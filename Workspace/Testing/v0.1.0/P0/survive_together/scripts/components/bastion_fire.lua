-- scripts/components/bastion_fire.lua
-- Server side of a Torch Stand or Campfire: its health, and a campfire sets everyone on fire who walks over it.

local GEAR = require("defs/gear").GEAR
local FortUpgrades = require("fort_upgrades")
local TICK = 0.5

local BastionFire = Class(function(self, inst)
    self.inst = inst
end)

function BastionFire:Setup(id)
    self.id, self.def = id, GEAR[id]
    self.hp = self.def.stand_health
    TheWorld.bastion_fires = TheWorld.bastion_fires or {}
    table.insert(TheWorld.bastion_fires, self.inst)
    if self.def.walk_burn then self.inst:DoPeriodicTask(TICK, function() self:BurnWalkers() end) end
end

function BastionFire:OnRemoveEntity()
    for i, fire in ipairs(TheWorld.bastion_fires or {}) do
        if fire == self.inst then return table.remove(TheWorld.bastion_fires, i) end
    end
end

function BastionFire:BurnWalkers()
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local reach, grid = self.def.walk_burn_radius, TheWorld.components.spatial_grid
    for _, enemy in ipairs(grid and grid:QueryRadius(x, z, reach) or {}) do
        if enemy.components.bastion_burning then enemy.components.bastion_burning:Ignite(self.def.walk_burn) end
    end
    for _, player in ipairs(AllPlayers) do
        if player:IsValid() and player.components.bastion_burning then
            local px, _, pz = player.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 <= reach * reach and player.components.bastion_burning:Ignite(0) and player.components.talker then
                player.components.talker:Say("Ow! Hot!")
            end
        end
    end
end

function BastionFire:TakeDamage(damage)
    if self.hp <= 0 then return end
    self.hp = self.hp - damage
    if self.hp > 0 then
        if self.inst.SoundEmitter then self.inst.SoundEmitter:PlaySound("dontstarve/wilson/hit_wood") end
        return
    end
    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(self.inst.Transform:GetWorldPosition())
    if fx.SetMaterial then fx:SetMaterial("wood") end
    if self.id == "torch_stand" then FortUpgrades.OnTorchBreak(self.inst) end
    self.inst:Remove()
end

return BastionFire
