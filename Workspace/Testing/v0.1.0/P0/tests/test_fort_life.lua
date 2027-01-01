-- Walls and reach, the mole outside, the stall, smoking, gems and dread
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

test("mole: it hunts nobody inside, and digs around the fortress", function()
    local Ambush = require("ambush")
    Square(1)
    local inside, outside = NewEntity(0, 0), NewEntity(0, 20)
    for _, p in ipairs({ inside, outside }) do p.components.health = NewHealth(); p.HasTag = function() return false end end
    local hunted = Ambush.Outside({ inside, outside })
    eq(#hunted, 1); eq(hunted[1], outside)
    -- From one side to the other: it must arrive, and never come closer than the walls
    for _, trip in ipairs({ { 0, -20, 0, 20 }, { -20, 1, 20, -1 }, { 16, 16, -16, -16 }, { 13, 0, -13, 5 } }) do
        local x, z, left = trip[1], trip[2], 600
        while (trip[3] - x) ^ 2 + (trip[4] - z) ^ 2 > 0.05 and left > 0 do
            local tx, tz = Ambush.Steer(x, z, trip[3], trip[4])
            local d = math.max(0.001, math.sqrt((tx - x) ^ 2 + (tz - z) ^ 2))
            local step = math.min(0.2, d)
            x, z, left = x + (tx - x) / d * step, z + (tz - z) / d * step, left - 1
            eq(math.max(math.abs(x), math.abs(z)) > 12.3, true)
        end
        eq(left > 0, true)
    end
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
    eq((Market.Buy(player, "marble")), false); level = 2 -- the first stall sells only wood, stone and hay
    eq(Market.Buy(player, "marble"), true); eq(TheWorld.bastion_gold, 20 - base); eq(TheWorld.components.bastion_storage.counts.marble, 1)
    local ok, why = Market.Buy(player, "marble"); eq(ok, false); eq(why, string.format("We need %d more gold.", base * 1.5 - (20 - base)))
    Market.Reset(); eq(Market.Bought(stall).marble, nil)
    eq(Market.Buy(player, "nonsense"), false)
    TheWorld.bastion_gold, level = 1000, 3
    eq(Market.Buy(player, "meat"), true); eq(player.components.inventory.given[1].prefab, "meat"); eq(TheWorld.components.bastion_storage.counts.meat, nil)
    local text = require("draft_card_text")
    eq(text.Describe("powerup", "sales_stall", 0).body:match("log") ~= nil, true); eq(text.Describe("powerup", "sales_stall", 2).body, "The stall also sells meat.")
    TheSim.FindEntities = function() return {} end
    eq((Market.Buy(player, "marble")), false)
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
