-- scripts/components/bastion_werewolf.lua
-- Wolfgang: a hit that leaves him badly hurt turns him into a werewolf for a while. He is much faster and fights with claws,
-- which also hurt teammates and the fortress. Afterwards he needs a rest before it can happen again.
-- He wears The Wolfman if the player owns that skin; without it he keeps his own look with a red tint.

local DEF = require("defs/forms").werewolf
local SKIN = "wolfgang_wolfman"

local BastionWerewolf = Class(function(self, inst)
    self.inst = inst
    self.active = false
    self.ready_at = 0
    inst:ListenForEvent("healthdelta", function(_, data) self:OnHealth(data) end)
    inst:ListenForEvent("death", function() self:End() end)
end)

function BastionWerewolf:OnHealth(data)
    if self.active or GetTime() < self.ready_at or data.newpercent >= data.oldpercent then return end
    if data.newpercent > 0 and data.newpercent < DEF.below_health then self:Begin() end
end

function BastionWerewolf:OwnsSkin()
    return self.inst.userid ~= nil and TheInventory:CheckClientOwnership(self.inst.userid, SKIN) == true
end

function BastionWerewolf:Apply()
    local inst = self.inst
    inst.components.locomotor:SetExternalSpeedMultiplier(inst, "bastion_werewolf", self.active and 1 + DEF.speed_bonus or 1)
    inst.components.auto_attacker:SetForm(self.active and DEF or nil)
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
    self:Apply()
    inst.SoundEmitter:PlaySound("dontstarve/creatures/werepig/howl")
    if inst.components.talker then inst.components.talker:Say("AWOOOO!") end
    self.task = inst:DoTaskInTime(DEF.form_seconds, function() self:End() end)
end

function BastionWerewolf:End()
    if not self.active then return end
    self.active = false
    self.ready_at = GetTime() + DEF.form_rest
    if self.task then self.task:Cancel() end
    self.task = nil
    if self.own_skin then self.inst.components.skinner:SetSkinName(self.own_skin, true) end
    self.own_skin = nil
    self.inst.components.colouradder:PopColour("bastion_werewolf")
    self:Apply()
end

return BastionWerewolf
