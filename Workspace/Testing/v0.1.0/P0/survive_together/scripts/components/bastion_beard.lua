-- scripts/components/bastion_beard.lua
-- Wilson: every night he survives grows his beard one size, which makes him tougher.

local DEF = require("defs/characters").wilson

local BastionBeard = Class(function(self, inst)
    self.inst = inst
    self.level = 0
    inst.components.beard:EnableGrowth(false) -- DST grows it by day count
    inst:ListenForEvent("bastion_dawn", function() self:Grow() end, TheWorld)
    inst:ListenForEvent("ms_respawnedfromghost", function() self:Show() end) -- DST shaves him on revival
end)

function BastionBeard:Grow()
    if self.level >= DEF.levels or self.inst.components.health:IsDead() then return end
    self.level = self.level + 1
    self.inst.components.bastion_gear:Apply(DEF)
    self:Show()
    self.inst:PushEvent("bastion_passive_changed")
end

function BastionBeard:Show()
    local beard, days = self.inst.components.beard, {}
    for day in pairs(beard.callbacks) do days[#days + 1] = day end
    table.sort(days)
    local day = days[self.level]
    if day then
        beard.daysgrowth = day
        beard.callbacks[day](self.inst, beard.skinname)
    end
end

return BastionBeard
