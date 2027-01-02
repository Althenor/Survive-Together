-- scripts/components/bastion_hexed.lua
-- On every player: what bosses do to them. Webs of the Spider Queen slow them down until fire burns them off, and the
-- mark of a Varg's hunt. Add it before the client returns: everyone draws the webs and the mark.

local Fires = require("fires")
local Tendrils = require("tendrils")

local CHECK = 0.25
local SPLASH_AT = 0.5 -- the moment of DST's web splash at which it stays

local Hexed = Class(function(self, inst)
    self.inst = inst
    self.left = 0
    self._webbed = net_bool(inst.GUID, "st_hexed.webbed", "st_hexed_dirty")
    self._hunted = net_bool(inst.GUID, "st_hexed.hunted", "st_hexed_dirty")
    if not TheNet:IsDedicated() then inst:ListenForEvent("st_hexed_dirty", function() self:Draw() end) end
    if TheWorld.ismastersim then
        inst:ListenForEvent("death", function()
            self:Free()
            self:SetHunted(false)
        end)
    end
end)

function Hexed:IsWebbed() return self._webbed:value() == true end
function Hexed:IsHunted() return self._hunted:value() == true end

-- How fast this player attacks: 0.5 is half as fast
function Hexed:AttackShare() return self.left > 0 and 1 - self.def.web_attack_slow or 1 end

-- def: the boss's entry in defs/enemies.lua. Another web only starts the time over
function Hexed:Web(def)
    local health = self.inst.components.health
    if health == nil or health:IsDead() then return end
    self.def, self.left = def, def.web_seconds
    if self.task then return end
    self._webbed:set(true)
    self:Draw()
    self.inst.components.locomotor:SetExternalSpeedMultiplier(self.inst, "st_webbed", 1 - def.web_slow)
    if self.inst.components.talker then self.inst.components.talker:Say("Yuck! Webs! I need fire!") end
    self.task = self.inst:DoPeriodicTask(CHECK, function() self:Check() end)
end

function Hexed:Check()
    self.left = self.left - CHECK
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local burning = self.inst.components.bastion_burning
    if self.left <= 0 or burning and burning:IsBurning() or Fires.Nearest(x, z, self.def.web_fire_range) then self:Free() end
end

function Hexed:Free()
    self.left = 0
    if self.task == nil then return end
    self.task:Cancel()
    self.task = nil
    self._webbed:set(false)
    self:Draw()
    self.inst.components.locomotor:RemoveExternalSpeedMultiplier(self.inst, "st_webbed")
end

function Hexed:SetHunted(on)
    self._hunted:set(on)
    self:Draw()
end

local function Child(inst, bank, anim, scale, colour)
    local fx = CreateEntity()
    fx.entity:AddTransform()
    fx.entity:AddAnimState()
    fx:AddTag("FX")
    fx:AddTag("NOCLICK")
    fx.persists = false
    fx.entity:SetParent(inst.entity)
    fx.AnimState:SetBank(bank)
    fx.AnimState:SetBuild(bank)
    fx.AnimState:PlayAnimation(anim, true)
    fx.AnimState:SetMultColour(unpack(colour))
    fx.Transform:SetScale(scale, scale, scale)
    return fx
end

-- Only on this computer
function Hexed:Draw()
    if TheNet:IsDedicated() then return end
    if self:IsWebbed() and self.web == nil then
        self.web = Child(self.inst, "splash_spiderweb", "idle", 0.6, { 1, 1, 1, 1 })
        self.web.AnimState:SetAddColour(0.55, 0.55, 0.55, 0) -- DST's art is dark
        self.web.AnimState:SetTime(SPLASH_AT)
        self.web.AnimState:Pause()
        self.web.AnimState:SetFinalOffset(2)
    elseif not self:IsWebbed() and self.web then
        if self.web:IsValid() then self.web:Remove() end
        self.web = nil
    end
    if self:IsHunted() and self.mark == nil then
        self.mark = Child(self.inst, "reticuleaoe", "idle_small", 0.9, { 1, 0.15, 0.1, 1 })
        self.mark.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
        self.mark.AnimState:SetLayer(LAYER_BACKGROUND)
        self.mark.AnimState:SetSortOrder(3)
        self.mark.AnimState:SetLightOverride(1)
    elseif not self:IsHunted() and self.mark then
        if self.mark:IsValid() then self.mark:Remove() end
        self.mark = nil
    end
end

local M = Hexed

-- Fire struck here: webs on players close by burn off, and tendrils are hurt. Called for weapons, skills and walls of fire.
function M.FireAt(x, z)
    Tendrils.FireAt(x, z, 2)
    for _, player in ipairs(AllPlayers) do
        local hexed = player:IsValid() and player.components.bastion_hexed
        if hexed and hexed.left > 0 then
            local px, _, pz = player.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 <= hexed.def.web_fire_range ^ 2 then hexed:Free() end
        end
    end
end

return M
