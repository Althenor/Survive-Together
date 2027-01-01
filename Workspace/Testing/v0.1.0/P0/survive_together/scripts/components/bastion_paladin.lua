-- scripts/components/bastion_paladin.lua
-- Wurt: kills heal the paladin and the teammates nearby. His own skills add auras and more healing, but only in the full
-- paladin set: Halberd, helm and plate (components/bastion_worn.lua). What the auras look like: aura_fx.lua.

local DEF = require("defs/characters").wurt
local POWERUPS = require("defs/powerups")
local SMITE = POWERUPS.holy_smackdown
local AURA, CROWD, LEECH, TITHE, SHIELD = POWERUPS.aura_of_personal_space, POWERUPS.more_the_mermier, POWERUPS.lay_on_fins, POWERUPS.generous_tithe, POWERUPS.divine_snooze_button

local BastionPaladin = Class(function(self, inst)
    self.inst = inst
    self.kills = 0
    self.shield_until, self.shield_ready = 0, 0
    self.auras, self.bubbles = {}, {} -- the effects around each player
    inst:ListenForEvent("bastion_kill", function() self:OnKill() end)
    inst:ListenForEvent("bastion_swing", function(_, data) self:OnSwing(data) end)
    inst:ListenForEvent("healthdelta", function(_, data) self:OnHealth(data) end)
    inst:DoPeriodicTask(0.25, function() self:UpdateEffects() end)
    inst:ListenForEvent("onremove", function() self:ClearEffects() end)
end)

-- Copies of one of his skills, 0 without the full set
function BastionPaladin:Power(def)
    local attacker = self.inst.components.auto_attacker
    if attacker == nil or attacker.held ~= def.needs_weapon or not self.inst.components.bastion_worn:WearsOutfit() or self.inst.components.health:IsDead() then return 0 end
    return self.inst.components.proc_engine:GetPower(def.id)
end

function BastionPaladin:IsNear(x, z)
    local px, _, pz = self.inst.Transform:GetWorldPosition()
    return (px - x) ^ 2 + (pz - z) ^ 2 < DEF.oath_radius ^ 2
end

-- Aura of Personal Space: the share of damage it takes away
function BastionPaladin:GetAura() return self:Power(AURA) * AURA.aura_guard_per_stack end

-- The More the Mermier: the same, for the paladin alone. Also returns how many enemies count.
function BastionPaladin:GetCrowdGuard()
    local copies = self:Power(CROWD)
    if copies <= 0 then return 0, 0 end
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local enemies = math.min(CROWD.guard_most_enemies, #TheWorld.components.spatial_grid:QueryRadius(x, z, CROWD.guard_radius))
    return enemies * copies * CROWD.guard_per_enemy, enemies
end

-- Divine Snooze Button
function BastionPaladin:IsShielding() return GetTime() < self.shield_until and not self.inst.components.health:IsDead() end

function BastionPaladin:OnHealth(data)
    if data.overtime or data.newpercent <= 0 or data.newpercent >= SHIELD.shield_below or data.newpercent >= data.oldpercent then return end
    if GetTime() < self.shield_ready or self:Power(SHIELD) <= 0 then return end
    self.shield_until = GetTime() + SHIELD.shield_seconds
    self.shield_ready = GetTime() + SHIELD.shield_rest
    self:UpdateEffects()
    if self.inst.components.talker then self.inst.components.talker:Say("Five more minutes, florp!") end
end

-- Keeps one effect on a player for as long as it is wanted there
local function Keep(list, player, prefab, wanted)
    local fx = list[player]
    if fx and not fx:IsValid() then fx = nil end
    if wanted and fx == nil then
        fx = SpawnPrefab(prefab)
        fx.entity:SetParent(player.entity)
        fx.Transform:SetPosition(0, 0, 0)
    elseif fx and not wanted then
        if fx.kill_fx then fx:kill_fx() else fx:Remove() end -- DST's force field closes by itself
        fx = nil
    end
    list[player] = fx
    return fx
end

function BastionPaladin:UpdateEffects()
    local aura, shielding = self:GetAura() > 0, self:IsShielding()
    local _, enemies = self:GetCrowdGuard()
    local around = Keep(self.auras, self.inst, "st_aura", aura or enemies > 0)
    if around then
        around.ring:set(aura)
        around.guards:set(math.ceil(enemies / 2)) -- a shield for every two enemies
    end
    Keep(self.bubbles, self.inst, "forcefieldfx", shielding)
    for _, p in ipairs(AllPlayers) do
        if p ~= self.inst and p:IsValid() then
            local x, _, z = p.Transform:GetWorldPosition()
            local near = self:IsNear(x, z) and not p.components.health:IsDead()
            local mark = Keep(self.auras, p, "st_aura", aura and near)
            if mark then mark.marked:set(true) end
            Keep(self.bubbles, p, "forcefieldfx", shielding and near)
        end
    end
    for _, list in ipairs({ self.auras, self.bubbles }) do -- players who left took their effects with them
        for p in pairs(list) do if not p:IsValid() then list[p] = nil end end
    end
end

function BastionPaladin:ClearEffects()
    for _, list in ipairs({ self.auras, self.bubbles }) do
        for p in pairs(list) do Keep(list, p, nil, false) end
    end
end

local function Show(id, player)
    local x, _, z = player.Transform:GetWorldPosition()
    TheWorld:QueueBastionAttack(id, x, z, x, z)
end

-- Lay on Fins: every enemy the swing hit gives a little health back
function BastionPaladin:OnSwing(data)
    local copies = self:Power(LEECH)
    if copies > 0 and data.hits > 0 then
        self.inst.components.health:DoDelta(copies * LEECH.leech_per_hit * math.min(data.hits, LEECH.leech_most_hits), true, "lay_on_fins")
        Show("lay_on_fins", self.inst)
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
    local more = self:Power(TITHE) * TITHE.oath_heal_per_stack
    player.components.health:DoDelta(DEF.oath_heal + more, false, "paladins_oath")
    if more > 0 then Show("generous_tithe", player) end
    if player.components.combat then
        local fx = SpawnPrefab("wortox_soul_heal_fx")
        fx.entity:AddFollower():FollowSymbol(player.GUID, player.components.combat.hiteffectsymbol, 0, -50, 0)
        fx:Setup(player)
    end
end

return BastionPaladin
