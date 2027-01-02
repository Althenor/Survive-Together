-- scripts/ambush.lua
-- When the Butcher Mole comes, and for whom. The numbers are in defs/enemies.lua, its behaviour in components/bastion_burrower.lua.

local RULES = require("defs/enemies").AMBUSH
local Walls = require("walls")

local Lookout = require("lookout")

local AROUND, KEEP_CLEAR, SIEGE_AT = 2, 6, 3 -- it starts this far outside the walls, and never comes up this close to the middle of the Keep

local M = {}

-- How many may come in this wave, and how many did. Decided when it is first asked for. roll: 0 to 1, random unless given
function M.Today(world, roll)
    local day = world.st_mole_wave
    if day == nil or day.wave ~= world.bastion_wave then
        roll = roll or math.random()
        day = { wave = world.bastion_wave, came = 0, most = roll < RULES.three_moles and 3 or roll < RULES.three_moles + RULES.two_moles and 2 or 1 }
        world.st_mole_wave = day
    end
    return day
end

-- calm: seconds since the last one left. roll: 0 to 1, random unless given
function M.Comes(wave, calm, roll)
    return wave >= RULES.ambush_from_wave and calm >= RULES.quiet_time and (roll or math.random()) < RULES.ambush_chance
end

function M.Living(players)
    local out = {}
    for _, p in ipairs(players) do
        if p:IsValid() and p.components.health and not p.components.health:IsDead() then out[#out + 1] = p end
    end
    return out
end

-- Those who can be reached: everyone but those on top of the Keep
function M.Hunted(players)
    local out = {}
    for _, p in ipairs(M.Living(players)) do
        if not Lookout.IsUp(p) then out[#out + 1] = p end
    end
    return out
end

-- A good place to throw stones at the roof of the Keep from: as close to the walls as it gets without digging under them, or
-- where it is when it is inside already. dist: to the middle of the Keep
function M.CanBesiege(x, z, dist) return dist >= KEEP_CLEAR and dist <= RULES.stone_range and Walls.Inside(x, z, SIEGE_AT) end

-- A point on land, min to max away from (x, z), and outside the fortress. inside_too: anywhere but at the Keep.
function M.FindLand(x, z, min, max, inside_too)
    for _ = 1, 16 do
        local a, r = math.random() * 2 * math.pi, min + math.random() * (max - min)
        local px, pz = x + math.cos(a) * r, z + math.sin(a) * r
        local free = not Walls.Inside(px, pz, AROUND)
            or inside_too and (px - TheWorld.bastion_anchor_x) ^ 2 + (pz - TheWorld.bastion_anchor_z) ^ 2 > KEEP_CLEAR ^ 2
        if free and TheWorld.Map:IsPassableAtPoint(px, 0, pz) then return px, pz end
    end
end

-- How much stronger the next one is than the first: every one that was killed adds to it (loot.lua counts them). For health, damage and XP
function M.Growth(beaten) return (1 + RULES.growth_per_kill) ^ (beaten or 0) end

-- Seconds between two bites. faster: how much faster than the first one, from Growth and rage together
function M.Cooldown(seconds, faster) return math.max(RULES.min_attack_cd, seconds / faster) end

-- strength: of the current wave. growth: see above
function M.Start(player, strength, growth)
    growth = growth or 1
    local x, _, z = player.Transform:GetWorldPosition()
    local sx, sz = M.FindLand(x, z, 14, 18)
    if sx == nil then return nil end
    local mole = SpawnPrefab("horde_butcher_mole")
    mole.Transform:SetPosition(sx, 0, sz)
    local unit, digger = mole.components.horde_unit, mole.components.bastion_burrower
    unit:SetStrength(strength * growth)
    unit.xp_value = math.floor(unit.stats.xp * growth + 0.5)
    digger.growth, digger.target = growth, player
    if player.components.talker then player.components.talker:Say("Something is digging towards me!") end
    return mole
end

-- A mole from a saved run. It waits below the ground for the players to come back
function M.Resume(saved)
    local mole = SpawnPrefab("horde_butcher_mole")
    mole.Transform:SetPosition(saved.x, 0, saved.z)
    local unit, digger = mole.components.horde_unit, mole.components.bastion_burrower
    unit:SetStrength(saved.strength)
    unit.xp_value = saved.xp
    mole.components.health:SetCurrentHealth(saved.health)
    digger.growth, digger.rounds, digger.alone = saved.growth, saved.rounds, -60
    return mole
end

return M
