-- scripts/components/bastion_paladin.lua
-- Wurt: kills heal the paladin and the teammates nearby. His own skills add auras and more healing, but only while he
-- fights with the Halberd. The starting armour is in components/bastion_worn.lua.

local DEF = require("defs/characters").wurt
local POWERUPS = require("defs/powerups")
local SMITE = POWERUPS.holy_smackdown
local AURA, CROWD, LEECH, TITHE, SHIELD = POWERUPS.aura_of_personal_space, POWERUPS.more_the_mermier, POWERUPS.lay_on_fins, POWERUPS.generous_tithe, POWERUPS.divine_snooze_button

local BastionPaladin = Class(function(self, inst)
    self.inst = inst
    self.kills = 0
    self.shield_until, self.shield_ready = 0, 0
    inst:ListenForEvent("bastion_kill", function() self:OnKill() end)
    inst:ListenForEvent("bastion_swing", function(_, data) self:OnSwing(data) end)
    inst:ListenForEvent("healthdelta", function(_, data) self:OnHealth(data) end)
    inst:DoPeriodicTask(AURA.aura_pulse, function() self:ShowAura() end)
end)

-- Copies of one of his skills, 0 while another weapon is in his hands
function BastionPaladin:Power(def)
    local attacker = self.inst.components.auto_attacker
    if attacker == nil or attacker.held ~= def.needs_weapon or self.inst.components.health:IsDead() then return 0 end
    return self.inst.components.proc_engine:GetPower(def.id)
end

function BastionPaladin:IsNear(x, z)
    local px, _, pz = self.inst.Transform:GetWorldPosition()
    return (px - x) ^ 2 + (pz - z) ^ 2 < DEF.oath_radius ^ 2
end

-- Aura of Personal Space: the share of damage it takes away
function BastionPaladin:GetAura() return self:Power(AURA) * AURA.aura_guard_per_stack end

-- The More the Mermier: the same, for the paladin alone
function BastionPaladin:GetCrowdGuard()
    local copies = self:Power(CROWD)
    if copies <= 0 then return 0 end
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local enemies = math.min(CROWD.guard_most_enemies, #TheWorld.components.spatial_grid:QueryRadius(x, z, CROWD.guard_radius))
    return enemies * copies * CROWD.guard_per_enemy
end

-- Divine Snooze Button
function BastionPaladin:IsShielding() return GetTime() < self.shield_until and not self.inst.components.health:IsDead() end

function BastionPaladin:OnHealth(data)
    if data.overtime or data.newpercent <= 0 or data.newpercent >= SHIELD.shield_below or data.newpercent >= data.oldpercent then return end
    if GetTime() < self.shield_ready or self:Power(SHIELD) <= 0 then return end
    self.shield_until = GetTime() + SHIELD.shield_seconds
    self.shield_ready = GetTime() + SHIELD.shield_rest
    local fx = SpawnPrefab("forcefieldfx")
    fx.entity:SetParent(self.inst.entity)
    fx.Transform:SetPosition(0, 0.2, 0)
    self.inst:DoTaskInTime(SHIELD.shield_seconds, function() if fx:IsValid() then fx:kill_fx() end end)
    if self.inst.components.talker then self.inst.components.talker:Say("Five more minutes, florp!") end
end

function BastionPaladin:ShowAura()
    if self:GetAura() <= 0 then return end
    local x, _, z = self.inst.Transform:GetWorldPosition()
    TheWorld:QueueBastionAttack("paladin_aura", x, z, x, z)
end

-- Lay on Fins: every enemy the swing hit gives a little health back
function BastionPaladin:OnSwing(data)
    local copies = self:Power(LEECH)
    if copies > 0 and data.hits > 0 then
        self.inst.components.health:DoDelta(copies * LEECH.leech_per_hit * math.min(data.hits, LEECH.leech_most_hits), true, "lay_on_fins")
    end
end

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
            if self:IsNear(px, pz) then self:Heal(p) end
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
    player.components.health:DoDelta(DEF.oath_heal + self:Power(TITHE) * TITHE.oath_heal_per_stack, false, "paladins_oath")
    if player.components.combat then
        local fx = SpawnPrefab("wortox_soul_heal_fx")
        fx.entity:AddFollower():FollowSymbol(player.GUID, player.components.combat.hiteffectsymbol, 0, -50, 0)
        fx:Setup(player)
    end
end

return BastionPaladin
