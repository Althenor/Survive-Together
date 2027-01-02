-- scripts/attack_fx.lua
-- Client-only attack visuals: a shot that flies from attacker to target, or a slash. Damage is already dealt by the server.

local Lookout = require("lookout")
local POWERUPS = require("defs/powerups")
local ENEMIES = require("defs/enemies").ENEMIES
local AMBUSH = require("defs/enemies").AMBUSH
local FIREWALL, PERMIT = POWERUPS.unlicensed_firewall, POWERUPS.retroactive_permit
local GUNSHOT = { bank = "slingshotammo", build = "slingshotammo", anim = "spin_loop", hit = "used", scale = 0.7, hit_scale = 0.6 }
local DART = { bank = "blow_dart", build = "blow_dart", anim = "dart_pipe", ground = true, scale = 1.3 }

local function With(base, extra)
    local out = {}
    for k, v in pairs(base) do out[k] = v end
    for k, v in pairs(extra) do out[k] = v end
    return out
end

-- radius: how far the damage reaches, so that what players see is what gets hurt
local function Explosion(radius, volume)
    return { explosion = radius, volume = volume, build = "explode" }
end

-- Keyed by weapon id (defs/weapons.lua), tower branch (components/bastion_pad.lua) or Willow's passive
local FX = {
    flintlock_repeater = With(GUNSHOT, { colour = { 1.0, 0.85, 0.35 } }),
    hunters_longbow    = { bank = "st_arrow", build = "st_arrow", anim = "arrow", ground = true, upright = true, scale = 1.3, delay = 0.1 }, -- leaves when the string does
    ember_staff        = { bank = "fireball_fx", build = "fireball_2_fx", anim = "idle_loop", hit = "blast", scale = 0.7, hit_scale = 1.1 },
    willow_blast       = Explosion(require("defs/characters").willow.blast_radius, 0.5), -- quieter: several can go off at once
    -- sweep: the hand-held art to swing
    iron_broadsword    = { slash = true, sweep = "st_knight_sword", scale = 1.8, colour = { 0.85, 0.92, 1.0 } },
    sledgehammer       = { sweep = "st_sledgehammer", slam = true, bank = "cannonball_rock", build = "cannonball_rock", hit = "used", hit_scale = 1.3 },
    factory_arbalest   = { bank = "st_arrow", build = "st_arrow", anim = "arrow", ground = true, upright = true, scale = 1.5, colour = { 1.0, 0.75, 0.7 } },
    mark               = { ring = true, build = "reticuleaoe" }, -- Winona: a red ring around what the Ballistas aim at
    crossbow           = { bank = "st_arrow", build = "st_arrow", anim = "arrow", ground = true, upright = true, scale = 1.2 },
    black_powder_revolver = With(GUNSHOT, { colour = { 1.0, 0.7, 0.3 }, scale = 0.6 }),
    hook_gun         = { bank = "cannonball_rock", build = "cannonball_rock", anim = "spin_loop", hit = "used", scale = 0.8, hit_scale = 1.2 },
    fire_brigade_whistle = { bank = "fireball_fx", build = "fireball_2_fx", anim = "idle_loop", hit = "blast", scale = 0.85, hit_scale = 1.2 },
    werewolf           = { claws = true },
    firehound          = { flames = { ENEMIES.firehound.embers_seconds, "level2" } }, -- where a Red Hound died
    web_shot           = { bank = "spider_spit", build = "spider_spit", anim = "idle", scale = 1.6, add = 0.6, speed = ENEMIES.spiderqueen.web_speed, catches = true },
    queen_poison       = { bank = "spider_spit", build = "spider_spit", anim = "idle", scale = 2.2, colour = { 0.55, 1, 0.3 }, add = 0.25, speed = ENEMIES.spiderqueen.web_speed, catches = true },
    queen_spike        = { bank = "st_queen", build = "st_queen", anim = "spike", ground = true, upright = true, scale = 1.1, speed = ENEMIES.spiderqueen.spike_speed, catches = true },
    mole_stone         = { bank = "cannonball_rock", build = "cannonball_rock", anim = "spin_loop", hit = "used", scale = 1.0, hit_scale = 1.1, speed = AMBUSH.stone_speed, lob = 4 },
    spit               = { bank = "spider_spit", build = "spider_spit", anim = "idle", scale = 1.0, colour = { 0.7, 1, 0.5 }, add = 0.15, speed = ENEMIES.spider_spitter.spit_speed, catches = true },
    halberd            = { slash = true, sweep = "st_halberd", scale = 2.0, colour = { 0.9, 0.93, 1.0 } },
    battle_spear       = { sweep = "swap_spear_wathgrithr", thrust = 2.6 },
    ham_bat            = { slash = true, sweep = "swap_ham_bat", scale = 1.8, colour = { 1.0, 0.75, 0.7 } },
    morning_star       = { sweep = "st_morning_star", arc = 360 },

    ballista = With(DART, { scale = 1.8 }),
    keep     = { bank = "st_arrow", build = "st_arrow", anim = "arrow", ground = true, upright = true, scale = 1.4 },
    bombard  = { bank = "cannonball_rock", build = "cannonball_rock", anim = "spin_loop", hit = "used", scale = 1.0, hit_scale = 1.0 },
    pylon    = With(GUNSHOT, { colour = { 0.45, 0.70, 1.0 }, scale = 0.9 }),
    gunpowder_torches = Explosion(POWERUPS.gunpowder_torches.torch_blast_squares + 0.5, 1),
    explosive_rubble = Explosion(POWERUPS.explosive_rubble.rubble_radius, 1),
    commitment_issues = { bank = "st_arrow", build = "st_arrow", anim = "arrow", ground = true, upright = true, scale = 1.1, delay = 0.3 }, -- once the arrow has landed
    holy_smackdown = { smite = true }, -- a golden ring and a flash of light
    staff_burn = { slam = true, bank = "fireball_fx", build = "fireball_2_fx", hit = "blast", hit_scale = 0.6 }, -- a flare at the player
    gun_jam = { jam = true, build = "smoke_puff_small" }, -- a click and a puff of smoke, no shot
    lay_on_fins = { heal = "heal", build = "st_aura" }, -- green signs rise around the healed player
    generous_tithe = { heal = "blessing", build = "st_aura" }, -- golden crosses
    courier_pigeons = { bird = true }, -- takes off from where a monster died
    pop_up_spikes = { spikes = true }, -- from a point at the foot of a wall, along the direction to the target
    frog_kiss = { kiss = true }, -- hearts and a warm glow around a player
    sawkeep  = { slash = true, scale = 2.0, colour = { 1.0, 0.90, 0.70 } },
}

