local CardText = require("draft_card_text")
local AttackFX = require("attack_fx")
local PadArt = require("defs/pad_art")
local WEAPON_DATA = require("defs/weapons")
local POWERUPS = require("defs/powerups")
local Pad = require("components/bastion_pad")
local HordeUnit = require("components/horde_unit")
local AutoAttacker = require("components/auto_attacker")

local function has(str, part)
    if not string.find(str, part, 1, true) then error("'" .. str .. "' lacks '" .. part .. "'", 2) end
end

test("cards: every weapon and powerup has an icon, title, colour and full text", function()
    local function check(kind, id)
        for _, owned in ipairs({ 0, 1 }) do
            local c = CardText.Describe(kind, id, owned, false)
            for _, field in ipairs({ "icon", "title", "tag", "colour", "body", "status" }) do
                if c[field] == nil then error(id .. " has no " .. field) end
            end
        end
    end
    for id in pairs(WEAPON_DATA.WEAPONS) do check("weapon", id) end
    for id in pairs(POWERUPS) do check("powerup", id) end
end)

test("cards: a weapon shows new, then its next level with the damage it will really deal", function()
    local c = CardText.Describe("weapon", "flintlock_repeater", 0, false)
    eq(c.status, "New. Click its icon to use it.")
    has(c.body, "26 damage")
    c = CardText.Describe("weapon", "flintlock_repeater", 1, false)
    eq(c.status, "Level 1 to 2 (was 26 damage)")
    has(c.body, "31 damage")
end)

test("cards: a new weapon with full slots says what you get instead", function()
    has(CardText.Describe("weapon", "ember_staff", 0, true).body, "+10% damage")
    has(CardText.Describe("weapon", "ember_staff", 2, true).body, "fireball") -- owned weapons still level up
end)

