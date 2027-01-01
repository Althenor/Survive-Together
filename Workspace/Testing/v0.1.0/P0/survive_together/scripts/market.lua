-- scripts/market.lua
-- The sales stall: materials for gold. Each purchase makes the same material dearer until dawn, and every day starts a little
-- dearer than the last. Prices: defs/market.lua. The stall itself: prefabs/st_stall.lua.

local DATA = require("defs/market")
local CardText = require("draft_card_text")
local WEIGHTS = require("defs/materials").WEIGHTS

local M = { ORDER = { "log", "rocks", "cutgrass", "twigs", "flint", "marble", "meat" }, REACH = 4 }

-- bought: how many times today
function M.Price(id, wave, bought)
    local r = DATA.RULES
    return math.ceil(DATA.GOODS[id].price * r.price_day ^ (wave - 1) * math.min(r.price_most, (1 + r.price_up) ^ bought) - 1e-6)
end

-- Works on server and client: the stall carries what was bought today
function M.Find(player)
    local x, _, z = player.Transform:GetWorldPosition()
    return TheSim:FindEntities(x, 0, z, M.REACH, { "st_stall" })[1]
end

function M.Bought(stall) return CardText.UnpackCounts(stall.st_bought:value()) end

-- Server only. Returns ok, message.
function M.Buy(player, id)
    local goods, stall = DATA.GOODS[id], TheWorld.bastion_stall
    if goods == nil or stall == nil or not stall:IsValid() or player.components.health:IsDead() then return false end
    if M.Find(player) ~= stall then return false, "I have to stand at the stall." end
    if stall.st_level:value() < goods.stall_level then return false, "The stall does not sell that yet." end
    local bought = M.Bought(stall)
    local price = M.Price(id, TheWorld.bastion_wave, bought[id] or 0)
    if TheWorld.bastion_gold < price then return false, string.format("We need %d more gold.", price - TheWorld.bastion_gold) end
    TheWorld:AddBastionGold(-price)
    if WEIGHTS[id] then
        TheWorld.components.bastion_storage:Add(id, goods.pieces)
    else -- food goes to whoever pays
        for _ = 1, goods.pieces do player.components.inventory:GiveItem(SpawnPrefab(id)) end
    end
    bought[id] = (bought[id] or 0) + 1
    stall.st_bought:set(CardText.PackCounts(bought))
    return true
end

-- At dawn
function M.Reset()
    if TheWorld.bastion_stall then TheWorld.bastion_stall.st_bought:set("") end
end

return M