-- Unlicensed Firewall, by the number of Retroactive Permits: from one end of the line to the other
for n = 0, PERMIT.max_copies do FX["unlicensed_firewall_" .. n] = { flames = { FIREWALL.fire_seconds + n * PERMIT.fire_seconds_per_stack, "level3" } } end

local SHOT_SPEED = 45      -- units per second
local MAX_FLIGHT = 0.22    -- keeps the shot close to the moment the damage lands
local SHOT_HEIGHT = 1.0

local M = { FX = FX, ANIM_FILES = { "slingshotammo", "blow_dart", "fireball_2_fx", "cannonball_rock", "lavaarena_shadow_lunge_fx", "nightmaresword", "st_knight_sword", "st_halberd", "swap_spear_wathgrithr", "swap_ham_bat", "st_morning_star", "st_kiss", "st_spikes", "st_arrow", "st_sledgehammer", "st_claw_marks", "campfire_fire", "bearger_ring_fx", "crow", "robin_winter_build", "smoke_puff_small", "st_aura", "explode", "st_queen", "spider_spit", "splash_spiderweb", "reticuleaoe" } }

-- Unnecessary Spin: the same blade, once more and all the way around, right after the swing
for id, def in pairs(require("defs/weapons").WEAPONS) do
    if def.school == "Sword" then FX["spin_" .. id] = { sweep = FX[id].sweep, arc = 380, delay = 0.2 } end
