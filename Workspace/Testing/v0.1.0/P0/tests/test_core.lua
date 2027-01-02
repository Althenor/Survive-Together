local Pad = require("components/bastion_pad")
local HordeUnit = require("components/horde_unit")
local ProcEngine = require("components/proc_engine")

local function with_random(value, fn)
    local real = math.random
    math.random = function() return value end
    local ok, err = pcall(fn)
    math.random = real
    if not ok then error(err, 0) end
end

local function pad(kind, tier, branch)
    local e = NewEntity(0, 0)
    e.components.bastion_pad = Pad(e)
    e.components.bastion_pad:Setup(1, kind, branch, tier)
    return e.components.bastion_pad, e
end

test("overcrit: 135% crit is tier 1 or tier 2", function()
    local pe = ProcEngine(NewEntity(0, 0))
    with_random(0.9, function() eq((pe:RollOvercrit(1.35)), 1) end)
    with_random(0.1, function() eq((pe:RollOvercrit(1.35)), 2) end)
end)

test("DST skills: a learned skill counts as not learned, and is neither added nor removed", function()
    local learned = { wolfgang_normal_coach = true }
    local updater = {
        IsActivated = function(_, skill) return learned[skill] == true end,
        ActivateSkill = function(_, skill) learned[skill] = true end,
        DeactivateSkill = function(_, skill) learned[skill] = nil end,
    }
    require("dst_skills_off").Apply({ components = { skilltreeupdater = updater } })
    updater:ActivateSkill("wolfgang_autogym"); updater:DeactivateSkill("wolfgang_normal_coach")
    eq(updater:IsActivated("wolfgang_normal_coach"), false); eq(updater:HasSkillTag("any"), false)
    eq(learned.wolfgang_normal_coach, true); eq(learned.wolfgang_autogym, nil)
    require("dst_skills_off").Apply({ components = {} })
end)

test("procs: chains stop at depth 2", function()
    local pe, deepest = ProcEngine(NewEntity(0, 0)), 0
    pe.powerups.angry_bee_jar = 1
    local real = pe.DealDamage
    function pe:DealDamage(t, o) deepest = math.max(deepest, o.proc_depth or 0); return real(self, t, o) end
    local mob = NewEntity(1, 0)
    mob.components.health = NewHealth()
    with_random(0, function() pe:DealDamage(mob, { proc_coeff = 1 }) end)
    eq(deepest, 2)
end)

test("build: takes the materials, and is refused at night or when too poor", function()
    local bp = pad("GATE", 0)
    local player = NewEntity(0, 0)
    GivePack(player, { cutgrass = 7 })
    local stored = TheWorld.components.bastion_storage.counts
    eq(bp:TryBuildOrUpgrade(player), true)
    eq(bp.tier, 1)
    eq(stored.cutgrass, 1)
    local ok, msg = bp:TryBuildOrUpgrade(player)
    eq(ok, false)
    eq(msg, "We still need 6 logs.")
    stored.log = 50
    TheWorld.state.isnight = true
    eq((bp:TryBuildOrUpgrade(player)), false)
    eq(bp.tier, 1)
    eq(stored.log, 50)
end)

test("dawn: what was destroyed comes back for free, and no gold comes with it", function()
    local bp = pad("WALL", 2)
    local gold = TheWorld.bastion_gold
    bp:TakeDamage(99999); eq(bp.is_destroyed, true)
    bp:OnDawn()
    eq(bp.is_destroyed, false); eq(bp.hp, bp.max_hp); eq(bp.tier, 2); eq(TheWorld.bastion_gold, gold)
end)

test("rebuilding: a destroyed wall, gate or tower costs its last upgrade, also at night", function()
    for _, kind in ipairs({ { "WALL", 2, nil, { log = 4 } }, { "GATE", 3, nil, { rocks = 10, gold = 0 } }, { "TOWER", 2, "ballista", { log = 12, goldnugget = 2 } },
        { "TOWER", 3, "bombard", require("defs/fortress").TOWERS.bombard.plan_cost } }) do
        local player = GivePack(NewEntity(0, 0), { log = 50, rocks = 50, goldnugget = 50, marble = 50, moonrocknugget = 50, gears = 50 })
        local stored = TheWorld.components.bastion_storage.counts
        local had = {}
        for k, n in pairs(stored) do had[k] = n end
        local bp = pad(kind[1], kind[2], kind[3])
        TheWorld.bastion_gold, TheWorld.state.isnight = 100, true
        eq((bp:TryBuildOrUpgrade(player)), false) -- it still stands: no upgrade at night
        bp:TakeDamage(99999)
        eq(bp:GetHint(player, 100):find("^%[U%] Rebuild .*Free at dawn%.$") ~= nil, true)
        eq((bp:TryBuildOrUpgrade(player)), true)
        eq(bp.is_destroyed, false); eq(bp.hp, bp.max_hp); eq(bp.tier, kind[2])
        for item, n in pairs(kind[4]) do eq((had[item] or 0) - (stored[item] or 0), n) end
        eq(TheWorld.bastion_gold, 100) -- materials are enough
    end
    TheWorld.state.isnight = false
    local wall, poor = pad("WALL", 3), GivePack(NewEntity(0, 0), {})
    TheWorld.bastion_gold = 0
    wall:TakeDamage(99999)
    eq((wall:TryBuildOrUpgrade(poor)), false); eq(wall.is_destroyed, true)
    local box = pad("STORAGE", 2)
    TheWorld.components.bastion_storage.Clear = function() return 0 end
    box:TakeDamage(99999)
    eq(box:GetRebuildCost(), nil); eq(box:GetHint(poor, 0):find("rebuilt at dawn") ~= nil, true)
    local price = select(2, wall:GetRebuildCost())
    TheWorld.bastion_gold = price -- gold instead of the materials
    eq((wall:TryBuildOrUpgrade(poor)), true); eq(wall.is_destroyed, false); eq(TheWorld.bastion_gold, 0)
end)

