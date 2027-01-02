-- scripts/draft.lua
-- Which three cards a level-up brings: 1. a weapon, 2. a skill, 3. an upgrade for the fortress.
-- Sometimes one of them makes way for a card that heals at once, one that collects all gems, or a stack of materials.

local WEAPON_DATA = require("defs/weapons")
local POWERUPS = require("defs/powerups")
local FortUpgrades = require("fort_upgrades")
local Rarity = require("rarity")
local PLAYER = require("defs/player")
local HEAL, GEMS, SUPPLY = PLAYER.HEAL_CARD, PLAYER.GEM_CARD, PLAYER.SUPPLY_CARD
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
-- rejected: { [weapon id] = true } for those the player never wants to see again.
function M.Weapon(levels, character, random, odds, rejected)
    rejected = rejected or {}
    local upgrades, new, pools, owned = {}, {}, Pools(), 0
    for _, id in ipairs(WEAPON_IDS) do
        local level, def = levels[id] or 0, WEAPON_DATA.WEAPONS[id]
        if level > 0 then
            owned = owned + 1
            if level < def.max_level and not rejected[id] then upgrades[#upgrades + 1] = id end
        elseif not rejected[id] and (def.only == nil or def.only == character) then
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
        and (def.needs_keep_level == nil or FortUpgrades.KeepLevel() >= def.needs_keep_level)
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
-- random: 0 to 1, math.random unless given. rejected: see M.Weapon. Where no skill or upgrade is left, there is a stack of materials.
function M.Roll(levels, character, unlocked, copies, odds, random, rejected)
    random = random or math.random
    local function Powerup(fortress) return M.Powerup(fortress, unlocked, random, odds, copies) or { kind = "supply", id = Any(M.SUPPLIES, random), amount = M.SupplySize(1, random()) } end
    return { M.Weapon(levels, character, random, odds, rejected), Powerup(false), Powerup(true) }
end

-- Whether a player may turn this card down for good: weapons, skills and fortress upgrades, but not healing, gems, materials or plain damage
function M.CanReject(card)
    return (card.kind == "weapon" or card.kind == "powerup") and not card.full and not card.slots_full
end

M.SUPPLIES = { "log", "rocks", "flint", "twigs", "cutgrass" }

-- How many pieces a stack has. roll: 0 to 1. Small stacks are likelier, but less so with every wave.
function M.SupplySize(wave, roll)
    local lean = math.max(1, SUPPLY.supply_lean - SUPPLY.supply_lean_less * (wave - 1))
    local steps = math.floor((SUPPLY.supply_most - SUPPLY.supply_least) / SUPPLY.supply_step)
    return SUPPLY.supply_least + SUPPLY.supply_step * math.min(steps, math.floor(roll ^ lean * (steps + 1)))
end

-- Puts these cards in the place of random ones, each with its own chance. gems: how many lie on the ground
function M.AddExtras(cards, wave, gems, random)
    random = random or math.random
    local free = { 1, 2, 3 }
    local function Place(card) cards[table.remove(free, math.min(#free, 1 + math.floor(random() * #free)))] = card end
    if random() < HEAL.heal_card_chance then Place({ kind = "heal", id = "heal_card" }) end
    if gems >= GEMS.gem_card_least and random() < GEMS.gem_card_chance then Place({ kind = "gems", id = "gem_card" }) end
    if random() < SUPPLY.supply_chance then Place({ kind = "supply", id = Any(M.SUPPLIES, random), amount = M.SupplySize(wave, random()) }) end
    return cards
end

return M
