-- scripts/components/bastion_worn.lua
-- Worn DST armour (defs/equipment.lua). Enemy bites skip DST's own armour, so each piece adds its value to
-- proc_engine while it is worn. Also dresses the characters who start with an outfit.

local ARMOUR = require("defs/equipment").ARMOUR
local CHARACTERS = require("defs/characters")

local BastionWorn = Class(function(self, inst)
    self.inst = inst
    self.slots = {}
    inst:ListenForEvent("equip", function(_, data) self:Set(data.eslot, ARMOUR[data.item.prefab]) end)
    inst:ListenForEvent("unequip", function(_, data) self:Set(data.eslot, nil) end)

    local outfit = CHARACTERS[inst.prefab] and CHARACTERS[inst.prefab].outfit
    if outfit then
        inst:DoTaskInTime(0, function()
            for _, id in ipairs(outfit) do self:Give(id) end
        end)
    end
end)

function BastionWorn:Set(slot, piece)
    local armor = piece and piece.worn_armor or 0
    local procs = self.inst.components.proc_engine
    procs.armor = procs.armor + armor - (self.slots[slot] or 0)
    self.slots[slot] = armor
end

function BastionWorn:Give(id)
    local item = SpawnPrefab(id)
    item.persists = false -- handed out again when the player joins, like the weapons
    item.components.inventoryitem.keepondeath = true
    -- Against DST's own creatures: the same protection, and it never breaks
    item.components.armor:InitIndestructible(1 - 100 / (100 + ARMOUR[id].worn_armor))
    self.inst.components.inventory:Equip(item)
end

return BastionWorn