test("cards: choices survive the trip to the client", function()
    local got = CardText.Unpack(CardText.Pack({
        { kind = "weapon", id = "ember_staff", owned = 2, slots_full = true },
        { kind = "powerup", id = "angry_bee_jar" },
    }))
    eq(#got, 2)
    eq(got[1].id, "ember_staff"); eq(got[1].owned, 2); eq(got[1].slots_full, true)
    eq(got[2].kind, "powerup"); eq(got[2].owned, 0); eq(got[2].slots_full, false)
    eq(#CardText.Unpack(""), 0)
end)

test("pads: no pad uses the giant range ring, and every anim file it needs is loaded", function()
    local files = {}
    for _, f in ipairs(PadArt.ANIM_FILES) do files[f] = true end
    for _, kind in ipairs({ "CITADEL", "GATE", "WALL", "TOWER", "ECONOMY" }) do
        for tier = 0, 3 do
            for _, branch in ipairs({ "ballista", "bombard", "pylon", "sawkeep" }) do
                local e = NewEntity(0, 0)
                e.components.bastion_pad = Pad(e)
                e.components.bastion_pad:Setup(1, kind, branch, tier)
                local build = e.AnimState.now.SetBuild
                eq(files[build], true)
                eq(build == "winona_catapult_placement", false)
            end
        end
    end
end)

test("attack fx: every weapon and tower has a visual, and its anim file is loaded", function()
    local files = {}
    for _, f in ipairs(AttackFX.ANIM_FILES) do files[f] = true end
    local ids = { "willow_blast", "ballista", "bombard", "pylon", "sawkeep" }
    for id in pairs(WEAPON_DATA.WEAPONS) do ids[#ids + 1] = id end
    for _, id in ipairs(ids) do
        local spec = AttackFX.FX[id]
        eq(spec ~= nil and (files[spec.sweep or spec.build] or (spec.slash and not spec.sweep)), true)
    end
end)

test("attack fx: firing sends a shot from the shooter to the enemy", function()
    local player, mob = NewEntity(1, 2), NewEntity(6, 2)
    TheWorld.components.spatial_grid = {
        FindNearest = function() return mob end,
        QueryRadius = function() return { mob } end,
    }
    local shots = {}
    function TheWorld:QueueBastionAttack(id, sx, sz, tx, tz) shots[#shots + 1] = { id = id, sx = sx, sz = sz, tx = tx, tz = tz } end
    player.components.proc_engine = { DealDamage = function() end }
    player.components.inventory = NewInventory({})
    for id in pairs(WEAPON_DATA.WEAPONS) do
        shots = {}
        local attacker = AutoAttacker(player)
        attacker:AddWeapon(id)
        attacker:FireWeapon(attacker.slots[1])
        eq(#shots, 1)
        local s = AttackFX.Unpack(AttackFX.Pack(shots))[1]
        eq(s.id, id); eq(s.sx, 1); eq(s.sz, 2); eq(s.tx, 6); eq(s.tz, 2)
    end
end)

test("spiders: walk while moving, bite when in range, then go back to idle", function()
    TheWorld.state.isnight = true
    local player = NewEntity(10, 0)
    player.components.health = NewHealth()
    AllPlayers = { player }
    local e = NewEntity(0, 0)
    local mob = HordeUnit(e)
    mob.bucket = 1
    mob:OnUpdate(0.033)
    eq(e.AnimState.now.PlayAnimation, "walk_loop")
    player.Transform.GetWorldPosition = function() return 1, 0, 0 end
    for _ = 1, 4 do mob:OnUpdate(0.033) end
    eq(e.AnimState.now.PlayAnimation, "atk")
    for _ = 1, 27 do mob:OnUpdate(0.033) end
    eq(e.AnimState.now.PlayAnimation, "idle")
end)

test("skill plan: stars are kept per character and survive a restart", function()
    local files, OldSim = {}, TheSim
    TheSim = {
        SetPersistentString = function(_, name, data) files[name] = data end,
        GetPersistentString = function(_, name, fn) fn(files[name] ~= nil, files[name]) end,
    }
    local function fresh()
        package.loaded["skill_plan"] = nil
        return require("skill_plan")
    end
    local plan = fresh()
    eq(plan.Toggle("wilson", "ember_staff"), true)
    eq(plan.Toggle("wilson", "angry_bee_jar"), true)
    eq(plan.Toggle("wilson", "ember_staff"), false)
    eq(next(plan.Get("willow")), nil)
    plan = fresh()
    eq(plan.Get("wilson").angry_bee_jar, true); eq(plan.Get("wilson").ember_staff, nil)
    package.loaded["skill_plan"] = nil
    TheSim = OldSim
end)

test("skill plan: weapon and powerup ids never clash, as a plan stores only the id", function()
    for id in pairs(WEAPON_DATA.WEAPONS) do eq(POWERUPS[id], nil) end
end)

test("hud: the weapon in use and everything that works with it is in colour, the rest is grey", function()
    local function why(kind, id, held, inactive) return CardText.WhyInactive({ kind = kind, id = id, owned = 1, inactive = inactive }, held) end
    eq(why("weapon", "halberd", "halberd"), nil)
    eq(why("weapon", "halberd", "battle_spear", true), "Not in use. Click to hold it.")
    eq(why("powerup", "volt_goat_socks", "halberd"), nil)
    eq(why("passive", "willow", "iron_broadsword"), "Inactive: needs a Magic weapon")
    eq(why("passive", "willow", "ember_staff"), nil)
    eq(why("passive", "wilson", "halberd"), nil)
    eq(why("gear", "armour_padding", "halberd"), nil)
    eq(why("powerup", "best_friend_bracelets", "halberd", true), "Inactive: no teammate has it")
    eq(CardText.Unpack(CardText.Pack({ { kind = "powerup", id = "best_friend_bracelets", owned = 2, inactive = true } }))[1].inactive, true)
end)

test("pads: a piece looks damaged below half of its health, broken when destroyed, and whole again after dawn", function()
    for kind, looks in pairs({ WALL = { "full", "hurt", "broken" }, TOWER = { "ballista", "ballista", "ruins" } }) do
        local e = NewEntity(0, 0)
        local bp = Pad(e)
        bp:Setup(1, kind, "ballista", 2)
        local function look() return e.AnimState.now.PlayAnimation end
        eq(look(), looks[1])
        bp:TakeDamage(bp.max_hp * 0.4); eq(look(), looks[1]); eq(bp:IsHurt(), false)
        bp:TakeDamage(bp.max_hp * 0.2); eq(look(), looks[2]); eq(bp:IsHurt(), true)
        eq(bp.sides[1].AnimState.now.PlayAnimation, "hurt")
        bp:OnDawn(); eq(look(), looks[1]); eq(bp.sides[1].AnimState.now.PlayAnimation, "full")
        bp:TakeDamage(99999); eq(look(), looks[3])
        bp:OnDawn(); eq(look(), looks[1])
    end
end)

test("see-through: only what stands between the camera and the player fades", function()
    local Covers = require("see_through").Covers
    local down, right = { x = 0, z = 1 }, { x = 1, z = 0 }
    eq(Covers("WALL", 0, 12, 0, 10, down, right), true)
    eq(Covers("WALL", 0, 8, 0, 10, down, right), false)  -- behind the player
    eq(Covers("WALL", 4, 12, 0, 10, down, right), false) -- beside the player
    eq(Covers("WALL", 0, 12, 0, 5, down, right), false)  -- too far away to cover anything
    eq(Covers("TOWER", 0, 12, 0, 7, down, right), true)
    eq(Covers("CITADEL", 0, 12, 0, 10, down, right), false)
end)

test("character selection: the four ready ones come first, and there is no random one", function()
    local order = require("widgets/st_lobby").Order({ "wilson", "wendy", "willow", "wolfgang", "wx78", "wurt", "random" })
    eq(table.concat(order, " "), "wilson willow wolfgang wurt wendy wx78")
end)
