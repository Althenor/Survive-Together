-- scripts/components/bastion_respawn.lua
-- Brings a dead player back at the Citadel after a fixed time. A teammate can still revive them sooner.

local PLAYER_DEFS = require("defs/player")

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
        self.left = PLAYER_DEFS.RESPAWN_SECONDS
    elseif self.left > 0 then
        self.left = self.left - 1
        if self.left == 0 then self:Return() end
    end
    return true
end

function BastionRespawn:Refill()
    local hunger = self.inst.components.hunger
    if hunger and hunger:GetPercent() < PLAYER_DEFS.RESPAWN_HUNGER then
        hunger:SetPercent(PLAYER_DEFS.RESPAWN_HUNGER)
    end
end

function BastionRespawn:Return()
    if TheWorld.bastion_anchor_x then
        self.inst.Physics:Teleport(TheWorld.bastion_anchor_x + 3, 0, TheWorld.bastion_anchor_z + 3)
    end
    self.inst:PushEvent("respawnfromcorpse")
end

return BastionRespawn
