-- scripts/firewall.lua
-- Unlicensed Firewall: a magic attack sometimes leaves a burning line across its path. It hurts everything that stands in it,
-- and teammates and the fortress just as much, unless its maker has the Friendly Fire Department. Only its maker is safe.
-- Every second it may deal critical damage: one roll for everything in the fire.

local POWERUPS = require("defs/powerups")
local DEF, PERMIT = POWERUPS.unlicensed_firewall, POWERUPS.retroactive_permit
local FriendlyFire = require("friendly_fire")
local Hexed = require("components/bastion_hexed")

local TICK, REACH = 1, 1.3 -- seconds between burns, and how far from the line they reach
local M = { TICK = TICK }

function M.Chance(copies) return math.min(1, DEF.cast_chance * copies) end

-- Its length, damage per second before all bonuses, and burning time. roll: 0 to 1, random unless given
function M.Size(copies, permits, roll)
    local length = DEF.fire_length_min + (roll or math.random()) * (DEF.fire_length_max - DEF.fire_length_min)
    return length + permits * PERMIT.fire_length_per_stack, DEF.fire_damage * copies * (1 + permits * PERMIT.fire_damage_per_stack), DEF.fire_seconds + permits * PERMIT.fire_seconds_per_stack
end

-- A line of fire through (x, z), across the direction (ux, uz)
function M.Cast(player, copies, x, z, ux, uz, roll)
    local procs = player.components.proc_engine
    local permits = procs:GetPower("retroactive_permit")
    local length, damage, seconds = M.Size(copies, permits, roll)
    local half = length / 2
    local ax, az, bx, bz = x - uz * half, z + ux * half, x + uz * half, z - ux * half
    local function Inside(px, pz)
        local along = (px - x) * -uz + (pz - z) * ux
        local across = (px - x) * ux + (pz - z) * uz
        return math.abs(along) <= half + REACH and math.abs(across) <= REACH
    end
    local left = math.floor(seconds / TICK + 0.5)
    local task
    local function Burn()
        if not player:IsValid() then return task:Cancel() end
        local tier, factor = procs:RollOvercrit(procs:GetTotalCritChance())
        for _, enemy in ipairs(TheWorld.components.spatial_grid:QueryRadius(x, z, half + REACH * 2)) do
            local ex, _, ez = enemy.Transform:GetWorldPosition()
            if Inside(ex, ez) then
                procs:DealDamage(enemy, {
                    base_damage = damage * TICK, school = "Magic", crit = { tier, factor }, proc_coeff = 0, proc_depth = 1, weapon_id = "unlicensed_firewall",
                })
            end
        end
        for _, at in ipairs({ -half, 0, half }) do Hexed.FireAt(x - uz * at, z + ux * at) end
        if procs:GetPower("friendly_fire_department") <= 0 then
            local same = damage * TICK * factor * procs:GetDamageFactor("Magic")
            FriendlyFire.Hit(player, Inside, same, same, "unlicensed_firewall")
        end
        left = left - 1
        if left <= 0 then task:Cancel() end
    end
    task = TheWorld:DoPeriodicTask(TICK, Burn)
    TheWorld:QueueBastionAttack("unlicensed_firewall_" .. permits, ax, az, bx, bz, true) -- drawn along the line
    return task
end

-- After every attack with a magic weapon
function M.Try(player, px, pz, tx, tz, roll, length_roll)
    local copies = player.components.proc_engine:GetPower("unlicensed_firewall")
    if copies <= 0 or (roll or math.random()) >= M.Chance(copies) then return false end
    local dx, dz = tx - px, tz - pz
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 0.001 then dx, dz, len = 1, 0, 1 end
    M.Cast(player, copies, tx, tz, dx / len, dz / len, length_roll)
    return true
end

return M
