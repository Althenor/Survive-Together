-- Wave bosses, the monsters of waves 12 to 18, and what Winona and the Crossbow do against them
local DEFS = require("defs/enemies")
local ENEMIES = DEFS.ENEMIES
local Waves, Bosses, Shots, Damage = require("waves"), require("wave_bosses"), require("enemy_shots"), require("damage")
local HordeUnit, Boss, Hexed = require("components/horde_unit"), require("components/bastion_boss"), require("components/bastion_hexed")
local Overtime, AutoAttacker = require("components/bastion_overtime"), require("components/auto_attacker")
local WEAPONS, TOWERS = require("defs/weapons").WEAPONS, require("defs/fortress").TOWERS
local Lookout = require("lookout")
-- The Keep of the test world, or nil. Put back at once, because other tests have their own
local function with_keep(keep, fn)
    local Keep = Lookout.Keep
    Lookout.Keep = function() return keep end
    local ok, err = pcall(fn)
    Lookout.Keep = Keep
    if not ok then error(err, 0) end
end
local QUEEN, VARG = ENEMIES.spiderqueen, ENEMIES.warg

local function near(a, b) if math.abs(a - b) > 1e-6 then error("got " .. tostring(a) .. ", want " .. tostring(b), 2) end end

-- Somebody who can be moved, and whose repeating tasks the test runs itself
local function Body(x, z, hp)
    local e = NewEntity(x, z)
    e.Transform = setmetatable({ GetWorldPosition = function() return x, 0, z end, SetPosition = function(_, a, _, c) x, z = a, c end }, { __index = function() return function() return 0 end end })
    e.Physics = setmetatable({}, { __index = function() return function() end end })
    e.DoPeriodicTask = function(self, _, fn) self.run = fn; return { Cancel = function() self.run = nil end } end
    e.DoTaskInTime = function() end
    e.components.health = { currenthealth = hp or 100, maxhealth = hp or 100, lost = 0, IsDead = function(self) return self.currenthealth <= 0 end,
        DoDelta = function(self, d) self.lost = self.lost - d; self.currenthealth = self.currenthealth + d end,
        GetPercent = function(self) return self.currenthealth / self.maxhealth end,
        SetInvincible = function(self, on) self.invincible = on end, SetMaxHealth = function(self, n) self.maxhealth, self.currenthealth = n, n end }
    return e
