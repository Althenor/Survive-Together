-- scripts/materials.lua
-- Prices such as { log = 4, gold = 2 }. "gold" is the shared treasury; everything else comes from the team's storage box.
-- "any_unique" is a unique material of any kind.

local ORDER = { "log", "rocks", "flint", "twigs", "cutgrass", "berries", "carrot", "petals", "gold", "marble", "minotaurhorn", "any_unique" }
local NAMES = {
    log = { "log", "logs" }, rocks = { "rock", "rocks" }, flint = { "flint", "flint" },
    twigs = { "twig", "twigs" }, cutgrass = { "grass", "grass" }, gold = { "gold", "gold" },
    berries = { "berry", "berries" }, carrot = { "carrot", "carrots" }, petals = { "petal", "petals" },
    marble = { "marble", "marble" }, minotaurhorn = { "Guardian's Horn", "Guardian's Horns" },
    any_unique = { "unique material", "unique materials" },
}

local WEIGHT = require("defs/materials")
local UNIQUE = require("defs/rarity").UNIQUE_MATERIALS
local BACKPACK_SIZE = require("defs/player").GATHERING.backpack_size
local CHARACTERS = require("defs/characters")

local M = { ORDER = ORDER }

-- Works on server and client
function M.BackpackSize(player)
    local trait = CHARACTERS[player.prefab]
    return BACKPACK_SIZE * (trait and trait.backpack_times or 1)
end

-- How heavy the backpack is: 0 to 1, a full one with only the heaviest material
function M.Load(counts, player)
    local load = 0
    for item, n in pairs(counts) do load = load + n * (WEIGHT.WEIGHTS[item] or WEIGHT.other_weight) end
    return math.min(1, load / (M.BackpackSize(player) * WEIGHT.HEAVIEST))
end

-- The share of speed lost by carrying these materials, and the extra damage Wolfgang gets from it
function M.Slowdown(counts, player)
    local load, trait = M.Load(counts, player), CHARACTERS[player.prefab]
    if trait and trait.backpack_times then return load * trait.slow_at_full, load * trait.damage_at_full end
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
M.STASHED = { log = true, rocks = true, flint = true, twigs = true, cutgrass = true, minotaurhorn = true, deerclops_eyeball = true }

-- These work on server and client: clients get copies through the BackpackState and StorageState RPCs.
function M.GetStorage(player)
    local storage = TheWorld.components.bastion_storage
    return storage and storage.counts or player._bastion_storage or {}
end

function M.GetBackpack(player)
    local backpack = player.components.bastion_backpack
    return backpack and backpack.counts or player._bastion_backpack or {}
end

-- Everything the player can call theirs: the team's storage, their backpack and their inventory
function M.Owned(player, item)
    local inv = player.components.inventory
    local _, carried = nil, 0
    if inv then _, carried = inv:Has(item, 1) end
    return (M.GetStorage(player)[item] or 0) + (M.GetBackpack(player)[item] or 0) + (carried or 0)
end

local function Stored(storage, item)
    if item ~= "any_unique" then return storage[item] or 0 end
    local total = 0
    for _, id in ipairs(UNIQUE) do total = total + (storage[id] or 0) end
    return total
end

-- Only storage counts. nil when affordable, otherwise what is still needed, e.g. "2 logs, 1 gold"
function M.Missing(cost, player, gold)
    local short, storage = {}, M.GetStorage(player)
    for _, item in ipairs(ORDER) do
        if cost[item] then
            local have = item == "gold" and (gold or 0) or Stored(storage, item)
            if have < cost[item] then short[item] = cost[item] - have end
        end
    end
    return next(short) ~= nil and M.Text(short) or nil
end

-- Server only. Takes everything or nothing; returns ok, message.
function M.Pay(cost, player)
    local missing = M.Missing(cost, player, TheWorld.bastion_gold)
    if missing then return false, "We still need " .. missing .. " in storage." end
    for item, n in pairs(cost) do
        if item == "gold" then
            TheWorld:AddBastionGold(-n)
        elseif item == "any_unique" then -- what the team has most of
            local storage = TheWorld.components.bastion_storage
            for _ = 1, n do
                local most = UNIQUE[1]
                for _, id in ipairs(UNIQUE) do if (storage.counts[id] or 0) > (storage.counts[most] or 0) then most = id end end
                storage:Add(most, -1)
            end
        else
            TheWorld.components.bastion_storage:Add(item, -n)
        end
    end
    return true
end

return M