end

local function NewFX(bank, build, anim, loop, scale, colour)
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:SetCanSleep(false)
    inst.persists = false
    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst.AnimState:SetBank(bank)
    inst.AnimState:SetBuild(build)
    inst.AnimState:PlayAnimation(anim, loop)
    inst.AnimState:SetLightOverride(1) -- stays visible at night
    if colour then
        inst.AnimState:SetMultColour(colour[1], colour[2], colour[3], 1)
    end
    inst.Transform:SetScale(scale, scale, scale)
    return inst
end

local function PlayHit(spec, x, z)
    if spec.hit == nil then return end
    local fx = NewFX(spec.bank, spec.build, spec.hit, false, spec.hit_scale, spec.colour)
    fx.Transform:SetPosition(x, 0.5, z)
    fx:DoTaskInTime(0.6, fx.Remove)
end

-- A blade that sweeps from one side of the attacker to the other, alternating direction. spec.arc widens the sweep;
-- spec.thrust stabs forward by that many units instead.
-- It uses the hand-held art, whose anchor is the grip and whose blade points to image-up, so the blade faces outward.
local SWEEP_ARC, SWEEP_TIME, SWEEP_RADIUS = math.rad(140), 0.24, 0.7
local sweep_side = 1

local function PlaySweep(spec, sx, sz, tx, tz)
    local fx = NewFX("nightmaresword", "nightmaresword", "idle", false, 1.6)
    fx.AnimState:OverrideSymbol("nightmaresword01", spec.sweep, spec.sweep)
    fx.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    local aim, side, elapsed = math.atan2(tz - sz, tx - sx), sweep_side, 0
    sweep_side = -sweep_side
    local arc = spec.arc and math.rad(spec.arc) or SWEEP_ARC
    local function Place()
        local t, angle, radius = elapsed / SWEEP_TIME, aim, SWEEP_RADIUS
        if spec.thrust then
            radius = radius + spec.thrust * math.sin(math.pi * t)
        else
            angle = aim + side * arc * (t - 0.5)
        end
        fx.Transform:SetPosition(sx + math.cos(angle) * radius, 0.8, sz + math.sin(angle) * radius)
        fx.Transform:SetRotation(-math.deg(angle) - 90)
    end
    Place()
    fx:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed >= SWEEP_TIME then fx:Remove() else Place() end
    end)
end

-- Hearts and stars circle upwards and fade, in a light that goes out with them
local KISS_TIME, KISS_PIECES = 1.8, 11

local function PlayKiss(x, z)
    local glow = CreateEntity()
    glow.entity:AddTransform()
    glow.entity:AddLight()
    glow.entity:SetCanSleep(false)
    glow.persists = false
    glow:AddTag("FX")
    glow:AddTag("NOCLICK")
    glow.Transform:SetPosition(x, 0, z)
    glow.Light:SetFalloff(0.6)
    glow.Light:SetColour(1.0, 0.72, 0.5)
    glow.Light:Enable(true)
    local pieces, elapsed = {}, 0
    for i = 1, KISS_PIECES do
        pieces[i] = NewFX("st_kiss", "st_kiss", i % 3 == 0 and "star" or "heart", false, 1)
        pieces[i].AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    end
    local function Place()
        local t = elapsed / KISS_TIME
        glow.Light:SetRadius(5 * (1 - t) + 0.1)
        glow.Light:SetIntensity(0.85 * (1 - t))
        for i, fx in ipairs(pieces) do
            local own = math.max(0, math.min(1, t * 1.5 - 0.5 * (i - 1) / KISS_PIECES)) -- they start one after the other
            local angle = 2 * math.pi * (i * 0.382 + own * 0.6)
            local radius, scale = 0.5 + 0.7 * own, (0.35 + 0.3 * ((i * 7) % 5) / 4) * math.min(1, own * 6)
            fx.Transform:SetPosition(x + math.cos(angle) * radius, 0.3 + 3 * own, z + math.sin(angle) * radius)
            fx.Transform:SetScale(scale, scale, scale)
            fx.AnimState:SetMultColour(1, 1, 1, math.min(1, 2.5 * (1 - own)))
        end
    end
    Place()
    glow:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed < KISS_TIME then return Place() end
        for _, fx in ipairs(pieces) do fx:Remove() end
        glow:Remove()
    end)
