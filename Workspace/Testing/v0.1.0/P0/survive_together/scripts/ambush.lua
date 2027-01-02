-- scripts/ambush.lua
-- When the Butcher Mole comes, and for whom. The numbers are in defs/enemies.lua, its behaviour in components/bastion_burrower.lua.

local RULES = require("defs/enemies").AMBUSH
local Walls = require("walls")

local Lookout = require("lookout")

local AROUND, KEEP_CLEAR = 2, 5 -- it starts this far outside the walls, and never comes up this close to the middle of the Keep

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

-- Those it can hunt: everyone but those on top of the Keep
function M.Hunted(players)
    local out = {}
    for _, p in ipairs(M.Living(players)) do
        if not Lookout.IsUp(p) then out[#out + 1] = p end
    end
    return out
end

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

-- How much stronger the next one is than the first: every one that came before adds to it
function M.Growth(before) return (1 + RULES.growth_per_ambush) ^ (before or 0) end

-- strength: of the current wave, times Growth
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
