-- scripts/components/bastion_stash.lua
-- Unlimited storage for materials. Whatever the player picks up goes here instead of into an inventory slot,
-- unless they can equip it, eat it or use it.

local Materials = require("materials")

local BastionStash = Class(function(self, inst)
    self.inst = inst
    self.counts = {}
    self.dirty = true

    local inventory = inst.components.inventory
    if inventory == nil then return end
    local GiveItem = inventory.GiveItem
    inventory.GiveItem = function(inv, item, slot, src_pos)
        if self:Takes(item) then
            self:Store(item, src_pos)
            return true
        end
        return GiveItem(inv, item, slot, src_pos)
    end
end)

function BastionStash:Takes(item)
    if item == nil or not item:IsValid() or item.components.inventoryitem == nil then return false end
    if Materials.STASHED[item.prefab] then return true end
    if item.components.stackable == nil or item.components.equippable or item.components.healer or item:HasTag("irreplaceable") then
        return false
    end
    local eater = self.inst.components.eater
    return not (eater and eater:CanEat(item))
end

function BastionStash:Store(item, src_pos)
    if item.components.inventoryitem.owner then
        item.components.inventoryitem:RemoveFromOwner(true)
    end
    -- Lets the item run its own "picked up" logic, for example for things that grow back
    if item.components.inventoryitem:OnPickup(self.inst, src_pos) then return end
    self:Add(item.prefab, item.components.stackable and item.components.stackable:StackSize() or 1)
    item:Remove()
end

function BastionStash:Add(name, n)
    self.counts[name] = math.max(0, (self.counts[name] or 0) + n)
    self.dirty = true
end

function BastionStash:OnSave()
    return { counts = self.counts }
end

function BastionStash:OnLoad(data)
    for name, n in pairs(data and data.counts or {}) do self:Add(name, n) end
end

return BastionStash
