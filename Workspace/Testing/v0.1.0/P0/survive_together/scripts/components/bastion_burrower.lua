-- scripts/components/bastion_burrower.lua
-- The Butcher Mole. Tunnels after one player, rumbles under their feet, bursts out, slashes, dives and comes again.
-- Nothing can hit it below ground. Above ground it stays in its hole. It also digs into the fortress, and each wall, gate or tower
-- it digs under falls down. It never digs under the Keep. Whoever its claws do not reach gets stones thrown at them, also on top of
-- the Keep, which the stones damage. It gives up after a while when everyone is dead.
-- horde_unit calls Update, so stuns work as on every other enemy.

local RULES = require("defs/enemies").AMBUSH
local Ambush = require("ambush")
local Walls = require("walls")
local Bait = require("bait")
local Lookout = require("lookout")
local Shots = require("enemy_shots")

local SOUND = "dontstarve_DLC001/creatures/mole/"
local BURST_TIME, DIVE_TIME = 0.6, 1.1 -- the animations take 0.93s and 2s and are sped up to this
local STRIKE_DELAY = 0.3               -- from raising the claws to the hit
local LOST_TIME = 0.8                  -- dives when nobody is in reach for this long
local DIG_LIMIT = 5                    -- cannot get there in this time (water): digs on closer to the player

