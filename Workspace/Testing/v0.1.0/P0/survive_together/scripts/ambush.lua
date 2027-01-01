-- scripts/ambush.lua
-- When the Butcher Mole comes, and for whom. The numbers are in defs/enemies.lua, its behaviour in components/bastion_burrower.lua.

local RULES = require("defs/enemies").AMBUSH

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

-- A point on land, min to max away from (x, z)
function M.FindLand(x, z, min, max)
    for _ = 1, 16 do
        local a, r = math.random() * 2 * math.pi, min + math.random() * (max - min)
        local px, pz = x + math.cos(a) * r, z + math.sin(a) * r
        if TheWorld.Map:IsPassableAtPoint(px, 0, pz) then return px, pz end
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
