-- The Other Side and its garden, Winona's weak spots, and the night that waits for a boss
local POWERUPS, WEAPONS = require("defs/powerups"), require("defs/weapons").WEAPONS
local DEF = POWERUPS.the_other_side
local Tendrils, Tendril, LongNight = require("tendrils"), require("components/bastion_tendril"), require("long_night")
local HordeUnit, Overtime, AutoAttacker = require("components/horde_unit"), require("components/bastion_overtime"), require("components/auto_attacker")
local ENEMIES, WINONA = require("defs/enemies").ENEMIES, require("defs/characters").winona

local function near(a, b) if math.abs(a - b) > 1e-6 then error("got " .. tostring(a) .. ", want " .. tostring(b), 2) end end
local function Anything() return setmetatable({}, { __index = function() return function() end end }) end
local function Body(x, z, hp)
    local e = NewEntity(x, z)
    e.valid = true
    e.IsValid = function(self) return self.valid end
    e.Transform = { GetWorldPosition = function() return x, 0, z end, SetPosition = function(_, a, _, c) x, z = a, c end, SetRotation = function() end }
    e.AnimState, e.SoundEmitter, e.Physics = Anything(), Anything(), Anything()
    e.components.health = { currenthealth = hp or 100, IsDead = function(self) return self.currenthealth <= 0 end, DoDelta = function(self, d) self.currenthealth = self.currenthealth + d end }
    return e
