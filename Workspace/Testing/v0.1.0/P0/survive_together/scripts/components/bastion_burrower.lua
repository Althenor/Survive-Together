-- scripts/components/bastion_burrower.lua
-- The Butcher Mole. Tunnels after one player, rumbles under their feet, bursts out, slashes, dives and comes again.
-- Nothing can hit it below ground. Above ground it stays in its hole. It cannot get into the fortress: it digs around it,
-- leaves everyone inside alone, and gives up after a while when nobody comes out.
-- horde_unit calls Update, so stuns work as on every other enemy.

local RULES = require("defs/enemies").AMBUSH
local Ambush = require("ambush")

local SOUND = "dontstarve_DLC001/creatures/mole/"
local BURST_TIME, DIVE_TIME = 0.6, 1.1 -- the animations take 0.93s and 2s and are sped up to this
local STRIKE_DELAY = 0.3               -- from raising the claws to the hit
local LOST_TIME = 0.8                  -- dives when nobody is in reach for this long
local DIG_LIMIT = 5                    -- cannot get there in this time (water): digs on closer to the player

local Burrower = Class(function(self, inst)
    self.inst, self.unit = inst, inst.components.horde_unit
    self.unit.burrower = self
    self.rounds, self.dust = 0, 0
    self:Enter("dig")
end)

function Burrower:Play(anim, loop, seconds)
    local state = self.inst.AnimState
    state:PlayAnimation(anim, loop)
    state:SetDeltaTimeMultiplier(seconds and state:GetCurrentAnimationLength() / seconds or 1)
end

-- How much faster it is than usual: enraged when badly hurt
function Burrower:Rage()
    if self.enraged == nil and self.inst.components.health:GetPercent() < RULES.rage_below then
        self.enraged = true
        self.inst.AnimState:SetMultColour(1, 0.3, 0.3, 1)
    end
    return self.enraged and RULES.rage_speed or 1
end

function Burrower:SetBelow(below)
    if self.below == below then return end
    self.below = below
    self.inst.components.health:SetInvincible(below)
    if below and self.inst.components.bastion_burning then self.inst.components.bastion_burning:Stop() end -- earth puts it out
    local grid = TheWorld.components.spatial_grid
    if grid and below then grid:Unregister(self.inst) elseif grid then grid:Register(self.inst) end
end

local ENTER = {
    dig = function(self)
        self:SetBelow(true)
        self:Play("walk_loop", true)
        self.inst.SoundEmitter:PlaySound(SOUND .. "move", "move")
    end,
    warn = function(self)
        self.inst.Physics:ClearMotorVelOverride()
        self.inst.Physics:Stop()
        self:Play("idle_under", true)
        ShakeAllCameras(CAMERASHAKE.VERTICAL, RULES.warning_time, 0.03, 0.4, self.inst, 15)
    end,
    burst = function(self)
        self.inst.SoundEmitter:KillSound("move")
        self.inst.SoundEmitter:PlaySound(SOUND .. "emerge")
        self.inst.SoundEmitter:PlaySound(SOUND .. "emerge_voice")
        self:SetBelow(false)
        self:Play("enter", false, BURST_TIME)
        self.rounds = self.rounds + 1
        local damage = RULES.burst_damage * self.unit.attack_damage / self.unit.stats.attack_damage
        for _, player in ipairs(Ambush.Outside(AllPlayers)) do
            if self:Distance(player) <= RULES.burst_radius then self.unit:Hurt(player, damage) end
        end
    end,
    up = function(self)
        self:Play("idle", true)
        self.cooldown, self.lost, self.strike = 0, 0, nil
    end,
    dive = function(self)
        self.inst.SoundEmitter:PlaySound(SOUND .. "jump")
        self:Play("exit", false, DIVE_TIME)
    end,
}

function Burrower:Enter(state)
    self.state, self.time = state, 0
    ENTER[state](self)
end

function Burrower:Distance(other)
    return math.sqrt(self.inst:GetDistanceSqToInst(other))
end

-- Stays on one player until they die or get inside the fortress, then takes the nearest other
function Burrower:GetTarget()
    local best, best_d
    for _, player in ipairs(Ambush.Outside(AllPlayers)) do
        if player == self.target then return player, self:Distance(player) end
        local d = self:Distance(player)
        if best_d == nil or d < best_d then best, best_d = player, d end
    end
    self.target = best
    return best, best_d
end

local UPDATE = {
    dig = function(self, dt)
        local target, dist = self:GetTarget()
        self.alone = target == nil and (self.alone or 0) + dt or 0
        if self.alone >= RULES.wait_outside or self.rounds >= RULES.ambush_rounds then
            self.inst:Remove()
            return
        end
        if target == nil then -- waits below the ground
            self.inst.Physics:ClearMotorVelOverride()
            self.inst.Physics:Stop()
            return
        end
        if dist < 0.7 then return self:Enter("warn") end
        local x, _, z = target.Transform:GetWorldPosition()
        if self.time > DIG_LIMIT then
            self.time = 0
            local nx, nz = Ambush.FindLand(x, z, 4, 6)
            if nx then self.inst.Transform:SetPosition(nx, 0, nz) end
        end
        local mx, _, mz = self.inst.Transform:GetWorldPosition()
        x, z = Ambush.Steer(mx, mz, x, z)
        self.inst:FacePoint(x, 0, z)
        self.inst.Physics:SetMotorVelOverride(RULES.dig_speed * self:Rage(), 0, 0)
        self.dust = self.dust - dt
        if self.dust <= 0 then
            self.dust = 0.17
            SpawnPrefab("mole_move_fx").Transform:SetPosition(self.inst.Transform:GetWorldPosition())
        end
    end,
    warn = function(self)
        if self.time >= RULES.warning_time / self:Rage() then self:Enter("burst") end
    end,
    burst = function(self)
        if self.time >= BURST_TIME then self:Enter("up") end
    end,
    up = function(self, dt)
        local target, dist = self:GetTarget()
        local near = target ~= nil and dist <= self.unit.attack_range
        self.cooldown, self.lost = self.cooldown - dt, near and 0 or self.lost + dt
        if self.strike then
            self.strike = self.strike - dt
            if self.strike > 0 then return end
            self.strike = nil
            if near then self.unit:Hurt(target, self.unit.attack_damage) end
        elseif self.time >= RULES.surface_time or self.lost >= LOST_TIME then
            self:Enter("dive")
        elseif near and self.cooldown <= 0 then
            local cd = self.unit.attack_cd / self:Rage()
            self.cooldown, self.strike = cd, STRIKE_DELAY
            self.inst:FacePoint(target.Transform:GetWorldPosition())
            self:Play("action", false, cd)
            self.inst.AnimState:PushAnimation("idle", true)
            self.inst.SoundEmitter:PlaySound(SOUND .. "pickup")
        end
    end,
    dive = function(self)
        if self.time >= DIVE_TIME then self:Enter("dig") end
    end,
}

function Burrower:Update(dt)
    self.time = self.time + dt
    UPDATE[self.state](self, dt)
end

return Burrower
