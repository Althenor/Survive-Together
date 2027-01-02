-- scripts/components/horde_unit.lua
-- Lightweight Brain-free enemy steering in 4 staggered round-robin buckets.
-- MOVING:    Only the motor velocity moves an enemy; DST ignores Physics:SetVel on them (measured 2027-01-01, finding R13).
-- FEATURE:   Daytime Ring-0 Sanctuary & mellow daytime skirmishers vs aggressive Night waves.
-- FEAR:      They run from Suspicious Marble outside the walls, attack nothing near it, and walk around it (scarecrow.lua).
-- BAIT:      On the way they stop for rotten food on the ground, once each (bait.lua).
-- SPITTERS:  Hit from a distance and over walls (enemy_shots.lua). Cave Spiders hide in their shell. Bosses: bastion_boss.lua
-- TENDRILS:  Held by one (tendrils.lua) it stands still and bites it.
-- CHARGES:   A Clockwork Rook runs walls over (bastion_charger.lua).
-- WALLS:     Nothing physical blocks an enemy. One about to cross the fortress line stops and bites the piece in its way. Nor does a bite reach through it.

local NEXT_UNIT_ID = 0
local RULES = require("defs/fortress").RULES
local ENEMIES = require("defs/enemies").ENEMIES
local Damage = require("damage")
local Fires = require("fires")
local Walls = require("walls")
local Lookout = require("lookout")
local Scarecrow = require("scarecrow")
local Bait = require("bait")
local WallFire = require("wall_fire")
local Shots = require("enemy_shots")
local Bosses = require("wave_bosses")
local BOSS_CONTROL, HUNT_SPEED = require("defs/enemies").BOSSES.boss_control, ENEMIES.warg.hunt_speed
local HOUNDS = { hound = true, firehound = true }
local MOST_PUSH = require("defs/effects").most_push
local DAY_AGGRO = 16      -- by day enemies only notice what is this close
local WALL_LINE = require("defs/pads").FORTRESS.wall
local WALL_STOP = 1.6     -- how far from the line an enemy stops
local ROB_RANGE = { CITADEL = 1e6, TREASURY = RULES.treasury_rob_range, STORAGE = RULES.treasury_rob_range }
-- Half the size of what stands there: a bite reaches its side, not its middle
local function HalfSize(bp)
    if bp.pad_type == "CITADEL" then return 2.8 end
    return (bp.pad_type == "TREASURY" or bp.pad_type == "STORAGE") and (bp.tier > 1 and 1.5 or 0.7) or 0
end
local BLOCKS = Walls.BLOCKS

local HordeUnit = Class(function(self, inst)
    self.inst = inst
    NEXT_UNIT_ID = NEXT_UNIT_ID + 1
    self.bucket = NEXT_UNIT_ID % 4
    self.tick_counter = 0

    self.role = "HUNTER" -- "HUNTER" | "SIEGER"
    self.attack_timer = 0
    self:Setup(ENEMIES.swarmer, { idle = "idle", walk = "walk_loop", bite = { "atk" }, bite_length = 1.43 }, "swarmer")

    self.knockback_timer = 0
    self.kb_vx = 0
    self.kb_vz = 0
    self.stun_timer = 0
    self.slow_mult = 1.0
    self.slow_timer = 0
    self.shell_timer, self.shell_wait = 0, 0
    self.dies_in = 0.9

    self.moving_forward = false
    self.current_speed = 0
    self.bite_timer = 0

    self.inst:StartUpdatingComponent(self)
end)

-- stats: one entry of defs/enemies.lua. anims: idle, walk, bite (played one after the other) and their total length.
-- id: its name in defs/, for its resistances
function HordeUnit:Setup(stats, anims, id)
    self.stats, self.anims, self.id = stats, anims, id
    self.move_speed = stats.move_speed
    self.attack_damage = stats.attack_damage
    self.attack_range = stats.attack_range
    self.attack_cd = stats.attack_cd
    self.xp_value = stats.xp
    self.gold_chance = stats.gold_chance
end

-- Later waves: more health and harder bites (waves.lua)
function HordeUnit:SetStrength(strength)
    self.inst.components.health:SetMaxHealth(math.floor(self.stats.health * strength + 0.5))
    self.attack_damage = self.stats.attack_damage * strength
end

local BITE_LENGTH = 0.8 -- bites are sped up to this, so that they fit inside attack_cd

