-- scripts/materials.lua
-- Prices such as { log = 4, gold = 2 }. "gold" is the shared treasury; everything else is an item the player carries.
-- inv is either components.inventory (server) or replica.inventory (client): both have Has().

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

-- nil when affordable, otherwise what is still needed, e.g. "2 logs, 1 gold"
function M.Missing(cost, inv, gold)
    local short = {}
    for _, item in ipairs(ORDER) do
        if cost[item] then
            local have = item == "gold" and (gold or 0) or 0
            if item ~= "gold" and inv ~= nil then
                local _, count = inv:Has(item, cost[item])
                have = count or 0
            end
            if have < cost[item] then short[item] = cost[item] - have end
        end
    end
    return next(short) ~= nil and M.Text(short) or nil
end

-- Server only. Takes everything or nothing; returns ok, message.
function M.Pay(cost, player)
    local inv = player and player.components.inventory
    local missing = M.Missing(cost, inv, TheWorld.bastion_gold)
    if missing then return false, "I still need " .. missing .. "." end
    for item, n in pairs(cost) do
        if item == "gold" then
            TheWorld:AddBastionGold(-n)
        else
            inv:ConsumeByName(item, n)
        end
    end
    return true
end

return M
