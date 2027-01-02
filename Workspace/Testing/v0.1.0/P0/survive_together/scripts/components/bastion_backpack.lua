-- scripts/components/bastion_backpack.lua
-- Carries a limited number of materials. Whatever the player picks up goes here instead of into an inventory slot,
-- unless they can equip it, eat it or use it. Standing at the storage box empties it, and so does dying: everything falls to
-- the ground. Its weight slows the player down.

local Materials = require("materials")
local GATHERING = require("defs/player").GATHERING

local BastionBackpack = Class(function(self, inst)
    self.inst = inst
    self.counts = {}
    self.dirty = true

    inst:ListenForEvent("death", function() self:DropAll() end)
    local inventory = inst.components.inventory
    if inventory == nil then return end
    local GiveItem = inventory.GiveItem
    inventory.GiveItem = function(inv, item, slot, src_pos)
        if self:Takes(item) then return self:Store(item, src_pos) end
        return GiveItem(inv, item, slot, src_pos)
    end
end)

function BastionBackpack:Takes(item)
    if item == nil or not item:IsValid() or item.components.inventoryitem == nil then return false end
    if Materials.STASHED[item.prefab] then return true end
    if item.components.stackable == nil or item.components.equippable or item.components.healer or item:HasTag("irreplaceable") or item:HasTag("st_placeable") or item:HasTag("deployedplant") then
        return false
    end
    local eater = self.inst.components.eater
    return not (eater and eater:CanEat(item))
end

function BastionBackpack:GetTotal()
    local total = 0
    for _, n in pairs(self.counts) do total = total + n end
    return total
end

-- Takes as much of the stack as fits and leaves the rest on the ground. Returns true when all of it fitted.
function BastionBackpack:Store(item, src_pos)
    if item.components.inventoryitem.owner then
        item.components.inventoryitem:RemoveFromOwner(true)
    end
    -- Lets the item run its own "picked up" logic, for example for things that grow back
    if item.components.inventoryitem:OnPickup(self.inst, src_pos) then return end

    local size = item.components.stackable and item.components.stackable:StackSize() or 1
    local fits = math.min(size, math.max(0, Materials.BackpackSize(self.inst) - self:GetTotal()))
    if fits > 0 then self:Add(item.prefab, fits) end
    if fits == size then
        item:Remove()
        return true
    end
    if fits > 0 then item.components.stackable:SetStackSize(size - fits) end
    self.inst.components.inventory:DropItem(item, true, true)
    if self.inst.components.talker then self.inst.components.talker:Say("My backpack is full.") end
    return false
end

function BastionBackpack:Add(name, n)
    self.counts[name] = math.max(0, (self.counts[name] or 0) + n)
    self:Changed()
end

function BastionBackpack:Changed()
    self.dirty = true
    local berserk = self.inst.components.bastion_berserk
    if berserk then return berserk:Refresh() end -- makes Wolfgang stronger, and slower in its own way
    self.inst.components.locomotor:SetExternalSpeedMultiplier(self.inst, "bastion_backpack", 1 - Materials.Slowdown(self.counts, self.inst))
end

-- Everything falls to the ground around the player
function BastionBackpack:DropAll()
    local x, _, z = self.inst.Transform:GetWorldPosition()
    for name, n in pairs(self.counts) do
        while n > 0 do
            local item = SpawnPrefab(name)
            if item == nil then break end
            local stack = item.components.stackable
            local size = stack and math.min(n, stack.maxsize) or 1
            if stack then stack:SetStackSize(size) end
            item.Transform:SetPosition(x, 0, z)
            item.components.inventoryitem:OnDropped(true)
            n = n - size
        end
    end
    self.counts = {}
    self:Changed()
end

-- Empties the backpack into the storage box when the player stands next to it, unless the box is broken. Returns how many items moved.
function BastionBackpack:TryDropOff()
    local box, total = TheWorld.bastion_box, self:GetTotal()
    if total == 0 or box == nil or self.inst.components.health:IsDead() then return 0 end
    if box.components.bastion_pad and box.components.bastion_pad.is_destroyed then return 0 end
    local x, _, z = box.Transform:GetWorldPosition()
    local px, _, pz = self.inst.Transform:GetWorldPosition()
    if (x - px) ^ 2 + (z - pz) ^ 2 > GATHERING.drop_off_range ^ 2 then return 0 end
    for name, n in pairs(self.counts) do TheWorld.components.bastion_storage:Add(name, n) end
    self.counts = {}
    self:Changed()
    return total
end

function BastionBackpack:OnSave()
    return { counts = self.counts }
end

function BastionBackpack:OnLoad(data)
    for name, n in pairs(data and data.counts or {}) do self:Add(name, n) end
end

return BastionBackpack