-- Only touches AnimState when the animation changes, because every change is sent to clients
function HordeUnit:PlayLoop(name)
    if self.bite_timer > 0 or self.current_anim == name then return end
    self.current_anim = name
    self.inst.AnimState:SetDeltaTimeMultiplier(1)
    self.inst.AnimState:PlayAnimation(name, true)
end

function HordeUnit:PlayBite()
    if self.sounds and self.inst.SoundEmitter then self.inst.SoundEmitter:PlaySound(self.sounds.bite) end
    self.bite_timer = BITE_LENGTH
    self.current_anim = "bite"
    self.inst.AnimState:SetDeltaTimeMultiplier(self.anims.bite_length / BITE_LENGTH)
    self.inst.AnimState:PlayAnimation(self.anims.bite[1])
    for i = 2, #self.anims.bite do self.inst.AnimState:PushAnimation(self.anims.bite[i], false) end
end

function HordeUnit:PlayDeath()
    self.current_anim = self.anims.death or "death"
    self.inst.AnimState:SetDeltaTimeMultiplier(1)
    self.inst.AnimState:PlayAnimation(self.current_anim)
    if self.sounds and self.inst.SoundEmitter then self.inst.SoundEmitter:PlaySound(self.sounds.death) end
end

-- Cave Spider: into its shell after a hit, where it takes far less damage (damage.lua) and does nothing
function HordeUnit:Hide()
    if self.stats.shell_seconds == nil or self.shell_timer > 0 or self.shell_wait > 0 or self.inst.components.health:IsDead() then return false end
    self.shell_timer, self.shell_wait = self.stats.shell_seconds, self.stats.shell_wait
    self.moving_forward, self.current_anim = false, "shell"
    self:Halt()
    self.inst.AnimState:SetDeltaTimeMultiplier(1)
    self.inst.AnimState:PlayAnimation("hide")
    self.inst.AnimState:PushAnimation("hide_loop", true)
    return true
end

-- Gone without having been killed: nothing can hit it any more, and it brings no experience, gold or drops
function HordeUnit:Vanish()
    if self.vanishing then return end
    self.vanishing = true
    self:Halt()
    self.inst.components.health:SetInvincible(true)
    if TheWorld.components.spatial_grid then TheWorld.components.spatial_grid:Unregister(self.inst) end
    self.inst:DoTaskInTime(BITE_LENGTH, function() self:PlayDeath() end)
    self.inst:DoTaskInTime(BITE_LENGTH + self.dies_in, self.inst.Remove)
end

-- Clearing the override alone leaves the last speed running (measured)
function HordeUnit:Halt()
    self.inst.Physics:ClearMotorVelOverride()
    self.inst.Physics:Stop()
end

-- A weaker push does not cut a stronger one short. Heavy monsters move less: defs/effects.lua
function HordeUnit:ApplyKnockback(dir_x, dir_z, speed)
    if self.burrower or self.boss or self.tendril or self.charger and self.charger.state then return end -- sits in its hole, or is far too big
    local clamped = math.min(MOST_PUSH, math.max(0, speed)) * Damage.PushFactor(self.id)
    if self.knockback_timer > 0 and clamped < self.kb_speed then return end
    self.knockback_timer, self.kb_speed = 0.14, clamped
    self.kb_vx = dir_x * clamped
    self.kb_vz = dir_z * clamped
    self:Push()
end

-- One step of a knockback. Nobody is knocked through a standing wall.
function HordeUnit:Push()
    local x, _, z = self.inst.Transform:GetWorldPosition()
    if self:GetBarrier(x, z, x + self.kb_vx, z + self.kb_vz) then self.knockback_timer = 0 end
    if self.knockback_timer <= 0 then return self:Halt() end
    -- The motor works in the enemy's own directions, and it keeps facing its target
    local facing = math.rad(self.inst.Transform:GetRotation())
    local cos, sin = math.cos(facing), math.sin(facing)
    self.inst.Physics:SetMotorVelOverride(self.kb_vx * cos - self.kb_vz * sin, 0, self.kb_vx * sin + self.kb_vz * cos)
end

function HordeUnit:ApplyStun(duration)
    self.stun_timer = math.max(self.stun_timer, (duration or 1.0) * (self.boss and BOSS_CONTROL or 1))
    self.moving_forward = false
    if self.charger then self.charger:Stop() end
    if self.inst.Physics then self:Halt() end
end

