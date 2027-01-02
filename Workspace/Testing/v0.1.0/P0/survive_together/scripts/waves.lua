-- scripts/waves.lua
-- How strong a wave is and which monsters it brings. The numbers are in defs/enemies.lua.

local DEFS = require("defs/enemies")
local ENEMIES, WAVES, SPAWNING = DEFS.ENEMIES, DEFS.WAVES, DEFS.SPAWNING

local NEW, BOSSES = {}, {} -- monsters that join later and bosses, earliest wave first
for id, def in pairs(ENEMIES) do
    if def.appears_wave then table.insert(def.wave_boss and BOSSES or NEW, id) end
end
local function Earlier(a, b)
    local x, y = ENEMIES[a].appears_wave, ENEMIES[b].appears_wave
    return x == y and a < b or x < y
end
table.sort(NEW, Earlier)
table.sort(BOSSES, Earlier)

local M = { BOSSES = BOSSES }

-- Days since the run began, with the part of the present day: 0 on the first morning, 1 on the second.
-- Strength and numbers grow with it all the time, not in steps at dawn.
function M.Progress(wave)
    return wave - 1 + math.max(0, math.min(1, TheWorld.state.time or 0))
end

-- 1 on the first morning. Multiplies health and bite damage.
function M.Strength(progress)
    return math.min(WAVES.max_strength, 1 + WAVES.growth_per_wave * progress)
end

-- How many monsters come at once at night, with a fraction. Most of the growth is here.
function M.Group(progress)
    return SPAWNING.night_group + SPAWNING.night_group_per_wave * progress
end

-- The same as a multiple of the first morning
function M.Numbers(progress)
    return M.Group(progress) / M.Group(0)
end

-- A whole number of monsters. A group of 5.3 is 6 in 3 of 10 cases. roll: 0 to 1, random unless given. share: only a part of them
function M.Count(progress, roll, share)
    local group = M.Group(progress) * (share or 1)
    return math.floor(group) + ((roll or math.random()) < group % 1 and 1 or 0)
end

-- The part of a night's monsters that are not spiders
function M.NewShare(wave)
    local first = NEW[1] and ENEMIES[NEW[1]].appears_wave
    if first == nil or wave < first then return 0 end
    return math.min(WAVES.new_share_max, WAVES.new_share + WAVES.new_share_per_wave * (wave - first))
end

-- Which monster spawns next at night. roll: 0 to 1, random unless given
function M.Pick(wave, roll)
    roll = roll or math.random()
    local share = M.NewShare(wave)
    if roll >= share then return "swarmer" end
    local total = 0
    for _, id in ipairs(NEW) do
        if ENEMIES[id].appears_wave <= wave then total = total + ENEMIES[id].mix end
    end
    local left = roll / share * total
    for _, id in ipairs(NEW) do
        if ENEMIES[id].appears_wave <= wave then
            left = left - ENEMIES[id].mix
            if left < 0 then return id end
        end
    end
    return "swarmer"
end

-- The boss of this wave, or nil
function M.Boss(wave)
    for _, id in ipairs(BOSSES) do if ENEMIES[id].appears_wave == wave then return id end end
end

-- Names of the monsters that come for the first time in this wave
function M.NewIn(wave)
    local out = {}
    for _, id in ipairs(NEW) do
        if ENEMIES[id].appears_wave == wave then out[#out + 1] = ENEMIES[id].name end
    end
    return out
end

-- Besiegers head for the Fortress, hunters for the players. Monsters without a fixed role alternate.
function M.Role(id, index)
    local role = ENEMIES[id].role
    if role == "besieger" or (role ~= "hunter" and index % 2 == 0) then return "SIEGER" end
    return "HUNTER"
end

return M
