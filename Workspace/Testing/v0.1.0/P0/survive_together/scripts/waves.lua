-- scripts/waves.lua
-- How strong a wave is and which monsters it brings. The numbers are in defs/enemies.lua.

local DEFS = require("defs/enemies")
local ENEMIES, WAVES = DEFS.ENEMIES, DEFS.WAVES

local NEW = {} -- monsters that join later, weakest wave first
for id, def in pairs(ENEMIES) do
    if def.appears_at then NEW[#NEW + 1] = id end
end
table.sort(NEW, function(a, b)
    local x, y = ENEMIES[a].appears_at, ENEMIES[b].appears_at
    return x == y and a < b or x < y
end)

local M = {}

-- 1 for the first wave. Multiplies health and bite damage.
function M.Strength(wave)
    return math.min(WAVES.max_strength, 1 + WAVES.growth_per_wave * (wave - 1))
end

local function Comes(id, wave)
    return ENEMIES[id].appears_at <= M.Strength(wave) + 1e-6
end

-- Which monster spawns next at night. roll: 0 to 1, random unless given
function M.Pick(wave, roll)
    roll = roll or math.random()
    for _, id in ipairs(NEW) do
        if Comes(id, wave) then
            roll = roll - ENEMIES[id].spawn_share
            if roll < 0 then return id end
        end
    end
    return "swarmer"
end

-- Names of the monsters that come for the first time in this wave
function M.NewIn(wave)
    local out = {}
    for _, id in ipairs(NEW) do
        if Comes(id, wave) and not (wave > 1 and Comes(id, wave - 1)) then out[#out + 1] = ENEMIES[id].name end
    end
    return out
end

-- Besiegers head for the Citadel, hunters for the players. Monsters without a fixed role alternate.
function M.Role(id, index)
    local role = ENEMIES[id].role
    if role == "besieger" or (role ~= "hunter" and index % 2 == 0) then return "SIEGER" end
    return "HUNTER"
end

return M