end
local function Player(x, z, who)
    local p = Body(x, z)
    p.prefab = who or "wilson"
    p.components.locomotor = { SetExternalSpeedMultiplier = function(self, _, key, mult) self[key] = mult end, RemoveExternalSpeedMultiplier = function(self, _, key) self[key] = nil end }
    p.components.bastion_hexed = Hexed(p)
    AllPlayers[#AllPlayers + 1] = p
    return p
end
local function Monster(id, x, z, hp)
    local e = Body(x, z, hp or ENEMIES[id].health)
    local unit = HordeUnit(e)
    unit:Setup(ENEMIES[id], { idle = "idle", walk = "walk", bite = { "atk" }, bite_length = 1 }, id)
    unit.bucket, unit.tick_counter = 1, 0
    e.components.horde_unit = unit
    return e, unit
end
-- Every attack that is drawn, and a clock the test sets
local function Watch()
    local shown = {}
    TheWorld.QueueBastionAttack = function(_, id, x, z, tx, tz) shown[#shown + 1] = { id = id, x = x, z = z, tx = tx, tz = tz } end
    TheWorld.DoPeriodicTask = function() return { Cancel = function() end } end
    return shown
end
local function at(seconds, fn)
    local clock = GetTime
    GetTime = function() return seconds end
    local ok, err = pcall(fn)
    GetTime = clock
    if not ok then error(err, 0) end
end
local function fly(seconds) for _ = 1, math.ceil(seconds / 0.05) do Shots.Update(0.05) end end
local function Grid(mobs)
    local grid = { Unregister = function() end }
    function grid:QueryRadius(x, z, r, filter)
        local found = {}
        for _, m in ipairs(mobs) do
            local mx, _, mz = m.Transform:GetWorldPosition()
            if (mx - x) ^ 2 + (mz - z) ^ 2 <= r * r and (filter == nil or filter(m)) then found[#found + 1] = m end
        end
        return found
    end
    function grid:FindNearest(x, z, r, filter)
        local best, best_d2
        for _, m in ipairs(self:QueryRadius(x, z, r, filter)) do
            local mx, _, mz = m.Transform:GetWorldPosition()
            local d2 = (mx - x) ^ 2 + (mz - z) ^ 2
            if best == nil or d2 < best_d2 then best, best_d2 = m, d2 end
        end
        return best
    end
    TheWorld.components.spatial_grid = grid
end

test("bosses: one in his own wave, never in the normal mix, and half the others meanwhile", function()
    eq(Waves.Boss(10), "spiderqueen"); eq(Waves.Boss(20), "warg")
    for wave = 1, 30 do
        if wave ~= 10 and wave ~= 20 then eq(Waves.Boss(wave), nil) end
        for i = 0, 200 do if ENEMIES[Waves.Pick(wave, i / 201)].wave_boss then error("a boss in the mix of wave " .. wave) end end
    end
    local all = Waves.Group(9)
    eq(Waves.Count(9, 0.999, 0.5), math.floor(all / 2)); eq(Waves.Count(9, 0.999), math.floor(all))
    eq(Bosses.Others(), 1)
    local queen = Monster("spiderqueen", 0, 0)
    TheWorld.st_bosses = { queen }
    eq(Bosses.Others(), DEFS.BOSSES.boss_others)
    local which, share = Bosses.Shown()
    eq(which, 1); eq(share, 1)
    queen.components.health.currenthealth = 0
    eq(Bosses.Others(), 1); eq((Bosses.Shown()), 0)
    near(Bosses.Health("warg", 1), VARG.health); near(Bosses.Health("warg", 3), VARG.health * (1 + 2 * DEFS.BOSSES.boss_health_more))
end)

test("the monsters of waves 12, 15 and 18 join the mix in their wave", function()
    for id, wave in pairs({ spider_spitter = 12, spider_hider = 15, firehound = 18 }) do
        local function comes(w) for i = 0, 999 do if Waves.Pick(w, i / 1000) == id then return true end end return false end
        eq(comes(wave - 1), false); eq(comes(wave), true)
    end
end)

test("webs: half speed and half the attacks until they end or fire burns them off", function()
    local p = Player(0, 0)
    local hexed, legs = p.components.bastion_hexed, p.components.locomotor
    hexed:Web(QUEEN)
    near(legs.st_webbed, 1 - QUEEN.web_slow); near(hexed:AttackShare(), 1 - QUEEN.web_attack_slow); eq(hexed:IsWebbed(), true)
    local n = 0
    while p.run do p.run(); n = n + 1 end
    near(n * 0.25, QUEEN.web_seconds); eq(legs.st_webbed, nil); eq(hexed:AttackShare(), 1); eq(hexed:IsWebbed(), false)
    hexed:Web(QUEEN)
    Hexed.FireAt(QUEEN.web_fire_range + 1, 0); eq(hexed:IsWebbed(), true) -- too far away
    Hexed.FireAt(1, 0); eq(hexed:IsWebbed(), false); eq(p.run, nil)
    hexed:Web(QUEEN)
    p.components.bastion_burning = { IsBurning = function() return true end }
    p.run(); eq(hexed:IsWebbed(), false)
    p.components.bastion_burning = nil
    p.components.health.currenthealth = 0
    hexed:Web(QUEEN); eq(hexed:IsWebbed(), false)
end)

test("the Spider Queen warns, then spits five webs in a fan: one catches who stands still", function()
    local shown = Watch()
    local still, aside = Player(8, 0), Player(8, 30)
    local queen, unit = Monster("spiderqueen", 0, 0)
    local boss = Boss(queen)
    eq(unit.boss, boss)
    boss.web_in, boss.brood_in = 0, 99
    with_keep(nil, function()
    eq(boss:Update(0.03), true); eq(#shown, 0) -- she only rears up
    for _ = 1, 40 do boss:Update(0.03) end
    eq(#shown, QUEEN.web_shots)
    for _, s in ipairs(shown) do eq(s.id, "web_shot") end
    near(shown[3].tz, 0); near(shown[1].tz, -shown[5].tz)
    fly(QUEEN.web_range / QUEEN.web_speed + 0.1)
    eq(still.components.bastion_hexed:IsWebbed(), true); eq(aside.components.bastion_hexed:IsWebbed(), false)
    -- She aims where somebody stood: a step aside is enough
    still.components.bastion_hexed:Free()
    boss.web_in = 0
    boss:Update(0.03)
    still.Transform:SetPosition(8, 0, 11)
    for _ = 1, 40 do boss:Update(0.03) end
    fly(QUEEN.web_range / QUEEN.web_speed + 0.1)
    eq(still.components.bastion_hexed:IsWebbed(), false)
    end)
end)

test("a shot hits the first player in its way, and ends where nobody stands", function()
    local shown = Watch()
    local first, second = Player(4, 0), Player(6, 0)
    local hit, ended = {}, 0
    local function shot() Shots.Fire({ fx = "spit", x = 0, z = 0, ux = 1, uz = 0, speed = 10, range = 9, OnHit = function(p) hit[#hit + 1] = p end, OnEnd = function() ended = ended + 1 end }) end
    shot(); fly(1); eq(#hit, 1); eq(hit[1], first); eq(ended, 0); eq(#shown, 1)
    AllPlayers = {}
    shot(); fly(1); eq(#hit, 1); eq(ended, 1)
    eq(second.components.health.lost, 0)
end)

test("the Cave Spider: takes far less in its shell, and cannot hide again at once", function()
    local mob, unit = Monster("spider_hider", 0, 0)
    local stats, open = ENEMIES.spider_hider, Damage.EnemyFactor(mob, "morning_star")
    eq(unit:Hide(), true); eq(unit:Hide(), false)
    near(Damage.EnemyFactor(mob, "morning_star"), open * (1 - stats.shell_less))
    for _ = 1, math.ceil(stats.shell_seconds / 0.1) + 1 do unit:OnUpdate(0.1) end
    near(Damage.EnemyFactor(mob, "morning_star"), open)
    eq(unit:Hide(), false)
    for _ = 1, math.ceil(stats.shell_wait / 0.1) + 1 do unit:OnUpdate(0.1) end
    eq(unit:Hide(), true)
end)

test("the Spitter: over a wall, and only at who is there when it lands", function()
    TheWorld.state.isnight = true
    local shown = Watch()
    local p = Player(0, 0)
    local mob, unit = Monster("spider_spitter", 9, 0)
    unit.attack_timer = 0
    unit:OnUpdate(0.03)
    eq(#shown, 1); eq(shown[1].id, "spit"); eq(p.components.health.lost, 0)
    fly(1); near(p.components.health.lost, ENEMIES.spider_spitter.attack_damage)
    unit.attack_timer, unit.tick_counter = 0, 0
    unit:OnUpdate(0.03); p.Transform:SetPosition(0, 0, 4); fly(1)
    near(p.components.health.lost, ENEMIES.spider_spitter.attack_damage)
end)

test("the Varg: every hound is after one player until the time is up, by day too", function()
    Watch()
    local far, close = Player(30, 0), Player(3, 0)
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 200, 200
    local _, hound = Monster("hound", 0, 0)
    local _, spider = Monster("swarmer", 0, 0)
    eq(hound:PickTarget(), close)
    at(100, function()
        Bosses.Hunt(far, VARG.hunt_seconds)
        eq(hound:PickTarget(), far); eq(spider:PickTarget(), close); eq(far.components.bastion_hexed:IsHunted(), true); eq(hound:IsHunting(), true)
    end)
    at(100 + VARG.hunt_seconds, function() eq(hound:PickTarget(), close); eq(far.components.bastion_hexed:IsHunted(), false); eq(hound:IsHunting(), false) end)
    at(200, function()
        Bosses.Hunt(far, VARG.hunt_seconds)
        far.components.health.currenthealth = 0
        eq(hound:PickTarget(), close)
    end)
end)

test("bosses: no knockback, half the stun and slow, and they leave when the Keep has fallen", function()
    Watch(); Grid({})
    local queen, unit = Monster("spiderqueen", 0, 0)
    local boss = Boss(queen)
    unit:ApplyKnockback(1, 0, 9); eq(unit.knockback_timer, 0)
    unit:ApplyStun(2); near(unit.stun_timer, 2 * DEFS.BOSSES.boss_control)
    unit:ApplySlow(0.4, 3); near(unit.slow_mult, 1 - 0.6 * DEFS.BOSSES.boss_control)
    local keep = NewEntity(5, 0)
    keep.components.bastion_pad = { pad_type = "CITADEL", tier = 1, is_destroyed = false }
    TheWorld.bastion_pads = { keep }
    with_keep(keep, function()
        boss:Update(0.03); eq(unit.vanishing, nil)
        keep.components.bastion_pad.is_destroyed = true
        boss:Update(0.03)
    end)
    eq(unit.vanishing, true); eq(queen.components.health.invincible, true)
end)

test("bosses: gold for the team and a card for everyone", function()
    Watch()
    local events = {}
    TheWorld.PushEvent = function(_, e, data) events[#events + 1] = e .. " " .. tostring(data) end
    TheWorld.bastion_gold = 0
    eq(require("loot").OnDeath(Monster("warg", 0, 0), 1, 1, 1, 1), "cards")
    eq(TheWorld.bastion_gold, VARG.boss_gold); eq(events[1], "bastion_bonus_cards boss_cards")
end)

-- The Crossbow's fight: a strong enemy behind a row of weak ones
local function Archer(id, row)
    local shown, mobs = Watch(), {}
    for i, hp in ipairs(row) do
        mobs[i] = Monster("swarmer", 2 * i, 0, hp)
        mobs[i].HasTag = function() return false end
    end
    Grid(mobs)
    local p = Player(0, 0, "winona")
    p.components.inventory = NewInventory({})
    local hits = {}
    p.components.proc_engine = { DealDamage = function(_, e) hits[#hits + 1] = e end, GetExtraShots = function() return 0 end, GetPower = function() return 0 end }
    local arms = AutoAttacker(p)
    arms.random = function() return 1 end
    arms:AddWeapon(id)
    arms:FireWeapon(arms.slots[1])
    return mobs, hits, shown, arms
end

test("the Crossbow aims at the enemy with the most health and goes through five, that one always among them", function()
    eq(WEAPONS.crossbow.pierce, 5)
    local mobs, hits = Archer("crossbow", { 10, 10, 10, 10, 10, 10, 900 })
    eq(#hits, 5); eq(hits[1], mobs[1]); eq(hits[4], mobs[4]); eq(hits[5], mobs[7])
    mobs, hits = Archer("crossbow", { 900, 10, 10, 10, 10, 10 })
    eq(#hits, 5); eq(hits[1], mobs[1]); eq(hits[5], mobs[5])
end)

test("Winona: what her arbalest hits is marked, and a Ballista prefers it and hurts it more", function()
    local def = WEAPONS.factory_arbalest
    eq(def.only, "winona"); eq(require("defs/weapons").CHARACTER_STARTERS.winona, "factory_arbalest")
    local mobs, hits, shown = Archer("factory_arbalest", { 10, 900 })
    eq(#hits, 2); eq(Overtime.IsMarked(mobs[1]), true); eq(Overtime.Marked(0, 0, 20), mobs[2])
    local rings = 0
    for _, s in ipairs(shown) do if s.id == "mark" then rings = rings + 1 end end
    eq(rings, 2)
    eq(Overtime.Marked(0, 0, 20, function(e) return e ~= mobs[2] end), mobs[1]) -- not behind the tower
    AllPlayers = {}
    local function shoot(id)
        local struck, HitEnemy = {}, Damage.HitEnemy
        Damage.HitEnemy = function(e, d) struck[#struck + 1] = { e, d } end
        local e = NewEntity(0, 0)
        local pad = require("components/bastion_pad")(e)
        pad.pad_type, pad.branch_id, pad.tier, pad.is_destroyed, pad.attack_timer = "TOWER", id, 1, false, 0
        local ok, err = pcall(pad.OnUpdate, pad, 0.1)
        Damage.HitEnemy = HitEnemy
        if not ok then error(err, 0) end
        return struck[1][1], struck[1][2], pad.attack_timer
    end
    local target, damage, wait = shoot("ballista")
    eq(target, mobs[2]); near(damage, TOWERS.ballista.base_damage * (1 + def.mark_damage)); near(wait, TOWERS.ballista.base_cd)
    target, damage = shoot("bombard"); near(damage, TOWERS.bombard.base_damage)
    at(def.mark_seconds, function() target, damage = shoot("ballista") end)
    eq(target, mobs[1]); near(damage, TOWERS.ballista.base_damage)
    -- Overtime: near, alive, and only once
    local trait = require("defs/characters").winona
    local one, two = Player(trait.overtime_radius, 0, "winona"), Player(1, 0, "winona")
    one.components.bastion_overtime, two.components.bastion_overtime = Overtime(one), Overtime(two)
    near(select(3, shoot("ballista")), TOWERS.ballista.base_cd / (1 + trait.overtime_speed))
    two.components.health.currenthealth = 0
    near(Overtime.TowerSpeed(0, 0), 1 + trait.overtime_speed); near(Overtime.TowerSpeed(-1, 0), 1)
end)
