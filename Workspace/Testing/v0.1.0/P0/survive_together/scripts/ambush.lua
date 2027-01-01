-- scripts/ambush.lua
-- When the Butcher Mole comes, and for whom. The numbers are in defs/enemies.lua, its behaviour in components/bastion_burrower.lua.

local RULES = require("defs/enemies").AMBUSH
local Walls = require("walls")

local KEEP_OUT, AROUND = 0.6, 2 -- units outside the walls: as close as it comes, and where it turns the corners

local M = {}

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

-- Those it can hunt: the fortress is out of its reach, and so is everyone inside
function M.Outside(players)
    local out = {}
    for _, p in ipairs(M.Living(players)) do
        local x, _, z = p.Transform:GetWorldPosition()
        if not Walls.Inside(x, z, KEEP_OUT + 0.4) then out[#out + 1] = p end
    end
    return out
end

-- The next point on the way from (x, z) to (tx, tz) that leads around the fortress, never through it
function M.Steer(x, z, tx, tz)
    if Walls.Crossing(x, z, tx, tz, KEEP_OUT) == nil then return tx, tz end
    local cx, cz, half = TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z, require("defs/pads").FORTRESS.wall + AROUND
    local best, best_x, best_z = 1e12, tx, tz
    for _, corner in ipairs({ { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }) do
        local px, pz = cx + corner[1] * half, cz + corner[2] * half
        if Walls.Crossing(x, z, px, pz, KEEP_OUT) == nil then
            local way = math.sqrt((px - x) ^ 2 + (pz - z) ^ 2) + math.sqrt((tx - px) ^ 2 + (tz - pz) ^ 2)
            if Walls.Crossing(px, pz, tx, tz, KEEP_OUT) then way = way + 2 * half end -- one more corner to turn
            if way < best then best, best_x, best_z = way, px, pz end
        end
    end
    return best_x, best_z
end

-- A point on land and outside the fortress, min to max away from (x, z)
function M.FindLand(x, z, min, max)
    for _ = 1, 16 do
        local a, r = math.random() * 2 * math.pi, min + math.random() * (max - min)
        local px, pz = x + math.cos(a) * r, z + math.sin(a) * r
        if not Walls.Inside(px, pz, AROUND) and TheWorld.Map:IsPassableAtPoint(px, 0, pz) then return px, pz end
    end
end

-- strength: of the current wave
function M.Start(player, strength)
    local x, _, z = player.Transform:GetWorldPosition()
    local sx, sz = M.FindLand(x, z, 14, 18)
    if sx == nil then return nil end
    local mole = SpawnPrefab("horde_butcher_mole")
    mole.Transform:SetPosition(sx, 0, sz)
    mole.components.horde_unit:SetStrength(strength)
    mole.components.bastion_burrower.target = player
    if player.components.talker then player.components.talker:Say("Something is digging towards me!") end
    return mole
end

return M