end

-- A row of spikes that shoots out of the ground and sinks back
local SPIKE_TIME, SPIKE_ROW = 0.5, { -2, 0, 2 }

local function PlaySpikes(sx, sz, tx, tz)
    for _, at in ipairs(SPIKE_ROW) do
        local fx, elapsed = NewFX("st_spikes", "st_spikes", "spikes", false, 1), 0
        fx.Transform:SetPosition(sx + (tx - sx) * at, 0, sz + (tz - sz) * at)
        local function Place()
            local t = elapsed / SPIKE_TIME
            fx.Transform:SetScale(1, math.max(0.05, math.min(1, t * 6, (1 - t) * 2.5)), 1)
        end
        Place()
        fx:DoPeriodicTask(0, function()
            elapsed = elapsed + FRAMES
            if elapsed < SPIKE_TIME then Place() else fx:Remove() end
        end)
    end
end

-- Claw marks that tear outwards all around the attacker and fade, once from each side in turn
local CLAW_TIME, claw_side = 0.2, 1

local function PlayClaw(sx, sz, aim, side)
    local fx, elapsed = NewFX("st_claw_marks", "st_claw_marks", "claws", false, 1), 0
    fx.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    fx.Transform:SetScale(1.5 * side, 1.5, 1.5)
    fx.Transform:SetRotation(-math.deg(aim) - 90)
    local function Place()
        local t = elapsed / CLAW_TIME
        fx.Transform:SetPosition(sx + math.cos(aim) * (1.4 + 1.6 * t), 0.8, sz + math.sin(aim) * (1.4 + 1.6 * t))
        fx.AnimState:SetMultColour(1, 1, 1, 1 - t * t)
    end
    Place()
    fx:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed >= CLAW_TIME then fx:Remove() else Place() end
    end)
end

local function PlayClaws(sx, sz, tx, tz)
    local aim = math.atan2(tz - sz, tx - sx)
    for i = 0, 3 do PlayClaw(sx, sz, aim + i * math.pi / 2, claw_side) end
    claw_side = -claw_side
end

-- A row of flames that grows, burns as long as the real one on the server, and dies down
local function PlayFlames(flame, ax, az, bx, bz)
    local seconds, n = flame[1], math.max(2, math.floor(math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2) / 1.3 + 0.5)) -- a flame every 1.3 units
    local glow, elapsed, flames = CreateEntity(), 0, {}
    glow.entity:AddTransform()
    glow.entity:AddLight()
    glow.entity:AddSoundEmitter()
    glow.entity:SetCanSleep(false)
    glow.persists = false
    glow:AddTag("FX")
    glow:AddTag("NOCLICK")
    glow.Transform:SetPosition((ax + bx) / 2, 0, (az + bz) / 2)
    glow.Light:SetFalloff(0.5)
    glow.Light:SetIntensity(0.8)
    glow.Light:SetColour(1.0, 0.6, 0.25)
    glow.Light:Enable(true)
    glow.SoundEmitter:PlaySound("dontstarve/wilson/fireball_explo")
    for i = 0, n do
        local fx = NewFX("campfire_fire", "campfire_fire", i % 2 == 0 and flame[2] or "level2", true, 1)
        fx.Transform:SetPosition(ax + (bx - ax) * i / n, 0, az + (bz - az) * i / n)
        fx.AnimState:SetTime(math.random() * 0.5)
        flames[#flames + 1] = fx
    end
    local function Place()
        local s = math.max(0.05, math.min(1, elapsed * 4, (seconds - elapsed) * 2))
        for _, fx in ipairs(flames) do fx.Transform:SetScale(s, s, s) end
        glow.Light:SetRadius(1 + 5 * s)
    end
    Place()
    glow:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed < seconds then return Place() end
        for _, fx in ipairs(flames) do fx:Remove() end
        glow:Remove()
    end)
