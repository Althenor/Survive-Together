-- Walls and reach, the mole, the top of the Keep, towers, wild creatures, the stall, smoking, gems and dread
local Walls = require("walls")

local function Square(tier)
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 0, 0
    TheWorld.bastion_pads = {}
    for _, at in ipairs({ { 0, 12, "GATE" }, { 6, 12, "WALL" }, { -6, 12, "WALL" }, { 12, 0, "WALL" } }) do
        local e = NewEntity(at[1], at[2])
        e.components.bastion_pad = { pad_type = at[3], tier = tier, is_destroyed = false }
        TheWorld.bastion_pads[#TheWorld.bastion_pads + 1] = e
    end
    return TheWorld.bastion_pads
end

test("walls: what stands between two points", function()
    eq(Walls.Between(0, 10, 0, 14), nil) -- no fortress yet
    local pads = Square(1)
    eq(Walls.Between(6, 11, 6, 13), pads[2]); eq(Walls.Between(6, 13, 6, 11), pads[2])
    eq(Walls.Between(6, 9, 6, 11), nil); eq(Walls.Between(6, 13, 9, 13), nil)
    eq(Walls.Between(0, 11, 0, 13), pads[1])
    pads[1].components.bastion_pad.is_open = true; eq(Walls.Between(0, 11, 0, 13), nil)
    pads[2].components.bastion_pad.is_destroyed = true; eq(Walls.Between(6, 11, 6, 13), nil)
    eq(Walls.Inside(11.9, 0), true); eq(Walls.Inside(12.5, 0), false); eq(Walls.Inside(12.5, 0, 1), true)
end)

test("walls: a sword and a bite do not reach through, a shot does", function()
    TheWorld.state.isnight = true
    local pads = Square(1)
    for _, p in ipairs(pads) do p.components.bastion_pad.TakeDamage = function(self, d) self.took = (self.took or 0) + d end end
    local mob = NewEntity(6, 13)
    mob.components.health = NewHealth()
    TheWorld.QueueBastionAttack = function() end
    local function Find(_, x, z, range, filter) if filter == nil or filter(mob) then return mob end end
    TheWorld.components.spatial_grid = { FindNearest = Find, QueryRadius = function(...) return { Find(...) } end }
    local player = NewEntity(6, 11)
    player.components.health = NewHealth()
    player.components.proc_engine = require("components/proc_engine")(player)
    AllPlayers = { player }
    local unit = require("components/horde_unit")(mob)
    unit.attack_range, unit.bucket, unit.tick_counter, unit.attack_timer = 2.5, 1, 0, 0
    unit:OnUpdate(0.033)
    eq(player.components.health.lost, 0); eq((pads[2].components.bastion_pad.took or 0) > 0, true)
    pads[2].components.bastion_pad.is_destroyed = true
    unit.tick_counter, unit.attack_timer, unit.bite_timer = 0, 0, 0
    unit:OnUpdate(0.033)
    eq(player.components.health.lost > 0, true)
    -- The player's side
    player.components.inventory = NewInventory({})
    local attacker = require("components/auto_attacker")(player)
    local function attacks(id, standing)
        pads[2].components.bastion_pad.is_destroyed = not standing
        attacker.weapons = {}
        attacker:AddWeapon(id); attacker:HoldWeapon(id)
        local shots = 0
        TheWorld.QueueBastionAttack = function() shots = shots + 1 end
        for _ = 1, 100 do attacker:OnUpdate(0.1) end
        return shots > 0
    end
    eq(attacks("iron_broadsword", true), false); eq(attacks("iron_broadsword", false), true)
    eq(attacks("sledgehammer", true), false); eq(attacks("crossbow", true), true)
end)

local function Seat(player, n)
    player._st_lookout = { value = function() return n end, set = function(_, v) n = v end }
    return player
end

test("mole: its claws reach nobody on the Keep, and it brings down what it digs under", function()
    local Ambush = require("ambush")
    local pads = Square(1)
    local inside, outside, above = NewEntity(0, 5), NewEntity(0, 20), Seat(NewEntity(0, 0), 1)
    for _, p in ipairs({ inside, outside, above }) do p.components.health = NewHealth() end
    local hunted = Ambush.Hunted({ inside, outside, above })
    eq(#hunted, 2); eq(hunted[1], inside); eq(hunted[2], outside)

    local broken = {}
    for i, p in ipairs(pads) do
        local bp = p.components.bastion_pad
        bp.GetName = function() return "Hay Wall" end
        bp.TakeDamage = function(self, d, _, id) eq(d > 1e5, true); eq(id, "butcher_mole"); self.is_destroyed = true; broken[#broken + 1] = i end
    end
    ShakeAllCameras, CAMERASHAKE = function() end, {}
    local dig = { inst = NewEntity(0, 0) }
    local Undermine = require("components/bastion_burrower").Undermine
    Undermine(dig, 6, 14); Undermine(dig, 6, 12.1); eq(#broken, 0)
    Undermine(dig, 6, 11.9); eq(#broken, 1); eq(broken[1], 2)
    Undermine(dig, 0, 1); eq(#broken, 1)                      -- the Keep is not on the line, so nothing happens to it
    pads[1].components.bastion_pad.is_open = true
    dig.from = nil; Undermine(dig, 0, 14); eq(#broken, 1)     -- it came up somewhere else: that is no way through the wall
    Undermine(dig, 0, 11); eq(#broken, 2); eq(broken[2], 1)   -- an open gate falls too
end)

test("keep: four can stand on top, and nobody else; bows reach further from there, swords not at all", function()
    local Lookout, L = require("lookout"), require("defs/fortress").LOOKOUT
    local keep = NewEntity(0, 0)
    keep.HasTag = function(_, tag) return tag == "bastion_citadel" end
    keep.components.bastion_pad = { GetState = function() return 1, keep.down or false, "CITADEL", "" end }
    TheSim = { FindFirstEntityWithTag = function() return keep end }
    Lookout.Keep() -- it is remembered; make sure it is this one
    local players = {}
    for i = 1, 5 do
        local p = Seat(NewEntity(4, 0), 0)
        p.replica, p.RemoveTag = {}, function() end
        p.components.health, p.components.auto_attacker = NewHealth(), {}
        p.components.locomotor = { Stop = function() end }
        p.Physics = { SetActive = function(_, on) p.active = on end, Teleport = function(_, x, y, z) p.at = { x, y, z } end }
        p.Transform.GetRotation = function() return 0 end
        p.Transform.SetPosition = function(_, x, y, z) p.at = { x, y, z } end
        p.components.talker = { Say = function(_, text) p.said = text end }
        players[i] = p
    end
    AllPlayers = players
    for i = 1, 5 do Lookout.Climb(players[i], keep) end
    eq(L.lookout_seats, 4); eq(Lookout.Count(), 4); eq(Lookout.IsUp(players[5]), false); eq(players[5].said, "There is no more room up there.")
    eq(players[1].at[2] > 6, true); eq(players[1].active, false)
    local range, damage = Lookout.KeepBonus()
    eq(range, 1 + 4 * L.keep_range_each); eq(damage, 1 + 4 * L.keep_damage_each)
    local WEAPONS = require("defs/weapons").WEAPONS
    eq(Lookout.Weapon(players[1], WEAPONS.iron_broadsword), nil)
    local bow, more = Lookout.Weapon(players[1], WEAPONS.hunters_longbow)
    eq(bow.range, WEAPONS.hunters_longbow.range * (1 + L.lookout_range)); eq(more, 1 + L.lookout_damage); eq(bow.id, "hunters_longbow")
    eq(Lookout.Weapon(players[5], WEAPONS.hunters_longbow), WEAPONS.hunters_longbow)
    Lookout.Down(players[1]); eq(Lookout.IsUp(players[1]), false); eq(players[1].at[2], 0); eq(players[1].active, true)
    eq(players[1].at[1] ^ 2 + players[1].at[3] ^ 2 > 16, true)
    players[2].components.auto_attacker.form = {}; Lookout.Check(players[2]); eq(Lookout.IsUp(players[2]), false) -- a werewolf
    keep.down = true; Lookout.Check(players[3]); eq(Lookout.IsUp(players[3]), false)                            -- the Keep fell
end)

test("keep: with somebody on top, every monster goes for the treasure box, by day too, and then for the others", function()
    local mob = NewEntity(0, 30)
    mob.components.health = NewHealth()
    local unit = require("components/horde_unit")(mob)
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 0, 0
    local box, keep = NewEntity(-5, 5), NewEntity(0, 0)
    box.components.bastion_pad = { pad_type = "TREASURY", tier = 1, is_destroyed = false }
    keep.components.bastion_pad = { pad_type = "CITADEL", tier = 1, is_destroyed = false, GetState = function() return 1, false, "CITADEL" end }
    TheWorld.bastion_treasury = box
    package.loaded["lookout"].Keep = function() return keep end
    local up, down = Seat(NewEntity(0, 0), 0), NewEntity(0, 50)
    for _, p in ipairs({ up, down }) do p.components.health = NewHealth() end
    AllPlayers = { up, down }
    eq((unit:PickTarget()), nil)        -- a calm day
    up._st_lookout:set(1)
    eq((unit:PickTarget()), box)
    box.components.bastion_pad.is_destroyed = true
    eq((unit:PickTarget()), down)
    AllPlayers = { up }
    eq((unit:PickTarget()), keep)
    package.loaded["lookout"] = nil
end)

test("wild: a creature is fought while it goes for a player, and left alone otherwise", function()
    local Wild, now = require("wild"), 0
    local RealTime = GetTime
    GetTime = function() return now end
    local player, other = NewEntity(0, 0), NewEntity(0, 0)
    player.HasTag = function(_, tag) return tag == "player" end
    other.HasTag = function() return false end
    AllPlayers = { player }
    local function creature(target)
        local c = NewEntity(3, 0)
        c.components.health, c.components.combat, c.IsInLimbo = NewHealth(), { target = target }, function() return false end
        return c
    end
    local bee, beefalo, hunter, ours = creature(player), creature(nil), creature(other), creature(player)
    ours.components.horde_unit = {}
    TheSim = { FindEntities = function() return { bee, beefalo, hunter, ours } end }
    local grid = require("components/spatial_grid")(NewEntity(0, 0))
    TheWorld.components.spatial_grid = grid
    Wild.Tick(TheWorld)
    eq(grid.units[bee], true); eq(grid.units[beefalo], nil); eq(grid.units[hunter], nil); eq(grid.units[ours], nil)
    eq(grid:GetActiveCount(), 0) -- it does not take the place of a monster
    bee.components.combat.target = nil
    now = 2; Wild.Tick(TheWorld); eq(grid.units[bee], true)
    now = 5; Wild.Tick(TheWorld); eq(grid.units[bee], nil); eq(next(Wild.angry), nil)
    -- Nothing that walks close to it may trip over a target that is not one of our monsters
    grid.QueryRadius = function() return { bee } end
    eq(require("dread").Slow(0, 0, grid), 0)
    GetTime = RealTime
end)

test("towers: hay, then wood, then stone without any card; only then the other types, with their plans", function()
    local Plans, FORT = require("tower_plans"), require("defs/fortress")
    for _, def in ipairs(require("defs/pads").FORTRESS.pads) do if def.type == "TOWER" then eq(def.branch, "ballista") end end
    eq(require("defs/powerups").tower_blueprints, nil)
    local player, copies = GivePack(NewEntity(0, 0), { goldnugget = 50, marble = 50, moonrocknugget = 50, gears = 50, rocks = 99, log = 99 }), {}
    player.components.proc_engine = { GetStacks = function(_, id) return copies[id] or 0 end }
    AllPlayers = { player }
    local tower = require("components/bastion_pad")(NewEntity(0, 0))
    tower:Setup(1, "TOWER", "ballista", 1)
    copies.bombard_plans = 1 -- of no use yet
    for level, name in ipairs({ "Hay Ballista Spire", "Wooden Ballista Spire" }) do
        eq(tower:GetName(), name)
        local options = Plans.Options(tower, player)
        eq(#options, 1); eq(options[1].id, "level"); eq(options[1].needs, nil)
        eq(Plans.Icon(options[1].branch, options[1].level), level == 1 and "st_ballista_wood" or "st_ballista")
        eq((tower:UpgradeTower(player, "bombard")), false)
        eq(tower:UpgradeTower(player, "level"), true); eq(tower.tier, level + 1)
    end
    eq(tower:GetName(), "Stone Ballista Spire")
    local options = Plans.Options(tower, player)
    eq(#options, 3)
    for _, o in ipairs(options) do eq(o.id ~= "level" and o.id ~= "ballista", true); eq(o.needs ~= nil, o.id ~= "bombard") end
    local nuggets = TheWorld.components.bastion_storage.counts.goldnugget
    eq(tower:UpgradeTower(player, "bombard"), true); eq(tower.branch_id, "bombard"); eq(tower.tier, 3); eq(tower:GetName(), "Bombard Cannon")
    eq(nuggets - TheWorld.components.bastion_storage.counts.goldnugget, FORT.TOWERS.bombard.plan_cost.goldnugget)
    eq((tower:UpgradeTower(player, "pylon")), false)
    eq(tower:UpgradeTower(player, "ballista"), true) -- back again needs no card
    eq((tower:UpgradeTower(player, "keep")), false); eq((tower:UpgradeTower(player, "nonsense")), false)
    eq(tower.tier, 3); eq((tower:UpgradeTower(player, "level")), false)
    TheWorld.state.isnight = true; eq((tower:UpgradeTower(player, "bombard")), false)
end)

test("mole: every one that is killed makes the next 2.5% stronger", function()
    local Ambush = require("ambush")
    eq(Ambush.Growth(nil), 1); eq(Ambush.Growth(0), 1)
    eq(math.abs(Ambush.Growth(1) - 1.025) < 1e-9, true); eq(math.abs(Ambush.Growth(10) - 1.025 ^ 10) < 1e-9, true)
    local function near(a, b) eq(math.abs(a - b) < 1e-9, true) end
    near(Ambush.Cooldown(0.8, 1), 0.8); near(Ambush.Cooldown(0.8, Ambush.Growth(1)), 0.8 / 1.025)
    near(Ambush.Cooldown(0.8, Ambush.Growth(28)), 0.8 / 1.025 ^ 28); near(Ambush.Cooldown(0.8, Ambush.Growth(29)), 0.4); near(Ambush.Cooldown(0.8, 100), 0.4)
end)

test("mole: half of them leave 1 to 6 gold nuggets, besides the cards or the material", function()
    local Loot, LOOT, world, spawn = require("loot"), require("defs/enemies").LOOT, TheWorld, SpawnPrefab
    local dropped = {}
    TheWorld = { PushEvent = function() end }
    SpawnPrefab = function(id) dropped[#dropped + 1] = id; return NewEntity(0, 0) end
    local real = require("fort_upgrades").Power
    require("fort_upgrades").Power = function() return 0 end
    eq(Loot.Nuggets(0, 0, LOOT.mole_nugget_chance, 0), 0); eq(#dropped, 0)
    local seen = {}
    for i = 0, 5 do
        dropped = {}
        local n = Loot.Nuggets(0, 0, 0, (i + 0.5) / 6)
        eq(n, i + 1); eq(#dropped, n); seen[dropped[n]] = true
    end
    eq(Loot.Nuggets(0, 0, 0, 1), 6)
    eq(next(seen), "goldnugget"); eq(next(seen, "goldnugget"), nil)
    require("fort_upgrades").Power = real
    TheWorld, SpawnPrefab = world, spawn
end)

test("rotten food: two monsters eat for five seconds, three for three, a fourth walks on, and nobody eats twice", function()
    local Bait, clock, real = require("bait"), 100, GetTime
    GetTime = function() return clock end
    local function Food(x, n)
        local e = NewEntity(x, 0)
        e.IsInLimbo = function() return e.held or false end
        e.ListenForEvent = function(_, _, fn) e.gone = fn end
        e.valid = true
        e.IsValid = function() return e.valid end
        e.Remove = function() e.valid = false e.gone() end
        e.components.stackable = { Get = function() n = n - 1 return n > 0 and { Remove = function() end } or e end }
        Bait.Add(e)
        return e
    end
    local function Mob()
        local u = { inst = NewEntity(2, 0), moving_forward = true }
        u.inst.components.health = NewHealth()
        return u
    end
    local function Meal(food, n)
        local mobs, start = {}, clock
        for i = 1, n do mobs[i] = Mob(); eq((Bait.Find(mobs[i], 2, 0)), food) end
        while mobs[1].meal and clock - start < 20 do
            for _, u in ipairs(mobs) do if u.meal then eq(Bait.Eat(u, 1), true) end end
            clock = clock + 0.1
        end
        return clock - start, mobs
    end
    local food = Food(0, 3)
    local took, mobs = Meal(food, 1); eq(math.abs(took - 5) < 0.35, true); eq(food.valid, true)
    eq(mobs[1].fed, true); eq((Bait.Find(mobs[1], 2, 0)), nil)
    took = Meal(food, 2); eq(math.abs(took - 5) < 0.35, true)
    local a, b, c, d = Mob(), Mob(), Mob(), Mob()
    for _, u in ipairs({ a, b, c }) do eq((Bait.Find(u, 2, 0)), food) end
    eq((Bait.Find(d, 2, 0)), nil) -- all places are taken
    a.inst.components.health.IsDead = function() return true end; eq((Bait.Find(d, 2, 0)), food)
    for _, u in ipairs({ b, c, d }) do u.meal = nil end
    took = Meal(food, 3); eq(math.abs(took - 3) < 0.35, true); eq(food.valid, false)
    local other, standing, far = Food(0, 1), Mob(), Mob()
    standing.moving_forward = false; eq((Bait.Find(standing, 2, 0)), nil); eq((Bait.Find(far, 30, 0)), nil)
    eq(Bait.Eat({ meal = other }, 3), false)
    other.held = true; eq((Bait.Find(far, 2, 0)), nil)
    other:Remove()
    -- A boss takes three seconds and comes back for more, up to ten times
    local RULES = require("defs/enemies").BAIT
    local plenty, boss = Food(0, 20), Mob()
    boss.stats = { boss = true }
    for meal = 1, RULES.boss_meals do
        eq((Bait.Find(boss, 2, 0)), plenty)
        local start = clock
        while boss.meal do Bait.Eat(boss, 1); clock = clock + 0.1 end
        eq(math.abs(clock - start - RULES.boss_meal_seconds) < 0.35, true); eq(boss.meals, meal)
    end
    eq((Bait.Find(boss, 2, 0)), nil); eq(RULES.boss_meals, 10); eq(RULES.boss_meal_seconds, 3)
    plenty:Remove()
    GetTime = real
end)

test("towers: the moon pylon jumps to three enemies, each of them once", function()
    local mobs = {}
    for i = 1, 5 do
        mobs[i] = NewEntity(4 * i, 0)
        mobs[i].components.health = NewHealth()
    end
    TheWorld.components.spatial_grid = { FindNearest = function(_, x, _, range, filter)
        local best, best_d
        for i, m in ipairs(mobs) do
            local d = math.abs(4 * i - x)
            if d <= range and (filter == nil or filter(m)) and (best_d == nil or d < best_d) then best, best_d = m, d end
        end
        return best, best_d
    end }
    local shots = 0
    TheWorld.QueueBastionAttack = function() shots = shots + 1 end
    local tower = require("components/bastion_pad")(NewEntity(0, 0))
    tower:Setup(1, "TOWER", "pylon", 1)
    tower:OnUpdate(5)
    eq(shots, 3)
    for i = 1, 5 do eq(mobs[i].components.health.lost > 0, i <= 3) end
    eq(mobs[1].components.health.lost, mobs[3].components.health.lost)
end)

test("stall: every purchase raises the price up to ten times, and every day it starts a tenth higher", function()
    local Market, DATA = require("market"), require("defs/market")
    local base = DATA.GOODS.marble.price
    eq(Market.Price("marble", 1, 0), base); eq(Market.Price("marble", 1, 1), base * 1.5); eq(Market.Price("marble", 1, 50), base * 10)
    eq(Market.Price("marble", 2, 0), math.ceil(base * 1.1 - 1e-6))
    for id in pairs(DATA.GOODS) do local listed = false; for _, o in ipairs(Market.ORDER) do listed = listed or o == id end; eq(listed, true) end
    local stall, bought = NewEntity(0, 0), ""
    stall.st_bought = { value = function() return bought end, set = function(_, v) bought = v end }
    local level = 1
    stall.st_level = { value = function() return level end }
    local player = GivePack(NewEntity(1, 0), {})
    TheWorld.bastion_stall, TheWorld.bastion_wave, TheWorld.bastion_gold = stall, 1, 20
    TheSim = { FindEntities = function() return { stall } end }
    eq((Market.Buy(player, "marble")), false); level = 4 -- the first stall sells only wood, stone and hay
    eq(Market.Buy(player, "marble"), true); eq(TheWorld.bastion_gold, 20 - base); eq(TheWorld.components.bastion_storage.counts.marble, 1)
    local ok, why = Market.Buy(player, "marble"); eq(ok, false); eq(why, string.format("We need %d more gold.", base * 1.5 - (20 - base)))
    Market.Reset(); eq(Market.Bought(stall).marble, nil)
    eq(Market.Buy(player, "nonsense"), false)
    TheWorld.bastion_gold, level = 1000, 5
    eq((Market.Buy(player, "meat")), false); level = 6
    eq(Market.Buy(player, "meat"), true); eq(player.components.inventory.given[1].prefab, "meat"); eq(TheWorld.components.bastion_storage.counts.meat, nil)
    local text = require("draft_card_text")
    eq(text.Describe("powerup", "sales_stall", 0).body:match("logs, rocks, hay and berries") ~= nil, true); eq(text.StallGoods(6):match("and meat$") ~= nil, true)
    TheSim.FindEntities = function() return {} end
    eq((Market.Buy(player, "marble")), false)
end)

test("stall: six levels, bought one after the other for gold alone", function()
    local Market, DATA = require("market"), require("defs/market")
    eq(DATA.GOODS.berries.stall_level, 1); eq(DATA.GOODS.berries.pieces, 3); eq(#DATA.LEVEL_PRICES, 5); eq(require("rarity").Most("sales_stall"), 1)
    local sells = {}
    for _, g in pairs(DATA.GOODS) do sells[g.stall_level] = true end
    for level = 1, 6 do eq(sells[level], true) end
    local stall, level = NewEntity(0, 0), 1
    stall.st_level = { value = function() return level end, set = function(_, v) level = v end }
    local player, said = GivePack(NewEntity(1, 0), { log = 9 }), 0
    local before = TheWorld.components.bastion_storage.counts.log
    TheNet.Announce = function() said = said + 1 end
    TheWorld.bastion_stall, TheWorld.bastion_gold = stall, DATA.LEVEL_PRICES[1] - 1
    TheSim = { FindEntities = function() return { stall } end }
    local ok, why = Market.Upgrade(player); eq(ok, false); eq(why, "We need 1 more gold."); eq(level, 1)
    for i, price in ipairs(DATA.LEVEL_PRICES) do
        eq(i == 1 or price > DATA.LEVEL_PRICES[i - 1], true)
        TheWorld.bastion_gold = price + 3
        eq(Market.Upgrade(player), true); eq(level, i + 1); eq(TheWorld.bastion_gold, 3)
    end
    eq(said, 5); eq(TheWorld.components.bastion_storage.counts.log, before)
    TheWorld.bastion_gold = 9999; eq((Market.Upgrade(player)), false); eq(TheWorld.bastion_gold, 9999); eq(Market.LevelPrice(stall), nil)
    level = 1; TheSim.FindEntities = function() return {} end; eq((Market.Upgrade(player)), false); eq(level, 1)
end)

test("smoking: the hearth gives smoked food, and cooks everything else as usual", function()
    local Smoking = require("smoking")
    local made
    local cooker = { CookItem = function(_, item) made = item.components.cookable.product; return {} end }
    Smoking.Patch(cooker)
    cooker:CookItem({ prefab = "carrot", components = { cookable = { product = "carrot_cooked" } } }); eq(made, "st_smoked_carrot")
    cooker:CookItem({ prefab = "twigs", components = { cookable = { product = "ash" } } }); eq(made, "ash")
    eq(Smoking.IsWarm("st_smoked_carrot"), true); eq(Smoking.IsWarm("carrot_cooked"), true); eq(Smoking.IsWarm("carrot"), false)
end)

test("gems: they come from half as far as before, further with the magpie, and a card calls them all", function()
    local xp = 0
    TheWorld.AddBastionXP = function(_, n) xp = xp + n end
    local manager = require("components/xp_manager")(NewEntity(0, 0))
    local player = NewEntity(0, 0)
    player.components.health = NewHealth()
    player.components.proc_engine = require("components/proc_engine")(player)
    AllPlayers = { player }
    local function gem(x)
        local e = NewEntity(x, 0)
        local gone = false
        e.xp_value = 3
        e.Transform = { GetWorldPosition = function() return x, 0, 0 end, SetPosition = function(_, nx) x = nx end }
        e.IsValid = function() return not gone end; e.Remove = function() gone = true end
        manager.gems[#manager.gems + 1] = e
        return e, function() return x end
    end
    eq(manager:Range(player), 2.25)
    local _, near = gem(2); local far = gem(30)
    for _ = 1, 10 do manager:OnUpdate(0.05) end
    eq(xp, 3); eq(#manager.gems, 1)
    for _ = 1, 2 do player.components.proc_engine:AddPowerup("light_fingered_magpie") end
    eq(manager:Range(player), 4.5)
    manager:CallAll(player)
    for _ = 1, 40 do manager:OnUpdate(0.05) end
    eq(xp, 6); eq(#manager.gems, 0); eq(far:IsValid(), false); eq(near() < 2, true)
end)

test("clean-up crew: brings in half, three quarters or all of the experience at dawn, but not when the Keep fell", function()
    local FortUpgrades, xp, told = require("fort_upgrades"), 0, 0
    TheWorld.AddBastionXP = function(_, n) xp = xp + n end
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 0, 0
    TheNet.Announce = function() told = told + 1 end
    local player = NewEntity(0, 0)
    player.components.health = NewHealth()
    AllPlayers = { player }
    local function dawn(copies, values, held)
        local manager = require("components/xp_manager")(NewEntity(0, 0))
        player.components.proc_engine = { GetStacks = function(_, id) return id == "morning_cleanup_crew" and copies or 0 end, GetPower = function() return 0 end }
        TheWorld.components.xp_manager, xp, told = manager, 0, 0
        for i, value in ipairs(values) do
            local e, x, gone = NewEntity(0, 0), 30 + i, false
            e.xp_value = value
            e.Transform = { GetWorldPosition = function() return x, 0, 0 end, SetPosition = function(_, nx) x = nx end }
            e.IsValid = function() return not gone end; e.Remove = function() gone = true end
            manager.gems[i] = e
        end
        FortUpgrades.OnDawn(held)
        player.IsValid = function() return false end -- nobody has to be alive for it
        for _ = 1, 60 do manager:OnUpdate(0.05) end
        player.IsValid = function() return true end
        return xp .. " " .. #manager.gems .. " " .. told
    end
    local eight = { 3, 3, 3, 3, 3, 3, 3, 3 }
    eq(dawn(0, eight, true), "0 8 0")
    eq(dawn(1, eight, true), "12 4 1"); eq(dawn(2, eight, true), "18 2 1"); eq(dawn(3, eight, true), "24 0 1")
    eq(dawn(5, eight, true), "24 0 1") -- picked by two players at once: never more than everything
    eq(dawn(3, eight, false), "0 8 0") -- the Keep fell
    eq(dawn(1, { 36, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3 }, true):match("^%d+"), "36") -- by experience: a merged gem counts for all it holds
    eq(dawn(3, {}, true), "0 0 0")
    for n, share in ipairs({ "50%", "75%", "100%" }) do eq(require("draft_card_text").Describe("powerup", "morning_cleanup_crew", n - 1).body:find(share, 1, true) ~= nil, true) end
end)

test("crawling horror: players close to it are 5% slower, however many there are", function()
    local Dread, stats = require("dread"), require("defs/enemies").ENEMIES.crawling_horror
    local player = GivePack(NewEntity(0, 0), {})
    AllPlayers = { player }
    local near = {}
    TheWorld.components.spatial_grid = { QueryRadius = function() return near end }
    local function horror(x, s) local e = NewEntity(x, 0); e.components.horde_unit = { stats = s }; return e end
    near = { horror(2, stats), horror(3, stats), horror(1, require("defs/enemies").ENEMIES.swarmer) }
    Dread.Tick(TheWorld); eq(player.components.locomotor.bastion_dread, 0.95)
    near = { horror(stats.dread_radius + 1, stats) }
    Dread.Tick(TheWorld); eq(player.components.locomotor.bastion_dread, 1)
end)

test("keep: five levels of health, each paid with gold and materials", function()
    local player = GivePack(NewEntity(0, 0), { log = 99, rocks = 99, goldnugget = 99, marble = 99, minotaurhorn = 1 })
    TheWorld.bastion_gold = 500
    TheWorld.AddBastionGold = function(w, n) w.bastion_gold = w.bastion_gold + n end
    local keep = require("components/bastion_pad")(NewEntity(0, 0))
    keep:Setup(1, "CITADEL", nil, 1)
    local seen = { keep.hp }
    for _ = 1, 4 do
        eq(keep:TryBuildOrUpgrade(player), true)
        seen[#seen + 1] = keep.hp
    end
    eq(table.concat(seen, " "), "500 1000 1500 2250 3000"); eq(keep:GetName(), "Gilded Keep")
    eq(TheWorld.bastion_gold, 500 - 10 - 20 - 30 - 50)
    eq((keep:TryBuildOrUpgrade(player)), false)
end)

-- The only marble in the world, at (x, z)
local marble
local function Marble(x, z)
    if marble then marble.gone = true end
    local m = NewEntity(x, z)
    marble, m.held = m, false
    m.IsValid = function() return not m.gone end
    m.components.inventoryitem = { IsHeld = function() return m.held end }
    m.IsInLimbo = function() return false end
    require("scarecrow").Add(m)
    return m
end

test("marble: scares outside the walls, but not inside them or while it is carried", function()
    local Scarecrow = require("scarecrow")
    Marble(0, 20)
    eq((Scarecrow.Near(0, 15)), 0); eq(Scarecrow.Near(0, 28), nil) -- no fortress: it works anywhere
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 0, 0
    eq((Scarecrow.Near(0, 14)), 0)
    eq(Scarecrow.Near(0, 11), nil)                          -- whoever is inside is not afraid
    marble.held = true; eq(Scarecrow.Near(0, 15), nil); marble.held = false
    Marble(0, 11); eq(Scarecrow.Near(0, 14), nil)
end)

test("marble: monsters run from it, go around it, and bite nothing near it", function()
    TheWorld.state.isnight = true
    local pads = Square(1)
    Marble(0, 16)
    local mob = NewEntity(0, 18)
    mob.components.health = NewHealth()
    local unit = require("components/horde_unit")(mob)
    local x, z = unit:Flee(0, 18)
    eq(z > 18, true)                                        -- away from it
    eq((unit:Flee(0, 30)), nil)
    -- From the north to the middle: around it, never into it, and the gate behind it is not what it bites
    local cx, cz, barrier = 0, 30, nil
    for _ = 1, 200 do
        local tx, tz = unit:Detour(cx, cz, 0, 0)
        barrier = unit:GetBarrier(cx, cz, tx, tz)
        if barrier then break end
        local len = math.sqrt((tx - cx) ^ 2 + (tz - cz) ^ 2)
        cx, cz = cx + (tx - cx) / len * 0.3, cz + (tz - cz) / len * 0.3
        if cz > 12 then eq(math.sqrt(cx ^ 2 + (cz - 16) ^ 2) > 6.3, true) end
    end
    eq(barrier ~= nil, true); eq(barrier ~= pads[1], true)
    -- Nobody near it is a target. By night the Keep is, then.
    local safe, other = NewEntity(0, 21), NewEntity(40, 21)
    for _, p in ipairs({ safe, other }) do p.components.health = NewHealth() end
    AllPlayers = { safe, other }; eq((unit:PickTarget()), other)
    AllPlayers = { safe }; eq((unit:PickTarget()) ~= safe, true)
end)

local function near(a, b) if math.abs(a - b) > 1e-6 then error(a .. " is not " .. b, 2) end end

test("burning walls: fire runs along more than a whole side of hay, only to the next piece of wood, and never past stone", function()
    local WallFire, F, Damage = require("wall_fire"), require("defs/enemies").WALL_FIRE, require("damage")
    local pads
    local draw = WallFire.Draw
    WallFire.Draw = function() end -- the bot draws them in the real engine
    local function piece(x, z, kind, tier)
        local e = NewEntity(x, z)
        e.DoPeriodicTask = function(_, _, fn) e.tick = fn; return { Cancel = function() e.tick = nil end } end
        e.components.bastion_pad = require("components/bastion_pad")(e)
        e.components.bastion_pad:Setup(1, kind, nil, tier)
        pads[#pads + 1] = e
        return e.components.bastion_pad
    end
    -- The real fortress, all of one material. Returns its pieces by place
    local function fort(tier)
        pads = {}
        TheWorld.bastion_pads = pads
        local at = {}
        for _, p in ipairs(require("defs/pads").FORTRESS.pads) do
            if require("walls").BLOCKS[p.type] then at[p.dx .. "," .. p.dz] = piece(p.dx, p.dz, p.type, tier) end
        end
        return at
    end
    -- Until every fire is out. Returns seconds, and the most pieces that burned at once
    local function burn()
        local n, most = 0, 0
        while true do
            local lit = {}
            for _, e in ipairs(pads) do if e.tick then lit[#lit + 1] = e end end
            if #lit == 0 then return n, most end
            most, n = math.max(most, #lit), n + 0.5
            for _, e in ipairs(lit) do if e.tick then e.tick() end end
        end
    end
    local function count()
        local gone, hurt, whole = 0, 0, 0
        for _, e in ipairs(pads) do
            local bp = e.components.bastion_pad
            if bp.is_destroyed then gone = gone + 1 elseif bp.hp < bp.max_hp then hurt = hurt + 1 else whole = whole + 1 end
        end
        return gone .. " " .. hurt .. " " .. whole
    end

    local hay = fort(1)
    eq(WallFire.Ignite(hay["5,12"]), true); eq(WallFire.Ignite(hay["5,12"]), false)
    local seconds, most = burn()
    eq(count(), "1 8 7"); eq(hay["5,12"].is_destroyed, true); eq(seconds <= 9, true); eq(most >= 5, true)
    for _, place in ipairs({ "11,11", "0,12", "-5,12", "-11,11", "-12,5", "12,5", "12,0", "12,-5" }) do near(hay[place].hp / hay[place].max_hp, 1 - F.hay_spread) end
    hay["5,12"].is_destroyed = false; hay["5,12"].hp = 1
    WallFire.Ignite(hay["0,12"]); burn(); eq(hay["-5,12"].is_destroyed, true); eq(hay["11,11"].is_destroyed, true) -- a second fire brings it all down

    local wood = fort(2)
    WallFire.Ignite(wood["5,12"]); eq(burn() > 10, true); eq(count(), "1 2 13")
    near(wood["0,12"].hp / wood["0,12"].max_hp, 1 - F.wood_spread)

    local mixed = fort(1) -- stone on one side, wood on the other
    mixed["0,12"]:Setup(1, "GATE", nil, 3); mixed["11,11"]:Setup(1, "TOWER", "ballista", 2)
    WallFire.Ignite(mixed["5,12"]); burn(); eq(count(), "1 1 14"); near(mixed["11,11"].hp / mixed["11,11"].max_hp, 1 - F.wood_spread)
    eq(WallFire.Ignite(mixed["0,12"]), false)

    TheWorld.state.israining = true -- rain halves speed, distance and damage
    local wet = fort(1)
    WallFire.Ignite(wet["5,12"]); eq(burn(), 1 / (F.hay_burn * Damage.Rain())); eq(count(), "1 4 11"); near(wet["0,12"].hp / wet["0,12"].max_hp, 1 - F.hay_spread * Damage.Rain())
    TheWorld.state.israining = nil

    pads = {}; TheWorld.bastion_pads = pads
    local keep = piece(0, 0, "CITADEL", 1); local beside = piece(5, 0, "WALL", 1)
    WallFire.Ignite(keep); eq(burn(), F.keep_seconds); near(keep.hp / keep.max_hp, 1 - F.hay_burn * F.keep_burn * F.keep_seconds); eq(beside.hp, beside.max_hp)
    local late = piece(100, 0, "WALL", 1); WallFire.Ignite(late); pads[3].tick(); late:OnDawn(); eq(pads[3].tick, nil); eq(late.hp, late.max_hp)
    WallFire.Draw = draw
end)

test("ballista: shoots within 270 degrees, never back into the fortress", function()
    local TOWERS, old_x, old_z = require("defs/fortress").TOWERS, TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 100, 50
    eq(TOWERS.ballista.fire_arc, 270)
    for _, def in ipairs(require("defs/pads").FORTRESS.pads) do
        if def.type == "TOWER" then
            local e = NewEntity(100 + def.dx, 50 + def.dz)
            local pad = require("components/bastion_pad")(e)
            local sx, sz = def.dx / 11, def.dz / 11 -- outwards
            local aims = pad:InArc(TOWERS.ballista, 100 + def.dx, 50 + def.dz)
            local function at(x, z) return aims(NewEntity(100 + x, 50 + z)) end
            eq(at(0, 0), false); eq(at(5 * sx, 9 * sz), false); eq(at(10 * sx, -5 * sz), false) -- inside, close to a wall too
            eq(at(16 * sx, 16 * sz), true); eq(at(13 * sx, 0), true); eq(at(0, 13 * sz), true); eq(at(12.5 * sx, -4 * sz), true) -- along the outside of both walls
            eq(pad:InArc(TOWERS.bombard, 0, 0), nil); eq(pad:InArc(TOWERS.keep, 0, 0), nil)
        end
    end
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = old_x, old_z
end)

test("stall and hearth: a card only brings the plan, and building costs gold, by day", function()
    local Sites, OTHER, real = require("building_sites"), require("defs/fortress").OTHER, SpawnPrefab
    local spawned, world = {}, TheWorld
    SpawnPrefab = function(name)
        local e = NewEntity(0, 0)
        e.prefab, spawned[name] = name, (spawned[name] or 0) + 1
        e.Transform.SetPosition = function(_, x, _, z) e.Transform.GetWorldPosition = function() return x, 0, z end end
        e.Remove = function() e.gone = true end
        return e
    end
    world.bastion_anchor_x, world.bastion_anchor_z, world.bastion_stall, world.bastion_hearth = 0, 0, nil, nil
    world.AddBastionGold = function(w, n) w.bastion_gold = w.bastion_gold + n end
    local cards = {}
    local function plan() Sites.Plan(world, function(card) return cards[card] end) end
    plan(); eq(next(spawned), nil)
    cards.cosy_hearth, cards.sales_stall = true, true
    plan(); plan(); eq(spawned.st_hearth_site, 1); eq(spawned.st_stall_site, 1); eq(world.bastion_stall, nil)
    for _, t in ipairs({ { "sales_stall", "bastion_stall", "st_stall" }, { "cosy_hearth", "bastion_hearth", "st_hearth" } }) do
        local price, site = OTHER[t[1]].build_cost.gold, world[t[2] .. "_site"]
        eq(price > 0, true)
        TheSim = { FindEntities = function() return { site } end }
        local x, _, z = site.Transform:GetWorldPosition()
        local player = GivePack(NewEntity(x + 2, z), {})
        eq(Sites.Find(player), site); eq(Sites.Find(player, 1.5), nil); eq(Sites.Find(NewEntity(x + 4, z)), nil)
        world.bastion_gold = price - 1
        local ok, why = Sites.Build(site, player); eq(ok, false); eq(why, "We still need 1 gold.")
        eq(Sites.Hint(site, player, price - 1):match("%(missing 1 gold%)$") ~= nil, true)
        world.bastion_gold, world.state.isnight = price + 7, true
        eq((Sites.Build(site, player)), false); world.state.isnight = false
        eq(Sites.Build(site, player), true); eq(world.bastion_gold, 7); eq(site.gone, true); eq(world[t[2]].prefab, t[3]); eq(world[t[2] .. "_site"], nil)
        eq((Sites.Build(site, player)), false); eq(world.bastion_gold, 7)
        eq(require("draft_card_text").Describe("powerup", t[1], 0).body:match(price .. " gold") ~= nil, true)
    end
    plan(); eq(spawned.st_stall_site, 1)
    world.bastion_stall, world.bastion_hearth, SpawnPrefab = nil, nil, real
end)

test("mole: one to three in a wave, usually one", function()
    local Ambush, RULES = require("ambush"), require("defs/enemies").AMBUSH
    local world = { bastion_wave = 5 }
    local function most(roll) world.st_mole_wave = nil; return Ambush.Today(world, roll).most end
    eq(most(0), 3); eq(most(RULES.three_moles), 2); eq(most(RULES.three_moles + RULES.two_moles), 1); eq(most(0.999), 1)
    local day = Ambush.Today(world); day.came = 1
    eq(Ambush.Today(world, 0), day) -- decided once for the whole wave
    world.bastion_wave = 6
    eq(Ambush.Today(world, 0).came, 0); eq(Ambush.Today(world).most, 3)
end)

-- A mole above the ground at (x, z), whose stones land at once
local function Thrower(x, z)
    package.loaded["components/bastion_burrower"] = nil -- with the same modules as this test
    local Burrower, Shots, hurt = require("components/bastion_burrower"), require("enemy_shots"), {}
    local inst, fired = NewEntity(x, z), {}
    inst.GetDistanceSqToInst = function(_, other) local ox, _, oz = other.Transform:GetWorldPosition(); return (ox - x) ^ 2 + (oz - z) ^ 2 end
    local unit = { attack_damage = 60, stats = { attack_damage = 30 }, attack_range = 3.4, attack_cd = 0.8, Hurt = function(_, p, d, id) hurt[#hurt + 1] = { p, d, id } end }
    local mole = setmetatable({ inst = inst, unit = unit, growth = 1, state = "up", time = 0, cooldown = 0, lost = 0, Rage = function() return 1 end, Play = function() end, Walled = function() return false end,
        Enter = function(self, s) self.state = s end }, { __index = Burrower })
    inst.SoundEmitter = { PlaySound = function() end }
    local Fire = Shots.Fire
    Shots.Fire = function(shot) fired[#fired + 1] = shot; eq(shot.Catches(), false); shot.OnEnd() end
    return mole, hurt, fired, function() Shots.Fire = Fire end
end

test("mole: throws stones at whoever its claws do not reach, aimed ahead of a runner", function()
    local RULES, x = require("defs/enemies").AMBUSH, 10
    local p, other = Seat(NewEntity(0, 0), 0), Seat(NewEntity(-9, 0), 0)
    p.components.health, other.components.health = NewHealth(), NewHealth()
    p.Transform.GetWorldPosition = function() return x, 0, 0 end
    AllPlayers = { p, other }
    local mole, hurt, fired, done = Thrower(0, 0)
    mole.target = p
    local ok, err = pcall(function()
        for _ = 1, 20 do mole:Update(0.05) end
        eq(#fired, 1); eq(fired[1].fx, "mole_stone"); eq(math.abs(fired[1].range - 10) < 1e-6, true)
        eq(#hurt, 1); eq(hurt[1][1], p); eq(hurt[1][2], RULES.stone_damage * 2); eq(hurt[1][3], "mole_stone") -- twice as strong as the first one
        eq(mole.state, "up") -- it does not dive while it can throw
        for _ = 1, 30 do x = x + 0.1; mole:Update(0.05) end -- 2 units per second away from it
        eq(#fired, 2); eq(fired[2].range > 12.5, true) -- it was at 11.8 then
        x, mole.cooldown = 2, 0
        for _ = 1, 8 do mole:Update(0.05) end
        eq(#fired, 2); eq(hurt[#hurt][2], 60); eq(hurt[#hurt][3], nil) -- close enough for the claws
        x = RULES.stone_range + 5
        for _ = 1, 20 do if mole.state == "up" then mole:Update(0.05) end end
        eq(mole.state, "dive")
    end)
    done()
    if not ok then error(err, 0) end
end)

test("mole: stones at the Keep hurt everyone on top and the Keep, and it stays outside the walls for that", function()
    local Ambush, Lookout, RULES = require("ambush"), require("lookout"), require("defs/enemies").AMBUSH
    Square(1)
    eq(Ambush.CanBesiege(0, 20, 20), false); eq(Ambush.CanBesiege(0, 14.5, 14.5), true); eq(Ambush.CanBesiege(14.5, 14.5, 20.5), false); eq(Ambush.CanBesiege(14, 14, 19.8), true); eq(Ambush.CanBesiege(0, 3, 3), false)
    local keep, lost = NewEntity(0, 0), 0
    keep.components.bastion_pad = { TakeDamage = function(_, d, by, id) eq(by, nil); eq(id, "mole_stone"); lost = lost + d end }
    local Keep = Lookout.Keep
    Lookout.Keep = function() return keep end
    local a, b, below = Seat(NewEntity(0.8, 0.8), 1), Seat(NewEntity(-0.8, 0.8), 2), Seat(NewEntity(0, 1), 0)
    for _, p in ipairs({ a, b, below }) do p.components.health = NewHealth() end
    AllPlayers = { a, b, below }
    local mole, hurt, fired, done = Thrower(0, 14.5)
    mole.target = a
    local ok, err = pcall(function()
        for _ = 1, 10 do mole:Update(0.05) end
        eq(#fired, 1); eq(#hurt, 2); eq(hurt[1][1], a); eq(hurt[2][1], b); eq(lost, RULES.stone_keep_damage * 2)
    end)
    Lookout.Keep = Keep
    done()
    if not ok then error(err, 0) end
end)
