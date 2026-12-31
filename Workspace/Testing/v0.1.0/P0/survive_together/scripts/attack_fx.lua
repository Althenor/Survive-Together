-- scripts/attack_fx.lua
-- Client-only attack visuals: a shot that flies from attacker to target, or a slash. Damage is already dealt by the server.

local GUNSHOT = { bank = "slingshotammo", build = "slingshotammo", anim = "spin_loop", hit = "used", scale = 0.7, hit_scale = 0.6 }
local DART = { bank = "blow_dart", build = "blow_dart", anim = "dart_pipe", ground = true, scale = 1.3 }

local function With(base, extra)
    local out = {}
    for k, v in pairs(base) do out[k] = v end
    for k, v in pairs(extra) do out[k] = v end
    return out
end

-- Keyed by weapon id (defs/weapons.lua), tower branch (components/bastion_pad.lua) or Willow's passive
local FX = {
    flintlock_repeater = With(GUNSHOT, { colour = { 1.0, 0.85, 0.35 } }),
    hunters_longbow    = DART,
    ember_staff        = { bank = "fireball_fx", build = "fireball_2_fx", anim = "idle_loop", hit = "blast", scale = 0.7, hit_scale = 1.1 },
    willow_blast       = { bank = "fireball_fx", build = "fireball_2_fx", anim = "idle_loop", hit = "blast", scale = 0.7, hit_scale = 1.6 },
    -- sweep: the hand-held art to swing. The shadow sword is nearly black; "add" makes it steel
    iron_broadsword    = { slash = true, sweep = "swap_nightmaresword", add = { 0.45, 0.48, 0.55 }, scale = 1.8, colour = { 0.85, 0.92, 1.0 } },
    halberd            = { slash = true, sweep = "swap_spear_gungnir", scale = 2.0, colour = { 1.0, 0.88, 0.45 } },
    battle_spear       = { sweep = "swap_spear_wathgrithr", thrust = 2.6 },
    ham_bat            = { slash = true, sweep = "swap_ham_bat", scale = 1.8, colour = { 1.0, 0.75, 0.7 } },
    morning_star       = { sweep = "swap_nightstick", arc = 360 },
    axe                = { slash = true, sweep = "swap_axe", scale = 1.2, colour = { 0.75, 0.75, 0.70 } },
    pickaxe            = { slash = true, sweep = "swap_pickaxe", scale = 1.2, colour = { 0.75, 0.75, 0.70 } },

    ballista = With(DART, { scale = 1.8 }),
    bombard  = { bank = "cannonball_rock", build = "cannonball_rock", anim = "spin_loop", hit = "used", scale = 1.0, hit_scale = 1.0 },
    pylon    = With(GUNSHOT, { colour = { 0.45, 0.70, 1.0 }, scale = 0.9 }),
    sawkeep  = { slash = true, scale = 2.0, colour = { 1.0, 0.90, 0.70 } },
}

local SHOT_SPEED = 45      -- units per second
local MAX_FLIGHT = 0.22    -- keeps the shot close to the moment the damage lands
local SHOT_HEIGHT = 1.0

local M = { FX = FX, ANIM_FILES = { "slingshotammo", "blow_dart", "fireball_2_fx", "cannonball_rock", "lavaarena_shadow_lunge_fx", "nightmaresword", "swap_nightmaresword", "swap_spear_gungnir", "swap_spear_wathgrithr", "swap_ham_bat", "swap_nightstick", "swap_axe", "swap_pickaxe" } }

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
    if spec.add then fx.AnimState:SetAddColour(spec.add[1], spec.add[2], spec.add[3], 0) end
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

function M.Play(id, sx, sz, tx, tz)
    local spec = FX[id]
    if spec == nil then return end

    if spec.sweep then PlaySweep(spec, sx, sz, tx, tz) end
    if spec.slash then
        local fx = NewFX("lavaarena_shadow_lunge_fx", "lavaarena_shadow_lunge_fx", "curve", false, spec.scale, spec.colour)
        fx.Transform:SetEightFaced()
        fx.Transform:SetPosition((sx + tx) / 2, 0.5, (sz + tz) / 2)
        fx:ForceFacePoint(tx, 0.5, tz)
        fx:DoTaskInTime(0.25, fx.Remove)
    end
    if spec.bank == nil then return end -- a blade, not a shot

    local fx = NewFX(spec.bank, spec.build, spec.anim, true, spec.scale, spec.colour)
    if spec.ground then
        fx.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    end
    fx.Transform:SetPosition(sx, SHOT_HEIGHT, sz)
    fx:ForceFacePoint(tx, SHOT_HEIGHT, tz)

    local dx, dz = tx - sx, tz - sz
    local flight = math.max(FRAMES, math.min(MAX_FLIGHT, math.sqrt(dx * dx + dz * dz) / SHOT_SPEED))
    local elapsed = 0
    fx:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed >= flight then
            PlayHit(spec, tx, tz)
            fx:Remove()
        else
            local t = elapsed / flight
            fx.Transform:SetPosition(sx + dx * t, SHOT_HEIGHT, sz + dz * t)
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
