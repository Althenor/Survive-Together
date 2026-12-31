-- scripts/components/bastion_storage.lua
-- On the world: the team's storage box. No limit. Building and the Forge pay from here.

local BastionStorage = Class(function(self, inst)
    self.inst = inst
    self.counts = {}
    self.version = 0 -- goes up with every change, so each client can be told once
end)

function BastionStorage:Add(name, n)
    self.counts[name] = math.max(0, (self.counts[name] or 0) + n)
    self.version = self.version + 1
end

function BastionStorage:OnSave()
    return { counts = self.counts }
end

function BastionStorage:OnLoad(data)
    for name, n in pairs(data and data.counts or {}) do self:Add(name, n) end
end

return BastionStorage
