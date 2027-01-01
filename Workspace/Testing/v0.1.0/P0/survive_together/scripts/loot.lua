-- scripts/loot.lua
-- Server only. What monsters leave behind besides XP and gold. The chances and what can drop are in defs/rarity.lua.

local LOOT = require("defs/enemies").LOOT
local RARITY = require("defs/rarity")
local Rarity = require("rarity")
local FortUpgrades = require("fort_upgrades")

local M = {}

function M.Drop(tier, x, z)
    local list = RARITY.DROPS[tier]
    local id = list[math.random(#list)]
    if FortUpgrades.Power("courier_pigeons") > 0 then -- flown to the storage box
        TheWorld.components.bastion_storage:Add(id, 1)
        TheWorld:QueueBastionAttack("courier_pigeons", x, z, x, z)
        return id
    end
    local item = SpawnPrefab(id)
    if item == nil then return end
    item.Transform:SetPosition(x, 0, z)
    if item.components.inventoryitem then item.components.inventoryitem:OnDropped(true) end
    if tier ~= "common" then -- glows in the colour of its tier
        local c = Rarity.COLOUR[tier]
        item.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
        item.AnimState:SetAddColour(c[1] * 0.4, c[2] * 0.4, c[3] * 0.4, 0)
    end
    return id, item
end

-- The tier of a drop, or nil for nothing. What the three chances leave over is the chance of nothing.
function M.Tier(odds, roll)
    for _, tier in ipairs({ "unique", "rare", "common" }) do
        if roll < odds[tier] then return tier end
        roll = roll - odds[tier]
    end
end

-- A gift box next to the body
function M.Gift(x, z)
    local gift = SpawnPrefab("st_gift")
    if gift == nil then return end
    gift.Transform:SetPosition(x + 0.8, 0, z + 0.8)
    TheNet:Announce("A monster dropped a gift box!")
    return gift
end

-- roll, tier_roll, gift_roll: 0 to 1, random unless given
function M.OnDeath(inst, roll, tier_roll, gift_roll)
    roll = roll or math.random()
    local x, _, z = inst.Transform:GetWorldPosition()
    if (gift_roll or math.random()) < LOOT.gift_chance then M.Gift(x, z) end
    if inst.components.horde_unit.stats.role ~= "ambusher" then
        local tier = M.Tier(RARITY.ODDS.monster_drops, roll)
        local id = tier and M.Drop(tier, x, z)
        if id and tier == "unique" then TheNet:Announce("A monster dropped something unique: " .. RARITY.DROP_NAMES[id] .. "!") end
        return id
    end
    if roll < LOOT.mole_cards then
        TheNet:Announce("The Butcher Mole is dead! Everyone picks a card.")
        TheWorld:PushEvent("bastion_bonus_cards", "mole_cards")
        return "cards"
    end
    local tier = M.Tier(RARITY.ODDS.mole_drop, tier_roll or math.random()) or "rare"
    local id = M.Drop(tier, x, z)
    TheNet:Announce(string.format("The Butcher Mole is dead! It dropped something %s: %s.", tier, RARITY.DROP_NAMES[id]))
    return id
end

return M
