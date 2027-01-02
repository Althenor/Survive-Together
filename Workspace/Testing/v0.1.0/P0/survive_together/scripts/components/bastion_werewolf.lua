-- scripts/components/bastion_werewolf.lua
-- Wolfgang: at night, every hit he takes while badly hurt may turn him into a werewolf for a while. He is much faster and fights with
-- claws, which also hurt teammates and the fortress. Afterwards he needs a rest before it can happen again.
-- At dawn he is himself again. Kills in this form give him back some health and hunger, and being hungry does not weaken him.
-- Everything in his backpack falls to the ground when he changes.
-- He wears The Wolfman if the player owns that skin; without it he keeps his own look with a red tint. Either way he has long claws (weapon_pose.lua).
-- A faint grey glow around him lets him see in the dark. Everybody sees it, but towers and monsters take no notice of it.

local DEF = require("defs/forms").werewolf
local POWERUPS = require("defs/powerups")
local SKIN = "wolfgang_wolfman"
local GLOW = { 0.42, 0.44, 0.48 }

local BastionWerewolf = Class(function(self, inst)
    self.inst = inst
    self.active = false
    self.ready_at = 0
    self.fed = 0 -- kills since he changed
    self.random = math.random -- tests replace it
    inst:ListenForEvent("healthdelta", function(_, data) self:OnHealth(data) end)
    inst:ListenForEvent("bastion_kill", function() self:OnKill() end)
    inst:ListenForEvent("death", function() self:End() end)
    inst:WatchWorldState("isnight", function(_, night) if not night then self:End() end end)
end)

function BastionWerewolf:Power(id) return self.inst.components.proc_engine:GetPower(id) end

function BastionWerewolf:Below()
    return self:Power("full_moon_subscription") > 0 and POWERUPS.full_moon_subscription.below_health or DEF.below_health
end

function BastionWerewolf:Chance()
    return math.min(1, DEF.form_chance + self:Power("anger_mismanagement") * POWERUPS.anger_mismanagement.chance_per_stack)
end

function BastionWerewolf:Seconds()
    return DEF.form_seconds + self:Power("moonlight_savings_time") * POWERUPS.moonlight_savings_time.seconds_per_stack
end

-- overtime: slow losses such as hunger are not hits
function BastionWerewolf:OnHealth(data)
    if self.active or not TheWorld.state.isnight or data.overtime or GetTime() < self.ready_at or data.newpercent >= data.oldpercent then return end
    if data.newpercent > 0 and data.newpercent < self:Below() and self.random() < self:Chance() then self:Begin() end
end

function BastionWerewolf:OnKill()
    if not self.active then return end
    self.fed = self.fed + 1
    if self.fed % DEF.kills_per_drain == 0 then
        self.inst.components.health:DoDelta(DEF.drain_heal, nil, "werewolf")
        if self.inst.components.hunger then self.inst.components.hunger:DoDelta(DEF.drain_food) end
    end
    local copies = self:Power("whos_a_good_boy")
    if copies > 0 then self.inst.components.health:DoDelta(copies * POWERUPS.whos_a_good_boy.frenzy_heal, true, "whos_a_good_boy") end
    if self:Power("full_moon_subscription") <= 0 then return end
    local more = math.min(POWERUPS.full_moon_subscription.seconds_per_kill, POWERUPS.full_moon_subscription.most_extra_seconds - self.extra)
    self.extra = self.extra + more
    self.ends_at = self.ends_at + more
end

-- Who's a Good Boy?: extra damage that grows with every kill and is gone when he changes back
function BastionWerewolf:GetFrenzy()
    local def = POWERUPS.whos_a_good_boy
    return self:Power("whos_a_good_boy") * def.frenzy_per_kill * math.min(def.frenzy_most_kills, self.fed)
end

function BastionWerewolf:OwnsSkin()
    return self.inst.userid ~= nil and TheInventory:CheckClientOwnership(self.inst.userid, SKIN) == true
end

function BastionWerewolf:Apply()
    local inst = self.inst
    inst.components.locomotor:SetExternalSpeedMultiplier(inst, "bastion_werewolf", self.active and 1 + DEF.speed_bonus or 1)
    inst.components.auto_attacker:SetForm(self.active and DEF or nil)
    local light = inst.Light -- every player has one; DST itself only uses it for ghosts
    if light then
        light:SetRadius(DEF.light_radius)
        light:SetFalloff(0.6)
        light:SetIntensity(0.7)
        light:SetColour(unpack(GLOW))
        light:Enable(self.active)
    end
    if inst.components.bastion_berserk then inst.components.bastion_berserk:Refresh() end -- hunger counts again, or no longer
    local x, _, z = inst.Transform:GetWorldPosition()
    SpawnPrefab("weremoose_transform_fx").Transform:SetPosition(x, 0, z)
    inst:PushEvent("bastion_passive_changed")
end

function BastionWerewolf:Begin()
    local inst = self.inst
    self.active = true
    if self:OwnsSkin() then
        self.own_skin = inst.components.skinner.skin_name or ""
        inst.components.skinner:SetSkinName(SKIN, true)
    else
        inst.components.colouradder:PushColour("bastion_werewolf", 0.28, 0.02, 0, 0)
    end
    if inst.components.bastion_backpack then inst.components.bastion_backpack:DropAll() end
    self:Apply()
    inst.SoundEmitter:PlaySound("dontstarve/creatures/werepig/howl")
    if inst.components.talker then inst.components.talker:Say("AWOOOO!") end
    self.extra, self.fed = 0, 0
    self.ends_at = GetTime() + self:Seconds()
    self:Wait()
end

-- Kills can move the end while it waits
function BastionWerewolf:Wait()
    self.task = self.inst:DoTaskInTime(self.ends_at - GetTime(), function()
        if GetTime() < self.ends_at - 0.01 then self:Wait() else self:End() end
    end)
end

function BastionWerewolf:End()
    if not self.active then return end
    self.active = false
    self.ready_at = GetTime() + DEF.form_rest
    if self.task then self.task:Cancel() end
    self.task = nil
    self.inst.AnimState:ClearOverrideSymbol("hand")
    local skinner = self.inst.components.skinner
    if skinner then skinner:SetSkinName(self.own_skin or skinner.skin_name or "", true) end -- with the gloves he wore
    self.own_skin = nil
    self.inst.components.colouradder:PopColour("bastion_werewolf")
    self:Apply()
end

return BastionWerewolf
