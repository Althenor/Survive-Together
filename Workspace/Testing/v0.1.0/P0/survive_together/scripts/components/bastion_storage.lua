-- scripts/components/bastion_storage.lua
-- On the world: what is in the team's storage box. No limit. Building and the Forge pay from here. All of it is lost when the box breaks.

local LOGS = require("defs/materials").logs_per_living_log
local PLANTS = require("materials").PLANTS

local BastionStorage = Class(function(self, inst)
    self.inst = inst
    self.counts = {}
    self.version = 0 -- goes up with every change, so each client can be told once
end)

function BastionStorage:Add(name, n)
    if name == "livinglog" then name, n = "log", n * LOGS end
    self.counts[name] = math.max(0, (self.counts[name] or 0) + n)
    self.version = self.version + 1
    if PLANTS[name] and n > 0 then self.inst:DoTaskInTime(1, function() self:ReturnPlants() end) end
end

-- What can be planted and was stored before: in stacks in front of the box
function BastionStorage:ReturnPlants()
    local box = TheWorld.bastion_box
    if box == nil or not box:IsValid() then return end
    local x, _, z = box.Transform:GetWorldPosition()
    for name in pairs(PLANTS) do
        while (self.counts[name] or 0) > 0 do
            local item = SpawnPrefab(name)
            if item == nil then break end
            local stack = item.components.stackable
            local size = stack and math.min(self.counts[name], stack.maxsize) or 1
            if stack then stack:SetStackSize(size) end
            item.Transform:SetPosition(x + math.random() * 2 - 1, 0, z + 2.5)
            self.counts[name] = self.counts[name] - size
            self.version = self.version + 1
        end
    end
end

-- Returns how many pieces there were
function BastionStorage:Clear()
    local total = 0
    for name, n in pairs(self.counts) do
        total = total + n
        self.counts[name] = 0
    end
    self.version = self.version + 1
    return total
end

function BastionStorage:OnSave()
    return { counts = self.counts }
end

function BastionStorage:OnLoad(data)
    for name, n in pairs(data and data.counts or {}) do self:Add(name, n) end
end

return BastionStorage
