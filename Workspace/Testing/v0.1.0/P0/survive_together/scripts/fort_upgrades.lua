-- scripts/fort_upgrades.lua
-- Fortress upgrades from level-up cards: the powerups of the group "fortress" in defs/powerups.lua.
-- Every player's copies count for the whole fort. Used by components/bastion_pad.lua, and once a second by modmain.lua.

local POWERUPS = require("defs/powerups")
local Rarity = require("rarity")
local Damage = require("damage")
local FORTRESS = require("defs/pads").FORTRESS
local WALL_LINE = FORTRESS.wall
local MAX_KICK = require("defs/effects").most_push
local SPIKE_REACH = 2.5 -- from the line of the walls; enemies bite from 1.6 away
local HALF_PIECE = 3      -- half the length of a wall piece
local SLOWEST = 0.4   -- however many copies, enemies keep this share of their speed

local M = {}

function M.Is(id) return POWERUPS[id] ~= nil and POWERUPS[id].group == "fortress" end

function M.KeepLevel()
    for _, pad in ipairs(TheWorld.bastion_pads or {}) do
        if pad:IsValid() and pad.components.bastion_pad.pad_type == "CITADEL" then return pad.components.bastion_pad.tier end
    end
    return 0
end

-- Copies of the whole team
function M.Stacks(id)
    local total = 0
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p.components.proc_engine then total = total + p.components.proc_engine:GetStacks(id) end
    end
    return total
end

function M.Power(id) return Rarity.Power(id, M.Stacks(id)) end

local function Bonus(id, field) return M.Power(id) * POWERUPS[id][field] end

function M.HealthMult() return 1 + Bonus("beefalo_wool_insulation", "fort_health_per_stack") end
function M.TowerSpeed() return Bonus("unionized_wrench", "turret_rof_per_stack") end
function M.TowerDamage() return 1 + Bonus("pointier_ammunition", "turret_damage_per_stack") end
function M.TowerRange() return 1 + Bonus("nosy_lookout", "turret_range_per_stack") end
function M.Thorns() return Bonus("illegal_gate_spikes", "gate_thorns_per_stack") end

function M.OnTowerHit(enemy)
    local stacks, def = M.Power("frozen_cannon_grease"), POWERUPS.frozen_cannon_grease
    if stacks > 0 and enemy.components.horde_unit then
        enemy.components.horde_unit:ApplySlow(math.max(SLOWEST, 1 - stacks * def.chill_per_stack), def.slow_duration)
    end
end

-- Straight away from the wall, to the side the enemy is on
function M.Kick(enemy)
    local strength = math.min(MAX_KICK, Bonus("trampoline_battlements", "wall_kick_per_stack"))
    local cx, cz = TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z
    if strength <= 0 or cx == nil or enemy.components.horde_unit == nil or enemy.components.health:IsDead() then return end
    local x, _, z = enemy.Transform:GetWorldPosition()
    local dx, dz = x - cx, z - cz
    local out = math.max(math.abs(dx), math.abs(dz)) < WALL_LINE and -1 or 1
    if math.abs(dx) > math.abs(dz) then
        enemy.components.horde_unit:ApplyKnockback(dx < 0 and -out or out, 0, strength)
    else
        enemy.components.horde_unit:ApplyKnockback(0, dz < 0 and -out or out, strength)
    end
end

-- A wall, gate or tower breaks
function M.OnBreak(pad)
    local stacks, def = M.Power("explosive_rubble"), POWERUPS.explosive_rubble
    local grid = TheWorld.components.spatial_grid
    if stacks == 0 or grid == nil then return end
    local x, _, z = pad.Transform:GetWorldPosition()
    for _, enemy in ipairs(grid:QueryRadius(x, z, def.rubble_radius)) do
        if enemy.components.health and not enemy.components.health:IsDead() then
            Damage.HitEnemy(enemy, stacks * def.rubble_damage, "explosive_rubble", pad, "bastion_tower")
        end
    end
    if TheWorld.QueueBastionAttack then TheWorld:QueueBastionAttack("explosive_rubble", x, z, x, z) end
end

-- A Torch Stand is destroyed. The blast is a square: the torch's own one, and torch_blast_squares more in each direction.
function M.OnTorchBreak(torch)
    local damage, grid = Bonus("gunpowder_torches", "torch_blast_damage"), TheWorld.components.spatial_grid
    if damage <= 0 or grid == nil then return end
    local x, _, z = torch.Transform:GetWorldPosition()
    local reach = POWERUPS.gunpowder_torches.torch_blast_squares + 0.5
    for _, enemy in ipairs(grid:QueryRadius(x, z, reach * math.sqrt(2))) do
        local ex, _, ez = enemy.Transform:GetWorldPosition()
        if math.abs(ex - x) <= reach and math.abs(ez - z) <= reach then Damage.HitEnemy(enemy, damage, "gunpowder_torches", torch, "bastion_tower") end
    end
    if TheWorld.QueueBastionAttack then TheWorld:QueueBastionAttack("gunpowder_torches", x, z, x, z) end
