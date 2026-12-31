-- scripts/components/bastion_paladin.lua
-- Wurt: kills heal the paladin and the teammates nearby. The starting armour is in components/bastion_worn.lua.

local DEF = require("defs/characters").wurt

local BastionPaladin = Class(function(self, inst)
    self.inst = inst
    self.kills = 0
    inst:ListenForEvent("bastion_kill", function() self:OnKill() end)
end)

function BastionPaladin:OnKill()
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
