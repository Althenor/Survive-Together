-- scripts/components/bastion_gear.lua
-- Server side of the Forge: what this player has made, and its effect on their stats.

local GEAR = require("defs/gear").GEAR
local ARMOUR = require("defs/equipment").ARMOUR
local Materials = require("materials")
local Rarity = require("rarity")

local function Owns(inventory, prefab)
    for _, slot in ipairs({ EQUIPSLOTS.HANDS, EQUIPSLOTS.HEAD, EQUIPSLOTS.BODY }) do
        local item = inventory:GetEquippedItem(slot)
        if item and item.prefab == prefab then return true end
    end
    return inventory:FindItem(function(item) return item.prefab == prefab end) ~= nil
end

local BastionGear = Class(function(self, inst)
    self.inst = inst
    self.levels = {}
end)

function BastionGear:GetLevel(id)
    return self.levels[id] or 0
end

function BastionGear:Craft(id)
    local def = GEAR[id]
    local health = self.inst.components.health
    if def == nil or (health and health:IsDead()) or (def.only and def.only ~= self.inst.prefab) then return false end

    local level = self:GetLevel(id)
    if def.levels and level >= def.levels then return false, "That is as good as it gets." end
    if def.heal and health and health:GetPercent() >= 1 then return false, "I am not hurt." end
    if def.gives and Owns(self.inst.components.inventory, def.gives) then return false, "I already have one." end
    local unique = Rarity.IsUnique("gear", id)
    if unique and TheWorld.st_made and TheWorld.st_made[id] then return false, "There can be only one of these, and our team has it." end

    local today = TheWorld.st_today or {} -- emptied at dawn
    if def.per_day and (today[id] or 0) >= def.per_day then return false, "We did that today. Again after the next dawn." end

    local ok, msg = Materials.Pay(def.costs[def.levels and level + 1 or 1], self.inst)
    if not ok then return false, msg end

    if def.levels then self.levels[id] = level + 1 end
    if def.per_day then
        today[id] = (today[id] or 0) + 1
        TheWorld.st_today = today
    end
    if unique then
        TheWorld.st_made = TheWorld.st_made or {}
        TheWorld.st_made[id] = true
    end
    self:Apply(def)
    return true
end

function BastionGear:Apply(def)
    local procs, health = self.inst.components.proc_engine, self.inst.components.health
    if def.armor_per_level then procs.armor = procs.armor + def.armor_per_level end
    if def.might_per_level then procs.might_bonus = procs.might_bonus + def.might_per_level end
    if def.attack_speed_per_level then procs.attack_speed_bonus = procs.attack_speed_bonus + def.attack_speed_per_level end
    if def.jam_less_per_level then procs.jam_less = procs.jam_less + def.jam_less_per_level end
    if def.claw_damage_per_level then
        procs.claw_bonus = procs.claw_bonus + def.claw_damage_per_level
        procs.claw_rest_less = procs.claw_rest_less + def.claw_rest_less_per_level
    end
    if def.max_health_per_level then
        -- SetMaxHealth also heals to full, so put the old health back, plus the new points
        local current = health.currenthealth
        health:SetMaxHealth(health.maxhealth + def.max_health_per_level)
        health:SetCurrentHealth(current + def.max_health_per_level)
        health:ForceUpdateHUD(true)
    end
    if def.bonus_cards then TheWorld:PushEvent("bastion_bonus_cards", def.bonus_cards) end
    if def.heal then health:DoDelta(def.heal, false, def.id) end
    if def.places then
        local item = SpawnPrefab(def.places .. "_item")
        self.inst.components.inventory:GiveItem(item, nil, self.inst:GetPosition())
        if self.inst.components.talker then self.inst.components.talker:Say("Pick it up with the mouse, then right-click where it goes.", 5) end
    end
    if def.gives then
        local inventory, item, piece = self.inst.components.inventory, SpawnPrefab(def.gives), ARMOUR[def.gives]
        local slot = piece and EQUIPSLOTS[string.upper(piece.slot)] or EQUIPSLOTS.HANDS
        if inventory:GetEquippedItem(slot) == nil then
            inventory:Equip(item) -- armour goes on, and a tool into the free hand, if that slot is empty
        else
            inventory:GiveItem(item)
        end
    end
end

return BastionGear
