-- scripts/components/bastion_respawn.lua
-- Brings a dead player back at the Fortress after a fixed time. A teammate can still revive them sooner.

local SURVIVAL = require("defs/player").SURVIVAL
local SPAWN = require("defs/pads").FORTRESS.spawn -- in front of the Keep, like everybody who joins

local BastionRespawn = Class(function(self, inst)
    self.inst = inst
    self.left = nil -- seconds until the player returns, nil while alive
    inst:ListenForEvent("ms_respawnedfromghost", function() self:Refill() end) -- DST sends this for corpses too
end)

-- Called once a second. Returns true when the number to show has changed.
function BastionRespawn:Tick()
    if not self.inst:HasTag("corpse") then
        local was_dead = self.left ~= nil
        self.left = nil
        return was_dead
    end
    if self.left == nil then
        self.left = SURVIVAL.respawn_seconds
    elseif self.left > 0 then
        self.left = self.left - 1
        if self.left == 0 then self:Return() end
    end
    return true
end

function BastionRespawn:Refill()
    local hunger = self.inst.components.hunger
    if hunger and hunger:GetPercent() < SURVIVAL.respawn_hunger then
        hunger:SetPercent(SURVIVAL.respawn_hunger)
    end
end

function BastionRespawn:Return()
    if TheWorld.bastion_anchor_x then
        self.inst.Physics:Teleport(TheWorld.bastion_anchor_x + SPAWN.dx, 0, TheWorld.bastion_anchor_z + SPAWN.dz)
    end
    self.inst:PushEvent("respawnfromcorpse")
end

return BastionRespawn
