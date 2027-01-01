-- scripts/draft.lua
-- Which three cards a level-up brings: 1. a weapon, 2. a skill, 3. an upgrade for the fortress.

local WEAPON_DATA = require("defs/weapons")
local POWERUPS = require("defs/powerups")
local FortUpgrades = require("fort_upgrades")
local Rarity = require("rarity")
local ODDS, OWNED_CHANCE = require("defs/rarity").ODDS, require("defs/rarity").OWNED_CHANCE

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

local function Pools() return { common = {}, rare = {}, unique = {} } end

-- Mostly the next level of a weapon the player has, sometimes a new one of a rolled tier.
-- Once nothing is left: more damage with everything (full = true).
function M.Weapon(levels, character, random, odds)
    local upgrades, new, pools, owned = {}, {}, Pools(), 0
    for _, id in ipairs(WEAPON_IDS) do
        local level, def = levels[id] or 0, WEAPON_DATA.WEAPONS[id]
        if level > 0 then
            owned = owned + 1
            if level < def.max_level then upgrades[#upgrades + 1] = id end
        elseif def.only == nil or def.only == character then
            new[#new + 1] = id
            table.insert(pools[Rarity.Of("weapon", id)], id)
        end
    end
    if owned >= WEAPON_DATA.MAX_SLOTS then new = {} end
    if #upgrades > 0 and #new > 0 then
        if random() < WEAPON_DATA.NEW_WEAPON_CHANCE then upgrades = {} else new = {} end
    end
    local id = Any(upgrades, random)
    if id == nil and #new > 0 then id = Any(pools[Rarity.Pick(odds or ODDS.level_up_cards, pools, random)], random) end
    if id then return { kind = "weapon", id = id } end
    return { kind = "weapon", id = next(levels) or WEAPON_IDS[1], full = true }
end

-- Whether a powerup is of any use to this player. schools: { [school] = true } for the weapons they have.
function M.Suits(def, character, schools, copies)
    return (def.only == nil or def.only == character) and (def.needs == nil or schools[def.needs] == true) and (def.after == nil or copies(def.after) > 0)
end

-- One more copy would do nothing: the skill only gets likelier, and already happens on every hit with each of these weapons
function M.IsCertain(id, copies, weapon_ids)
    local def = POWERUPS[id]
    if not def.chance_only then return false end
    local chance, least = def.base_proc_chance * Rarity.Power(id, copies), 1
    for _, weapon in ipairs(weapon_ids) do least = math.min(least, WEAPON_DATA.WEAPONS[weapon].proc_coeff) end
    return chance * least >= 1
end

-- Rolls the tier first. Within it, there is a good chance of another copy of something the player (or for the fortress: the team) has.
-- Left out: what is still locked, unique or limited ones that are taken, and what needs teammates when there are none.
function M.Powerup(fortress, unlocked, random, odds, copies)
    local pools = Pools()
    for _, id in ipairs(POWERUP_IDS) do
        local taken = copies(id) >= Rarity.Most(id)
        if FortUpgrades.Is(id) == fortress and unlocked(id) and not taken and not (POWERUPS[id].coop_only and #AllPlayers < 2) then
            table.insert(pools[Rarity.Of("powerup", id)], id)
        end
    end
    local tier = Rarity.Pick(odds or ODDS.level_up_cards, pools, random)
    if tier == nil then return end
    local mine = {}
    for _, id in ipairs(pools[tier]) do if copies(id) > 0 then mine[#mine + 1] = id end end
    local again = #mine > 0 and random() < OWNED_CHANCE
    return { kind = "powerup", id = Any(again and mine or pools[tier], random) }
end

-- levels: { [weapon id] = level }. unlocked, copies: function(powerup id). odds: an entry of ODDS in defs/rarity.lua.
-- random: 0 to 1, math.random unless given
function M.Roll(levels, character, unlocked, copies, odds, random)
    random = random or math.random
    return { M.Weapon(levels, character, random, odds), M.Powerup(false, unlocked, random, odds, copies), M.Powerup(true, unlocked, random, odds, copies) }
end

return M