function HordeUnit:ApplySlow(mult, duration)
    self.slow_mult, self.slow_timer = Damage.Slow(self.slow_mult, self.slow_timer, 1 - (1 - mult) * (self.boss and BOSS_CONTROL or 1), duration)
end

-- A tendril has caught it. false: that is not possible
function HordeUnit:Hold(tendril)
    if self.tendril or self.burrower or self.vanishing or self.inst.components.health:IsDead() then return false end
    self.tendril, self.meal = tendril, nil
    self.moving_forward = false
    self:Halt()
    return true
end

-- Held: bites the tendril until it gives way. A boss tears at it harder.
function HordeUnit:Struggle()
    self.moving_forward = false
    self:Halt()
    self:PlayLoop(self.anims.idle)
    if self.attack_timer > 0 then return end
    self.attack_timer = self.attack_cd
    self:PlayBite()
    self.tendril:TakeDamage(self.attack_damage / (self.boss and BOSS_CONTROL or 1))
end

function HordeUnit:TriggerHitFlash()
    if self.inst.AnimState then
        self.inst.AnimState:SetAddColour(0.85, 0.85, 0.85, 0)
        self.inst:DoTaskInTime(0.07, function(inst)
            if inst:IsValid() and inst.AnimState then
                inst.AnimState:SetAddColour(0, 0, 0, 0)
            end
        end)
    end
end

-- id: what hits, when it is not its bite (defs/damage_types.lua)
function HordeUnit:Hurt(player, damage, id)
    local procs = player.components.proc_engine
    if procs then damage = procs:DamageTaken(damage, id or self.id) end
    player.components.health:DoDelta(-damage, nil, self.inst.prefab, false, self.inst:IsValid() and self.inst or nil, true)
    player:PushEvent("bastion_hurt") -- not DST's "attacked", which would make the player flinch and stop
end

-- Spits at something, over whatever stands between. At the fort it always hits; players can step aside.
function HordeUnit:Spit(target, tx, tz, mult)
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local dx, dz = tx - x, tz - z
    local dist = math.max(0.1, math.sqrt(dx * dx + dz * dz))
    Shots.Fire({ fx = "spit", x = x, z = z, ux = dx / dist, uz = dz / dist, speed = self.stats.spit_speed, range = dist,
        Catches = function(player) return target.components.bastion_pad == nil and not Lookout.IsUp(player) end,
        OnHit = function(player) self:Hurt(player, self.attack_damage) end,
        OnEnd = function()
            if not target:IsValid() then return end
            if target.components.bastion_pad then target.components.bastion_pad:TakeDamage(self.attack_damage * mult, nil, self.id) -- nobody hurts it: it did not bite
            elseif target.components.bastion_fire then target.components.bastion_fire:TakeDamage(self.attack_damage) end
        end })
end

-- As at night. Also by day while somebody is on top of the Keep (lookout.lua), bosses always, and hounds while a Varg hunts.
function HordeUnit:IsHunting() return self.boss ~= nil or TheWorld.state.isnight or Lookout.Count() > 0 or HOUNDS[self.id] and Bosses.Prey() ~= nil end

-- A player a boss can bite without taking a step
function HordeUnit:WithinBite(x, z)
    local best, best_d2 = nil, (self.attack_range + 0.5) ^ 2
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p.components.health and not p.components.health:IsDead() and not Lookout.IsUp(p) then
            local px, _, pz = p.Transform:GetWorldPosition()
            local d2 = (px - x) ^ 2 + (pz - z) ^ 2
            if d2 <= best_d2 and Walls.Between(x, z, px, pz) == nil then best, best_d2 = p, d2 end
        end
    end
    return best, best and math.min(self.attack_range, math.sqrt(best_d2))
end

-- The distance to something of the fort that still stands, or nil
local function Standing(pad, x, z)
    local bp = pad and pad:IsValid() and pad.components.bastion_pad
    if not bp or bp.tier == 0 or bp.is_destroyed then return end
    local px, _, pz = pad.Transform:GetWorldPosition()
    return math.max(0, math.sqrt((px - x) ^ 2 + (pz - z) ^ 2) - HalfSize(bp))
end

