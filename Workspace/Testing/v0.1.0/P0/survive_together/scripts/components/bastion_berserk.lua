-- scripts/components/bastion_berserk.lua
-- Wolfgang: every kill builds strength. The stronger he is, the harder everything he does hits, and the slower he walks.
-- Replaces DST's rule that his strength only drains, so he never drops below normal. DST still draws him bigger from 75.

local DEF = require("defs/characters").wolfgang

local BastionBerserk = Class(function(self, inst)
    self.inst = inst
    self.last_kill = -math.huge
    inst.components.mightiness:Pause() -- DST's own drain
    inst:ListenForEvent("bastion_kill", function() self:OnKill() end)
    inst:DoPeriodicTask(1, function() self:Tick() end)
    inst:ListenForEvent("mightinessdelta", function() self:Refresh() end)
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

-- 0 at rest, 1 at full strength
function BastionBerserk:GetRage()
    return math.max(0, math.min(1, (self.inst.components.mightiness:GetCurrent() - DEF.rest) / (100 - DEF.rest)))
end

function BastionBerserk:Refresh()
    local rage = self:GetRage()
    self.inst.components.proc_engine.rage_bonus = DEF.damage_at_full * rage
    self.inst.components.locomotor:SetExternalSpeedMultiplier(self.inst, "bastion_berserk", 1 - DEF.slow_at_full * rage)
end

return BastionBerserk
