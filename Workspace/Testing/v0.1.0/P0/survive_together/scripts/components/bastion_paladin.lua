-- scripts/components/bastion_paladin.lua
-- Wurt: kills heal the paladin and the teammates nearby. The starting armour is in components/bastion_worn.lua.

local DEF = require("defs/characters").wurt
local SMITE = require("defs/powerups").holy_smackdown

local BastionPaladin = Class(function(self, inst)
    self.inst = inst
    self.kills = 0
    inst:ListenForEvent("bastion_kill", function() self:OnKill() end)
end)

function BastionPaladin:OnKill()
    if self.smiting then return end -- or one smackdown could set off the next
    self.kills = self.kills + 1
    if self.kills < DEF.kills_per_heal then return end
    self.kills = 0
    self:Heal(self.inst)
    local x, _, z = self.inst.Transform:GetWorldPosition()
    for _, p in ipairs(AllPlayers) do
        if p ~= self.inst and p:IsValid() then
            local px, _, pz = p.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 < DEF.oath_radius ^ 2 then self:Heal(p) end
        end
    end
    self:Smite(x, z)
end

-- Holy Smackdown: the healing light hurts the enemies close by
function BastionPaladin:Smite(x, z)
    local procs = self.inst.components.proc_engine
    local copies = procs:GetPower("holy_smackdown")
    if copies <= 0 then return end
    self.smiting = true
    for _, enemy in ipairs(TheWorld.components.spatial_grid:QueryRadius(x, z, SMITE.smite_radius)) do
        procs:DealDamage(enemy, { base_damage = SMITE.smite_damage * copies, proc_coeff = 0, proc_depth = 1, weapon_id = "holy_smackdown" })
    end
    self.smiting = false
    TheWorld:QueueBastionAttack("holy_smackdown", x, z, x, z)
end

function BastionPaladin:Heal(player)
    if player.components.health:IsDead() then return end
    player.components.health:DoDelta(DEF.oath_heal, false, "paladins_oath")
    if player.components.combat then
        local fx = SpawnPrefab("wortox_soul_heal_fx")
        fx.entity:AddFollower():FollowSymbol(player.GUID, player.components.combat.hiteffectsymbol, 0, -50, 0)
        fx:Setup(player)
    end
end

return BastionPaladin
