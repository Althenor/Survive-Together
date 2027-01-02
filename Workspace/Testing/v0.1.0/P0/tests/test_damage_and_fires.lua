-- Damage types, resistances, burning, and the Torch Stand and Campfire. Numbers that are the owner's choice come from defs/.
local Damage, Fires = require("damage"), require("fires")
local TYPES, EFFECTS = require("defs/damage_types"), require("defs/effects")
local Burning, Fire = require("components/bastion_burning"), require("components/bastion_fire")
local ProcEngine, HordeUnit, Pad = require("components/proc_engine"), require("components/horde_unit"), require("components/bastion_pad")
local CardText, GEAR = require("draft_card_text"), require("defs/gear").GEAR

local function near(a, b) if math.abs(a - b) > 1e-6 then error("got " .. tostring(a) .. ", want " .. tostring(b), 2) end end

-- An entity whose repeating tasks the test runs itself
local function Living(x, z, hp)
    local e = NewEntity(x, z)
    e.DoPeriodicTask = function(self, _, fn) self.run = fn; return { Cancel = function() self.run = nil end } end
    e.components.health = { currenthealth = hp or 100, lost = 0, IsDead = function(self) return self.currenthealth <= 0 end,
        DoDelta = function(self, d, overtime, cause) self.lost = self.lost - d; self.currenthealth = self.currenthealth + d; self.cause, self.overtime = cause, overtime end }
    e.components.bastion_burning = Burning(e)
    return e
end
local function Monster(id, x, z, hp)
    local e = Living(x or 0, z or 0, hp or 1000)
    e.components.horde_unit = { id = id, TriggerHitFlash = function() end, ApplySlow = function() end }
    return e
end
local function Player(who, x, z, hp)
    local e = Living(x or 0, z or 0, hp)
    e.prefab = who
    e.components.proc_engine = ProcEngine(e)
    return e
end
local function burn_out(e)
    local n = 0
    while e.run do e.run(); n = n + 1 end
    return n
end

test("rain: halves fire on everyone and everything, and nothing else", function()
    TheWorld.state.israining = true
    local wet = TYPES.rain_fire
    local monster, wurt = Damage.EnemyFactor(Monster("swarmer"), "ember_staff"), Damage.PlayerFactor(Player("wurt"), "burning")
    local mixed, blade = Damage.EnemyFactor(Living(0, 0), "hook_gun"), Damage.EnemyFactor(Living(0, 0), "halberd")
    local wall, keep = Damage.FortFactor("WALL", 1, "unlicensed_firewall"), Damage.FortFactor("CITADEL", 3, "unlicensed_firewall")
    TheWorld.state.israining = nil
    eq(wet, 0.5); near(monster, 1.2 * wet); near(wurt, 1.2 * wet); near(mixed, (1 + wet) / 2); near(blade, 1); near(wall, 1.5 * wet); near(keep, wet)
    near(Damage.Rain(), 1)
end)

