-- scripts/draft.lua
-- Which three cards a level-up brings: 1. a weapon, 2. a skill, 3. an upgrade for the fortress.

local WEAPON_DATA = require("defs/weapons")
local POWERUPS = require("defs/powerups")
local FortUpgrades = require("fort_upgrades")

local M = {}

local function Any(list, random)
    return #list > 0 and list[math.min(#list, 1 + math.floor(random() * #list))] or nil
end

local function Sorted(defs)
    local ids = {}
    for id in pairs(defs) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end
local WEAPON_IDS, POWERUP_IDS = Sorted(WEAPON_DATA.WEAPONS), Sorted(POWERUPS)

-- Mostly the next level of a weapon the player has, sometimes a new one. Once nothing is left: more damage with everything (full = true).
function M.Weapon(levels, character, random)
    local upgrades, new, owned = {}, {}, 0
    for _, id in ipairs(WEAPON_IDS) do
        local level, only = levels[id] or 0, WEAPON_DATA.WEAPONS[id].only
        if level > 0 then
            owned = owned + 1
            if level < WEAPON_DATA.MAX_LEVEL then upgrades[#upgrades + 1] = id end
        elseif only == nil or only == character then
            new[#new + 1] = id
        end
    end
    if owned >= WEAPON_DATA.MAX_SLOTS then new = {} end
    if #upgrades > 0 and #new > 0 then
        if random() < WEAPON_DATA.NEW_WEAPON_CHANCE then upgrades = {} else new = {} end
    end
    local id = Any(upgrades, random) or Any(new, random)
    if id then return { kind = "weapon", id = id } end
    return { kind = "weapon", id = next(levels) or WEAPON_IDS[1], full = true }
end

-- Powerups that are still locked never come up
function M.Powerup(fortress, unlocked, random)
    local pool = {}
    for _, id in ipairs(POWERUP_IDS) do
        if FortUpgrades.Is(id) == fortress and unlocked(id) then pool[#pool + 1] = id end
    end
    local id = Any(pool, random)
    return id and { kind = "powerup", id = id }
end

-- levels: { [weapon id] = level }. unlocked: function(powerup id). random: 0 to 1, math.random unless given
function M.Roll(levels, character, unlocked, random)
    random = random or math.random
    return { M.Weapon(levels, character, random), M.Powerup(false, unlocked, random), M.Powerup(true, unlocked, random) }
end

return M