end

-- The share of the gems on the ground that comes in at dawn with this many copies
function M.DawnGems(copies)
    local def = POWERUPS.morning_cleanup_crew
    return copies > 0 and math.min(1, def.dawn_gems + def.dawn_gems_per_copy * (copies - 1)) or 0
end

-- At dawn. held: the Keep did not fall that night
function M.OnDawn(held)
    local share = held and M.DawnGems(M.Stacks("morning_cleanup_crew")) or 0
    if share > 0 and TheWorld.components.xp_manager:BringIn(share) > 0 then
        TheNet:Announce("The Morning Clean-Up Crew sweeps up the gems!")
    end
end

-- Spikes shoot out of every standing wall and gate that has an enemy close to it, on either side
function M.Spikes(world)
    local damage, grid = Bonus("pop_up_spikes", "spike_damage"), world.components.spatial_grid
    if damage <= 0 or grid == nil then return end
    local cx, cz, hit = world.bastion_anchor_x, world.bastion_anchor_z, {}
    for _, pad in ipairs(world.bastion_pads) do
        local bp = pad:IsValid() and pad.components.bastion_pad
        if bp and (bp.pad_type == "WALL" or bp.pad_type == "GATE") and bp.tier > 0 and not bp.is_destroyed then
            local px, _, pz = pad.Transform:GetWorldPosition()
            local along_x, side = math.abs(pz - cz) > math.abs(px - cx), nil
            for _, enemy in ipairs(grid:QueryRadius(px, pz, HALF_PIECE + 1)) do
                local x, _, z = enemy.Transform:GetWorldPosition()
                local off = along_x and z - pz or x - px
                if math.abs(off) <= SPIKE_REACH and not hit[enemy] and not enemy.components.health:IsDead() then
                    hit[enemy], side = true, off < 0 and -1 or 1
                    Damage.HitEnemy(enemy, damage, "pop_up_spikes", pad, "gate_thorns")
                end
            end
            if side and world.QueueBastionAttack then -- from the foot of the wall, and the direction it runs in
                local sx, sz = px + (along_x and 0 or side), pz + (along_x and side or 0)
                world:QueueBastionAttack("pop_up_spikes", sx, sz, sx + (along_x and 1 or 0), sz + (along_x and 0 or 1))
            end
        end
    end
end

-- More copies hit harder but less often
function M.SpikeSeconds() return POWERUPS.pop_up_spikes[M.Stacks("pop_up_spikes") > 1 and "spike_seconds_more" or "spike_seconds"] end

-- What some cards add to the fort. It stays, even when the player who picked the card leaves.
local BUILDINGS = {
    { card = "sales_stall", prefab = "st_stall", at = "stall", key = "bastion_stall", says = "A sales stall opens in the fortress!" },
    { card = "cosy_hearth", prefab = "st_hearth", at = "hearth", key = "bastion_hearth", says = "A cosy hearth burns in the fortress!" },
}

function M.Build(world)
    for _, b in ipairs(BUILDINGS) do
        if world[b.key] == nil and M.Stacks(b.card) > 0 then
            local spot, inst = FORTRESS[b.at], SpawnPrefab(b.prefab)
            inst.Transform:SetPosition(world.bastion_anchor_x + spot.dx, 0, world.bastion_anchor_z + spot.dz)
            if inst.st_level then inst.st_level:set(1) end -- the stall; market.lua raises it
            world[b.key] = inst
            local puff = SpawnPrefab("collapse_small")
            if puff then puff.Transform:SetPosition(inst.Transform:GetWorldPosition()) end
            TheNet:Announce(b.says)
        end
    end
end

-- Once a second: new health limits, repairs, and healing inside the walls
function M.Tick(world)
    M.Build(world)
    local repair = Bonus("night_shift_masons", "fort_repair_per_stack")
    for _, pad in ipairs(world.bastion_pads or {}) do
        if pad:IsValid() then pad.components.bastion_pad:Maintain(repair) end
    end
    world._spike_wait = (world._spike_wait or 0) + 1
    if world._spike_wait >= M.SpikeSeconds() then
        world._spike_wait = 0
        M.Spikes(world)
    end
    local heal = Bonus("cosy_hearth", "hearth_heal_per_stack")
    if heal <= 0 then return end
    for _, p in ipairs(AllPlayers) do
        local health = p:IsValid() and p.components.health
        if health and not health:IsDead() and health:GetPercent() < 1 then
            local x, _, z = p.Transform:GetWorldPosition()
            if math.max(math.abs(x - world.bastion_anchor_x), math.abs(z - world.bastion_anchor_z)) < WALL_LINE then
                health:DoDelta(heal, true, "cosy_hearth")
            end
        end
    end
end

return M
