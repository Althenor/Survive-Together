-- scripts/loot.lua
-- Server only. What monsters leave behind besides XP and gold. The chances and what can drop are in defs/rarity.lua.

local LOOT = require("defs/enemies").LOOT
local RARITY = require("defs/rarity")
local Rarity = require("rarity")
local FortUpgrades = require("fort_upgrades")

local M = {}

-- id: what to drop, a random material of that tier unless given
function M.Drop(tier, x, z, id)
    local list = RARITY.DROPS[tier]
    id = id or list[math.random(#list)]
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

-- Gold nuggets from a Butcher Mole, in a circle around the body. Returns how many.
-- roll, amount_roll: 0 to 1, random unless given
function M.Nuggets(x, z, roll, amount_roll)
    if (roll or math.random()) >= LOOT.mole_nugget_chance then return 0 end
    local n = math.min(LOOT.mole_nuggets, 1 + math.floor((amount_roll or math.random()) * LOOT.mole_nuggets))
    for i = 1, n do
        local a = 2 * math.pi * i / n
        M.Drop("rare", x + math.cos(a) * 1.2, z + math.sin(a) * 1.2, "goldnugget")
    end
    return n
end

-- What only this kind of monster leaves behind, besides everything else: iron from clockworks. Returns its name or nil
function M.Own(stats, x, z, roll)
    if stats.own_drop and (roll or math.random()) < stats.own_drop_chance then
        M.Drop(RARITY.OWN_TIER[stats.own_drop], x - 0.8, z - 0.8, stats.own_drop)
        return stats.own_drop
    end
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

-- roll, tier_roll, gift_roll, nugget_roll, own_roll: 0 to 1, random unless given
function M.OnDeath(inst, roll, tier_roll, gift_roll, nugget_roll, own_roll)
    roll = roll or math.random()
    local x, _, z = inst.Transform:GetWorldPosition()
    if (gift_roll or math.random()) < LOOT.gift_chance then M.Gift(x, z) end
    local stats = inst.components.horde_unit.stats
    M.Own(stats, x, z, own_roll)
    if stats.wave_boss then
        TheWorld:AddBastionGold(stats.boss_gold)
        TheNet:Announce(string.format("The %s is dead! %d gold, and everyone picks a card.", stats.name, stats.boss_gold))
        TheWorld:PushEvent("bastion_bonus_cards", "boss_cards")
        return "cards"
    end
    if inst.components.horde_unit.stats.role ~= "ambusher" then
        local tier = M.Tier(RARITY.ODDS.monster_drops, roll)
        local id = tier and M.Drop(tier, x, z)
        if id and tier == "unique" then TheNet:Announce("A monster dropped something unique: " .. RARITY.DROP_NAMES[id] .. "!") end
        return id
    end
    TheWorld.st_moles_beaten = (TheWorld.st_moles_beaten or 0) + 1 -- the next one is stronger (ambush.lua)
    local nuggets = M.Nuggets(x, z, nugget_roll)
    local more = nuggets > 0 and string.format(" It also left %d gold nugget%s.", nuggets, nuggets == 1 and "" or "s") or ""
    if roll < LOOT.mole_cards then
        TheNet:Announce("The Butcher Mole is dead! Everyone picks a card." .. more)
        TheWorld:PushEvent("bastion_bonus_cards", "mole_cards")
        return "cards"
    end
    local tier = M.Tier(RARITY.ODDS.mole_drop, tier_roll or math.random()) or "rare"
    local id = M.Drop(tier, x, z)
    TheNet:Announce(string.format("The Butcher Mole is dead! It dropped something %s: %s.", tier, RARITY.DROP_NAMES[id]) .. more)
    return id
end

return M
