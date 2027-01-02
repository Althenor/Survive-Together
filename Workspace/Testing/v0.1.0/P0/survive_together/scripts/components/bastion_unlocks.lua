-- scripts/components/bastion_unlocks.lua
-- Some powerups only join the level-up cards once the player has gathered a set of materials.
-- Progress is the most of each item ever owned at once, so nothing is used up and dropping items does not count twice.

local POWERUPS = require("defs/powerups")
local Materials = require("materials")

local BastionUnlocks = Class(function(self, inst)
    self.inst = inst
    self.best = {}
    self.rejected = {} -- [weapon or powerup id] = true: cards this player turned down for good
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
    local was_locked, changed, new = {}, false, {}
    for id, def in pairs(POWERUPS) do
        if def.unlock and not self:IsUnlocked(id) then was_locked[#was_locked + 1] = id end
    end
    for _, id in ipairs(was_locked) do
        for item in pairs(POWERUPS[id].unlock) do
            local count = Materials.Owned(self.inst, item)
            if count > (self.best[item] or 0) then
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
