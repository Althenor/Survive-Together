-- scripts/components/bastion_gear.lua
-- Server side of the Forge: what this player has made, and its effect on their stats.

local GEAR = require("defs/gear").GEAR
local Materials = require("materials")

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
    if def == nil or (health and health:IsDead()) then return false end

    local level = self:GetLevel(id)
    if def.levels and level >= def.levels then return false, "That is as good as it gets." end
    if def.heal and health and health:GetPercent() >= 1 then return false, "I am not hurt." end

    local ok, msg = Materials.Pay(def.costs[def.levels and level + 1 or 1], self.inst)
    if not ok then return false, msg end

    if def.levels then self.levels[id] = level + 1 end
    self:Apply(def)
    return true
end

function BastionGear:Apply(def)
    local procs, health = self.inst.components.proc_engine, self.inst.components.health
    if def.armor_per_level then procs.armor = procs.armor + def.armor_per_level end
    if def.might_per_level then procs.might_bonus = procs.might_bonus + def.might_per_level end
    if def.attack_speed_per_level then procs.attack_speed_bonus = procs.attack_speed_bonus + def.attack_speed_per_level end
    if def.max_health_per_level then
        -- SetMaxHealth also heals to full, so put the old health back, plus the new points
        local current = health.currenthealth
        health:SetMaxHealth(health.maxhealth + def.max_health_per_level)
        health:SetCurrentHealth(current + def.max_health_per_level)
        health:ForceUpdateHUD(true)
    end
    if def.heal then health:DoDelta(def.heal, false, def.id) end
    if def.gives then self.inst.components.inventory:GiveItem(SpawnPrefab(def.gives)) end
end

return BastionGear