end

-- DST's gunpowder explosion, a ring of fire that runs along the ground to the edge of the damage, flames thrown
-- outwards, a flash of light, and smoke that stays for a moment
local BLAST_TIME, BLAST_FLAMES = 0.7, 7
local BLAST_WIDTH, RING_RADIUS = 3.7, 9.8 -- of DST's art at scale 1, in units

local function PlayExplosion(x, z, radius, volume)
    local blast = NewFX("explode", "explode", "small", false, 1.6 * radius / BLAST_WIDTH)
    blast.entity:AddLight()
    blast.entity:AddSoundEmitter()
    blast.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    blast.AnimState:SetFinalOffset(2)
    blast.Transform:SetPosition(x, 0.1, z)
    blast.Light:SetFalloff(0.6)
    blast.Light:SetColour(1.0, 0.62, 0.25)
    blast.Light:Enable(true)
    blast.SoundEmitter:PlaySound("dontstarve/common/blackpowder_explo", nil, volume)

    local ring = NewFX("bearger_ring_fx", "bearger_ring_fx", "idle", false, radius / RING_RADIUS)
    ring.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    ring.AnimState:SetLayer(LAYER_BACKGROUND)
    ring.AnimState:SetSortOrder(3)
    ring.AnimState:SetAddColour(1.0, 0.2, 0, 0)
    ring.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    ring.Transform:SetPosition(x, 0.1, z)

    local smoke = NewFX("small_puff", "smoke_puff_small", "puff", false, 0.6 * radius)
    smoke.AnimState:SetMultColour(0.2, 0.18, 0.17, 0.7)
    smoke.Transform:SetPosition(x, 0.5 * radius, z)

    local flames, turn, elapsed = {}, math.random() * 2 * math.pi, 0
    for i = 1, BLAST_FLAMES do
        flames[i] = NewFX("campfire_fire", "campfire_fire", "level2", true, 1)
        flames[i].AnimState:SetTime(math.random() * 0.5)
    end
    local function Place()
        local t = elapsed / BLAST_TIME
        blast.Light:SetRadius(2.5 * radius * (1 - t) + 0.1)
        blast.Light:SetIntensity(0.9 * (1 - t))
        for i, fx in ipairs(flames) do
            local angle = turn + 2 * math.pi * i / BLAST_FLAMES
            local way = radius * (0.7 + 0.25 * (i % 2)) * (1 - (1 - t) ^ 2) -- fast at first
            local s = math.max(0.03, 1.5 * (1 - t))
            fx.Transform:SetPosition(x + math.cos(angle) * way, 1.6 * math.sin(math.pi * t), z + math.sin(angle) * way)
            fx.Transform:SetScale(s, s, s)
        end
    end
    Place()
    blast:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed < BLAST_TIME then return Place() end
        for _, fx in ipairs(flames) do fx:Remove() end
        ring:Remove()
        smoke:Remove()
        blast:Remove()
    end)
end

-- A click, and a puff of smoke instead of a shot
local function PlayJam(x, z)
    local puff = NewFX("small_puff", "smoke_puff_small", "puff", false, 0.9)
    puff.entity:AddSoundEmitter()
    puff.AnimState:SetMultColour(0.35, 0.33, 0.3, 0.9)
    puff.Transform:SetPosition(x, 1.3, z)
    puff.SoundEmitter:PlaySound("dontstarve/wilson/use_break")
    puff:DoTaskInTime(0.8, puff.Remove)
