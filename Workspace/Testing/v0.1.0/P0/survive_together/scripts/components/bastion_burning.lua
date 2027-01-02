-- scripts/components/bastion_burning.lua
-- On every enemy and player. While someone burns they lose health twice a second, and everyone sees the flames.
-- The rules are in defs/effects.lua. DST's own fire has nothing to do with this.

local RULES = require("defs/effects")
local Damage = require("damage")
local TICK = 0.5

-- Exists on clients too, which draw the flames. Add it before SetPristine.
local Burning = Class(function(self, inst)
    self.inst = inst
    self.ticks, self.dps = 0, 0
    self._on = net_bool(inst.GUID, "st_burning.on", "st_burning_dirty")
    if not TheNet:IsDedicated() then inst:ListenForEvent("st_burning_dirty", function() self:Draw() end) end
    if TheWorld.ismastersim then inst:ListenForEvent("death", function() self:Stop() end) end
end)

function Burning:IsBurning() return self.ticks > 0 end

-- Burning again only starts the time over. Of two fires the hotter one counts. dps: for monsters; players have their own number.
-- blast: the damage of the explosion that Willow's fire can end in, or nil. Only as long as that fire itself would burn:
-- what lights the enemy again in the meantime, such as the explosion, does not make the danger last longer.
-- Returns true when this is what set them on fire.
function Burning:Ignite(dps, source, blast)
    local health, unit = self.inst.components.health, self.inst.components.horde_unit
    if health == nil or health:IsDead() or (unit and unit.burrower and unit.burrower.below) then return false end
    local ticks = math.floor(RULES.burning_seconds * (unit and Damage.BurnFactor(unit.id) or 1) / TICK + 0.5)
    if ticks <= 0 then return false end
    local new = not self:IsBurning()
    self.ticks, self.dps = ticks, math.max(new and 0 or self.dps, dps)
    self.source = source or not new and self.source or nil
    if new then self.age, self.blast, self.blaster = 0, nil, nil end
    if blast and blast >= (self.blast or 0) then self.blast, self.blaster, self.blast_ticks = blast, source, ticks end
    if new then
        self._on:set(true)
        if not TheNet:IsDedicated() then self:Draw() end
        self.task = self.inst:DoPeriodicTask(TICK, function() self:Tick() end)
    end
    return new
end

function Burning:Tick()
    local health, unit = self.inst.components.health, self.inst.components.horde_unit
    if health:IsDead() then return self:Stop() end
    self.ticks, self.age = self.ticks - 1, self.age + TICK
    if self.blast then
        self.blast_ticks = self.blast_ticks - 1
        if self.age % 1 == 0 and self.blaster:IsValid() then
            self.blaster.components.bastion_firestarter:TryExplode(self.inst, self.blast)
            if health:IsDead() then return self:Stop() end
        end
        if self.blast_ticks <= 0 then self.blast, self.blaster = nil, nil end
    end
    if unit then
        local damage = self.dps * TICK * Damage.EnemyFactor(self.inst, "burning") * (1 + Damage.Vulnerability(self.inst))
        local source = self.source and self.source:IsValid() and self.source or nil
        health:DoDelta(-damage, nil, "burning", false, source, true)
        local procs = source and source.components.proc_engine
        if health:IsDead() and procs then procs:Killed(self.inst, nil, self.dps, 1) end
    else -- a player loses health, but never dies of it
        local damage = RULES.burning_player_damage * TICK
        if self.inst.components.proc_engine then damage = self.inst.components.proc_engine:DamageTaken(damage, "burning") end
        damage = math.min(damage, health.currenthealth - 1)
        if damage > 0 then health:DoDelta(-damage, true, "burning") end
    end
    if self.ticks <= 0 then self:Stop() end
end

function Burning:Stop()
    if self.task then self.task:Cancel() end
    self.task, self.ticks, self.dps, self.source, self.blast, self.blaster = nil, 0, 0, nil, nil, nil
    self._on:set(false)
    if not TheNet:IsDedicated() then self:Draw() end
end

-- A small fire that only exists on this computer
function Burning:Draw()
    if self._on:value() and self.flame == nil then
        local flame = CreateEntity()
        flame.entity:AddTransform()
        flame.entity:AddAnimState()
        flame:AddTag("FX")
        flame:AddTag("NOCLICK")
        flame.persists = false
        flame.entity:SetParent(self.inst.entity)
        flame.AnimState:SetBank("campfire_fire")
        flame.AnimState:SetBuild("campfire_fire")
        flame.AnimState:PlayAnimation("level1", true)
        flame.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
        flame.AnimState:SetLightOverride(1)
        flame.AnimState:SetFinalOffset(2)
        self.flame = flame
    elseif not self._on:value() and self.flame then
        if self.flame:IsValid() then self.flame:Remove() end
        self.flame = nil
    end
end

return Burning
