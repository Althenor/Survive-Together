-- scripts/components/bastion_unlocks.lua
-- Some powerups only join the level-up cards once the player has gathered a set of materials.
-- Progress is the most of each item ever carried at once, so nothing is used up and dropping items does not count twice.

local POWERUPS = require("defs/powerups")

local BastionUnlocks = Class(function(self, inst)
    self.inst = inst
    self.best = {}
end)

function BastionUnlocks:IsUnlocked(id)
    local needs = POWERUPS[id] and POWERUPS[id].unlock
    for item, n in pairs(needs or {}) do
        if (self.best[item] or 0) < n then return false end
    end
    return true
end

-- Returns whether anything changed, and the names of powerups unlocked by it
function BastionUnlocks:Check()
    local inv = self.inst.components.inventory
    if inv == nil then return false, {} end
    local was_locked, changed, new = {}, false, {}
    for id, def in pairs(POWERUPS) do
        if def.unlock and not self:IsUnlocked(id) then was_locked[#was_locked + 1] = id end
    end
    for _, id in ipairs(was_locked) do
        for item, n in pairs(POWERUPS[id].unlock) do
            local _, count = inv:Has(item, n)
            if (count or 0) > (self.best[item] or 0) then
                self.best[item] = count
                changed = true
            end
        end
    end
    for _, id in ipairs(was_locked) do
        if self:IsUnlocked(id) then new[#new + 1] = POWERUPS[id].name end
    end
    return changed, new
end

return BastionUnlocks