end
local function Procs(copies) return { GetPower = function(_, id) return copies[id] or 0 end } end
local function Player(x, z, copies)
    local p = Body(x, z)
    p.prefab, p.components.proc_engine = "winona", Procs(copies or {})
    p.AddComponent = function(self, name) self.components[name] = { n = 0, AddSource = function(r) r.n = r.n + 1 end, RemoveSource = function(r) r.n = r.n - 1 end } end
    AllPlayers[#AllPlayers + 1] = p
    return p
end
local function Monster(id, x, z)
    local e = Body(x, z, ENEMIES[id].health)
    local unit = HordeUnit(e)
    unit:Setup(ENEMIES[id], { idle = "idle", walk = "walk", bite = { "atk" }, bite_length = 1 }, id)
    unit.bucket, unit.tick_counter, e.components.horde_unit = 1, 0, unit
    e.DoTaskInTime = function() end
    return e, unit
end
local function World(mobs)
    TheWorld.QueueBastionAttack = function() end
    TheWorld.Map = { IsPassableAtPoint = function() return true end }
    TheWorld.st_tendrils, TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = {}, 500, 500
    TheWorld.components.spatial_grid = { Unregister = function() end, QueryRadius = function(_, x, z, r)
        local found = {}
        for _, m in ipairs(mobs or {}) do
            local mx, _, mz = m.Transform:GetWorldPosition()
            if (mx - x) ^ 2 + (mz - z) ^ 2 <= r * r then found[#found + 1] = m end
        end
        return found
    end, FindNearest = function() end }
end
-- A tendril that has grown. Its own clock does not run: the test calls Check
local function Grown(x, z, health)
    local e = Body(x, z)
    e.Show, e.Hide, e.st_look = function() end, function() end, { set = function() end }
    e.ListenForEvent, e.RemoveEventCallback = function() end, function() end
    e.DoTaskInTime = function(_, _, fn) if type(fn) == "function" and not e.grown then fn() end end
    e.DoPeriodicTask = function() return { Cancel = function() end } end
    local t = Tendril(e)
    e.components.bastion_tendril = t
    t:Grow(health or DEF.tendril_health, 0)
    e.grown = true
    return t
end

test("The Other Side: three to nine tendrils in a line, a square or a rectangle, more with a permit", function()
    local seen, procs = {}, Procs({})
    for a = 0, 9 do for b = 0, 9 do
        local rolls = { a / 10, b / 10 }
        local shape, n = Tendrils.Roll(procs, function() return table.remove(rolls, 1) end)
        seen[shape] = true
        if n < 3 or n > 9 then error(shape .. " of " .. n) end
        local places = Tendrils.Places(shape, n)
        eq(#places, n)
        local along, across = 0, 0
        for _, at in ipairs(places) do along, across = along + at[1], across + at[2] end
        near(along, 0); near(across, 0) -- around the target
        if shape == "line" then for _, at in ipairs(places) do eq(at[1], 0) end end
    end end
    eq(seen.line and seen.square and seen.rectangle, true)
    eq(select(2, Tendrils.Roll(Procs({ invasive_species = 2 }), function() return 0 end)), 3 + 2 * POWERUPS.invasive_species.tendrils_per_stack)
    near(Tendrils.Chance(procs), 0.1); near(Tendrils.Chance(Procs({ green_thumbscrew = 5 })), 0.3)
    near(Tendrils.Health(Procs({ miracle_grudge = 2 })), DEF.tendril_health * 2)
end)

test("The Other Side: only with the skill, only so often, and never in the Keep", function()
    World()
    local Spawn, made = SpawnPrefab, 0
    SpawnPrefab = function() made = made + 1; local e = Body(0, 0); e.components.bastion_tendril = { Grow = function() end, Alive = function() return true end }; return e end
    local ok, err = pcall(function()
        eq(Tendrils.Try(Player(0, 0), 0, 0, 8, 0, function() return 0 end), nil)
        local p = Player(0, 0, { the_other_side = 1 })
        eq(Tendrils.Try(p, 0, 0, 8, 0, function() return 0.1 end), nil)
        for _ = 1, 5 do Tendrils.Try(p, 0, 0, 8, 0, function() return 0 end) end
        eq(made, 3 * DEF.tendril_patches)
        TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 0, 0
        eq(#Tendrils.Grow(p, 0, 0, 1, 0, "line", 3), 0)
    end)
    SpawnPrefab = Spawn
    if not ok then error(err, 0) end
end)

test("a tendril holds a monster, which bites it until it gives way; a boss needs half as long", function()
    local mob, unit = Monster("swarmer", 0.5, 0)
    World({ mob })
    local t = Grown(0, 0)
    t:Check()
    eq(unit.tendril, t); eq(unit:Hold(Grown(9, 9)), false)
    unit:ApplyKnockback(1, 0, 9); eq(unit.knockback_timer, 0)
    unit.attack_timer = 0
    unit:OnUpdate(0.03)
    near(t.health, DEF.tendril_health - unit.attack_damage)
    unit.boss, unit.attack_timer = {}, 0
    unit:Struggle()
    near(t.health, DEF.tendril_health - unit.attack_damage * (1 + 1 / require("defs/enemies").BOSSES.boss_control))
    t:TakeDamage(1000)
    eq(t:Alive(), false); eq(unit.tendril, nil); eq(#TheWorld.st_tendrils, 1)
    unit.boss, unit.burrower = nil, {}
    eq(unit:Hold(Grown(0, 0)), false) -- it is below the ground
end)

test("a tendril feels a fifth of every hit on what it holds, and nothing once it has let go", function()
    local mob = Monster("swarmer", 0.5, 0)
    World({ mob })
    local p = Player(-0.5, 0)
    local t, heard = Grown(0, 0), {}
    t.inst.ListenForEvent = function(_, event, fn, source) eq(event, "healthdelta"); heard[source] = fn end
    t.inst.RemoveEventCallback = function(_, _, fn, source) eq(heard[source], fn); heard[source] = nil end
    t:Check()
    heard[mob](mob, { amount = -100 }); near(t.health, DEF.tendril_health - 100 * DEF.tendril_share); near(DEF.tendril_share, 0.2)
    heard[p](p, { amount = -50 }); near(t.health, DEF.tendril_health - 30)
    heard[p](p, { amount = 50 }); near(t.health, DEF.tendril_health - 30) -- healing does not hurt it
    heard[mob](mob, { amount = -1000 })
    eq(t:Alive(), false); eq(next(heard), nil)
end)

test("a tendril holds players too: their attacks cut it even with no enemy near, and fire hurts it", function()
    World()
    local p, up = Player(0.5, 0), Player(0.2, 0)
    local Lookout = require("lookout")
    local IsUp = Lookout.IsUp
    Lookout.IsUp = function(who) return who == up end
    local ok, err = pcall(function()
        local t = Grown(0, 0)
        t:Check()
        eq(Tendrils.Holding(p), t); eq(p.components.rooted.n, 1); eq(Tendrils.Holding(up), nil)
        Tendrils.FireAt(9, 0, 2); near(t.health, DEF.tendril_health)
        Tendrils.FireAt(1, 0, 2); near(t.health, DEF.tendril_health - DEF.tendril_fire)
        t.health = 1000
        p.components.inventory = NewInventory({})
        p.components.proc_engine = { DealDamage = function() end, GetExtraShots = function() return 0 end, GetPower = function() return 0 end }
        local arms = AutoAttacker(p)
        arms:AddWeapon("iron_broadsword")
        eq(arms:FireWeapon(arms.slots[1]), true)
        if t.health >= 1000 then error("not cut") end
        t:TakeDamage(5000)
        eq(Tendrils.Holding(p), nil); eq(p.components.rooted.n, 0); eq(arms:FireWeapon(arms.slots[1]), false)
        local again = Grown(0, 0)
        again:Check(); eq(Tendrils.Holding(p), nil) -- a moment to get away
        for _ = 1, DEF.tendril_empty / 0.2 + 1 do again:Check() end
        eq(again:Alive(), false) -- nobody to hold
    end)
    Lookout.IsUp = IsUp
    if not ok then error(err, 0) end
end)

test("Winona's weak spots: held by tendrils 30%, held otherwise 20%, slowed 10%, and only the highest", function()
    World()
    local mob, unit = Monster("swarmer", 0, 0)
    near(Overtime.WeakSpot(mob), 0)
    unit.stun_timer = 1; near(Overtime.WeakSpot(mob), WINONA.weak_other); near(Overtime.WeakSpot(mob), 0.2)
    unit.slow_mult = 0.5; near(Overtime.WeakSpot(mob), 0.2)
    unit.stun_timer = 0; near(Overtime.WeakSpot(mob), 0.1)
    unit.tendril = {}; near(Overtime.WeakSpot(mob), 0.3)
    near(Overtime.WeakSpot(NewEntity(0, 0)), 0) -- a wild animal
    local function hit(who, crit)
        local p = Player(0, 0)
        local pe = require("components/proc_engine")(p)
        p.components.proc_engine, p.components.bastion_overtime = pe, who and Overtime(p) or nil
        pe.RollOvercrit = function() return crit, crit > 0 and 2 or 1 end
        mob.components.health.currenthealth = 1e6
        return (pe:DealDamage(mob, { base_damage = 1000 }))
    end
    local plain = hit(false, 1)
    near(hit(true, 1) / plain, 1.3); near(hit(true, 0), plain / 2)
end)

test("the Factory Arbalest deals 25% more to bosses", function()
    World()
    near(WEAPONS.factory_arbalest.boss_damage, 0.25)
    local dealt
    local p = Player(0, 0)
    p.components.inventory = NewInventory({})
    p.components.proc_engine = { DealDamage = function(_, _, o) dealt = o.base_damage end, GetExtraShots = function() return 0 end, GetPower = function() return 0 end }
    local arms = AutoAttacker(p)
    local function hit(boss)
        arms:Hit(Monster(boss and "spiderqueen" or "swarmer", 5, 0), WEAPONS.factory_arbalest, 100)
        return dealt
    end
    near(hit(false), 100); near(hit(true), 125)
end)

test("dawn waits two seconds before its time while a boss lives, and is announced once", function()
    local step, waits = LongNight.Step(0.03, 50, true, 1); near(step, 0.03); eq(waits, false)
    step, waits = LongNight.Step(500, 50, true, 1); near(step, 48); eq(waits, true)
    near((LongNight.Step(0.03, 2, true, 1)), 0); near((LongNight.Step(0.03, 1, true, 1)), 0)
    near((LongNight.Step(0.03, 1, true, 0)), 0.03); near((LongNight.Step(500, 1, false, 1)), 500)
    local left, said, Announce, ismaster = 60, 0, TheNet.Announce, TheWorld.ismastersim
    TheWorld.ismastersim, TheWorld.state.isnight = true, true
    TheNet.Announce = function() said = said + 1 end
    local clock = { OnUpdate = function(_, dt) left = left - dt end, GetTimeUntilPhase = function() return left end }
    LongNight.Patch(clock)
    local queen = Monster("spiderqueen", 0, 0)
    TheWorld.st_bosses = { queen }
    clock:LongUpdate(1000); near(left, 2)
    clock:OnUpdate(1); clock:LongUpdate(0); clock:OnUpdate(1); near(left, 2); eq(said, 1)
    queen.components.health.currenthealth = 0
    clock:OnUpdate(3); near(left, -1)
    TheNet.Announce, TheWorld.ismastersim = Announce, ismaster
end)