test("types: every attack has one, resistances add up inside the limits, and two types count half each", function()
    for id in pairs(require("defs/weapons").WEAPONS) do if TYPES.TYPES[id] == nil then error("no type: " .. id) end end
    for id in pairs(require("defs/enemies").ENEMIES) do
        if TYPES.TYPES[id] == nil or TYPES.MONSTERS[id] == nil or EFFECTS.MONSTERS[id] == nil then error("no type or resistances: " .. id) end
    end
    for id in pairs(require("defs/fortress").TOWERS) do if TYPES.TYPES[id] == nil then error("no type: " .. id) end end
    local knight, list = Monster("clockwork_knight"), TYPES.MONSTERS.clockwork_knight
    near(Damage.EnemyFactor(knight, "halberd"), 1 - list.blade); near(Damage.EnemyFactor(knight, "sledgehammer"), 1 - list.blunt)
    near(Damage.EnemyFactor(knight, "hook_gun"), 1 - (list.piercing + list.fire) / 2)
    near(Damage.EnemyFactor(knight, "something_else"), 1); near(Damage.EnemyFactor(Living(0, 0), "halberd"), 1)
    near(Damage.EnemyFactor(Monster("swarmer"), "ember_staff"), 1.2); near(Damage.EnemyFactor(Monster("spider_warrior"), "ember_staff"), 1.2)
    local p = Player("wurt")
    near(Damage.PlayerFactor(p, "burning"), 1.2); near(Damage.PlayerFactor(p, "swarmer"), 1); near(Damage.PlayerFactor(p, nil), 1)
    p.components.bastion_worn = { pieces = { head = "st_bascinet", body = "st_knight_plate" } }
    near(Damage.PlayerFactor(p, "butcher_mole"), 1 - TYPES.ARMOUR.st_bascinet.blade - TYPES.ARMOUR.st_knight_plate.blade)
    p.components.bastion_worn.pieces.body = "armorwood"
    near(Damage.PlayerFactor(p, "burning"), 1.45)
    near(Damage.FortFactor("WALL", 1, "unlicensed_firewall"), 1.5); near(Damage.FortFactor("TOWER", 3, "unlicensed_firewall"), 0.5)
    near(Damage.FortFactor("CITADEL", 3, "unlicensed_firewall"), 1); near(Damage.FortFactor("WALL", 2, nil), 1)
end)

test("types: a player's hit, a bite, a tower and a wall all use them", function()
    local p, real = Player("wolfgang"), math.random
    math.random = function() return 0.999 end
    p.components.proc_engine.crit_chance = 0
    local function hit(id, weapon) return (p.components.proc_engine:DealDamage(Monster(id), { base_damage = 100, weapon_id = weapon })) end
    eq(hit("clockwork_knight", "sledgehammer"), 130); eq(hit("clockwork_knight", "halberd"), 70); eq(hit("hound", "halberd"), 100)
    near(p.components.proc_engine:DamageTaken(25, "clockwork_knight"), 20); near(p.components.proc_engine:DamageTaken(25, "swarmer"), 25)
    local unit = HordeUnit(NewEntity(0, 0))
    unit:Setup(require("defs/enemies").ENEMIES.clockwork_knight, {}, "clockwork_knight")
    unit:Hurt(p, 10); near(p.components.health.lost, 8)
    local mob = Monster("clockwork_knight")
    near(Damage.HitEnemy(mob, 100, "ballista", nil, "bastion_tower", true), 70)
    mob.bastion_vuln, mob.bastion_vuln_until = 0.5, 10
    near(Damage.HitEnemy(mob, 100, "pylon", nil, "bastion_tower", true), 195)
    local wall = Pad(NewEntity(0, 0))
    wall:Setup(1, "WALL", nil, 3)
    local hp = wall.hp
    wall:TakeDamage(10, nil, "butcher_mole"); near(hp - wall.hp, 5)
    wall:TakeDamage(10, nil, "clockwork_knight"); near(hp - wall.hp, 17.5)
    math.random = real
end)

