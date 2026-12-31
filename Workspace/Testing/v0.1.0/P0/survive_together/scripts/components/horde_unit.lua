-- scripts/components/horde_unit.lua
-- Lightweight Brain-free enemy steering in 4 staggered round-robin buckets.
-- BUGFIX #1: Uses local-forward SetMotorVelOverride(speed, 0, 0) after FacePoint,
--            and world-space Physics:SetVel(dx, 0, dz) for knockback impulses!
-- FEATURE:   Daytime Ring-0 Sanctuary & mellow daytime skirmishers vs aggressive Night waves.
-- WALLS:     Nothing physical blocks an enemy. One about to cross the fortress line stops and bites the piece in its way.

local NEXT_UNIT_ID = 0
local SANCTUARY_RADIUS = 14.0
local STATS = require("defs/enemies").SWARMER
local WALL_LINE = require("defs/pads").FORTRESS.wall
local WALL_STOP = 1.6     -- how far from the line an enemy stops
local CHEST_AGGRO = 6     -- besiegers turn aside for a treasure chest this close
local BLOCKS = { GATE = true, WALL = true, TOWER = true }

local HordeUnit = Class(function(self, inst)
    self.inst = inst
    NEXT_UNIT_ID = NEXT_UNIT_ID + 1
    self.bucket = NEXT_UNIT_ID % 4
    self.tick_counter = 0

    self.role = "HUNTER" -- "HUNTER" | "SIEGER"
    self.move_speed = STATS.move_speed
    self.attack_damage = STATS.attack_damage
    self.attack_range = STATS.attack_range
    self.attack_cd = STATS.attack_cd
    self.attack_timer = 0
    self.xp_value = STATS.xp
    self.gold_chance = STATS.gold_chance

    self.knockback_timer = 0
    self.kb_vx = 0
    self.kb_vz = 0
    self.stun_timer = 0
    self.slow_mult = 1.0
    self.slow_timer = 0

    self.moving_forward = false
    self.current_speed = 0
    self.bite_timer = 0

    self.inst:StartUpdatingComponent(self)
end)

local BITE_LENGTH = 0.8 -- the spider's bite is 1.43s; sped up so it fits inside attack_cd
local BITE_SPEED = 1.43 / BITE_LENGTH

-- Only touches AnimState when the animation changes, because every change is sent to clients
function HordeUnit:PlayLoop(name)
    if self.bite_timer > 0 or self.current_anim == name then return end
    self.current_anim = name
    self.inst.AnimState:SetDeltaTimeMultiplier(1)
    self.inst.AnimState:PlayAnimation(name, true)
end

function HordeUnit:PlayBite()
    self.bite_timer = BITE_LENGTH
    self.current_anim = "atk"
    self.inst.AnimState:SetDeltaTimeMultiplier(BITE_SPEED)
    self.inst.AnimState:PlayAnimation("atk")
end

function HordeUnit:PlayDeath()
    self.current_anim = "death"
    self.inst.AnimState:SetDeltaTimeMultiplier(1)
    self.inst.AnimState:PlayAnimation("death")
end

function HordeUnit:ApplyKnockback(dir_x, dir_z, speed)
    self.knockback_timer = 0.14
    local clamped = math.min(22, math.max(0, speed))
    self.kb_vx = dir_x * clamped
    self.kb_vz = dir_z * clamped
    if self.inst.Physics then
        self.inst.Physics:ClearMotorVelOverride()
        self.inst.Physics:SetVel(self.kb_vx, 0, self.kb_vz)
    end
end

function HordeUnit:ApplyStun(duration)
    self.stun_timer = math.max(self.stun_timer, duration or 1.0)
    self.moving_forward = false
    if self.inst.Physics then
        self.inst.Physics:ClearMotorVelOverride()
    end
end

function HordeUnit:ApplySlow(mult, duration)
    self.slow_mult = math.min(self.slow_mult, mult or 0.65)
    self.slow_timer = math.max(self.slow_timer, duration or 3.0)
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

