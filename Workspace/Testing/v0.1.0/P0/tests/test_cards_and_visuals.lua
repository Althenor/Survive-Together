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
    eq(c.status, "Level 1 to 2 (was 26 every 0.75s)")
    has(c.body, "31 damage")
end)

test("cards: with nothing left to upgrade, the card says what you get instead", function()
    has(CardText.Describe("weapon", "ember_staff", 5, true).body, "+10% damage")
    has(CardText.Describe("weapon", "ember_staff", 2, false).body, "fireball")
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
    for _, kind in ipairs({ "CITADEL", "TREASURY", "STORAGE", "GATE", "WALL", "TOWER" }) do
        for tier = 0, kind == "CITADEL" and 5 or 3 do
            for _, branch in ipairs({ "ballista", "bombard", "pylon", "sawkeep" }) do
                local e = NewEntity(0, 0)
                e.components.bastion_pad = Pad(e)
                e.components.bastion_pad:Setup(1, kind, branch, tier)
                local shown = e.components.bastion_pad.pieces or { e }
                for _, piece in ipairs(shown) do eq(files[piece.AnimState.now.SetBuild], true) end
            end
        end
    end
end)

test("attack fx: every weapon and tower has a visual, and its anim file is loaded", function()
    local files = {}
    for _, f in ipairs(AttackFX.ANIM_FILES) do files[f] = true end
    local ids = { "willow_blast", "gunpowder_torches", "explosive_rubble", "unlicensed_firewall_0", "unlicensed_firewall_3", "werewolf", "commitment_issues", "holy_smackdown", "gun_jam", "staff_burn", "lay_on_fins", "generous_tithe", "courier_pigeons", "spin_halberd", "spin_sledgehammer", "ballista", "bombard", "pylon", "sawkeep" }
    for id in pairs(WEAPON_DATA.WEAPONS) do ids[#ids + 1] = id end
    for _, id in ipairs(ids) do
        local spec = AttackFX.FX[id]
        eq(spec ~= nil and not not (spec.claws or spec.flames or spec.smite or spec.bird or files[spec.sweep or spec.build] or (spec.slash and not spec.sweep)), true)
    end
end)

test("attack fx: firing sends a shot from the shooter to the enemy", function()
    local player, mob = NewEntity(1, 2), NewEntity(6, 2)
    mob.components.health = NewHealth()
    mob.HasTag = function() return false end
    TheWorld.components.spatial_grid = {
        FindNearest = function() return mob end,
        QueryRadius = function() return { mob } end,
    }
    local shots = {}
    function TheWorld:QueueBastionAttack(id, sx, sz, tx, tz) shots[#shots + 1] = { id = id, sx = sx, sz = sz, tx = tx, tz = tz } end
    player.components.proc_engine = { DealDamage = function() end, GetExtraShots = function() return 0 end, GetPower = function() return 0 end }
    player.components.inventory = NewInventory({})
    for id in pairs(WEAPON_DATA.WEAPONS) do
        shots = {}
        local attacker = AutoAttacker(player)
        attacker:AddWeapon(id)
        attacker.random = function() return 1 end -- no jams
        attacker:FireWeapon(attacker.slots[1])
        eq(#shots, WEAPON_DATA.WEAPONS[id].mark_seconds and 2 or 1) -- and the mark on what it hit
        shots = { shots[#shots] }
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
    eq(why("weapon", "sledgehammer", nil, true), "On hold: a werewolf only uses his claws")
    eq(why("powerup", "volt_goat_socks", "halberd"), nil); eq(why("powerup", "volt_goat_socks", nil), nil)
    eq(why("passive", "willow", "iron_broadsword"), "Inactive: needs a weapon that deals fire damage"); eq(why("passive", "willow", "hook_gun"), nil)
    eq(why("passive", "willow", "ember_staff"), nil); eq(why("passive", "willow", "black_powder_revolver"), "Inactive: needs a weapon that deals fire damage")
    eq(why("passive", "wilson", "halberd"), nil)
    for _, id in ipairs({ "wilson", "willow", "wolfgang", "werewolf", "wurt", "winona" }) do eq(CardText.Describe("passive", id, 1).tag, "Epic: your default trait") end
    eq(why("powerup", "beard_insurance", "halberd", true), "Inactive: no beard yet"); eq(why("powerup", "overdue_manicure", "halberd", true), "Waits until you are a werewolf"); eq(why("powerup", "overdue_manicure", "halberd", false), nil)
    eq(CardText.WhyInactive({ kind = "powerup", id = "generous_tithe", inactive = true }, "halberd"), "Inactive: wear the helm and plate")
    eq(why("powerup", "generous_tithe", "black_powder_revolver"), "Inactive: needs the Halberd in hand"); eq(why("powerup", "generous_tithe", "halberd"), nil)
    eq(CardText.Describe("passive", "wolfgang", 0).body, "Kills and a heavy backpack (60 items) give up to +60% damage, but only +30% at 50% hunger or less, and make you up to 15% slower. Kills fade after 6 seconds. Badly hurt: werewolf form. You take 20% less from blunt.")
    eq(CardText.Describe("passive", "wurt", 0).body, "Every 10 kills heal you and teammates nearby for 10. Your chest plate and helm stop 25% of the damage you take. You take 20% less from arcane, 20% more from fire.")
    eq(why("gear", "cleaning_oil", "halberd"), "Inactive: needs a Gun weapon"); eq(why("gear", "cleaning_oil", "hook_gun"), nil); eq(why("gear", "honed_edge", "halberd"), nil)
    eq(why("powerup", "unnecessary_spin", "crossbow"), "Inactive: needs a Sword weapon"); eq(why("powerup", "commitment_issues", "crossbow"), nil)
    eq(why("powerup", "bonus_bullets", "halberd"), "Inactive: needs a Gun weapon"); eq(why("powerup", "bonus_bullets", "hook_gun"), nil)
    eq(why("passive", "werewolf", "sledgehammer", true), "Waits for a hit at night, below 25% health"); eq(why("passive", "werewolf", "sledgehammer", false), nil)
    eq(why("gear", "armour_padding", "halberd"), nil)
    eq(why("powerup", "best_friend_bracelets", "halberd", true), "Inactive: no teammate has it")
    eq(CardText.Unpack(CardText.Pack({ { kind = "powerup", id = "best_friend_bracelets", owned = 2, inactive = true } }))[1].inactive, true)
end)

test("pads: a piece looks damaged below half of its health, broken when destroyed, and whole again after dawn", function()
    for kind, looks in pairs({ WALL = { "full", "hurt", "broken" }, GATE = { "gate", "gate", "broken" }, TOWER = { "ballista", "ballista", "ruins" } }) do
        local e = NewEntity(0, 0)
        local bp = Pad(e)
        bp:Setup(1, kind, "ballista", 2)
        local function look(i) return (bp.pieces[i or 1].AnimState.now.PlayAnimation:gsub("_%d$", "")) end
        eq(look(), looks[1])
        bp:TakeDamage(bp.max_hp * 0.4); eq(look(), looks[1]); eq(bp:IsHurt(), false)
        bp:TakeDamage(bp.max_hp * 0.2); eq(look(), looks[2]); eq(bp:IsHurt(), true)
        eq(look(2), "hurt")
        bp:OnDawn(); eq(look(), looks[1]); eq(look(2), kind == "GATE" and "post" or "full")
        bp:TakeDamage(99999); eq(look(), looks[3])
        bp:OnDawn(); eq(look(), looks[1])
    end
end)

test("fort view: each piece shows the side the camera sees, in every direction", function()
    local FortView = require("fort_view")
    for heading = -315, 405, 45 do
        for _, rot in ipairs({ 0, 90, 180, 270 }) do
            local h, r = math.rad(heading), math.rad(rot)
            local ax, az = math.cos(r), -math.sin(r) -- where the wall runs in the world
            -- The camera's own axes: FollowCamera:GetRightVec and GetDownVec
            local right, down = -ax * math.sin(h) + az * math.cos(h), ax * math.cos(h) + az * math.sin(h)
            local drawn = math.rad(FortView.Index(rot, 8, heading) * 45)
            eq(math.abs(right - math.cos(drawn)) < 0.01 and math.abs(down - math.sin(drawn)) < 0.01, true)
            eq(FortView.Index(rot, 4, heading), FortView.Index(rot + 180, 4, heading)) -- walls: the same from both sides
        end
    end
    eq(FortView.Index(0, 8, 45 + 20), FortView.Index(0, 8, 45)); eq(FortView.Index(0, 8, 45 + 25), FortView.Index(0, 8, 90)) -- changes halfway
end)

test("fort view: turning the camera turns the whole fort, and only then", function()
    local FortView, old = require("fort_view"), TheCamera
    local e, heading = NewEntity(0, 0), 45
    local bp = Pad(e)
    bp:Setup(1, "WALL", "", 1)
    TheCamera = { GetHeading = function() return heading end }
    FortView.Update(1)
    local first = bp.pieces[1].AnimState.now.PlayAnimation
    bp.pieces[1].AnimState.now.PlayAnimation = "untouched"
    FortView.Update(1); eq(bp.pieces[1].AnimState.now.PlayAnimation, "untouched")
    heading = 90
    FortView.Update(1); eq(bp.pieces[1].AnimState.now.PlayAnimation ~= first and bp.pieces[1].AnimState.now.PlayAnimation:match("^full_%d$") ~= nil, true)
    bp.is_open = true; bp.pad_type = "GATE"; bp.pieces = nil
    bp:RefreshVisuals(); eq(bp.pieces[1].AnimState.now.PlayAnimation:match("^open_%d$") ~= nil, true)
    TheCamera = old; FortView.heading = 45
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
    local order = require("widgets/st_lobby").Order({ "wilson", "wendy", "willow", "wolfgang", "wx78", "wurt", "winona", "random" })
    eq(table.concat(order, " "), "wilson willow wolfgang wurt winona wendy wx78")
end)

test("character selection: our own title, text and starting weapon, and nothing of DST's starting items or sanity", function()
    local Lobby, CHARACTERS = require("widgets/st_lobby"), require("defs/characters")
    local function Piece()
        return {
            shown = true, Hide = function(self) self.shown = false end, GetPosition = function() return { x = 100, y = 25 } end, SetPosition = function(self, x, y) self.x, self.y = x, y end,
            SetString = function(self, s) self.text = s end, SetMultilineTruncatedString = function(self, s) self.text = s end, GetRegionSize = function() return 300, 100 end,
        }
    end
    local root = { _perks_left = -175, _perks_top = -80, SetPortrait = function(self, who) self.currentcharacter = who; self.perks.text = "DST's" end }
    for _, name in ipairs({ "inv", "perks", "perks_title", "sanity_status", "health_status", "hunger_status", "survivability", "survivability_title" }) do root[name] = Piece() end
    root.currentcharacter = "wurt"
    Lobby.PatchDetails(root)
    eq(root.inv.shown, false); eq(root.sanity_status.shown, false); eq(root.survivability_title.text, "Starts with")
    eq(root.survivability.text, "Halberd"); eq(root.perks_title.text, "The Merm Paladin") -- also for the one who was already shown
    for who, def in pairs(CHARACTERS) do
        root:SetPortrait(who)
        eq(root.perks_title.text, def.lobby_title); eq(#def.lobby_text, 4)
        eq(root.perks.text, "*" .. table.concat(def.lobby_text, "\n*")); eq(root.perks.y, -145) -- right below the title
        for _, line in ipairs(def.lobby_text) do assert(#line <= 100, who .. ": " .. line) end -- two rows at most
    end
    root:SetPortrait("wendy"); eq(root.perks.text, "DST's")
    Lobby.PatchDetails({}) -- a screen of DST's without these parts
end)

test("the screen says it is ready until the server answers, because DST loses the first messages", function()
    local sent, known, tick, stopped = 0, nil, nil, false
    require("say_ready")({ DoPeriodicTask = function(_, every, fn) eq(every, 1); tick = fn; return { Cancel = function() stopped = true end } end },
        function() sent = sent + 1 end, function() return known end)
    eq(sent, 1) -- at once: this one is usually lost
    tick(); tick(); eq(sent, 3); eq(stopped, false)
    known = true
    tick(); eq(sent, 3); eq(stopped, true)
end)

test("extra cards: one in twenty heals, one in ten brings materials, in the place of a random card; big stacks come later", function()
    local Draft, seed = require("draft"), 1
    local function random() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end
    local heal, supply, place = 0, 0, {}
    local gems = 0
    for _ = 1, 20000 do
        local cards = Draft.AddExtras({ { kind = "weapon" }, { kind = "powerup" }, { kind = "powerup" } }, 1, 50, random)
        eq(#cards, 3)
        for i, c in ipairs(cards) do
            if c.kind == "heal" then heal, place[i] = heal + 1, true end
            if c.kind == "gems" then gems = gems + 1 end
            if c.kind == "supply" then
                supply = supply + 1
                if c.amount < 10 or c.amount > 50 or c.amount % 5 ~= 0 then error(c.amount) end
            end
        end
    end
    eq(math.abs(heal / 20000 - 0.05) < 0.005, true); eq(math.abs(supply / 20000 - 0.1) < 0.007, true); eq(#place, 3)
    eq(math.abs(gems / 20000 - 0.05) < 0.005, true)
    for _ = 1, 2000 do for _, c in ipairs(Draft.AddExtras({ {}, {}, {} }, 1, 3)) do eq(c.kind ~= "gems", true) end end -- not worth a card
    local function mean(wave) local sum = 0; for i = 0, 999 do sum = sum + Draft.SupplySize(wave, i / 1000) end return sum / 1000 end
    eq(mean(1) < 21, true); eq(mean(5) > mean(1), true); eq(mean(11) > 29.9, true); eq(mean(30), mean(11))
    eq(Draft.SupplySize(1, 0), 10); eq(Draft.SupplySize(1, 0.999), 50)
    local card = CardText.Describe(CardText.Unpack(CardText.Pack({ { kind = "supply", id = "rocks", owned = 25 } }))[1].kind, "rocks", 25)
    eq(card.title, "25 rocks"); eq(card.icon, "rocks")
    eq(CardText.Describe("heal", "heal_card", 0).body, "Brings you back to full health and fills your stomach.")
end)

test("spikes: 13.5 damage every 4 seconds; from the second copy on every 5 seconds", function()
    local Fort = require("fort_upgrades")
    local p = NewEntity(0, 0)
    p.components.proc_engine = require("components/proc_engine")(p)
    AllPlayers = { p }
    for copies, seconds in ipairs({ 4, 5, 5 }) do
        p.components.proc_engine:AddPowerup("pop_up_spikes")
        eq(Fort.SpikeSeconds(), seconds)
        local want = string.format("Every %d seconds, spikes shoot out of gates and walls and deal %s damage to enemies close by.", seconds, ({ "13.5", "27", "54" })[copies])
        eq(CardText.Describe("powerup", "pop_up_spikes", copies - 1).body, want)
    end
end)

test("cards: every text fits its box", function()
    local function fits(card, id) if card and #card.body > 220 then error(id .. ": " .. #card.body .. " letters") end end
    for id in pairs(require("defs/weapons").WEAPONS) do fits(CardText.Describe("weapon", id, 1), id) end
    for id in pairs(require("defs/powerups")) do fits(CardText.Describe("powerup", id, 1), id) end
    for id in pairs(require("defs/gear").GEAR) do fits(CardText.Describe("gear", id, 0), id) end
    for id in pairs(require("defs/characters")) do fits(CardText.Describe("passive", id, 1), id) end
    fits(CardText.Describe("passive", "werewolf", 1), "werewolf")
end)
