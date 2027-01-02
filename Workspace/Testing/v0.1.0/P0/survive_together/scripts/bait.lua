-- scripts/bait.lua
-- Rotten food on the ground: monsters on their way past stop and eat it. One piece of a stack is one meal, for a few of them
-- at once. A monster eats only once, a boss several times. Server only; components/horde_unit.lua does the walking, and
-- components/bastion_burrower.lua for the Butcher Mole. The numbers are in defs/enemies.lua.

local RULES = require("defs/enemies").BAIT
local WAVE_BOSS_MEALS = require("defs/enemies").BOSSES.wave_boss_meals
local Walls = require("walls")
local Scarecrow = require("scarecrow")

local REACH = 1.5     -- this close, it eats
local STILL = 0.5     -- seconds after its last bite during which a monster still counts as eating

local M = { IDS = { "spoiled_food", "rottenegg", "spoiled_fish", "spoiled_fish_small" } }
local baits = {} -- item -> { eaters = { unit = time of its last bite, or false on its way }, done = share of this meal, last = time }

function M.Add(item)
    baits[item] = { eaters = {}, done = 0 }
    item:ListenForEvent("onremove", function() baits[item] = nil end)
end

local function IsBoss(unit) return unit.stats ~= nil and unit.stats.boss == true end

local function MostMeals(unit)
    if not IsBoss(unit) then return 1 end
    return unit.stats.wave_boss and WAVE_BOSS_MEALS or RULES.boss_meals
end

local function Lies(item) return item:IsValid() and not item:IsInLimbo() end

-- Those on their way to it or eating. Forgets the dead and those who have left.
local function Count(item, bait)
    local n = 0
    for unit in pairs(bait.eaters) do
        if unit.inst:IsValid() and not unit.inst.components.health:IsDead() and unit.meal == item then n = n + 1 else bait.eaters[unit] = nil end
    end
    return n
end

-- What this monster eats next, or nil, and how far away it is. Only one that is walking looks for something new.
function M.Find(unit, x, z)
    local item = unit.meal
    if item and (baits[item] == nil or not Lies(item)) then item, unit.meal = nil, nil end
    if item then
        local ix, _, iz = item.Transform:GetWorldPosition()
        local dist = math.sqrt((ix - x) ^ 2 + (iz - z) ^ 2)
        if dist <= RULES.bait_range * 1.5 and Walls.Between(x, z, ix, iz) == nil then return item, dist end
        unit.meal = nil -- pushed away, or a wall went up
        return
    end
    if unit.fed or not unit.moving_forward then return end
    local best, best_d
    for food, bait in pairs(baits) do
        if Lies(food) then
            local ix, _, iz = food.Transform:GetWorldPosition()
            local d = math.sqrt((ix - x) ^ 2 + (iz - z) ^ 2)
            if d <= RULES.bait_range and (best_d == nil or d < best_d) and Count(food, bait) < RULES.bait_eaters
                and Scarecrow.Near(ix, iz) == nil and Walls.Between(x, z, ix, iz) == nil then
                best, best_d = food, d
            end
        end
    end
    if best then
        unit.meal = best
        baits[best].eaters[unit] = false
    end
    return best, best_d
end

-- Whether it stands still at its food right now
function M.IsEating(unit)
    local bait = unit.meal and baits[unit.meal]
    return bait ~= nil and GetTime() - (bait.eaters[unit] or -9) < STILL
end

-- Called again and again while the monster stands at its food. Returns false as long as it is still on its way.
function M.Eat(unit, dist)
    if dist > REACH then return false end
    local item, now = unit.meal, GetTime()
    local bait = baits[item]
    bait.eaters[unit] = now
    local n, boss = 0, false
    for _, bite in pairs(bait.eaters) do if bite and now - bite < STILL then n = n + 1 end end
    for eater, bite in pairs(bait.eaters) do boss = boss or bite and IsBoss(eater) end
    local seconds = boss and RULES.boss_meal_seconds or n >= RULES.bait_eaters and RULES.bait_seconds_full or RULES.bait_seconds
    bait.done = bait.done + math.min(STILL, now - (bait.last or now)) / seconds
    bait.last = now
    if bait.done >= 1 then
        for eater, bite in pairs(bait.eaters) do
            if bite then
                eater.meals = (eater.meals or 0) + 1
                eater.fed = eater.meals >= MostMeals(eater)
            end
            eater.meal = nil
        end
        bait.eaters, bait.done, bait.last = {}, 0, nil
        local stack = item.components.stackable
        local piece = stack and stack:Get() or item -- the item itself when it is the last one
        piece:Remove()
    end
    return true
end

return M