test("dawn: from night 11 on, destroyed pieces come back for gold, in order, and the rest stays in ruins", function()
    local RULES, S = require("defs/fortress").RULES, require("defs/fortress").STRUCTURES
    eq(RULES.free_dawns, 10)
    GivePack(NewEntity(0, 0), {})
    TheWorld.components.bastion_storage.Clear = function() return 0 end
    local function ruins()
        local list = {}
        for i, k in ipairs({ { "TOWER", 1, "ballista" }, { "WALL", 3 }, { "GATE", 2 }, { "TREASURY", 3 }, { "STORAGE", 2 } }) do
            local bp = pad(k[1], k[2], k[3]); bp:TakeDamage(99999); eq(bp.is_destroyed, true)
            list[i] = { IsValid = function() return true end, components = { bastion_pad = bp } }
        end
        return list
    end
    local function standing(list) local t = {}; for i, p in ipairs(list) do t[i] = p.components.bastion_pad.is_destroyed and "-" or "+" end return table.concat(t) end
    local Pad = require("components/bastion_pad")
    TheWorld.bastion_gold, TheWorld.bastion_wave = 0, 11 -- the dawn after night 10
    local list = ruins(); local gold, back, left = Pad.DawnForAll(list)
    eq(standing(list), "+++++"); eq(gold, 0); eq(back, 0); eq(left, 0)
    TheWorld.bastion_wave = 12
    local all = S.TOWER.rebuild_gold[1] + S.WALL.rebuild_gold[3] + S.GATE.rebuild_gold[2] + S.STORAGE.rebuild_gold[2]
    list = ruins(); TheWorld.bastion_gold = all + 1 -- a broken treasure box has emptied it
    gold, back, left = Pad.DawnForAll(list)
    eq(standing(list), "+++++"); eq(gold, all); eq(back, 4); eq(left, 0); eq(TheWorld.bastion_gold, 1)
    list = ruins(); TheWorld.bastion_gold = S.STORAGE.rebuild_gold[2] + S.GATE.rebuild_gold[2] + 1
    gold, back, left = Pad.DawnForAll(list)
    eq(standing(list), "--+++"); eq(back, 2); eq(left, 2) -- the treasure box is always free
    local wall, player = list[2].components.bastion_pad, GivePack(NewEntity(0, 0), { rocks = 50 })
    eq(wall:GetHint(player, 0):find("Dawn does it for the gold%.$") ~= nil, true)
    TheWorld.components.bastion_storage.counts.rocks = 0
    TheWorld.bastion_gold = 0
    eq((wall:TryBuildOrUpgrade(GivePack(NewEntity(0, 0), {}))), false)
    for level = 1, 4 do -- boxes by hand, now that dawn is not free
        local box = pad("STORAGE", level)
        TheWorld.components.bastion_storage.Clear = function() return 0 end
        box:TakeDamage(99999); eq(box:GetRebuildCost() ~= nil, level > 1)
        box = pad("TREASURY", level); box:TakeDamage(99999); eq(box:GetRebuildCost(), nil)
    end
    for _, k in ipairs({ "WALL", "GATE", "TOWER", "TREASURY", "STORAGE" }) do
        eq(#S[k].rebuild_gold, #S[k].hp)
        for i = 2, #S[k].hp do eq(k == "TREASURY" or S[k].rebuild_gold[i] > S[k].rebuild_gold[i - 1], true) end
    end
    TheWorld.bastion_wave = nil
end)

test("insulation: every part of the fortress gets 15% more health a copy, up to 10; masons only repair walls, gates and towers", function()
    local Fort, S = require("fort_upgrades"), require("defs/fortress").STRUCTURES
    local function near(a, b) if math.abs(a - b) > 1e-6 then error("got " .. tostring(a) .. ", want " .. tostring(b), 2) end end
    local had, copies = AllPlayers, 0
    local mult = function() AllPlayers = { { IsValid = function() return true end, components = { proc_engine = { GetStacks = function(_, id) return id == "beefalo_wool_insulation" and copies or 0 end } } } }; return Fort.HealthMult() end
    for _, c in ipairs({ { 0, 1 }, { 1, 1.15 }, { 3, 1.45 }, { 10, 2.5 }, { 14, 2.5 } }) do copies = c[1]; near(mult(), c[2]) end
    for _, kind in ipairs({ "CITADEL", "TREASURY", "STORAGE", "WALL", "GATE", "TOWER" }) do
        copies = 0
        local bp = pad(kind, 1); local base = S[kind].hp[1]
        eq(bp.max_hp, base); bp:TakeDamage(100)
        copies = 2; bp:Maintain(0)
        local share = 1 - 100 / base
        near(bp.max_hp, base * 1.3); near(bp.hp, base * 1.3 * share)
        bp:Maintain(0.1)
        near(bp.hp, base * 1.3 * ((kind == "WALL" or kind == "GATE" or kind == "TOWER") and math.min(1, share + 0.1) or share))
    end
    AllPlayers = had
end)

test("insulation: a damaged fortress is just as damaged after its owner leaves and comes back, or the world is loaded", function()
    local had, copies = AllPlayers, 10
    AllPlayers = { { IsValid = function() return true end, components = { proc_engine = { GetStacks = function(_, id) return id == "beefalo_wool_insulation" and copies or 0 end } } } }
    local function share(bp) return math.floor(bp.hp / bp.max_hp * 1000 + 0.5) / 1000 end
    local bp = pad("WALL", 3); bp:TakeDamage(bp.max_hp * 0.8); eq(share(bp), 0.2)
    local record = bp:Record()
    copies = 0; bp:Maintain(0); eq(share(bp), 0.2)
    copies = 10; bp:Maintain(0); eq(share(bp), 0.2)
    copies = 0 -- loading: the fortress is there before the players
    local again = pad("WALL", 3); again:Resume(record); eq(share(again), 0.2)
    copies = 10; again:Maintain(0); eq(share(again), 0.2)
    AllPlayers = had
end)

test("winning: at the dawn after the last wave, unless the game is already lost", function()
    local GameOver, LAST = require("game_over"), require("defs/enemies").WAVES.waves_to_win
    TheWorld.DoTaskInTime = function() end
    eq(LAST <= require("defs/enemies").WAVES.goal_waves, true)
    TheWorld.st_stage = nil
    eq(GameOver.OnNightSurvived(LAST - 1), false); eq(GameOver.IsOver(), false)
    eq(GameOver.OnNightSurvived(LAST), true); eq(GameOver.Stage(), GameOver.WON); eq(GameOver.IsOver(), true)
    TheWorld.st_stage = GameOver.LAST_STAND; eq(GameOver.OnNightSurvived(LAST), true)
    TheWorld.st_stage = GameOver.OVER; eq(GameOver.OnNightSurvived(LAST), false); eq(GameOver.Stage(), GameOver.OVER)
    TheWorld.st_stage = nil
end)

test("dawn: damaged walls, gates and towers are repaired for free; the Keep costs gold", function()
    for _, kind in ipairs({ "WALL", "GATE", "TOWER", "CITADEL" }) do
        local bp = pad(kind, 2)
        bp:TakeDamage(100)
        eq(bp.hp, bp.max_hp - 100)
        bp:OnDawn()
        eq(bp.hp, kind == "CITADEL" and bp.max_hp - 100 or bp.max_hp)
    end
    local RULES = require("defs/fortress").RULES
    local function keep(gold, lost)
        local bp = pad("CITADEL", 1)
        TheWorld.bastion_gold = gold
        if lost > 0 then bp:TakeDamage(bp.max_hp * lost) end
        return bp
    end
    local bp = keep(100, 0.5)
    eq((bp:Restore(1)), RULES.restore_gold / 2); eq(bp.hp, bp.max_hp); eq(TheWorld.bastion_gold, 100 - RULES.restore_gold / 2)
    eq((bp:Restore(1)), 0) -- nothing to restore
    eq((keep(100, 1):Restore(5)), RULES.restore_gold + 4 * RULES.restore_gold_per_wave) -- dearer every night
    bp = keep(6, 0.8) -- 8 gold would be needed
    eq((bp:Restore(1)), 6); eq(TheWorld.bastion_gold, 0); eq(math.abs(bp.hp / bp.max_hp - 0.8) < 0.001, true)
    bp = keep(0, 1)
    eq((bp:Restore(1)), 0); eq(bp.is_destroyed, false); eq(bp.hp, bp.max_hp * RULES.restore_least)
end)

test("game over: one free repair of the Keep, and the end when it falls after that", function()
    local GameOver, RULES = require("game_over"), require("defs/fortress").RULES
    TheWorld.DoTaskInTime = function() end
    local bp = pad("CITADEL", 1)
    for _ = 1, 3 do -- with enough gold it may fall as often as it likes
        TheWorld.bastion_gold = 100
        bp:TakeDamage(99999); eq(GameOver.Stage(), GameOver.FINE)
        eq((bp:TryBuildOrUpgrade(NewEntity(0, 0))), false) -- building it up is no way around dawn
        eq(select(3, bp:Restore(1)), false)
    end
    TheWorld.bastion_gold = 0
    bp:TakeDamage(bp.max_hp * 0.9)
    eq(select(3, bp:Restore(1)), false); eq(GameOver.Stage(), GameOver.FINE) -- badly damaged is not fallen
    bp:TakeDamage(99999)
    eq(select(3, bp:Restore(1)), true); eq(bp.hp, bp.max_hp * RULES.restore_least); eq(GameOver.Stage(), GameOver.LAST_STAND)
    TheWorld.bastion_gold = 1000
    bp:Restore(2); eq(bp.hp, bp.max_hp); eq(GameOver.Stage(), GameOver.LAST_STAND) -- gold later does not bring the free repair back
    bp:TakeDamage(99999); eq(GameOver.IsOver(), true)
end)

test("treasure box: besiegers go for it, all gold is lost with it, and it comes back empty at dawn", function()
    local bp = pad("TREASURY", 1)
    TheWorld.bastion_gold = 77
    bp:TakeDamage(bp.max_hp - 1); eq(TheWorld.bastion_gold, 77)
    bp:TakeDamage(5); eq(bp.is_destroyed, true); eq(TheWorld.bastion_gold, 0)
    bp:OnDawn(); eq(bp.is_destroyed, false); eq(bp.hp, bp.max_hp); eq(TheWorld.bastion_gold, 0)
end)

test("storage box: breaking it loses every material, it takes nothing until dawn, and both boxes grow to 2600 health", function()
    local p = NewEntity(0, 0)
    GivePack(p, { log = 30, rocks = 12 })
    local bp, storage = pad("STORAGE", 1), TheWorld.components.bastion_storage
    eq(TheWorld.bastion_box, bp.inst)
    TheWorld.bastion_gold = 1000; storage:Add("rocks", 60); storage:Add("goldnugget", 20); storage:Add("marble", 9)
    for _, name in ipairs({ "Storage Barn", "Stone Warehouse", "Gilded Warehouse" }) do eq(bp:TryBuildOrUpgrade(p), true); eq(bp:GetName(), name) end
    eq(bp.max_hp, 2600); eq(bp.hp, 2600); eq(bp:TryBuildOrUpgrade(p), false)
    eq(storage.counts.log > 0 and storage.counts.rocks > 0, true)
    p.components.bastion_backpack:Add("log", 5)
    bp:TakeDamage(1e6); eq(bp.is_destroyed, true)
    for _, n in pairs(storage.counts) do eq(n, 0) end
    eq(p.components.bastion_backpack:TryDropOff(), 0)
    bp:OnDawn(); eq(bp.is_destroyed, false); eq(bp.tier, 4); eq(storage.counts.log, 0)
    eq(p.components.bastion_backpack:TryDropOff(), 5)
    TheWorld.bastion_gold = 1000; GivePack(p, { log = 50, rocks = 50, goldnugget = 20, marble = 9 })
    local gold = pad("TREASURY", 1)
    for _, name in ipairs({ "Treasure Hut", "Stone Treasury", "Gilded Treasury" }) do eq(gold:TryBuildOrUpgrade(p), true); eq(gold:GetName(), name) end
    eq(gold.max_hp, 2600)
end)

test("keep: it shoots by itself, and cannot be chosen as a tower", function()
    local bp, shot, hurt = pad("CITADEL", 1), nil, 0
    local mob = NewEntity(10, 0)
    mob.components.health = { IsDead = function() return false end, DoDelta = function(_, d) hurt = hurt - d end }
    mob.components.horde_unit = { stats = {}, id = "swarmer" }
    TheWorld.components.spatial_grid = { FindNearest = function(_, _, _, range) if range >= 10 then return mob end end, QueryRadius = function() return {} end }
    TheWorld.QueueBastionAttack = function(_, id) shot = id end
    bp:OnUpdate(5)
    eq(shot, "keep"); eq(hurt > 0, true)
    bp:TakeDamage(1e9); shot = nil; bp:OnUpdate(5); eq(shot, nil)
    TheWorld.bastion_gold = 1000
    local tower = pad("TOWER", 1)
    GivePack(mob, { log = 99, rocks = 99, flint = 99 })
    tower:TryBuildOrUpgrade(mob, "keep"); eq(tower.branch_id ~= "keep", true)
end)

test("walls: solid until they break; a gate has only its posts, and opens for a living player who comes near", function()
    Bodies = 0
    local wall = pad("WALL", 1)
    eq(Bodies, 6)
    wall:TakeDamage(99999); eq(Bodies, 0)
    wall:OnDawn(); eq(Bodies, 6)
    pad("WALL", 0); eq(Bodies, 6)
    local gate = pad("GATE", 1)
    eq(Bodies, 8)
    local x, player = 8, NewEntity(0, 0)
    player.Transform.GetWorldPosition = function() return x, 0, 0 end
    player.components.health = NewHealth()
    AllPlayers = { player }
    gate:OnUpdate(1); eq(gate:IsOpen() or false, false)
    x = 2; gate:OnUpdate(1); eq(gate:IsOpen(), true)
    eq(gate.pieces[1].AnimState.now.PlayAnimation:match("^open_") ~= nil, true)
    gate:TakeDamage(99999); gate:OnUpdate(1); eq(gate:IsOpen(), false)
end)

test("citadel: when it falls everyone is weakened, until it is rebuilt at dawn", function()
    local p, speed, hunger = NewEntity(0, 0), nil, nil
    p.components.proc_engine = ProcEngine(p)
    p.components.locomotor = { SetExternalSpeedMultiplier = function(_, _, _, m) speed = m end }
    p.components.hunger = { burnratemodifiers = { SetModifier = function(_, _, m) hunger = m end } }
    local weakness = require("components/bastion_weakness")(p)
    TheWorld.PushEvent = function(_, name) if name == "bastion_fallen_changed" then weakness:Refresh() end end
    p.components.proc_engine.crit_chance = 0
    local function hit()
        local mob = NewEntity(1, 0)
        mob.components.health = NewHealth()
        return (p.components.proc_engine:DealDamage(mob, { base_damage = 100 }))
    end
    local bp = pad("CITADEL", 1)
    eq(hit(), 100); eq(speed, 1)
    bp:TakeDamage(99999)
    eq(hit(), 75); eq(speed, 0.85); eq(hunger, 1.5)
    bp:Restore(1)
    eq(bp.is_destroyed, false)
    eq(hit(), 100); eq(speed, 1); eq(hunger, 1)
end)

-- A fortress around (0, 0) with one gate at z = 12
local function fortress(gate_tier)
    TheWorld.state.isnight = true
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 0, 0
    local gate, citadel = NewEntity(0, 12), NewEntity(0, 0)
    for e, kind in pairs({ [gate] = "GATE", [citadel] = "CITADEL" }) do
        e.components.bastion_pad = Pad(e)
        e.components.bastion_pad:Setup(1, kind, nil, kind == "GATE" and gate_tier or 1)
    end
    TheWorld.bastion_pads = { gate, citadel }
    return gate.components.bastion_pad, citadel.components.bastion_pad
end

local function step(mob)
    mob.tick_counter, mob.attack_timer = mob.bucket - 1, 0
    mob:OnUpdate(0.033)
end

test("walls: a hunter chasing a player inside bites the gate in its way, and walks through once it is broken", function()
    local gate = fortress(1)
    local player = NewEntity(0, 0)
    player.components.health = NewHealth()
    AllPlayers = { player }
    local mob = HordeUnit(NewEntity(0, 13))
    mob.bucket = 1
    step(mob)
    eq(mob.moving_forward, false); eq(gate.hp < gate.max_hp, true); eq(player.components.health.lost, 0)
    gate:TakeDamage(99999)
    mob.bite_timer = 0
    step(mob)
    eq(mob.moving_forward, true)
end)

test("walls: besiegers head for the Keep, are stopped by an intact gate, and pass through ruins", function()
    local gate, citadel = fortress(1)
    local far, near, inside = HordeUnit(NewEntity(0, 22)), HordeUnit(NewEntity(0, 13)), HordeUnit(NewEntity(0, 1))
    for _, mob in ipairs({ far, near, inside }) do mob.role, mob.bucket = "SIEGER", 1 end
    eq((far:PickTarget()) == citadel.inst, true)
    step(far); eq(far.moving_forward, true); eq(gate.hp, gate.max_hp)
    step(near); eq(near.moving_forward, false); eq(gate.hp < gate.max_hp, true)
    step(inside); eq(citadel.hp < citadel.max_hp, true)
    fortress(0)
    step(near); eq(near.moving_forward, true)
end)

test("mandrake: a bite sets it off, and stuns the enemies around you", function()
    TheWorld.state.isnight = true
    local player, stunned = NewEntity(1, 0), 0
    player.components.health = NewHealth()
    player.components.proc_engine = ProcEngine(player)
    player.components.proc_engine:AddPowerup("screaming_mandrake")
    player.PushEvent = function(_, name) if name == "bastion_hurt" then player.components.proc_engine:TryMandrakeShriek() end end
    AllPlayers = { player }
    local mob = HordeUnit(NewEntity(0, 0))
    mob.inst.components.horde_unit = mob
    TheWorld.components.spatial_grid = { QueryRadius = function() return { mob.inst } end }
    mob.bucket = 1
    mob:OnUpdate(0.033)
    eq(player.components.health.lost > 0, true)
    eq(mob.stun_timer > 0, true)
end)

test("wet goop: extra damage wears off", function()
    local now, real = 0, GetTime
    GetTime = function() return now end
    local pe, mob = ProcEngine(NewEntity(0, 0)), NewEntity(1, 0)
    pe.crit_chance = 0
    pe:AddPowerup("weaponized_wet_goop")
    mob.components.health = NewHealth()
    with_random(0, function() pe:DealDamage(mob, { base_damage = 100 }) end)
    pe.powerups = {}
    eq((pe:DealDamage(mob, { base_damage = 100 })), 125)
    now = 10
    eq((pe:DealDamage(mob, { base_damage = 100 })), 100)
    GetTime = real
end)

test("waves: more monsters each night, each only a little stronger, and new kinds from wave 3 at 5% to 15%", function()
    local Waves = require("waves")
    local function near(a, b) eq(math.abs(a - b) < 1e-6, true) end
    near(Waves.Strength(0), 1); near(Waves.Strength(1), 1.01); near(Waves.Strength(10.5), 1.105); near(Waves.Strength(40), 1.3)
    near(Waves.Group(0), 3.3); near(Waves.Group(0.85), 5); near(Waves.Group(10), 23.3); near(Waves.Numbers(0), 1); near(Waves.Numbers(3.3), 3)
    eq(Waves.Count(0, 0.29), 4); eq(Waves.Count(0, 0.31), 3)
    -- Both grow all the time, and dawn is not a step
    local state = TheWorld.state
    TheWorld.state = { time = 0.5 }; near(Waves.Progress(3), 2.5)
    TheWorld.state.time = 1; local evening = Waves.Progress(3)
    TheWorld.state.time = 0; near(Waves.Progress(4), evening)
    TheWorld.state = state
    near(Waves.NewShare(2), 0); near(Waves.NewShare(3), 0.05); near(Waves.NewShare(11), 0.15); near(Waves.NewShare(40), 0.15)
    local function count(wave)
        local seen = {}
        for i = 0, 9999 do
            local id = Waves.Pick(wave, i / 10000)
            seen[id] = (seen[id] or 0) + 1
        end
        return seen
    end
    eq(count(2).swarmer, 10000)
    eq(count(3).spider_warrior, 500); eq(count(3).swarmer, 9500)
    eq(count(5).hound > 0, true); eq(count(5).clockwork_knight, nil); eq(count(7).clockwork_knight > 0, true)
    local late = count(20)
    eq(late.swarmer, 8500); eq(late.spider_warrior > late.hound and late.hound > late.clockwork_knight, true)
    eq(#Waves.NewIn(2), 0); eq(Waves.NewIn(3)[1], "Spider Warrior"); eq(Waves.NewIn(4)[1], "Crawling Horror"); eq(Waves.NewIn(5)[1], "Hound"); eq(#Waves.NewIn(6), 0); eq(#Waves.NewIn(1), 0)
    eq(Waves.Role("hound", 2), "HUNTER"); eq(Waves.Role("clockwork_knight", 1), "SIEGER"); eq(Waves.Role("swarmer", 1), "HUNTER"); eq(Waves.Role("swarmer", 2), "SIEGER")
end)
test("waves: strength raises health and bite damage", function()
    local ENEMIES = require("defs/enemies").ENEMIES
    local mob = NewEntity(0, 0)
    mob.components.health = { SetMaxHealth = function(self, n) self.max = n end }
    local unit = require("components/horde_unit")(mob)
    unit:Setup(ENEMIES.hound, {})
    unit:SetStrength(1.5)
    eq(mob.components.health.max, ENEMIES.hound.health * 1.5); eq(unit.attack_damage, ENEMIES.hound.attack_damage * 1.5)
end)

test("grid: an enemy that left is not found any more, even before the next rebuild", function()
    TheWorld = nil
    local unit = { IsValid = function() return true end, components = {}, Transform = { GetWorldPosition = function() return 1, 0, 1 end } }
    local grid = require("components/spatial_grid")({ StartUpdatingComponent = function() end })
    grid:Register(unit)
    grid:Rebuild()
    eq(#grid:QueryRadius(0, 0, 5), 1)
    grid:Unregister(unit)
    eq(#grid:QueryRadius(0, 0, 5), 0)
end)

test("ambush: a mole comes from wave 2, at random, and never soon after the last one", function()
    local Ambush, RULES = require("ambush"), require("defs/enemies").AMBUSH
    eq(Ambush.Comes(1, 9999, 0), false)
    eq(Ambush.Comes(2, RULES.quiet_time - 1, 0), false)
    eq(Ambush.Comes(2, RULES.quiet_time, 0), true); eq(Ambush.Comes(2, RULES.quiet_time, RULES.ambush_chance), false)
    for i = 0, 99 do eq(require("waves").Pick(20, i / 100) ~= "butcher_mole", true) end
end)

test("knockback: a weaker push does not cut a stronger one short, a stronger or equal one takes over", function()
    local mob = NewEntity(30, 30)
    mob.Transform.GetRotation = function() return 0 end
    mob.Physics = { SetMotorVelOverride = function() end, ClearMotorVelOverride = function() end, Stop = function() end }
    local unit = HordeUnit(mob)
    unit:ApplyKnockback(1, 0, 9)
    unit.knockback_timer = 0.05
    unit:ApplyKnockback(0, 1, 5); eq(unit.kb_vx, 9); eq(unit.kb_vz, 0); eq(unit.knockback_timer, 0.05)
    unit:ApplyKnockback(0, 1, 9); eq(unit.kb_vz, 9); eq(unit.knockback_timer, 0.14)
    unit:ApplyKnockback(1, 0, 20); eq(unit.kb_vx, 20)
    unit.knockback_timer = 0
    unit:ApplyKnockback(0, 1, 5); eq(unit.kb_vz, 5) -- the strong one is over
end)

test("slows: a weaker slow does not make a stronger one last longer, a stronger one takes over with its own time", function()
    local unit = HordeUnit(NewEntity(30, 30))
    local function is(mult, left) eq(math.abs(unit.slow_mult - mult) < 1e-9 and unit.slow_timer == left, true) end
    unit:ApplySlow(0.4, 2); is(0.4, 2)
    unit:ApplySlow(0.7, 4); is(0.4, 2)     -- weaker: nothing
    unit.slow_timer = 0.5
    unit:ApplySlow(0.4, 2); is(0.4, 2)     -- just as strong: starts again
    unit:ApplySlow(0.4, 1); is(0.4, 2)     -- but never ends sooner
    unit.slow_mult, unit.slow_timer = 1, 0 -- over
    unit:ApplySlow(0.7, 4); is(0.7, 4)
    unit:ApplySlow(0.4, 2); is(0.4, 2)     -- stronger: takes over
end)

test("knockback: pushes in the right direction whichever way the enemy faces, but never through a wall", function()
    local world = TheWorld
    local function push(x, z, facing, dx, dz)
        local mob, move = NewEntity(x, z), nil
        mob.Transform.GetRotation = function() return facing end
        mob.Physics = { SetMotorVelOverride = function(_, a, _, b) move = { a, b } end, ClearMotorVelOverride = function() end, Stop = function() move = nil end }
        local unit = HordeUnit(mob)
        unit:ApplyKnockback(dx, dz, 10)
        if move == nil then return "stopped" end
        -- Back from its own directions to the world's: forward is (cos, -sin), sideways (sin, cos)
        local a = math.rad(facing)
        return string.format("%.0f %.0f", move[1] * math.cos(a) + move[2] * math.sin(a) + 0.001, -move[1] * math.sin(a) + move[2] * math.cos(a) + 0.001)
    end
    for _, facing in ipairs({ 0, 37, 90, 180, -90 }) do
        eq(push(30, 30, facing, 1, 0), "10 0"); eq(push(30, 30, facing, 0, 1), "0 10")
    end
    local wall = NewEntity(0, 12)
    wall.components.bastion_pad = { pad_type = "WALL", tier = 1, is_destroyed = false }
    TheWorld = setmetatable({ bastion_anchor_x = 0, bastion_anchor_z = 0, bastion_pads = { wall } }, { __index = world })
    eq(push(0, 13, 0, 0, -1), "stopped"); eq(push(0, 13, 0, 0, 1), "0 10")
    wall.components.bastion_pad.is_destroyed = true
    eq(push(0, 13, 0, 0, -1), "0 -10")
    TheWorld = world
end)

test("loot: monsters drop common, rare and unique materials at their own chance; the mole gives cards or a material", function()
    local Loot, DATA, world, spawn, net = require("loot"), require("defs/rarity"), TheWorld, SpawnPrefab, TheNet
    eq(table.concat(DATA.DROPS.common, " "), "cutgrass log rocks")
    eq(table.concat(DATA.DROPS.rare, " "), "gears marble moonrocknugget st_iron steelwool")
    eq(table.concat(DATA.DROPS.unique, " "), "deerclops_eyeball dragon_scales minotaurhorn opalpreciousgem")
    local told, odds_for = 0, nil
    local gifts = 0
    SpawnPrefab = function(id) if id == "st_gift" then gifts = gifts + 1 end return NewEntity(0, 0) end
    TheNet = { Announce = function() told = told + 1 end }
    TheWorld = { PushEvent = function(_, name, source) if name == "bastion_bonus_cards" then odds_for = source end end }
    local function dies(role, roll, tier_roll, gift_roll)
        local mob = NewEntity(3, 4)
        mob.components.horde_unit = { stats = { role = role } }
        return Loot.OnDeath(mob, roll, tier_roll, gift_roll or 1, 1)
    end
    local tier_of = { cards = "cards" }
    for tier, list in pairs(DATA.DROPS) do for _, id in ipairs(list) do tier_of[id] = tier end end
    local got = {}
    for i = 0, 9999 do
        local tier = tier_of[dies(nil, (i + 0.5) / 10000)] or "nothing"
        got[tier] = (got[tier] or 0) + 1
    end
    eq(got.common, 250); eq(got.rare, 40); eq(got.unique, 10); eq(got.nothing, 9700)
    eq(told, 10) -- only the unique ones are announced
    eq(dies("ambusher", 0.49), "cards"); eq(odds_for, "mole_cards"); eq(DATA.ODDS[odds_for] ~= nil, true)
    eq(tier_of[dies("ambusher", 0.5, 0.19)], "unique"); eq(tier_of[dies("ambusher", 0.5, 0.21)], "rare"); eq(tier_of[dies("ambusher", 0.5, 0.999)], "rare")
    eq(gifts, 0)
    for i = 0, 9999 do dies(nil, 1, nil, (i + 0.5) / 10000) end
    eq(gifts, 10) -- 0.1%, whatever else drops
    TheWorld, SpawnPrefab, TheNet = world, spawn, net
end)

test("rarity: every third copy counts double, a unique one counts once", function()
    local Rarity = require("rarity")
    local worth = {}
    for n = 0, 9 do worth[#worth + 1] = Rarity.Power("beefalo_boot", n) end
    eq(table.concat(worth, " "), "0 1 2 4 5 6 8 9 10 12")
    eq(Rarity.Power("impatient_war_horn", 0), 0); eq(Rarity.Power("impatient_war_horn", 3), 1)
    local player = NewEntity(0, 0)
    local procs = require("components/proc_engine")(player)
    for _ = 1, 3 do procs:AddPowerup("overcaffeinated_jellybeans") end
    eq(string.format("%.2f", procs:GetAttackSpeedBonus()), "0.40"); eq(procs:GetStacks("overcaffeinated_jellybeans"), 3)
end)

test("walls: an enemy that dies of its bite into wood or stone bites three times as hard once more", function()
    local RULES = require("defs/fortress").FORTRESS or require("defs/fortress").RULES
    local function bitten(kind, tier, health)
        local bp = pad(kind, tier)
        local mob = NewEntity(1, 0)
        local unit = HordeUnit(mob); unit.id = "swarmer"
        mob.components.horde_unit = unit
        mob.components.health = { hp = health, IsDead = function(self) return self.hp <= 0 end, DoDelta = function(self, d) self.hp = self.hp + d end }
        local before = bp.hp
        bp:TakeDamage(10, mob, "swarmer")
        return before - bp.hp
    end
    eq(bitten("WALL", 1, 1), 10)      -- hay does not hurt back
    eq(bitten("WALL", 2, 500), 10)    -- it lives
    eq(bitten("WALL", 2, 1), 40); eq(bitten("GATE", 3, 1), 40)
    eq(bitten("TOWER", 3, 1), 10)     -- only walls and gates
end)

test("storage: a Living Log becomes ten logs, and what can be planted stays with the player", function()
    local p = GivePack(NewEntity(0, 0))
    local storage, pack = TheWorld.components.bastion_storage, p.components.bastion_backpack
    storage:Add("livinglog", 2); eq(storage.counts.log, 20); eq(storage.counts.livinglog, nil)
    local cone = NewEntity(0, 0)
    cone.prefab, cone.components.stackable, cone.components.inventoryitem = "twiggy_nut", {}, {}
    cone.HasTag = function(_, tag) return tag == "deployedplant" end
    eq(pack:Takes(cone), false)
    -- Stored before: back in front of the box
    local later, given, Spawn, box = nil, 0, SpawnPrefab, TheWorld.bastion_box
    storage.inst = { DoTaskInTime = function(_, _, fn) later = fn end }
    storage:OnLoad({ counts = { twiggy_nut = 33, livinglog = 1 } }); eq(storage.counts.log, 30)
    SpawnPrefab = function(name) eq(name, "twiggy_nut"); local e = NewEntity(0, 0); e.components.stackable = { maxsize = 20, SetStackSize = function(_, n) given = given + n end }; return e end
    TheWorld.bastion_box = nil; later(); eq(storage.counts.twiggy_nut, 33) -- no box yet: nothing is lost
    TheWorld.bastion_box = NewEntity(0, 0); later()
    SpawnPrefab, TheWorld.bastion_box = Spawn, box
    eq(given, 33); eq(storage.counts.twiggy_nut, 0)
end)

test("space: picks up the nearest gem or gift, unless something of DST's is nearer", function()
    local Grab, Sim, Action, Actions = require("grab"), TheSim, BufferedAction, ACTIONS
    local function thing(tag, x) local e = NewEntity(x, 0); e.HasTag = function(_, t) return t == tag end; return e end
    local gem, gift, tree = thing("xp_gem", 4), thing("st_gift", 2), thing("tree", 3)
    local p, found, default, busy = NewEntity(0, 0), { gem, gift }, nil, false
    p.replica, p.HasTag = {}, function() return false end
    p.GetDistanceSqToInst = function(_, o) return (o.Transform:GetWorldPosition()) ^ 2 end
    local range
    TheSim = { FindEntities = function(_, _, _, _, r) range = r; return found end }
    BufferedAction, ACTIONS, CONTROL_ACTION = function(_, target, action) return { target = target, action = action } end, { ST_GRAB = "grab" }, 1
    local c = { inst = p, ismastersim = true, remote_controls = {}, IsEnabled = function() return true end, IsBusy = function() return busy end, IsDoingOrWorking = function() return false end,
        GetActionButtonAction = function(_, t) return t and { target = t } or default end }
    local ok, err = pcall(function()
        Grab.PatchController(c)
        eq(c:GetActionButtonAction().target, gift); eq(range, 6)
        default = { target = tree }; found = { gem }; eq(c:GetActionButtonAction().target, tree)
        found = { gift }; eq(c:GetActionButtonAction().action, "grab")
        busy = true; eq(c:GetActionButtonAction(), default); eq(c:GetActionButtonAction(gem), nil); busy = false
        eq(c:GetActionButtonAction(gem).action, "grab"); eq(c:GetActionButtonAction(tree).action, nil)
        eq(c:GetActionButtonAction(thing("xp_gem", 30)), nil) -- a client cannot ask for one far away
        Grab.Grab(p, gem); eq(gem.called_by, p)
        local opened = 0
        gift.Open = function(self) opened = opened + 1; self.opened = true end
        Grab.Grab(p, gift); Grab.Grab(p, gift); eq(opened, 1)
    end)
    TheSim, BufferedAction, ACTIONS = Sim, Action, Actions
    if not ok then error(err, 0) end
end)
