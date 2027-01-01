-- scripts/components/bastion_weakness.lua
-- While the fortress has fallen (its Fortress is destroyed), every player hits softer, walks slower and gets hungry faster.

local FALLEN = require("defs/player").FALLEN

local BastionWeakness = Class(function(self, inst)
    self.inst = inst
    inst:ListenForEvent("bastion_fallen_changed", function() self:Refresh() end, TheWorld)
    self:Refresh()
end)

function BastionWeakness:Refresh()
    local fallen = TheWorld.bastion_fallen
    self.inst.components.proc_engine.fallen_mult = fallen and FALLEN.damage or 1
    self.inst.components.locomotor:SetExternalSpeedMultiplier(self.inst, "bastion_fallen", fallen and FALLEN.speed or 1)
    self.inst.components.hunger.burnratemodifiers:SetModifier(self.inst, fallen and FALLEN.hunger or 1, "bastion_fallen")
end

return BastionWeakness
