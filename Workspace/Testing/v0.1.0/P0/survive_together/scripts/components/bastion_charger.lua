-- scripts/components/bastion_charger.lua
-- Clockwork Rook: paws the ground, then charges in a straight line. The wall or gate in its way breaks at once, whatever it is
-- made of, and leaves it dazed. horde_unit.lua calls Update first, and leaves it alone while that returns true. Server only.

local Lookout = require("lookout")
local Scarecrow = require("scarecrow")
local Walls = require("walls")

local REACH = 1.7      -- from its middle to who it runs over
local LEAST = 3        -- closer than this there is no room to run
local LOOK_EVERY = 0.3 -- seconds
local STEP = 1.5

local Charger = Class(function(self, inst)
    self.inst = inst
    self.unit = inst.components.horde_unit
    self.unit.charger = self
    self.def = self.unit.stats
    self.wait = self.def.charge_every / 3 -- the first one comes soon
    self.look = 0
end)

function Charger:Sound(name)
    local sounds = self.unit.sounds
    if sounds and sounds[name] and self.inst.SoundEmitter then self.inst.SoundEmitter:PlaySound(sounds[name]) end
end

function Charger:Enter(state, seconds, anims, loop)
    self.state, self.left = state, seconds
    self.unit.moving_forward, self.unit.current_anim = false, state
    self.inst.AnimState:SetDeltaTimeMultiplier(1)
    self.inst.AnimState:PlayAnimation(anims[1], #anims == 1 and loop)
    for i = 2, #anims do self.inst.AnimState:PushAnimation(anims[i], i == #anims and loop) end
end

-- What is worth a run: a standing piece of wall on its way, or a player. Returns the direction, or nil
function Charger:Aim()
    local x, _, z = self.inst.Transform:GetWorldPosition()
    if Scarecrow.Near(x, z) then return end
    local target, dist = self.unit:PickTarget()
    if target == nil or dist < LEAST then return end
    local tx, _, tz = target.Transform:GetWorldPosition()
    local len = math.sqrt((tx - x) ^ 2 + (tz - z) ^ 2)
    if len < 0.001 then return end
    local ux, uz = (tx - x) / len, (tz - z) / len
    for at = 0, math.min(len, self.def.charge_range) - STEP, STEP do
        local pad = self.unit:GetBarrier(x + ux * at, z + uz * at, tx, tz)
        if pad then
            local px, _, pz = pad.Transform:GetWorldPosition()
            return at >= LEAST and Scarecrow.Near(px, pz) == nil and ux or nil, uz
        end
    end
    if len <= self.def.charge_range and target.components.bastion_pad == nil then return ux, uz end
end

function Charger:Stop(dazed)
    if self.state == nil then return end
    self.wait = self.def.charge_every
    self.unit:Halt()
    if dazed then
        self:Enter("dazed", self.def.charge_daze, { "atk_collide", self.unit.anims.idle }, true)
    else
        self.state, self.unit.current_anim = nil, nil
    end
end

-- One step of the run
function Charger:Run(dt)
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local pad = self.unit:GetBarrier(x, z, x + self.ux * 9, z + self.uz * 9)
    if pad then
        local px, _, pz = pad.Transform:GetWorldPosition()
        if Scarecrow.Near(px, pz) then return self:Stop() end
        local bp = pad.components.bastion_pad
        self:Sound("crash")
        -- A tower is too heavy for that
        bp:TakeDamage(bp.pad_type == "TOWER" and self.def.charge_damage * self.def.siege_damage or 1e6, self.inst, self.unit.id)
        if self.inst.components.health:IsDead() then return end -- thorns
        return self:Stop(true)
    end
    for _, player in ipairs(AllPlayers) do
        if player:IsValid() and not self.hit[player] and not player.components.health:IsDead() and not Lookout.IsUp(player) then
            local px, _, pz = player.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 <= REACH ^ 2 and Walls.Between(x, z, px, pz) == nil then
                self.hit[player] = true
                self.unit:Hurt(player, self.unit.attack_damage * self.def.charge_damage / self.def.attack_damage)
                self:Sound("crash")
            end
        end
    end
    self.left = self.left - dt
    if self.left <= 0 or Scarecrow.Near(x, z) then return self:Stop() end
    self.inst.Physics:SetMotorVelOverride(self.def.charge_speed, 0, 0)
end

function Charger:Update(dt)
    if self.unit.tendril then self:Stop() return false end
    if self.state == "run" then
        self:Run(dt)
        return true
    elseif self.state then
        self.unit:Halt()
        self.left = self.left - dt
        if self.left > 0 then return true end
        if self.state == "dazed" then
            self.state, self.unit.current_anim = nil, nil
            return false
        end
        self.hit = {}
        self:Enter("run", self.def.charge_range / self.def.charge_speed, { "atk" }, true)
        self:Sound("run")
        return true
    end

    self.wait, self.look = self.wait - dt, self.look - dt
    if self.wait > 0 or self.look > 0 or not self.unit:IsHunting() then return false end
    self.look = LOOK_EVERY
    self.ux, self.uz = self:Aim()
    if self.ux == nil then return false end
    local x, _, z = self.inst.Transform:GetWorldPosition()
    self.inst:FacePoint(x + self.ux * 20, 0, z + self.uz * 20)
    self.unit:Halt()
    self:Enter("paw", self.def.charge_windup, { "atk_pre", "paw_loop" }, true)
    self:Sound("paw")
    return true
end

return Charger
