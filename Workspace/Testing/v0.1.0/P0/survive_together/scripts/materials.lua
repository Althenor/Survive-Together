-- scripts/materials.lua
-- Prices such as { log = 4, gold = 2 }. "gold" is the shared treasury; everything else comes from the backpack of the player
-- who pays, and then from the team's storage box.
-- "any_unique" is a unique material of any kind. "fruit_or_mushroom" is raw food from the inventory of the player who pays:
-- food never goes into storage.

local ORDER = { "log", "rocks", "flint", "twigs", "cutgrass", "fruit_or_mushroom", "berries", "carrot", "petals", "gold", "goldnugget", "marble", "moonrocknugget", "gears", "silk", "houndstooth", "st_iron", "minotaurhorn", "any_unique" }
local NAMES = {
    log = { "log", "logs" }, rocks = { "rock", "rocks" }, flint = { "flint", "flint" },
    twigs = { "twig", "twigs" }, cutgrass = { "grass", "grass" }, gold = { "gold", "gold" },
    berries = { "berry", "berries" }, carrot = { "carrot", "carrots" }, petals = { "petal", "petals" },
    goldnugget = { "gold nugget", "gold nuggets" }, moonrocknugget = { "moon rock", "moon rocks" }, gears = { "gears", "gears" },
    marble = { "marble", "marble" }, minotaurhorn = { "Guardian's Horn", "Guardian's Horns" },
    st_iron = { "iron", "iron" }, silk = { "silk", "silk" }, houndstooth = { "hound's tooth", "hound's teeth" },
    any_unique = { "unique material", "unique materials" }, fruit_or_mushroom = { "fruit or mushroom", "fruits or mushrooms" },
}

-- Taken in this order: first what is bad to eat, last what is worth cooking
local FRUIT = { "red_cap", "durian", "green_cap", "blue_cap", "moon_cap", "berries", "berries_juicy", "fig", "cave_banana", "watermelon", "pomegranate", "dragonfruit" }

local WEIGHT = require("defs/materials")
local UNIQUE = require("defs/rarity").UNIQUE_MATERIALS
local BACKPACK_SIZE = require("defs/player").GATHERING.backpack_size
local CHARACTERS = require("defs/characters")

local M = { ORDER = ORDER }

-- Works on server and client
function M.BackpackSize(player)
    local trait = CHARACTERS[player.prefab]
    return trait and trait.backpack_items or BACKPACK_SIZE
end

-- How heavy the backpack is, 0 to 1. A rock weighs the same for everyone, however many they can carry, but Wolfgang is strong:
-- for him 1 is his own backpack full of the heaviest material.
function M.Load(counts, player)
    local load = 0
    for item, n in pairs(counts) do load = load + n * (WEIGHT.WEIGHTS[item] or WEIGHT.other_weight) end
    local trait = CHARACTERS[player.prefab]
    return math.min(1, load / ((trait and trait.slow_at_full and trait.backpack_items or BACKPACK_SIZE) * WEIGHT.HEAVIEST))
end

-- Wolfgang hits less hard on an empty stomach, but not as a werewolf: the share of his extra damage that is left.
-- Works on server and client; clients do not need to know about the werewolf, whose backpack is empty.
function M.WellFed(player)
    local trait, hunger = CHARACTERS[player.prefab], player.components.hunger or player.replica and player.replica.hunger
    local wolf = player.components.bastion_werewolf
    if trait == nil or trait.hungry_below == nil or hunger == nil or wolf and wolf.active then return 1 end
    return hunger:GetPercent() <= trait.hungry_below and 1 - trait.hungry_damage or 1
end

-- The share of speed lost by carrying these materials, and the extra damage Wolfgang gets from it
function M.Slowdown(counts, player)
    local load, trait = M.Load(counts, player), CHARACTERS[player.prefab]
    if trait and trait.slow_at_full then return load * trait.slow_at_full, load * trait.damage_at_full * M.WellFed(player) end
    return load * WEIGHT.max_slowdown, 0
end

local function Amount(item, n)
    return string.format("%d %s", n, NAMES[item][n == 1 and 1 or 2])
end