end

-- A ring that closes in on a marked enemy
local MARK_TIME = 0.6

local function PlayMark(x, z)
    local ring, elapsed = NewFX("reticuleaoe", "reticuleaoe", "idle_small", true, 1, { 1, 0.2, 0.12 }), 0
    ring.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    ring.AnimState:SetLayer(LAYER_BACKGROUND)
    ring.AnimState:SetSortOrder(3)
    ring.Transform:SetPosition(x, 0.05, z)
    local function Place()
        local t = elapsed / MARK_TIME
        local s = 1.3 - 0.6 * math.min(1, 2.5 * t)
        ring.Transform:SetScale(s, s, s)
        ring.AnimState:SetMultColour(1, 0.2, 0.12, math.min(1, 2.5 * (1 - t)))
    end
    Place()
    ring:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed < MARK_TIME then Place() else ring:Remove() end
    end)
end

local HEAL_TIME, HEAL_PIECES = 0.9, 5

local function PlayHeal(x, z, anim)
    local pieces, elapsed = {}, 0
    for i = 1, HEAL_PIECES do pieces[i] = NewFX("st_aura", "st_aura", anim, false, 0.8) end
    local function Place()
        local t = elapsed / HEAL_TIME
        for i, fx in ipairs(pieces) do
            local angle = 2 * math.pi * i / HEAL_PIECES
            fx.Transform:SetPosition(x + math.cos(angle) * 0.7, 0.5 + 0.35 * (i % 3) + 1.6 * t, z + math.sin(angle) * 0.7)
            fx.AnimState:SetMultColour(1, 1, 1, math.min(1, 2 * (1 - t)))
        end
    end
    Place()
    pieces[1]:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed < HEAL_TIME then return Place() end
        for i = HEAL_PIECES, 1, -1 do pieces[i]:Remove() end
    end)
end

-- A golden ring that spreads over the ground, in a light that fades with it
local SMITE_TIME = 0.6

local function PlaySmite(x, z)
    local ring, elapsed = NewFX("bearger_ring_fx", "bearger_ring_fx", "idle", false, 0.9), 0
    ring.entity:AddLight()
    ring.entity:AddSoundEmitter()
    ring.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    ring.AnimState:SetAddColour(0.7, 0.5, 0.05, 0)
    ring.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    ring.Transform:SetPosition(x, 0.1, z)
    ring.Light:SetFalloff(0.6)
    ring.Light:SetColour(1.0, 0.85, 0.45)
    ring.Light:Enable(true)
    ring.SoundEmitter:PlaySound("dontstarve/common/rebirth_amulet_poof")
    local function Place()
        local left = 1 - elapsed / SMITE_TIME
        ring.Light:SetRadius(6 * left + 0.1)
        ring.Light:SetIntensity(0.9 * left)
    end
    Place()
    ring:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed < SMITE_TIME then Place() else ring:Remove() end
    end)
end

-- A bird that flies off with what a monster dropped
local BIRD_TIME = 1.2

local function PlayBird(x, z)
    local fx, elapsed = NewFX("crow", "robin_winter_build", "takeoff_vertical_pre", false, 1), 0
    fx.AnimState:PushAnimation("takeoff_vertical_loop", true)
    fx.Transform:SetPosition(x, 0, z)
    fx:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        local t = elapsed / BIRD_TIME
        if t >= 1 then return fx:Remove() end
        fx.Transform:SetPosition(x, 12 * t * t, z)
    end)
end

local function CatchesPlayer(x, z)
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and not p:HasTag("playerghost") then
            local px, _, pz = p.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 <= 0.8 then return true end
        end
    end
end

