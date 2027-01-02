-- scripts/components/bastion_storage.lua
-- On the world: what is in the team's storage box. No limit. Building and the Forge pay from here. All of it is lost when the box breaks.

local BastionStorage = Class(function(self, inst)
    self.inst = inst
    self.counts = {}
    self.version = 0 -- goes up with every change, so each client can be told once
end)

function BastionStorage:Add(name, n)
    self.counts[name] = math.max(0, (self.counts[name] or 0) + n)
    self.version = self.version + 1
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