function M.Text(cost)
    local parts = {}
    for _, item in ipairs(ORDER) do
        if cost[item] then parts[#parts + 1] = Amount(item, cost[item]) end
    end
    return #parts > 0 and table.concat(parts, ", ") or "free"
end

-- Progress towards a cost, e.g. "3/5 grass, 2/2 rocks"
function M.Progress(cost, have)
    local parts = {}
    for _, item in ipairs(ORDER) do
        if cost[item] then
            parts[#parts + 1] = string.format("%d/%d %s", math.min(have[item] or 0, cost[item]), cost[item], NAMES[item][2])
        end
    end
    return table.concat(parts, ", ")
end

-- Always carried in the backpack, even by characters who could eat them
M.STASHED = { log = true, rocks = true, flint = true, twigs = true, cutgrass = true, minotaurhorn = true, deerclops_eyeball = true, dragon_scales = true, opalpreciousgem = true, st_iron = true }

-- Things to plant stay in the inventory, so that they can be planted. These went into storage before.
M.PLANTS = {}
for _, id in ipairs({ "pinecone", "twiggy_nut", "palmcone_seed", "acorn", "dug_grass", "dug_sapling", "dug_sapling_moon", "dug_berrybush",
    "dug_berrybush2", "dug_berrybush_juicy", "dug_marsh_bush", "dug_rock_avocado_bush", "dug_bananabush", "dug_monkeytail" }) do M.PLANTS[id] = true end

-- These work on server and client: clients get copies through the BackpackState and StorageState RPCs.
function M.GetStorage(player)
    local storage = TheWorld.components.bastion_storage
    return storage and storage.counts or player._bastion_storage or {}
end

function M.GetBackpack(player)
    local backpack = player.components.bastion_backpack
    return backpack and backpack.counts or player._bastion_backpack or {}
end

-- How many of an item are in the player's inventory. Clients only have DST's copy of it.
local function Carried(player, item)
    local inv = player.components.inventory or player.replica and player.replica.inventory
    return inv and select(2, inv:Has(item, 1)) or 0
end

local function CarriedFruit(player)
    local total = 0
    for _, item in ipairs(FRUIT) do total = total + Carried(player, item) end
    return total
end

-- Everything the player can call theirs: the team's storage, their backpack and their inventory
function M.Owned(player, item)
    local inv = player.components.inventory
    local _, carried = nil, 0
    if inv then _, carried = inv:Has(item, 1) end
    return (M.GetStorage(player)[item] or 0) + (M.GetBackpack(player)[item] or 0) + (carried or 0)
end

-- item: also any_unique
local function Count(storage, item)
    if item ~= "any_unique" then return storage[item] or 0 end
    local total = 0
    for _, id in ipairs(UNIQUE) do total = total + (storage[id] or 0) end
    return total
end

local function Short(cost, player, gold)
    local short, storage, pack = {}, M.GetStorage(player), M.GetBackpack(player)
    for _, item in ipairs(ORDER) do
        if cost[item] then
            local have = item == "gold" and (gold or 0) or item == "fruit_or_mushroom" and CarriedFruit(player) or Count(pack, item) + Count(storage, item)
            if have < cost[item] then short[item] = cost[item] - have end
        end
    end
    return short
end

-- The backpack and the storage count, and the inventory for fruits. nil when affordable, otherwise what is still needed, e.g. "2 logs, 1 gold"
function M.Missing(cost, player, gold)
    local short = Short(cost, player, gold)
    return next(short) ~= nil and M.Text(short) or nil
end

-- First from the player's own backpack, then from storage
local function Take(player, item, n)
    local pack, carried = player.components.bastion_backpack, math.min(n, M.GetBackpack(player)[item] or 0)
    if pack and carried > 0 then pack:Add(item, -carried) else carried = 0 end
    if n > carried then TheWorld.components.bastion_storage:Add(item, carried - n) end
end

-- Server only. Takes everything or nothing; returns ok, message.
function M.Pay(cost, player)
    local short, lines = Short(cost, player, TheWorld.bastion_gold), {}
    local fruit = short.fruit_or_mushroom
    short.fruit_or_mushroom = nil
    if next(short) then lines[1] = "We still need " .. M.Text(short) .. "." end
    if fruit then lines[#lines + 1] = "I must carry " .. fruit .. " more " .. NAMES.fruit_or_mushroom[fruit == 1 and 1 or 2] .. "." end
    if #lines > 0 then return false, table.concat(lines, " ") end
    for item, n in pairs(cost) do
        if item == "gold" then
            TheWorld:AddBastionGold(-n)
        elseif item == "fruit_or_mushroom" then
            for _, food in ipairs(FRUIT) do
                local taken = math.min(n, Carried(player, food))
                if taken > 0 then player.components.inventory:ConsumeByName(food, taken) end
                n = n - taken
            end
        elseif item == "any_unique" then -- what there is most of
            local storage, pack = M.GetStorage(player), M.GetBackpack(player)
            for _ = 1, n do
                local most, best = UNIQUE[1], -1
                for _, id in ipairs(UNIQUE) do
                    local have = (storage[id] or 0) + (pack[id] or 0)
                    if have > best then most, best = id, have end
                end
                Take(player, most, 1)
            end
        else
            Take(player, item, n)
        end
    end
    return true
end

return M