function HordeUnit:PickTarget()
    local ux, _, uz = self.inst.Transform:GetWorldPosition()
    local is_night, lured = self:IsHunting(), Lookout.Count() > 0

    -- A Varg hunts: every hound is after one player, and nothing else (wave_bosses.lua)
    local prey = HOUNDS[self.id] and Bosses.Prey()
    if prey then
        local px, _, pz = prey.Transform:GetWorldPosition()
        return prey, math.sqrt((px - ux) ^ 2 + (pz - uz) ^ 2)
    end
    if self.boss then
        local player, near = self:WithinBite(ux, uz)
        if player then return player, near end
    end

    -- Somebody on the Keep: all of them want the treasure box, at once
    local box_dist = lured and Standing(TheWorld.bastion_treasury, ux, uz)
    if box_dist then return TheWorld.bastion_treasury, box_dist end

    local cx = (TheWorld and TheWorld.bastion_anchor_x) or 0
    local cz = (TheWorld and TheWorld.bastion_anchor_z) or 0

    -- A few would rather put out the lights (waves of defs/enemies.lua FIRES; modmain.lua picks them)
    if self.goes_for_fires then
        local fire, dist = Fires.Nearest(ux, uz, not is_night and DAY_AGGRO or nil, self.goes_for_fires ~= true and self.goes_for_fires or nil)
        local fx, _, fz = 0, 0, 0
        if fire then fx, _, fz = fire.Transform:GetWorldPosition() end
        if fire and not Scarecrow.Near(fx, fz) then return fire, dist end
    end

    -- Besiegers head for the Keep, and turn aside for both boxes on the way
    if self.role == "SIEGER" and TheWorld and TheWorld.bastion_pads then
        local best_pad, best_d2 = nil, 1e12
        for _, pad in ipairs(TheWorld.bastion_pads) do
            local bp = pad:IsValid() and pad.components.bastion_pad
            if bp and bp.tier > 0 and not bp.is_destroyed and not BLOCKS[bp.pad_type] then
                local px, _, pz = pad.Transform:GetWorldPosition()
                local d2 = (px - ux) ^ 2 + (pz - uz) ^ 2
                if d2 < best_d2 and d2 < ROB_RANGE[bp.pad_type] ^ 2 then
                    best_pad, best_d2 = pad, d2
                end
            end
        end
        if best_pad ~= nil then return best_pad, math.max(0, math.sqrt(best_d2) - HalfSize(best_pad.components.bastion_pad)) end
    end

    -- Target nearest alive player (during Day, ignore players resting safely inside Ring-0 Sanctuary!)
    local max_aggro_d2 = is_night and 1e12 or DAY_AGGRO ^ 2 -- Calm/low-aggro during Day!
    local best_player, best_d2, guarded = nil, max_aggro_d2, false -- guarded: somebody stands near Suspicious Marble
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p.components.health and not p.components.health:IsDead() and not Lookout.IsUp(p) then
            local px, _, pz = p.Transform:GetWorldPosition()
            local dist_to_keep = math.sqrt((px - cx) ^ 2 + (pz - cz) ^ 2)
            if is_night or dist_to_keep >= RULES.safe_radius then
                local dx, dz = px - ux, pz - uz
                local d2 = dx * dx + dz * dz
                if d2 < best_d2 then
                    if Scarecrow.Near(px, pz) then
                        guarded = true
                    else
                        best_player = p
                        best_d2 = d2
                    end
                end
            end
        end
    end
    if best_player ~= nil then
        return best_player, math.sqrt(best_d2)
    end
    -- The box is broken and everybody is on the Keep, or nobody else dares to leave the marble
    local keep_dist = (lured or guarded and is_night) and Standing(Lookout.Keep(), ux, uz)
    if keep_dist then return Lookout.Keep(), keep_dist end
    return nil, 999
end

-- The intact wall, gate or tower between this enemy and its next steps towards (tx, tz), if any
function HordeUnit:GetBarrier(ux, uz, tx, tz)
    local cx, cz = TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z
    if cx == nil or TheWorld.bastion_pads == nil then return nil end
    local function Inside(x, z) return math.max(math.abs(x - cx), math.abs(z - cz)) < WALL_LINE end

    local dx, dz = tx - ux, tz - uz
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 0.001 then return nil end
    local ahead_x, ahead_z = ux + dx / len * WALL_STOP, uz + dz / len * WALL_STOP
    if Inside(ux, uz) == Inside(ahead_x, ahead_z) then return nil end

    -- The nearest piece covers this stretch of the line. If it is rubble, there is a gap.
    local nearest, best_d2 = nil, 1e12
    for _, pad in ipairs(TheWorld.bastion_pads) do
        if pad:IsValid() and BLOCKS[pad.components.bastion_pad.pad_type] then
            local px, _, pz = pad.Transform:GetWorldPosition()
            local d2 = (px - ahead_x) ^ 2 + (pz - ahead_z) ^ 2
            if d2 < best_d2 then nearest, best_d2 = pad, d2 end
        end
    end
    local bp = nearest and nearest.components.bastion_pad
    return bp and bp.tier > 0 and not bp.is_destroyed and nearest or nil