function HordeUnit:PickTarget()
    local ux, _, uz = self.inst.Transform:GetWorldPosition()
    local is_night = TheWorld and TheWorld.state and TheWorld.state.isnight
    local cx = (TheWorld and TheWorld.bastion_anchor_x) or 0
    local cz = (TheWorld and TheWorld.bastion_anchor_z) or 0

    -- Besiegers head for the Citadel, and rob treasure chests on the way
    if self.role == "SIEGER" and TheWorld and TheWorld.bastion_pads then
        local best_pad, best_d2 = nil, 1e12
        for _, pad in ipairs(TheWorld.bastion_pads) do
            local bp = pad:IsValid() and pad.components.bastion_pad
            if bp and bp.tier > 0 and not bp.is_destroyed and not BLOCKS[bp.pad_type] then
                local px, _, pz = pad.Transform:GetWorldPosition()
                local d2 = (px - ux) ^ 2 + (pz - uz) ^ 2
                if d2 < best_d2 and (bp.pad_type == "CITADEL" or d2 < CHEST_AGGRO * CHEST_AGGRO) then
                    best_pad, best_d2 = pad, d2
                end
            end
        end
        if best_pad ~= nil then return best_pad, math.sqrt(best_d2) end
    end

    -- Target nearest alive player (during Day, ignore players resting safely inside Ring-0 Sanctuary!)
    local max_aggro_d2 = is_night and 1e12 or (16 * 16) -- Calm/low-aggro during Day!
    local best_player, best_d2 = nil, max_aggro_d2
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p.components.health and not p.components.health:IsDead() then
            local px, _, pz = p.Transform:GetWorldPosition()
            local dist_to_keep = math.sqrt((px - cx) ^ 2 + (pz - cz) ^ 2)
            if is_night or dist_to_keep >= SANCTUARY_RADIUS then
                local dx, dz = px - ux, pz - uz
                local d2 = dx * dx + dz * dz
                if d2 < best_d2 then
                    best_player = p
                    best_d2 = d2
                end
            end
        end
    end
    if best_player ~= nil then
        return best_player, math.sqrt(best_d2)
    end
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

function HordeUnit:OnUpdate(dt)
    if self.inst.components.health and self.inst.components.health:IsDead() then
        if self.inst.Physics then
            self.inst.Physics:ClearMotorVelOverride()
        end
        return
    end

    if self.slow_timer > 0 then
        self.slow_timer = self.slow_timer - dt
        if self.slow_timer <= 0 then
            self.slow_mult = 1.0
        end
    end

    -- Active world-space knockback impulse
    if self.knockback_timer > 0 then
        self.knockback_timer = self.knockback_timer - dt
        if self.inst.Physics then
            self.inst.Physics:SetVel(self.kb_vx, 0, self.kb_vz)
        end
        if self.knockback_timer <= 0 and self.inst.Physics then
            self.inst.Physics:SetVel(0, 0, 0)
        end
        return
    end

    if self.stun_timer > 0 then
        self.stun_timer = self.stun_timer - dt
        return
    end

    self.attack_timer = math.max(0, self.attack_timer - dt)
    self.bite_timer = math.max(0, self.bite_timer - dt)
    self.tick_counter = (self.tick_counter + 1) % 4

    local is_night = TheWorld and TheWorld.state and TheWorld.state.isnight
    local speed_scale = (is_night and 1.0 or STATS.day_speed) * self.slow_mult

    if self.tick_counter == self.bucket then
        local target, dist = self:PickTarget()
        if target ~= nil then
            local ux, _, uz = self.inst.Transform:GetWorldPosition()
            local tx, _, tz = target.Transform:GetWorldPosition()

            -- Daytime Sanctuary barrier: gently push daytime mobs away if they drift inside Ring 0
            local cx = (TheWorld and TheWorld.bastion_anchor_x) or 0
            local cz = (TheWorld and TheWorld.bastion_anchor_z) or 0
            local d_keep = math.sqrt((ux - cx) ^ 2 + (uz - cz) ^ 2)

            local barrier = is_night and dist > self.attack_range and self:GetBarrier(ux, uz, tx, tz)
            if barrier then
                target, dist = barrier, 0
                tx, _, tz = barrier.Transform:GetWorldPosition()
                self.inst:FacePoint(tx, 0, tz)
            end

            if not is_night and d_keep < SANCTUARY_RADIUS then
                self.inst:FacePoint(ux + (ux - cx), 0, uz + (uz - cz))
                self.moving_forward = true
                self.current_speed = self.move_speed * 0.75
            elseif dist <= self.attack_range then
                self.moving_forward = false
                self.current_speed = 0
                if self.attack_timer <= 0 then
                    self.attack_timer = self.attack_cd
                    self:PlayBite()
                    if target.components.bastion_pad then
                        local mult = (self.role == "SIEGER") and STATS.siege_damage or 1.0
                        target.components.bastion_pad:TakeDamage(self.attack_damage * mult, self.inst)
                    elseif target.components.health then
                        local procs = target.components.proc_engine
                        local damage = procs and procs:DamageTaken(self.attack_damage) or self.attack_damage
                        target.components.health:DoDelta(-damage, nil, self.inst.prefab, false, self.inst, true)
                        target:PushEvent("bastion_hurt") -- not DST's "attacked", which would make the player flinch and stop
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

    self:PlayLoop(self.moving_forward and "walk_loop" or "idle")

    if self.inst.Physics then
        if self.moving_forward then
            -- Local-forward velocity along FacePoint rotation!
            self.inst.Physics:SetMotorVelOverride(self.current_speed, 0, 0)
        else
            self.inst.Physics:ClearMotorVelOverride()
        end
    end
end

return HordeUnit
