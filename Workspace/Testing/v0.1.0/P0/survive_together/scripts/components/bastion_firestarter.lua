-- scripts/components/bastion_firestarter.lua
-- Willow: fire damage sets enemies on fire more often (Damage.TryBurn), and while they burn they may explode, once a second.
-- An explosion also hurts teammates and the fortress, like a wall of fire, until she has the Friendly Fire Department.
-- What an explosion sets on fire does not explode, so there is no chain reaction.

local DEF = require("defs/characters").willow
local FriendlyFire = require("friendly_fire")
local Hexed = require("components/bastion_hexed")

local BastionFirestarter = Class(function(self, inst)
    self.inst = inst
    self.random = math.random -- tests replace it
end)

-- base_damage: of the hit that will set an enemy on fire. Returns the damage of its explosion, or nil if it cannot explode.
function BastionFirestarter:Blast(id, base_damage)
    return id ~= "willow_blast" and base_damage * DEF.blast_share or nil
end

-- Every second while an enemy burns from her hit. Returns whether it exploded.
function BastionFirestarter:TryExplode(target, damage)
    if self.random() >= DEF.explode_chance then return false end
    local x, _, z = target.Transform:GetWorldPosition()
    for _, enemy in ipairs(TheWorld.components.spatial_grid:QueryRadius(x, z, DEF.blast_radius)) do
        self.inst.components.proc_engine:DealDamage(enemy, { base_damage = damage, school = "Magic", proc_coeff = 0, proc_depth = 1, weapon_id = "willow_blast" })
    end
    if self.inst.components.proc_engine:GetPower("friendly_fire_department") <= 0 then
        FriendlyFire.Hit(self.inst, function(px, pz) return (px - x) ^ 2 + (pz - z) ^ 2 <= DEF.blast_radius ^ 2 end, DEF.player_damage, DEF.fort_damage, "willow_blast")
    end
    Hexed.FireAt(x, z)
    TheWorld:QueueBastionAttack("willow_blast", x, z, x, z)
    return true
end

return BastionFirestarter