end

local STEP = 1.5 -- how far ahead an enemy looks for Suspicious Marble
local TURNS = { 0, 20, 40, 60, 80, 100, 120, 140 }

-- The first heading, turned further and further from (dx, dz), that ok(x, z, barrier) accepts for the point a step ahead
function HordeUnit:FindWay(ux, uz, dx, dz, side, ok)
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 0.001 then dx, dz, len = 1, 0, 1 end
    for _, sign in ipairs({ side, -side }) do
        for _, turn in ipairs(TURNS) do
            local a = math.rad(turn * sign)
            local cos, sin = math.cos(a), math.sin(a)
            local x, z = ux + (dx * cos - dz * sin) / len * STEP, uz + (dx * sin + dz * cos) / len * STEP
            if ok(x, z, self:GetBarrier(ux, uz, x, z)) then return x, z end
        end
    end
end

-- Too close to Suspicious Marble: a point to run to. nil when it is not afraid.
function HordeUnit:Flee(ux, uz)
    local mx, mz = Scarecrow.Near(ux, uz)
    if mx == nil then return end
    local x, z = self:FindWay(ux, uz, ux - mx, uz - mz, self.bucket % 2 == 0 and 1 or -1, function(_, _, barrier) return barrier == nil end)
    return x or 2 * ux - mx, z or 2 * uz - mz
end

-- On its way to (tx, tz): that point, or one that leads around the marble. A piece of wall near the marble is not attacked.
function HordeUnit:Detour(ux, uz, tx, tz)
    local function Free(x, z, barrier)
        if Scarecrow.Near(x, z) then return false end
        if barrier == nil then return true end
        local bx, _, bz = barrier.Transform:GetWorldPosition()
        return Scarecrow.Near(bx, bz) == nil
    end
    local len = math.max(0.001, math.sqrt((tx - ux) ^ 2 + (tz - uz) ^ 2))
    local ax, az = ux + (tx - ux) / len * STEP, uz + (tz - uz) / len * STEP
    if Free(ax, az, self:GetBarrier(ux, uz, tx, tz)) then
        self.way_round = nil
        return tx, tz
    end
    if self.way_round == nil then -- the shorter way, and then it keeps to that side
        local mx, mz = Scarecrow.Near(ax, az)
        self.way_round = mx and (mx - ux) * (tz - uz) - (mz - uz) * (tx - ux) < 0 and -1 or 1
    end
    local x, z = self:FindWay(ux, uz, tx - ux, tz - uz, self.way_round, Free)
    return x or ux, z or uz
end