function M.Play(id, sx, sz, tx, tz, now)
    local spec = FX[id]
    if spec == nil then return end
    if spec.delay and not now then
        return TheWorld:DoTaskInTime(spec.delay, function() M.Play(id, sx, sz, tx, tz, true) end)
    end
    if spec.kiss then return PlayKiss(sx, sz) end
    if spec.spikes then return PlaySpikes(sx, sz, tx, tz) end
    if spec.claws then return PlayClaws(sx, sz, tx, tz) end
    if spec.explosion then return PlayExplosion(sx, sz, spec.explosion, spec.volume) end
    if spec.jam then return PlayJam(sx, sz) end
    if spec.ring then return PlayMark(sx, sz) end
    if spec.smite then return PlaySmite(sx, sz) end
    if spec.heal then return PlayHeal(sx, sz, spec.heal) end
    if spec.bird then return PlayBird(sx, sz) end
    if spec.flames then return PlayFlames(spec.flames, sx, sz, tx, tz) end

    if spec.sweep then PlaySweep(spec, sx, sz, tx, tz) end
    if spec.slash then
        local fx = NewFX("lavaarena_shadow_lunge_fx", "lavaarena_shadow_lunge_fx", "curve", false, spec.scale, spec.colour)
        fx.Transform:SetEightFaced()
        fx.Transform:SetPosition((sx + tx) / 2, 0.5, (sz + tz) / 2)
        fx:ForceFacePoint(tx, 0.5, tz)
        fx:DoTaskInTime(0.25, fx.Remove)
    end
    if spec.slam then return PlayHit(spec, tx, tz) end
    if spec.bank == nil then return end -- a blade, not a shot

    local fx = NewFX(spec.bank, spec.build, spec.anim, true, spec.scale, spec.colour)
    if spec.ground then
        fx.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    end
    if spec.add then fx.AnimState:SetAddColour(spec.add, spec.add, spec.add, 0) end -- DST's art is nearly black
    local from = Lookout.ShotHeight(sx, sz) or SHOT_HEIGHT
    local to = spec.lob and Lookout.ShotHeight(tx, tz) or SHOT_HEIGHT -- a thrown stone flies in an arc, and up to the roof
    fx.Transform:SetPosition(sx, from, sz)
    if spec.upright then -- drawn pointing up, like the hand-held art
        fx.Transform:SetRotation(-math.deg(math.atan2(tz - sz, tx - sx)) - 90)
    else
        fx:ForceFacePoint(tx, SHOT_HEIGHT, tz)
    end

    local dx, dz = tx - sx, tz - sz
    local dist = math.sqrt(dx * dx + dz * dz)
    -- What monsters spit has its own speed, and ends at the first player in its way, as on the server
    local flight = math.max(FRAMES, spec.speed and dist / spec.speed or math.min(MAX_FLIGHT, dist / SHOT_SPEED))
    local elapsed = 0
    fx:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed >= flight then
            PlayHit(spec, tx, tz)
            fx:Remove()
        else
            local t = elapsed / flight
            fx.Transform:SetPosition(sx + dx * t, from * (1 - t) + to * t + (spec.lob or 0) * 4 * t * (1 - t), sz + dz * t)
            if spec.catches and CatchesPlayer(sx + dx * t, sz + dz * t) then fx:Remove() end
        end
    end)
end

-- Shots travel to clients in batches; see QueueBastionAttack in modmain.lua
function M.Pack(shots)
    local out = {}
    for i, s in ipairs(shots) do
        out[i] = string.format("%s,%.1f,%.1f,%.1f,%.1f", s.id, s.sx, s.sz, s.tx, s.tz)
    end
    return table.concat(out, ";")
end

function M.Unpack(packed)
    local out = {}
    for id, sx, sz, tx, tz in string.gmatch(packed or "", "([%w_]+),([^,;]+),([^,;]+),([^,;]+),([^,;]+)") do
        out[#out + 1] = { id = id, sx = tonumber(sx), sz = tonumber(sz), tx = tonumber(tx), tz = tonumber(tz) }
    end
    return out
end

return M