local Burrower = Class(function(self, inst)
    self.inst, self.unit = inst, inst.components.horde_unit
    self.unit.burrower = self
    self.rounds, self.dust = 0, 0
    self.growth = 1 -- how much stronger than the first one: ambush.lua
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
        self.from = nil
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
        for _, player in ipairs(Ambush.Hunted(AllPlayers)) do
            if self:Distance(player) <= RULES.burst_radius and not self:Walled(player) then self.unit:Hurt(player, damage) end
        end
    end,
    up = function(self)
        self:Play("idle", true)
        self.cooldown, self.lost, self.strike = 0, 0, nil
    end,
    feast = function(self) -- rotten food: comes out without hurting anybody, and can be hit
        self.inst.Physics:ClearMotorVelOverride()
        self.inst.Physics:Stop()
        self.inst.SoundEmitter:KillSound("move")
        self.inst.SoundEmitter:PlaySound(SOUND .. "emerge")
        self:SetBelow(false)
        self:Play("enter", false, BURST_TIME)
        self.munching = false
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

-- Its claws do not reach through a wall
function Burrower:Walled(player)
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local px, _, pz = player.Transform:GetWorldPosition()
    return Walls.Between(x, z, px, pz) ~= nil
end

-- What it has dug under since the last time falls down
function Burrower:Undermine(x, z)
    local from = self.from or { x, z }
    self.from = { x, z }
    local pad = Walls.Between(from[1], from[2], x, z, true)
    if pad == nil then return end
    local bp = pad.components.bastion_pad
    TheNet:Announce(string.format("The Butcher Mole brings down a %s!", string.lower(bp:GetName())))
    bp:TakeDamage(1e6, nil, "butcher_mole")
    ShakeAllCameras(CAMERASHAKE.FULL, 0.5, 0.03, 0.6, self.inst, 25)
end

-- Stays on one player until they die, then takes the nearest other
function Burrower:GetTarget()
    local best, best_d
    for _, player in ipairs(Ambush.Living(AllPlayers)) do
        if player == self.target then return player, self:Distance(player) end
        local d = self:Distance(player)
        if best_d == nil or d < best_d then best, best_d = player, d end
    end
    self.target = best
    return best, best_d
end

-- Where a stone has to land to meet the target, who may be running
function Burrower:Aim(target)
    local x, _, z = target.Transform:GetWorldPosition()
    local mx, _, mz = self.inst.Transform:GetWorldPosition()
    if Lookout.IsUp(target) then
        x, _, z = Lookout.Keep().Transform:GetWorldPosition()
    elseif self.seen == target then
        local flight = math.sqrt((x - mx) ^ 2 + (z - mz) ^ 2) / RULES.stone_speed
        x, z = x + self.run_x * flight, z + self.run_z * flight
    end
    return x, z, math.min(RULES.stone_range, math.max(0.1, math.sqrt((x - mx) ^ 2 + (z - mz) ^ 2)))
end

-- How fast the target runs, smoothed over a few steps
function Burrower:Watch(target, dt)
    local x, _, z = target.Transform:GetWorldPosition()
    if self.seen ~= target then self.seen, self.run_x, self.run_z = target, 0, 0
    elseif dt > 0 then
        self.run_x = self.run_x * 0.7 + (x - self.seen_x) / dt * 0.3
        self.run_z = self.run_z * 0.7 + (z - self.seen_z) / dt * 0.3
    end
    self.seen_x, self.seen_z = x, z
end

-- A stone flies over walls, and hits everybody close to where it lands. At the Keep: the Keep itself, and everybody on top.
function Burrower:Throw(target)
    local unit, up = self.unit, Lookout.IsUp(target)
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local tx, tz, dist = self:Aim(target)
    local way, stronger = math.max(0.1, math.sqrt((tx - x) ^ 2 + (tz - z) ^ 2)), unit.attack_damage / unit.stats.attack_damage
    local ux, uz = (tx - x) / way, (tz - z) / way
    local lx, lz = x + ux * dist, z + uz * dist
    self.inst:FacePoint(tx, 0, tz)
    Shots.Fire({ fx = "mole_stone", x = x, z = z, ux = ux, uz = uz, speed = RULES.stone_speed, range = dist, Catches = function() return false end, OnEnd = function()
        for _, player in ipairs(Ambush.Living(AllPlayers)) do
            local px, _, pz = player.Transform:GetWorldPosition()
            if Lookout.IsUp(player) == up and (up or (px - lx) ^ 2 + (pz - lz) ^ 2 <= RULES.stone_radius ^ 2) then
                unit:Hurt(player, RULES.stone_damage * stronger, "mole_stone")
            end
        end
        local keep = up and Lookout.Keep()
        if keep then keep.components.bastion_pad:TakeDamage(RULES.stone_keep_damage * stronger, nil, "mole_stone") end
    end })
    if up and not self.told then
        self.told = true
        if target.components.talker then target.components.talker:Say("It throws stones at the Keep! We must get down!") end
    end
end

local UPDATE = {
    dig = function(self, dt)
        local target, dist = self:GetTarget()
        self.alone = target == nil and (self.alone or 0) + dt or 0
        if self.alone >= RULES.wait_alone or self.rounds >= RULES.ambush_rounds then
            self.inst:Remove()
            return
        end
        if target == nil then -- waits below the ground
            self.inst.Physics:ClearMotorVelOverride()
            self.inst.Physics:Stop()
            return
        end
        local mx, _, mz = self.inst.Transform:GetWorldPosition()
        self.unit.moving_forward = true
        local food, food_dist = Bait.Find(self.unit, mx, mz)
        if food and food_dist < 0.7 then return self:Enter("feast") end
        local up = food == nil and Lookout.IsUp(target)
        if up and Ambush.CanBesiege(mx, mz, dist) or food == nil and not up and dist < 0.7 then return self:Enter("warn") end
        local x, _, z = (food or target).Transform:GetWorldPosition()
        if up and dist < 6 then x, z = mx + (mx - x) + 0.1, mz + (mz - z) end -- away from the Keep
        if self.time > DIG_LIMIT then
            self.time = 0
            local nx, nz = Ambush.FindLand(x, z, 4, 6, Walls.Inside(x, z))
            if nx then
                self.inst.Transform:SetPosition(nx, 0, nz)
                self.from = nil
                mx, mz = nx, nz
            end
        end
        self:Undermine(mx, mz)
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
        local near = target ~= nil and not Lookout.IsUp(target) and dist <= self.unit.attack_range and not self:Walled(target)
        local far = target ~= nil and not near and dist <= RULES.stone_range
        if target then self:Watch(target, dt) end
        self.cooldown, self.lost = self.cooldown - dt, (near or far) and 0 or self.lost + dt
        if self.strike then
            self.strike = self.strike - dt
            if self.strike > 0 then return end
            self.strike = nil
            if near then self.unit:Hurt(target, self.unit.attack_damage) elseif far then self:Throw(target) end
        elseif self.time >= RULES.surface_time or self.lost >= LOST_TIME then
            self:Enter("dive")
        elseif (near or far) and self.cooldown <= 0 then
            local cd = near and Ambush.Cooldown(self.unit.attack_cd, self.growth * self:Rage()) or RULES.stone_every / self:Rage()
            self.cooldown, self.strike = cd, STRIKE_DELAY
            self.inst:FacePoint(target.Transform:GetWorldPosition())
            self:Play("action", false, cd)
            self.inst.AnimState:PushAnimation("idle", true)
            self.inst.SoundEmitter:PlaySound(SOUND .. "pickup")
        end
    end,
    feast = function(self)
        if self.time < BURST_TIME then return end
        if not self.munching then
            self.munching = true
            self:Play("action", true)
        end
        local x, _, z = self.inst.Transform:GetWorldPosition()
        local food, dist = Bait.Find(self.unit, x, z) -- still there, or the next piece
        if food == nil or not Bait.Eat(self.unit, dist) then self:Enter("dive") end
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
