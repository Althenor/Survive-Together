-- scripts/components/bastion_beard.lua
-- Wilson: every night he survives grows his beard, which makes him tougher. Dying costs him all of it.

local DEF = require("defs/characters").wilson
local INSURANCE = require("defs/powerups").beard_insurance

local BastionBeard = Class(function(self, inst)
    self.inst = inst
    self.level = 0
    inst.components.beard:EnableGrowth(false) -- DST grows it by day count
    inst:ListenForEvent("bastion_dawn", function() self:Grow() end, TheWorld)
    inst:ListenForEvent("death", function() self:Lose() end)
    local health = inst.components.health
    local Before = health.deltamodifierfn
    health.deltamodifierfn = function(player, amount, ...)
        if Before then amount = Before(player, amount, ...) end
        return self:Insure(amount)
    end
end)

function BastionBeard:Grow()
    if self.level >= DEF.levels or self.inst.components.health:IsDead() then return end
    self.level = self.level + 1
    self.inst.components.bastion_gear:Apply(DEF)
    self:Show()
    self.inst:PushEvent("bastion_passive_changed")
end

-- A player who comes back
function BastionBeard:Resume(level)
    for _ = 1, math.min(level, DEF.levels) do
        self.level = self.level + 1
        self.inst.components.bastion_gear:Apply(DEF)
    end
    if self.level > 0 then self:Show() end
end

-- Back to a clean chin. Leaves the present health alone: a dead player has to stay dead.
function BastionBeard:Lose()
    if self.level <= 0 then return end
    local health, procs = self.inst.components.health, self.inst.components.proc_engine
    procs.armor = procs.armor - DEF.armor_per_level * self.level
    health.maxhealth = health.maxhealth - DEF.max_health_per_level * self.level
    self.level = 0
    self.inst.components.beard:Reset()
    self.inst:PushEvent("bastion_passive_changed")
end

-- Beard Insurance: a deadly loss of health costs the whole beard instead. Returns the change of health to make.
function BastionBeard:Insure(amount)
    local health, procs = self.inst.components.health, self.inst.components.proc_engine
    if amount >= 0 or self.level <= 0 or health:IsDead() or health.currenthealth + amount > 0 or procs:GetPower("beard_insurance") <= 0 then
        return amount
    end
    self:Lose()
    health:SetMaxHealth(health.maxhealth) -- also fills it up
    if self.inst.components.talker then self.inst.components.talker:Say("My beard! It took the blow for me!") end
    return health.maxhealth * INSURANCE.survive_health - health.currenthealth
end

function BastionBeard:Show()
    local beard, days = self.inst.components.beard, {}
    for day in pairs(beard.callbacks) do days[#days + 1] = day end
    table.sort(days)
    local day = days[math.ceil(self.level / DEF.levels * #days)]
    if day then
        beard.daysgrowth = day
        beard.callbacks[day](self.inst, beard.skinname)
    end
end

return BastionBeard