function HordeUnit:OnUpdate(dt)
    if self.inst.components.health and self.inst.components.health:IsDead() then
        if self.inst.Physics then self:Halt() end
        return
    end
    if self.vanishing then return end

    if self.slow_timer > 0 then
        self.slow_timer = self.slow_timer - dt
        if self.slow_timer <= 0 then
            self.slow_mult = 1.0
        end
    end

    -- Active world-space knockback impulse
    if self.knockback_timer > 0 then
        self.knockback_timer = self.knockback_timer - dt
        self:Push()
        return
    end

    if self.stun_timer > 0 then
        self.stun_timer = self.stun_timer - dt
        return
    end

    if self.burrower then return self.burrower:Update(dt) end
    if self.boss and self.boss:Update(dt) then return end
    if self.charger and self.charger:Update(dt) then return end

    self.shell_wait = self.shell_timer > 0 and self.shell_wait or math.max(0, self.shell_wait - dt)
    if self.shell_timer > 0 then
        self.shell_timer = self.shell_timer - dt
        if self.shell_timer <= 0 then
            self.inst.AnimState:PlayAnimation("unhide")
            self.bite_timer, self.current_anim = 0.6, "unhide"
        end
        return self:Halt()
    end

    self.attack_timer = math.max(0, self.attack_timer - dt)
    self.bite_timer = math.max(0, self.bite_timer - dt)
    self.tick_counter = (self.tick_counter + 1) % 4
    if self.tendril then return self:Struggle() end

    local is_night = self:IsHunting()
    local speed_scale = (is_night and 1.0 or self.stats.day_speed) * self.slow_mult * (HOUNDS[self.id] and Bosses.Prey() and 1 + HUNT_SPEED or 1)

    if self.tick_counter == self.bucket then
        local ux, _, uz = self.inst.Transform:GetWorldPosition()
        local away_x, away_z
        if not self.boss then away_x, away_z = self:Flee(ux, uz) end
        local target, dist
        local meal, meal_dist
        if away_x == nil then meal, meal_dist = Bait.Find(self, ux, uz) end
        if away_x == nil and meal == nil then target, dist = self:PickTarget() end
        if away_x then
            self.inst:FacePoint(away_x, 0, away_z)
            self.moving_forward = true
            self.current_speed = self.move_speed * self.slow_mult
        elseif meal then
            local bx, _, bz = meal.Transform:GetWorldPosition()
            self.inst:FacePoint(bx, 0, bz)
            self.moving_forward = not Bait.Eat(self, meal_dist)
            self.current_speed = self.moving_forward and self.move_speed * speed_scale or 0
            if not self.moving_forward and self.attack_timer <= 0 then
                self.attack_timer = self.attack_cd
                self:PlayBite()
            end
        elseif target ~= nil then
            local tx, _, tz = target.Transform:GetWorldPosition()

            -- Daytime Sanctuary barrier: gently push daytime mobs away if they drift inside Ring 0
            local cx = (TheWorld and TheWorld.bastion_anchor_x) or 0
            local cz = (TheWorld and TheWorld.bastion_anchor_z) or 0
            local d_keep = math.sqrt((ux - cx) ^ 2 + (uz - cz) ^ 2)

            local barrier
            if dist <= self.attack_range then
                barrier = not (self.stats.spit_speed and is_night) and Walls.Between(ux, uz, tx, tz)
                if barrier and not is_night then target, dist = nil, 999 end -- by day it leaves the walls alone
            else
                if not self.boss then tx, tz = self:Detour(ux, uz, tx, tz) end
                barrier = is_night and self:GetBarrier(ux, uz, tx, tz)
            end
            if barrier and target then
                target, dist = barrier, 0
                tx, _, tz = barrier.Transform:GetWorldPosition()
                self.inst:FacePoint(tx, 0, tz)
            end

            if not is_night and d_keep < RULES.safe_radius then
                self.inst:FacePoint(ux + (ux - cx), 0, uz + (uz - cz))
                self.moving_forward = true
                self.current_speed = self.move_speed * 0.75
            elseif target == nil then
                self.moving_forward, self.current_speed = false, 0
            elseif dist <= self.attack_range then
                self.moving_forward = false
                self.current_speed = 0
                if self.attack_timer <= 0 then
                    self.attack_timer = self.attack_cd
                    self:PlayBite()
                    local mult = (self.role == "SIEGER") and self.stats.siege_damage or 1.0
                    if self.stats.spit_speed then
                        self.inst:FacePoint(tx, 0, tz)
                        self:Spit(target, tx, tz, mult)
                    elseif target.components.bastion_pad then
                        target.components.bastion_pad:TakeDamage(self.attack_damage * mult, self.inst, self.id)
                        if WallFire.STARTS[self.id] and WallFire.Ignite(target.components.bastion_pad) then return self:Vanish() end
                    elseif target.components.bastion_fire then
                        target.components.bastion_fire:TakeDamage(self.attack_damage)
                    elseif target.components.health then
                        self:Hurt(target, self.attack_damage)
                    end
                end
            else
                self.inst:FacePoint(tx, 0, tz)
                self.moving_forward = true
                self.current_speed = self.move_speed * speed_scale
            end
        else
            -- Calm daytime wandering/idling outside Ring 0
            self.moving_forward = false
            self.current_speed = 0
        end
    end

    self:PlayLoop(self.moving_forward and self.anims.walk or self.anims.idle)

    if self.inst.Physics then
        if self.moving_forward then
            -- Local-forward velocity along FacePoint rotation!
            self.inst.Physics:SetMotorVelOverride(self.current_speed, 0, 0)
        else
            self:Halt()
        end
    end
end

return HordeUnit