test("burning: a share of the hit every second, never added up, over after its time, and the kill counts", function()
    local p, mob, kills = Player("wilson"), Monster("hound"), {}
    p.PushEvent = function(_, name, data) if name == "bastion_kill" then kills[#kills + 1] = data.depth end end
    eq(Damage.TryBurn(mob, "halberd", 100, p, 0), false)
    eq(Damage.TryBurn(mob, "ember_staff", 100, p, EFFECTS.BURN_ON_HIT.ember_staff), false)
    eq(Damage.TryBurn(mob, "ember_staff", 100, p, 0), true); eq(mob.components.bastion_burning._on:value(), true); eq(mob.components.bastion_burning.flame ~= nil, true)
    eq(Damage.TryBurn(mob, "ember_staff", 50, p, 0), false) -- a cooler fire changes nothing
    eq(burn_out(mob), EFFECTS.burning_seconds * 2)
    near(mob.components.health.lost, 100 * EFFECTS.burning_enemy_share * EFFECTS.burning_seconds); eq(mob.components.health.cause, "burning")
    eq(mob.components.bastion_burning._on:value(), false); eq(mob.components.bastion_burning.flame, nil); eq(#kills, 0)
    mob.components.bastion_burning:Ignite(1, p); for _ = 1, 4 do mob.run() end
    mob.components.bastion_burning:Ignite(1, p); eq(burn_out(mob), EFFECTS.burning_seconds * 2) -- the time starts over
    local spider = Monster("swarmer", 0, 0, 6)
    spider.components.bastion_burning:Ignite(10, p); spider.run()
    spider.run() -- in the game the death event puts it out at once
    eq(spider.components.health:IsDead(), true); eq(#kills, 1); eq(kills[1], 1); eq(spider.run, nil) -- depth 1: not a direct hit
    eq(Monster("clockwork_knight").components.bastion_burning:Ignite(10), false)
    local mole = Monster("butcher_mole")
    mole.components.bastion_burning:Ignite(10); eq(burn_out(mole), EFFECTS.burning_seconds)
    mole.components.horde_unit.burrower = { below = true }; eq(mole.components.bastion_burning:Ignite(10), false)
end)

-- Willow, a crowd in a row, and what her explosions do to others
local function Firestarter()
    local w, mobs, drawn = Player("willow", 0, -20), {}, {}
    for i = 1, 3 do mobs[i] = Monster("swarmer", i, 0, 100000) end
    TheWorld.components.spatial_grid = { QueryRadius = function(_, x, z, r)
        local found = {}
        for _, m in ipairs(mobs) do local mx, _, mz = m.Transform:GetWorldPosition(); if (mx - x) ^ 2 + (mz - z) ^ 2 <= r * r then found[#found + 1] = m end end
        return found
    end }
    TheWorld.QueueBastionAttack = function(_, id) drawn[#drawn + 1] = id end
    w.components.bastion_firestarter = require("components/bastion_firestarter")(w)
    w.components.proc_engine.crit_chance = 0
    return w, mobs, drawn
end

test("willow: her fire sets enemies ablaze more often, whatever fire it is; others and blades keep their own chance", function()
    local WILLOW = require("defs/characters").willow
    local w, wilson = Player("willow"), Player("wilson")
    for _, id in ipairs({ "ember_staff", "fire_brigade_whistle", "hook_gun", "spontaneous_muffin", "willow_blast" }) do
        near(Damage.BurnChance(id, w), WILLOW.ignite_chance); near(Damage.BurnChance(id, wilson), EFFECTS.BURN_ON_HIT[id])
    end
    eq(Damage.BurnChance("unlicensed_firewall", w), 1); eq(Damage.BurnChance("halberd", w), nil); eq(Damage.BurnChance("black_powder_revolver", w), nil)
    eq(Damage.TryBurn(Monster("hound"), "ember_staff", 100, w, WILLOW.ignite_chance - 0.01), true)
    eq(Damage.TryBurn(Monster("hound"), "ember_staff", 100, w, WILLOW.ignite_chance), false)
    eq(Damage.TryBurn(Player("wilson"), "willow_blast", 0, w, EFFECTS.BURN_ON_HIT.willow_blast), false) -- teammates burn as before
end)

test("willow: a burning enemy may explode every second, for half the hit that lit it, without a chain reaction", function()
    local WILLOW = require("defs/characters").willow
    local w, mobs, drawn = Firestarter()
    local real, rolls = math.random, 0
    math.random = function() return 0.999 end -- nothing catches fire by chance
    w.components.bastion_firestarter.random = function() rolls = rolls + 1; return WILLOW.explode_chance end
    eq(Damage.TryBurn(mobs[1], "ember_staff", 500, w, 0, 100), true)
    burn_out(mobs[1]); eq(rolls, EFFECTS.burning_seconds); eq(#drawn, 0) -- bad luck each second
    w.components.bastion_firestarter.random = function() return WILLOW.explode_chance - 0.01 end
    eq(Damage.TryBurn(mobs[1], "ember_staff", 500, w, 0, 100), true)
    local before = mobs[2].components.health.lost
    mobs[1].run(); eq(#drawn, 0)
    math.random = function() return 0 end -- now the explosion lights the others
    w.components.proc_engine.RollOvercrit = function() return 0, 1 end
    mobs[1].run(); eq(#drawn, 1); eq(drawn[1], "willow_blast")
    near(mobs[2].components.health.lost - before, 100 * WILLOW.blast_share * Damage.EnemyFactor(mobs[2], "willow_blast"))
    eq(mobs[2].components.bastion_burning:IsBurning(), true)
    burn_out(mobs[2]); burn_out(mobs[3]); eq(#drawn, 1) -- they burn, but do not explode
    for i = #drawn, 1, -1 do drawn[i] = nil end
    burn_out(mobs[1]) -- each explosion lights it again, but only the first fire can explode
    eq(Damage.TryBurn(mobs[1], "ember_staff", 500, w, 0, 100), true)
    for i = #drawn, 1, -1 do drawn[i] = nil end
    for _ = 1, 2 * EFFECTS.burning_seconds + 4 do mobs[1].run() end
    eq(#drawn, EFFECTS.burning_seconds); eq(mobs[1].components.bastion_burning:IsBurning(), true)
    math.random = real
    local wilson, mob = Player("wilson"), Monster("hound") -- somebody else's fire never explodes
    eq(Damage.TryBurn(mob, "ember_staff", 100, wilson, 0, 100), true); eq(mob.components.bastion_burning.blast, nil); burn_out(mob)
end)

test("willow: explosions hurt teammates and the fortress, not her, until she has the Friendly Fire Department", function()
    local WILLOW = require("defs/characters").willow
    local w, mobs = Firestarter()
    local friend, far, wall, gate = Player("wilson", 1, 2), Player("wilson", 1, 9), Pad(NewEntity(2, 0)), NewEntity(2, 0)
    w.Transform:SetPosition(1, 0, 1)
    AllPlayers = { w, friend, far }
    wall:Setup(1, "WALL", nil, 3); gate.components.bastion_pad = wall; TheWorld.bastion_pads = { gate }
    local real = math.random
    math.random = function() return 0.999 end
    w.components.bastion_firestarter.random = function() return 0 end
    local hp = wall.hp
    eq(w.components.bastion_firestarter:TryExplode(mobs[1], 50), true)
    near(friend.components.health.lost, WILLOW.player_damage); eq(far.components.health.lost, 0); eq(w.components.health.lost, 0); eq(wall.hp < hp, true)
    hp = wall.hp
    w.components.proc_engine:AddPowerup("friendly_fire_department")
    local burnt = mobs[1].components.health.lost
    w.components.bastion_firestarter:TryExplode(mobs[1], 50)
    near(friend.components.health.lost, WILLOW.player_damage); eq(wall.hp, hp); eq(mobs[1].components.health.lost > burnt, true)
    math.random = real
end)

test("burning: players lose 2 a second, Willow a tenth of that, and nobody dies of it", function()
    local whole = EFFECTS.burning_player_damage * EFFECTS.burning_seconds
    for who, share in pairs({ wilson = 1, willow = 0.1, wurt = 1.2 }) do
        local p = Player(who)
        eq(p.components.bastion_burning:Ignite(0), true); burn_out(p)
        near(p.components.health.lost, whole * share); eq(p.components.health.overtime, true)
    end
    local p = Player("wilson", 0, 0, 2.5)
    p.components.bastion_burning:Ignite(0); burn_out(p); eq(p.components.health.currenthealth, 1)
    local dead = Player("wilson", 0, 0, 0)
    eq(dead.components.bastion_burning:Ignite(0), false)
end)

test("knockback: heavy monsters move less, light ones more", function()
    local function push(id)
        local e = NewEntity(30, 30)
        e.Transform.GetRotation = function() return 0 end
        e.Physics = { SetMotorVelOverride = function() end, ClearMotorVelOverride = function() end, Stop = function() end }
        local unit = HordeUnit(e)
        unit:Setup(require("defs/enemies").ENEMIES[id], {}, id)
        unit:ApplyKnockback(1, 0, 99)
        return unit.kb_vx
    end
    near(push("swarmer"), EFFECTS.most_push); near(push("clockwork_knight"), EFFECTS.most_push * 0.4); near(push("hound"), EFFECTS.most_push * 1.25)
end)

local function Stand(id, x, z)
    local e = NewEntity(x, z)
    e.DoPeriodicTask = function(self, _, fn) self.run = fn end
    e.components.bastion_fire = Fire(e)
    e.Remove = function(self) self.IsValid = function() return false end; self.components.bastion_fire:OnRemoveEntity() end
    e.components.bastion_fire:Setup(id)
    return e
end

test("torch stand: only monsters in its light take more damage, only from towers, and two lights do not add up", function()
    local def = GEAR.torch_stand
    local mob = Monster("hound", def.light_radius - 0.1, 0)
    near(Damage.HitEnemy(mob, 100, "ballista", nil, "bastion_tower", true), 100)
    Stand("torch_stand", 0, 0); Stand("torch_stand", 1, 0); Stand("campfire", 2, 0)
    near(Damage.HitEnemy(mob, 100, "ballista", nil, "bastion_tower", true), 100 * (1 + def.tower_weakness))
    near(Damage.HitEnemy(mob, 100, "pop_up_spikes", nil, "gate_thorns"), 100)
    near(Fires.TowerWeakness(Monster("hound", def.light_radius + 1.1, 0)), 0)
end)

test("gunpowder torches: a destroyed Torch Stand hits a square of three squares in each direction, a Campfire never does", function()
    local player = NewEntity(40, 0)
    player.components.proc_engine = { GetStacks = function(_, id) return id == "gunpowder_torches" and player.copies or 0 end }
    AllPlayers = { player }
    local mobs = {}
    TheWorld.components.spatial_grid = { QueryRadius = function(_, x, z, r)
        local near_by = {}
        for _, m in ipairs(mobs) do local mx, _, mz = m.Transform:GetWorldPosition(); if (mx - x) ^ 2 + (mz - z) ^ 2 <= r * r then near_by[#near_by + 1] = m end end
        return near_by
    end }
    for _, case in ipairs({ { 0, "torch_stand", 0 }, { 1, "torch_stand", 150 }, { 3, "torch_stand", 450 }, { 3, "campfire", 0 } }) do
        player.copies, mobs = case[1], { Monster("hound", 3.4, -3.4), Monster("hound", 3.6, 0) }
        Stand(case[2], 0, 0).components.bastion_fire:TakeDamage(1e6)
        near(mobs[1].components.health.lost, case[3] * Damage.EnemyFactor(mobs[1], "gunpowder_torches")); near(mobs[2].components.health.lost, 0)
    end
end)

test("fires: from wave 2 a few monsters go for them, more each wave up to a limit, and can destroy them", function()
    near(Fires.Chance(1), 0); near(Fires.Chance(2), 0.01); near(Fires.Chance(3), 0.02); near(Fires.Chance(11), 0.1); near(Fires.Chance(50), 0.1)
    -- Torch Stands draw twice as many as Campfires
    eq(Fires.Roll(1, 0), false)
    eq(Fires.Roll(11, 0.099), true); eq(Fires.Roll(11, 0.1), "torch_stand"); eq(Fires.Roll(50, 0.199), "torch_stand"); eq(Fires.Roll(50, 0.2), false)
    TheWorld.state.isnight = true
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 0, 0
    local player, torch = NewEntity(40, 0), Stand("torch_stand", 30, 0)
    player.components.health = NewHealth()
    AllPlayers = { player }
    local mob = HordeUnit(NewEntity(38.5, 0))
    eq((mob:PickTarget()), player)
    mob.goes_for_fires = true
    eq((mob:PickTarget()), torch)
    local campfire = Stand("campfire", 37, 0)
    eq((mob:PickTarget()), campfire)
    mob.goes_for_fires = "torch_stand"; eq((mob:PickTarget()), torch)
    campfire:Remove(); mob.goes_for_fires = true
    TheWorld.state.isnight = false; eq((mob:PickTarget()), torch)
    torch.Transform.GetWorldPosition = function() return 10, 0, 0 end; eq((mob:PickTarget()), player) -- by day, too far to care
    TheWorld.state.isnight = true
    torch.Transform.GetWorldPosition = function() return 38, 0, 0 end
    mob.bucket = 1
    for _ = 1, math.ceil(GEAR.torch_stand.stand_health / mob.attack_damage) do
        eq(#TheWorld.bastion_fires, 1)
        mob.tick_counter, mob.attack_timer = 0, 0
        mob:OnUpdate(0.033)
    end
    eq(#TheWorld.bastion_fires, 0); eq(player.components.health.lost, 0); eq((mob:PickTarget()), player)
end)

test("campfire: sets everyone on fire who walks over it, and nobody beside it", function()
    local reach = GEAR.campfire.walk_burn_radius
    local on, beside, mob = Player("wilson", reach - 0.1, 0), Player("wilson", reach + 0.1, 0), Monster("hound", 0, 0)
    AllPlayers = { on, beside }
    TheWorld.components.spatial_grid = { QueryRadius = function(_, _, _, r) eq(r, reach); return { mob } end }
    Stand("campfire", 0, 0).run()
    eq(on.components.bastion_burning:IsBurning(), true); eq(beside.components.bastion_burning:IsBurning(), false)
    burn_out(mob); near(mob.components.health.lost, GEAR.campfire.walk_burn * EFFECTS.burning_seconds)
end)

test("forge: a torch or campfire is an item to place, and you can have several", function()
    local p = GivePack(NewEntity(0, 0), { log = 20, twigs = 20, cutgrass = 20 })
    p.GetPosition = function() end
    p.components.proc_engine = ProcEngine(p)
    local gear = require("components/bastion_gear")(p)
    for _, id in ipairs({ "torch_stand", "torch_stand", "campfire" }) do eq((gear:Craft(id)), true) end
    local given = p.components.inventory.given
    eq(given[1].prefab, "st_torch_stand_item"); eq(given[2].prefab, "st_torch_stand_item"); eq(given[3].prefab, "st_campfire_item")
    eq(CardText.Describe("gear", "torch_stand", 0).body, "Place it anywhere. It lights the night, and towers deal 10% more damage to monsters in its light. Some monsters try to put it out.")
    eq(CardText.Describe("gear", "campfire", 0).body, "Place it anywhere and cook on it: cooked food heals twice as much. Burns whoever walks over it, you too. Some monsters try to put it out.")
end)

test("cards: weapons, skills and armour name their damage types", function()
    eq(CardText.Describe("weapon", "hook_gun", 0).tag, "Rare gun: piercing + fire"); eq(CardText.Describe("powerup", "spontaneous_muffin", 0).tag:match(": (.*)"), "fire")
    eq(CardText.Describe("powerup", "cowards_shoes", 0).tag:find(":"), nil)
    eq(Damage.ResistText({ blade = 0.2, piercing = 0.2, blunt = -0.15 }), "20% less from blade and piercing, 15% more from blunt"); eq(Damage.ResistText({}), nil)
end)
