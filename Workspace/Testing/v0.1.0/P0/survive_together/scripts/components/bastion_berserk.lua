-- scripts/components/bastion_berserk.lua
-- Wolfgang: every kill builds strength, and so does a heavy backpack. The stronger he is, the harder everything he does hits,
-- and the slower he walks. Together they never go above full strength. While he is hungry, half of the damage is gone.
-- Replaces DST's rule that his strength only drains, so he never drops below normal. DST still draws him bigger from 75.

local DEF = require("defs/characters").wolfgang
local Materials = require("materials")

local BastionBerserk = Class(function(self, inst)
    self.inst = inst
    self.last_kill = -math.huge
    inst.components.mightiness:Pause() -- DST's own drain
    inst:ListenForEvent("bastion_kill", function() self:OnKill() end)
    inst:DoPeriodicTask(1, function() self:Tick() end)
    inst:ListenForEvent("mightinessdelta", function() self:Refresh() end)
    inst:ListenForEvent("hungerdelta", function()
        if Materials.WellFed(inst) ~= self.well_fed then self:Refresh() end
    end)
end)

function BastionBerserk:OnKill()
    self.last_kill = GetTime()
    self.inst.components.mightiness:DoDelta(DEF.gain_per_kill)
end

function BastionBerserk:Tick()
    if self.inst.components.health:IsDead() or GetTime() - self.last_kill < DEF.calm_after then return end
    local mightiness = self.inst.components.mightiness
    local over = mightiness:GetCurrent() - DEF.rest
    -- Also runs when the number is right but the body is not, e.g. after a change that was refused while dead
    if over ~= 0 or not mightiness:IsNormal() then
        mightiness:DoDelta(-math.min(over, DEF.fade_per_second))
    end
end

-- From kills: 0 at rest, 1 at full strength
function BastionBerserk:GetRage()
    return math.max(0, math.min(1, (self.inst.components.mightiness:GetCurrent() - DEF.rest) / (100 - DEF.rest)))
end

-- From kills and the backpack together
function BastionBerserk:GetStrength()
    local pack = self.inst.components.bastion_backpack
    return math.min(1, self:GetRage() + (pack and Materials.Load(pack.counts, self.inst) or 0))
end

function BastionBerserk:Refresh()
    local strength = self:GetStrength()
    self.well_fed = Materials.WellFed(self.inst)
    self.inst.components.proc_engine.rage_bonus = DEF.damage_at_full * strength * self.well_fed
    self.inst.components.locomotor:SetExternalSpeedMultiplier(self.inst, "bastion_berserk", 1 - DEF.slow_at_full * strength)
end

return BastionBerserk
