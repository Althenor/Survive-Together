-- scripts/components/bastion_worn.lua
-- Worn DST armour (defs/equipment.lua). Enemy bites skip DST's own armour, so each piece adds its value to
-- proc_engine while it is worn. Also dresses the characters who start with an outfit.

local ARMOUR = require("defs/equipment").ARMOUR
local CHARACTERS = require("defs/characters")

local BastionWorn = Class(function(self, inst)
    self.inst = inst
    self.slots, self.pieces = {}, {}
    inst:ListenForEvent("equip", function(_, data) self:Set(data.eslot, data.item.prefab) end)
    inst:ListenForEvent("unequip", function(_, data) self:Set(data.eslot, nil) end)

    local outfit = CHARACTERS[inst.prefab] and CHARACTERS[inst.prefab].outfit
    if outfit then
        inst:DoTaskInTime(0, function()
            for _, id in ipairs(outfit) do self:Give(id) end
        end)
    end
end)

function BastionWorn:Set(slot, id)
    local armor = ARMOUR[id] and ARMOUR[id].worn_armor or 0
    local procs = self.inst.components.proc_engine
    procs.armor = procs.armor + armor - (self.slots[slot] or 0)
    self.slots[slot], self.pieces[slot] = armor, id
    if CHARACTERS[self.inst.prefab] then self.inst:PushEvent("bastion_passive_changed") end -- some skills need the outfit
end

-- Whether the character wears every piece of the starting outfit
function BastionWorn:WearsOutfit()
    local worn = {}
    for _, id in pairs(self.pieces) do worn[id] = true end
    for _, id in ipairs(CHARACTERS[self.inst.prefab] and CHARACTERS[self.inst.prefab].outfit or {}) do
        if not worn[id] then return false end
    end
    return true
end

function BastionWorn:Give(id)
    local item = SpawnPrefab(id)
    item.persists = false -- handed out again when the player joins, like the weapons
    item.components.inventoryitem.keepondeath = true
    local inventory, slot = self.inst.components.inventory, EQUIPSLOTS[string.upper(ARMOUR[id].slot)]
    if inventory:GetEquippedItem(slot) then inventory:GiveItem(item) else inventory:Equip(item) end -- somebody who came back may wear something better
end

return BastionWorn
