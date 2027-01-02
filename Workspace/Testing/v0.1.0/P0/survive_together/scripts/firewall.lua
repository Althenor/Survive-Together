-- scripts/firewall.lua
-- Unlicensed Firewall: a magic attack sometimes leaves a burning line across its path. It hurts everything that stands in it,
-- also teammates and the fortress unless its maker has the Friendly Fire Department, but not the player who made it.

local DEF = require("defs/powerups").unlicensed_firewall
local FriendlyFire = require("friendly_fire")
local Hexed = require("components/bastion_hexed")

local TICK, REACH = 0.5, 1.3 -- seconds between burns, and how far from the line they reach
local M = { TICK = TICK }

function M.Chance(copies) return math.min(1, DEF.cast_chance * copies) end

-- A line of fire through (x, z), across the direction (ux, uz)
function M.Cast(player, copies, x, z, ux, uz)
    local half = DEF.fire_length / 2
    local ax, az, bx, bz = x - uz * half, z + ux * half, x + uz * half, z - ux * half
    local function Inside(px, pz)
        local along = (px - x) * -uz + (pz - z) * ux
        local across = (px - x) * ux + (pz - z) * uz
        return math.abs(along) <= half + REACH and math.abs(across) <= REACH
    end
    local left = math.floor(DEF.fire_seconds / TICK + 0.5)
    local task
    local function Burn()
        if not player:IsValid() then return task:Cancel() end
        for _, enemy in ipairs(TheWorld.components.spatial_grid:QueryRadius(x, z, half + REACH * 2)) do
            local ex, _, ez = enemy.Transform:GetWorldPosition()
            if Inside(ex, ez) then
                player.components.proc_engine:DealDamage(enemy, {
                    base_damage = DEF.fire_damage * copies * TICK, school = "Magic", proc_coeff = 0, proc_depth = 1, weapon_id = "unlicensed_firewall",
                })
            end
        end
        for _, at in ipairs({ -half, 0, half }) do Hexed.FireAt(x - uz * at, z + ux * at) end
        if player.components.proc_engine:GetPower("friendly_fire_department") <= 0 then
            FriendlyFire.Hit(player, Inside, DEF.player_damage * TICK, DEF.fort_damage * TICK, "unlicensed_firewall")
        end
        left = left - 1
        if left <= 0 then task:Cancel() end
    end
    task = TheWorld:DoPeriodicTask(TICK, Burn)
    TheWorld:QueueBastionAttack("unlicensed_firewall", ax, az, bx, bz, true) -- drawn along the line
    return task
end

-- After every attack with a magic weapon
function M.Try(player, px, pz, tx, tz, roll)
    local copies = player.components.proc_engine:GetPower("unlicensed_firewall")
    if copies <= 0 or (roll or math.random()) >= M.Chance(copies) then return false end
    local dx, dz = tx - px, tz - pz
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 0.001 then dx, dz, len = 1, 0, 1 end
    M.Cast(player, copies, tx, tz, dx / len, dz / len)
    return true
end

return M
