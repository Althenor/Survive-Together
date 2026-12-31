-- scripts/materials.lua
-- Prices such as { log = 4, gold = 2 }. "gold" is the shared treasury; everything else is an item the player carries.

local ORDER = { "log", "rocks", "flint", "twigs", "cutgrass", "berries", "carrot", "petals", "gold" }
local NAMES = {
    log = { "log", "logs" }, rocks = { "rock", "rocks" }, flint = { "flint", "flint" },
    twigs = { "twig", "twigs" }, cutgrass = { "grass", "grass" }, gold = { "gold", "gold" },
    berries = { "berry", "berries" }, carrot = { "carrot", "carrots" }, petals = { "petal", "petals" },
}

local M = { ORDER = ORDER }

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

-- Picked up straight into storage, even by characters who could eat them
M.STASHED = { log = true, rocks = true, flint = true, twigs = true, cutgrass = true }

-- Storage plus inventory. Works on server and client: clients get their storage through the StashState RPC.
function M.Count(player, item)
    local stash = player.components.bastion_stash and player.components.bastion_stash.counts or player._bastion_stash or {}
    local inv = player.components.inventory or (player.replica and player.replica.inventory)
    local _, carried = false, 0
    if inv then _, carried = inv:Has(item, 1) end
    return (stash[item] or 0) + (carried or 0)
end

-- nil when affordable, otherwise what is still needed, e.g. "2 logs, 1 gold"
function M.Missing(cost, player, gold)
    local short = {}
    for _, item in ipairs(ORDER) do
        if cost[item] then
            local have = item == "gold" and (gold or 0) or M.Count(player, item)
            if have < cost[item] then short[item] = cost[item] - have end
        end
    end
    return next(short) ~= nil and M.Text(short) or nil
end

-- Server only. Takes everything or nothing; returns ok, message.
function M.Pay(cost, player)
    local missing = M.Missing(cost, player, TheWorld.bastion_gold)
    if missing then return false, "I still need " .. missing .. "." end
    local stash = player.components.bastion_stash
    for item, n in pairs(cost) do
        if item == "gold" then
            TheWorld:AddBastionGold(-n)
        else
            local stored = math.min(n, stash.counts[item] or 0)
            stash:Add(item, -stored)
            if n > stored then player.components.inventory:ConsumeByName(item, n - stored) end
        end
    end
    return true
end

return M
