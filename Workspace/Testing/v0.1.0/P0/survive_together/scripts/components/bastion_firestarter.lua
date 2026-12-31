-- scripts/components/bastion_firestarter.lua
-- Willow: enemies she kills with fire explode. An explosion never sets off another one.

local DEF = require("defs/characters").willow

local BastionFirestarter = Class(function(self, inst)
    self.inst = inst
    inst:ListenForEvent("bastion_kill", function(_, data) self:OnKill(data) end)
end)

function BastionFirestarter:OnKill(kill)
    if kill.school ~= "Magic" or kill.depth > 0 or not kill.target:IsValid() then return end
    local x, _, z = kill.target.Transform:GetWorldPosition()
    for _, enemy in ipairs(TheWorld.components.spatial_grid:QueryRadius(x, z, DEF.blast_radius)) do
        self.inst.components.proc_engine:DealDamage(enemy, {
            base_damage = kill.base_damage * DEF.blast_share,
            school = "Magic",
            proc_coeff = 0,
            proc_depth = kill.depth + 1,
            weapon_id = "willow_blast",
        })
    end
    TheWorld:QueueBastionAttack("willow_blast", x, z, x, z)
end

return BastionFirestarter
