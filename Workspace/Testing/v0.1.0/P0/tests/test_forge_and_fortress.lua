local GEAR_DATA = require("defs/gear")
local PAD_DATA = require("defs/pads")
local POWERUPS = require("defs/powerups")
local CardText = require("draft_card_text")
local Materials = require("materials")
local WeaponPose = require("weapon_pose")
local WEAPONS = require("defs/weapons").WEAPONS
local WeaponWork = require("weapon_work")
local AutoAttacker = require("components/auto_attacker")
local BastionBeard = require("components/bastion_beard")
local BastionBerserk = require("components/bastion_berserk")
local BastionGear = require("components/bastion_gear")
local BastionRespawn = require("components/bastion_respawn")
local BastionUnlocks = require("components/bastion_unlocks")
local ProcEngine = require("components/proc_engine")
local Pad = require("components/bastion_pad")

local function crafter(items)
    local p = NewEntity(0, 0)
    GivePack(p, items)
    p.components.proc_engine = ProcEngine(p)
    p.components.health = {
        maxhealth = 150, currenthealth = 100, IsDead = function() return false end,
        SetMaxHealth = function(self, n) self.maxhealth, self.currenthealth = n, n end,
        SetCurrentHealth = function(self, n) self.currenthealth = n end,
        GetPercent = function(self) return self.currenthealth / self.maxhealth end,
        ForceUpdateHUD = function() end,
        DoDelta = function(self, d) self.currenthealth = math.min(self.maxhealth, self.currenthealth + d) end,
    }
    p.components.bastion_gear = BastionGear(p)
    return p, p.components.bastion_gear
end

local function plenty()
    local items = {}
    for _, item in ipairs(Materials.ORDER) do items[item] = 1000 end
    return items
end

test("forge: every item has a card at every level, and every price uses known materials", function()
    local known, listed = {}, {}
    for _, item in ipairs(Materials.ORDER) do known[item] = true end
    for _, id in ipairs(GEAR_DATA.ORDER) do listed[id] = true end
    for id, def in pairs(GEAR_DATA.GEAR) do
        eq(listed[id], true)
        for level = 0, def.levels or 0 do
            local c = CardText.Describe("gear", id, level)
            for _, field in ipairs({ "icon", "title", "tag", "colour", "body", "status" }) do
                if c[field] == nil then error(id .. " has no " .. field) end
            end
        end
        for _, cost in ipairs(def.costs) do
            for item in pairs(cost) do eq(known[item], true) end
        end
    end
end)

test("pickles: every copy adds 15% of the first health and heals fully, the third counts double, and the dead stay dead", function()
    local p = crafter({})
    local procs, health = p.components.proc_engine, p.components.health
    p.prefab = "wolfgang"; health.maxhealth, health.currenthealth = 250, 40
    procs:AddPowerup("brine_pickled_cucumbers", 1); eq(health.maxhealth, 288); eq(health.currenthealth, 288) -- 37.5 more
    health.currenthealth = 10
    procs:AddPowerup("brine_pickled_cucumbers", 1); eq(health.maxhealth, 325); eq(health.currenthealth, 325)
    procs:AddPowerup("brine_pickled_cucumbers", 1); eq(health.maxhealth, 400)                                  -- works like 4
    health.maxhealth = health.maxhealth + 25                                                                   -- from the Forge or a beard
    procs:AddPowerup("brine_pickled_cucumbers", 1); eq(health.maxhealth, 463)                                  -- 5 x 37.5 and the 25
    health.currenthealth, health.IsDead = 0, function() return true end
    procs:AddPowerup("brine_pickled_cucumbers", 1); eq(health.maxhealth, 500); eq(health.currenthealth, 0)
    -- All at once, as when a saved game is loaded
    local q = crafter({})
    q.prefab = "wolfgang"; q.components.health.maxhealth = 250
    q.components.proc_engine:AddPowerup("brine_pickled_cucumbers", 5); eq(q.components.health.maxhealth, 475)
    eq(CardText.Describe("powerup", "brine_pickled_cucumbers", 0).body, "+15% maximum health, counted from what you started with. Also heals you completely right now.")
end)

test("forge: crafting takes materials, and refuses without them", function()
    local _, gear = crafter({ log = 5, cutgrass = 4 })
    eq(gear:Craft("armour_padding"), true)
    eq(gear:GetLevel("armour_padding"), 1)
    eq(TheWorld.components.bastion_storage.counts.log, 1)
    local ok, msg = gear:Craft("armour_padding")
    eq(ok, false)
    eq(msg, "We still need 7 logs, 6 rocks.")
    eq(gear:GetLevel("armour_padding"), 1)
    eq((gear:Craft("no_such_thing")), false)
end)

test("forge: the salve takes grass from storage, and fruits or mushrooms from whoever makes it, the worst first", function()
    local p, gear = crafter({ cutgrass = 4 })
    local health, items, stored = p.components.health, { berries = 2, red_cap = 1, berries_cooked = 5 }, TheWorld.components.bastion_storage.counts
    eq(require("materials").Text(GEAR_DATA.GEAR.healing_salve.costs[1]), "3 grass, 2 fruits or mushrooms")
    p.components.inventory.items = { berries_cooked = 5, carrot = 3 }
    local _, msg = gear:Craft("healing_salve"); eq(msg, "I must carry 2 more fruits or mushrooms.")
    p.components.inventory.items = items
    local before = health.currenthealth
    eq((gear:Craft("healing_salve")), true); eq(health.currenthealth, before + 40)
    eq(items.red_cap, 0); eq(items.berries, 1); eq(items.berries_cooked, 5); eq(stored.cutgrass, 1)
    _, msg = gear:Craft("healing_salve"); eq(msg, "We still need 2 grass. I must carry 1 more fruit or mushroom.")
    eq(items.berries, 1); eq(stored.cutgrass, 1) -- nothing is taken when something is missing
end)

test("forge: armour, health, damage and speed do what their cards say, and stop at the top level", function()
    local p, gear = crafter(plenty())
    local procs, health = p.components.proc_engine, p.components.health
    gear:Craft("armour_padding")
    eq(CardText.Describe("gear", "armour_padding", 0).body, "You take 20% less damage.")
    eq(procs:DamageTaken(100), 80)
    gear:Craft("stone_helmet")
    eq(health.maxhealth, 175); eq(health.currenthealth, 125) -- not a free full heal
    gear:Craft("honed_edge"); eq(procs.might_bonus, 0.10)
    gear:Craft("quickdraw_rig"); eq(procs.attack_speed_bonus, 0.10)
    p.components.inventory.items = { berries = 2 }
    gear:Craft("healing_salve"); eq(health.currenthealth, 165)
    gear:Craft("armour_padding"); gear:Craft("armour_padding")
    eq((gear:Craft("armour_padding")), false)
    eq(gear:GetLevel("armour_padding"), 3)
    eq(CardText.Describe("gear", "armour_padding", 3).status, "Fully upgraded")
end)

test("forge: bought armour is put on if the slot is free, and nobody buys the same thing twice", function()
    local p, gear = crafter(plenty())
    local inv = p.components.inventory
    eq(gear:Craft("log_suit"), true); eq(inv.worn.body.prefab, "armorwood")
    eq(gear:Craft("marble_suit"), true); eq(inv.worn.body.prefab, "armorwood"); eq(inv.given[1].prefab, "armormarble")
    local rocks = TheWorld.components.bastion_storage.counts.rocks
    for _, id in ipairs({ "log_suit", "marble_suit" }) do
        local ok, msg = gear:Craft(id)
        eq(ok, false); eq(msg, "I already have one.")
    end
    eq(TheWorld.components.bastion_storage.counts.rocks, rocks)
    eq(CardText.Describe("gear", "marble_suit", 0).body, "Wear it on your body to take 29% less damage. You walk 15% slower. It never breaks. Also 20% less from blade and piercing, 15% more from blunt.")
end)

test("unlocks: gathering the set unlocks a powerup, and using the items later does not lock it again", function()
    local p = NewEntity(0, 0)
    p.components.inventory = NewInventory({ cutgrass = 5, rocks = 2 })
    local u = BastionUnlocks(p)
    local changed, new = u:Check()
    eq(changed, true); eq(#new, 0)
    eq(u:IsUnlocked("weaponized_wet_goop"), false)
    eq(u:IsUnlocked("beefalo_boot"), true) -- has no requirement
    p.components.inventory.items = { berries = 4 }
    changed, new = u:Check()
    eq(new[1], POWERUPS.weaponized_wet_goop.name)
    p.components.inventory.items = {}
    changed, new = u:Check()
    eq(changed, false); eq(#new, 0)
    eq(u:IsUnlocked("weaponized_wet_goop"), true)
    local seen = CardText.UnpackCounts(CardText.PackCounts(u.best))
    eq(CardText.IsLocked("weaponized_wet_goop", seen), false)
    eq(CardText.IsLocked("spontaneous_muffin", seen), true)
    eq(Materials.Progress(POWERUPS.weaponized_wet_goop.unlock, { cutgrass = 9, rocks = 1 }), "1/2 rocks, 5/5 grass, 0/4 berries")
end)

test("fortress: 4 gates, 8 walls and a tower in each corner; unbuilt walls and gates are rubble", function()
    local count, corners = {}, {}
    for _, def in ipairs(PAD_DATA.FORTRESS.pads) do
        count[def.type] = (count[def.type] or 0) + 1
        if def.type == "TOWER" then corners[def.dx .. "," .. def.dz] = def.branch end
        local e = NewEntity(0, 0)
        local bp = Pad(e)
        bp:Setup(1, def.type, def.branch, 0)
        eq(bp.max_hp, 0)
        if def.type == "WALL" or def.type == "GATE" then eq(bp.pieces[1].AnimState.now.PlayAnimation:match("^broken_") ~= nil, true) end
    end
    eq(count.GATE, 4); eq(count.WALL, 8); eq(count.TOWER, 4)
    for _, c in ipairs({ "11,11", "11,-11", "-11,11", "-11,-11" }) do eq(corners[c] ~= nil, true) end
end)

test("pad hint: says what [U] does, the price, and what is missing", function()
    local bp = Pad(NewEntity(0, 0))
    bp:Setup(1, "WALL", nil, 0)
    eq(bp:GetHint(GivePack(NewEntity(0, 0), { cutgrass = 1 }), 0), "[U] Repair hay wall: 4 grass (missing 3 grass)")
    eq(bp:GetHint(GivePack(NewEntity(0, 0), { cutgrass = 4 }), 0), "[U] Repair hay wall: 4 grass")
    bp:Setup(1, "WALL", nil, 1)
    eq(bp:GetHint(GivePack(NewEntity(0, 0), { log = 4 }), 0), "[U] Upgrade to wooden wall: 4 logs")
    bp:Setup(1, "GATE", nil, 2)
    eq(bp:GetHint(GivePack(NewEntity(0, 0), { rocks = 10 }), 3), "[U] Upgrade to stone gate: 10 rocks, 3 gold")
    bp:Setup(1, "TOWER", "bombard", 0)
    eq(bp:GetHint(GivePack(NewEntity(0, 0), plenty()), 0), "[U] Build Bombard Cannon: 4 logs, 8 grass")
    bp:Setup(1, "WALL", nil, 3)
    eq(bp:GetHint(GivePack(NewEntity(0, 0)), 0), "Stone wall is fully upgraded.")
end)

test("pose: standing still plays the weapon's attack; walking, or an attack in progress, does not", function()
    for id in pairs(WEAPONS) do eq(WeaponPose.POSES[id] ~= nil, true) end
    local p = NewEntity(0, 0)
    local moving, attacking, state, anims = false, false, nil, nil
    p.components.locomotor = { WantsToMoveForward = function() return moving end }
    p.sg = {
        HasStateTag = function(_, tag) return tag == "idle" or attacking end,
        GoToState = function(_, s, a) state, anims = s, a end,
    }
    WeaponPose.Attack(p, "hunters_longbow", 5, 0)
    eq(state, WeaponPose.STATE); eq(anims[1], "slingshot")
    -- The bow is drawn first, then the string goes back; only the gun hides the cheeks
    local calls, made, real_state = {}, nil, State
    State = function(t) return t end
    local real_frames, real_handler = FRAMES, EventHandler
    FRAMES, EventHandler = 1 / 30, function() end
    made = WeaponPose.MakeState()
    local function Note(name) return function(_, v) calls[#calls + 1] = name .. tostring(v) end end
    local who = { sg = { statemem = {}, SetTimeout = function(_, t) calls[#calls + 1] = string.format("wait%.1f", t / FRAMES) end },
        components = { locomotor = { StopMoving = function() end } },
        AnimState = { PlayAnimation = Note("play "), PushAnimation = Note("push "), SetFrame = Note("frame "), HideSymbol = Note("hide "), ShowSymbol = Note("show ") } }
    made.onenter(who, anims); made.ontimeout(who); made.onexit(who)
    eq(table.concat(calls, ","), "play slingshot,frame 2,wait3.0,frame 11,show cheeks")
    calls = {}
    made.onenter(who, WeaponPose.POSES.flintlock_repeater.anims)
    eq(table.concat(calls, ","), "play dart,hide cheeks")
    State, FRAMES, EventHandler = real_state, real_frames, real_handler
    state, moving = nil, true
    WeaponPose.Attack(p, "hunters_longbow", 5, 0)
    eq(state, nil)
    moving, attacking = false, true
    WeaponPose.Attack(p, "iron_broadsword", 5, 0)
    eq(state, nil)
end)

test("weapons: the starter is held, later ones wait, none of them is an item, and a tool in the free hand changes nothing", function()
    local p, fired = GivePack(NewEntity(0, 0)), {}
    local inv, attacker = p.components.inventory, AutoAttacker(p)
    attacker.FireWeapon = function(_, slot) fired[#fired + 1] = slot.id; return true end
    attacker:AddWeapon("iron_broadsword"); attacker:AddWeapon("ember_staff")
    eq(attacker.held, "iron_broadsword"); eq(#inv.given, 0); eq(inv.hands, nil)
    attacker:OnUpdate(1)
    eq(#fired, 1); eq(fired[1], "iron_broadsword")
    inv.hands = SpawnPrefab("pickaxe")
    attacker:OnUpdate(2)
    eq(fired[2], "iron_broadsword")
    eq(attacker:HoldWeapon("halberd"), false); eq(attacker:HoldWeapon("iron_broadsword"), false)
    eq(attacker:HoldWeapon("ember_staff"), true)
    attacker:OnUpdate(0.1)
    eq(fired[3], "ember_staff")
    p.components.health = { IsDead = function() return true end }
    eq(attacker:HoldWeapon("iron_broadsword"), false)
end)

test("weapons: the hand shows the weapon, and the tool only while it works", function()
    local p, working = GivePack(NewEntity(0, 0)), false
    p.components.inventory.hands = SpawnPrefab("axe")
    p.sg = { HasStateTag = function(_, tag) return working and tag == "chopping" end }
    local shown
    p.AnimState.OverrideSymbol = function(_, _, build) shown = build end
    WeaponPose.Show(p, "halberd"); eq(shown, "st_halberd")
    working = true
    WeaponPose.Show(p, "halberd"); eq(shown, "swap_axe")
    p.components.inventory.hands = nil
    WeaponPose.Show(p, "halberd"); eq(shown, "st_halberd")
end)

test("attack speed: levels of the sledgehammer, halberd and broadsword, jellybeans and the war horn all make attacks faster", function()
    for id, faster in pairs({ sledgehammer = 0.35, halberd = 0.25, iron_broadsword = 0.15 }) do
        local d = WEAPONS[id]
        eq(CardText.WeaponTime(d, 1), d.base_cd)
        eq(CardText.WeaponTime(d, 2), d.base_cd / (1 + faster)); eq(CardText.WeaponTime(d, 3), d.base_cd / (1 + faster * 2))
        eq(CardText.WeaponTime(d, 3, 100), d.min_cd)
    end
    eq(CardText.WeaponTime(WEAPONS.ham_bat, 3), WEAPONS.ham_bat.base_cd)
    local card = CardText.Describe("weapon", "halberd", 1)
    eq(card.body:find("47 damage every 1.28s", 1, true) ~= nil, true); eq(card.status, "Level 1 to 2 (was 40 every 1.60s)")

    local now, real = 0, GetTime
    GetTime = function() return now end
    local procs = ProcEngine(NewEntity(0, 0))
    eq(procs:GetAttackSpeedBonus(), 0)
    procs:AddPowerup("overcaffeinated_jellybeans", 2)
    eq(procs:GetAttackSpeedBonus(), 0.2)
    procs.powerups = {}
    procs:AddPowerup("impatient_war_horn")
    for _ = 1, 9 do
        local mob, hp = NewEntity(1, 0), 1
        mob.components.health = { IsDead = function() return hp <= 0 end, DoDelta = function(_, d) hp = hp + d end }
        procs:DealDamage(mob, { base_damage = 100 })
    end
    eq(procs:GetAttackSpeedBonus(), 0.5) -- five kills count
    now = 3.9; eq(procs:GetAttackSpeedBonus(), 0.5)
    now = 4; eq(procs:GetAttackSpeedBonus(), 0)
    procs:AddFrenzy(); eq(procs:GetAttackSpeedBonus(), 0.1) -- starts again
    GetTime = real
end)

test("weapons at work: the halberd chops and the sledgehammer mines like the tool, and twice as fast together with it", function()
    for _, t in ipairs({ { "halberd", "CHOP", "axe" }, { "sledgehammer", "MINE", "pickaxe" } }) do
        local id, action, tool = t[1], t[2], t[3]
        local p, power = GivePack(NewEntity(0, 0)), {}
        p.components.workmultiplier = { AddMultiplier = function(_, a, m) power[a] = m end }
        local attacker = AutoAttacker(p)
        p.components.auto_attacker = attacker
        attacker:AddWeapon(id); attacker:AddWeapon("iron_broadsword")
        local target, other, actions = { HasTag = function(_, tag) return tag == action .. "_workable" end }, { HasTag = function() return false end }, {}
        eq(WeaponWork.Job(p).action, action); eq(power[action], 1); eq(power[action == "CHOP" and "MINE" or "CHOP"], 1)
        WeaponWork.SceneAction(target, p, actions, false); eq(actions[1], ACTIONS[action])
        WeaponWork.SceneAction(target, p, actions, true); WeaponWork.SceneAction(other, p, actions, false); eq(#actions, 1)
        p.components.inventory.hands = SpawnPrefab(tool)
        attacker:RefreshHeld(); eq(power[action], 2); eq(WeaponWork.Job(p), nil)
        attacker:HoldWeapon("iron_broadsword"); eq(power[action], 1)
        p.components.inventory.hands = nil
        eq(WeaponWork.Job(p), nil)
        -- A client only knows what the server sent
        local client = NewEntity(0, 0)
        client._bastion_build = { { kind = "weapon", id = "iron_broadsword", inactive = true }, { kind = "weapon", id = id } }
        eq(WeaponWork.Job(client).action, action)
        client._bastion_build[1].inactive, client._bastion_build[2].inactive = false, true
        eq(WeaponWork.Job(client), nil)
    end
end)

-- A player at 0,0 and enemies at the given places. hits[i]: the damage each attack dealt to enemy i.
local function Range(id, places)
    local p, mobs, shots = GivePack(NewEntity(0, 0)), {}, {}
    for i, at in ipairs(places) do mobs[i] = NewEntity(at[1], at[2]); mobs[i].hits = {}; mobs[i].components.health = NewHealth(); mobs[i].HasTag = function() return false end end
    local grid = {}
    function grid:QueryRadius(x, z, r)
        local found = {}
        for _, m in ipairs(mobs) do
            local mx, _, mz = m.Transform:GetWorldPosition()
            if (mx - x) ^ 2 + (mz - z) ^ 2 <= r * r then found[#found + 1] = m end
        end
        return found
    end
    function grid:FindNearest() return mobs[1] end
    TheWorld.components.spatial_grid = grid
    function TheWorld:QueueBastionAttack(fx, _, _, x, z) shots[#shots + 1] = { id = fx, x = x, z = z } end
    local procs = ProcEngine(p)
    p.components.proc_engine = procs
    function procs:DealDamage(target, opts) target.hits[#target.hits + 1] = opts.base_damage end
    local attacker = AutoAttacker(p)
    attacker.random = function() return 1 end -- no jams
    if id then attacker:AddWeapon(id) end
    return p, mobs, shots, attacker, procs
end

test("guns: one shot in ten jams them, cleaning oil makes it less, and other weapons never jam", function()
    local p, mobs, shots, attacker, procs = Range("black_powder_revolver", { { 5, 0 } })
    local function has(text, part) if not string.find(text, part, 1, true) then error(text) end end
    local roll, slot = 0.1999, attacker.slots[1] -- the revolver jams twice as often as other guns
    attacker.random = function() return roll end
    local function wait() return string.format("%.3f", slot.cooldown) end
    attacker:OnUpdate(1)
    eq(#mobs[1].hits, 0); eq(shots[1].id, "gun_jam"); eq(#shots, 1); eq(wait(), "2.550") -- the normal wait and two seconds more
    roll = 0.2
    attacker:OnUpdate(3); eq(#mobs[1].hits, 1); eq(wait(), "0.550")
    local gear = require("components/bastion_gear")(p)
    for level, jams in ipairs({ 0.09, 0.08, 0.07 }) do
        gear:Apply(require("defs/gear").GEAR.cleaning_oil)
        local hits = #mobs[1].hits
        roll = jams + 0.1001; attacker:OnUpdate(3); eq(#mobs[1].hits, hits + 1)
        roll = jams + 0.0999; attacker:OnUpdate(3); eq(#mobs[1].hits, hits + 1)
        has(CardText.Describe("gear", "cleaning_oil", level - 1).body, string.format("%d%% of shots instead of 10%%", jams * 100 + 0.5))
    end
    for _, id in ipairs({ "halberd", "crossbow", "fire_brigade_whistle" }) do
        local _, others, _, arms = Range(id, { { 3, 0 } })
        arms.random = function() return 0 end
        arms:FireWeapon(arms.slots[1]); eq(#others[1].hits, 1)
    end
end)

test("the Flintlock's bullets go through two enemies in a line, the revolver's stop at the first", function()
    for id, want in pairs({ flintlock_repeater = { 1, 1, 0, 0, 0 }, black_powder_revolver = { 1, 0, 0, 0, 0 } }) do
        local _, mobs, shots, attacker = Range(id, { { 3, 0 }, { 5, 0 }, { 7, 1 }, { 9, 0 }, { 5, 4 } })
        attacker:FireWeapon(attacker.slots[1])
        for i, hits in ipairs(want) do eq(#mobs[i].hits, hits) end
        eq(shots[1].x, id == "flintlock_repeater" and 5 or 3) -- where the shot ends
    end
end)

test("extra bullets slow every gun down, the Black Powder Revolver more than the others", function()
    local function has(text, part) if not string.find(text, part, 1, true) then error(text) end end
    for id, waits in pairs({ black_powder_revolver = { 0.55, 0.825, 0.9625, 1.1, 1.2375 }, flintlock_repeater = { 1.5, 1.8, 1.95, 2.1, 2.25 }, hook_gun = { 4, 4.8, 5.2, 5.6, 6 } }) do
        local _, _, _, attacker, procs = Range(id, { { 5, 0 } })
        for copies, want in ipairs(waits) do
            eq(string.format("%.4f", attacker:WaitAfter(attacker.slots[1])), string.format("%.4f", want))
            procs:AddPowerup("bonus_bullets")
        end
    end
    has(CardText.Describe("powerup", "bonus_bullets", 0).body, "fire 20% slower, the revolver 50%"); has(CardText.Describe("powerup", "bonus_bullets", 3).body, "fire 50% slower, the revolver 125%")
end)

test("extra bullets: each one adds 1% to the chance of a jam, for every gun", function()
    for id, base in pairs({ flintlock_repeater = 0.10, black_powder_revolver = 0.20, hook_gun = 0.10 }) do
        local _, _, _, attacker, procs = Range(id, { { 5, 0 } })
        local def = require("defs/weapons").WEAPONS[id]
        for _, more in ipairs({ 0, 0.02, 0.03, 0.04, 0.05, 0.05 }) do
            eq(string.format("%.4f", attacker:JamChance(def)), string.format("%.4f", base + more))
            procs:AddPowerup("bonus_bullets")
        end
    end
    eq(CardText.Describe("powerup", "bonus_bullets", 0).body:find("20% of the damage and adds 1%", 1, true) ~= nil, true)
end)

test("guns: half damage next to the shooter, more with distance, all of it at full range; other weapons do not care", function()
    local WEAPONS, guns = require("defs/weapons").WEAPONS, 0
    local steps = { { 0, 0.5 }, { 0.199, 0.5 }, { 0.201, 0.75 }, { 0.499, 0.75 }, { 0.501, 0.85 }, { 0.749, 0.85 }, { 0.75, 0.85 }, { 0.8, 0.88 }, { 0.875, 0.925 }, { 0.95, 0.97 }, { 1, 1 }, { 1.3, 1 } }
    for id, def in pairs(WEAPONS) do
        if def.school == "Gun" then guns = guns + 1 end
        for _, s in ipairs(steps) do
            local _, mobs, _, attacker = Range(id, { { 0, def.range * s[1] } })
            attacker:Hit(mobs[1], def, 100)
            eq(string.format("%.3f", mobs[1].hits[1]), string.format("%.3f", def.school == "Gun" and 100 * s[2] or 100))
        end
        local _, mobs, _, attacker = Range(id, { { def.range * 0.6, 0 } }) -- on top of the Keep it reaches further, the zones stay
        local raised = setmetatable({ range = def.range * 1.3 }, { __index = def })
        attacker:Hit(mobs[1], raised, 100); eq(string.format("%.3f", mobs[1].hits[1]), def.school == "Gun" and "85.000" or "100.000")
    end
    eq(guns >= 3, true)
    -- Every enemy counts with its own distance: along a bullet, and in a blast
    local _, mobs, _, attacker = Range("flintlock_repeater", { { 2, 0 }, { 5, 0 }, { 9, 0 } })
    attacker:FireWeapon(attacker.slots[1])
    for i, share in ipairs({ 0.5, 0.75 }) do eq(mobs[i].hits[1], 26 * share) end
    _, mobs, _, attacker = Range("hook_gun", { { 1.5, 0 }, { 3, 0 }, { 5, 0 } })
    attacker:FireWeapon(attacker.slots[1])
    for i, share in ipairs({ 0.5, 0.75, 0.85 }) do eq(mobs[i].hits[1], 180 * share) end
    eq(CardText.Describe("weapon", "hook_gun", 0).body:find("50% weaker at close range", 1, true) ~= nil, true)
    eq(CardText.Describe("weapon", "crossbow", 0).body:find("close range", 1, true), nil)
end)

test("extra bullets: each one takes 10% off what guns deal to bosses, the first bullet too; staffs and other monsters do not care", function()
    for id, def in pairs(require("defs/weapons").WEAPONS) do
        for who, boss in pairs({ butcher_mole = true, epic = true, clockwork_knight = false, swarmer = false }) do
            local _, mobs, _, attacker, procs = Range(id, { { def.range, 0 } })
            if who == "epic" then mobs[1].HasTag = function(_, tag) return tag == "epic" end else mobs[1].components.horde_unit = { id = who } end
            for copies, less in ipairs({ 0, 0.20, 0.30, 0.40, 0.50, 0.50 }) do
                attacker:Hit(mobs[1], def, 100)
                eq(string.format("%.3f", mobs[1].hits[copies]), string.format("%.3f", 100 * (1 - (boss and def.school == "Gun" and less or 0)) * (1 + (boss and def.boss_damage or 0))))
                procs:AddPowerup("bonus_bullets"); procs:AddPowerup("echoing_fire_alarm")
            end
        end
    end
    eq(CardText.Describe("powerup", "bonus_bullets", 0).body:find("Bosses take 20% less", 1, true) ~= nil, true)
    eq(CardText.Describe("powerup", "bonus_bullets", 3).body:find("Bosses take 50% less", 1, true) ~= nil, true)
end)

test("extra bullets: three shots at first, up to six, the extra ones weaker and to both sides", function()
    local _, mobs, shots, attacker, procs = Range("flintlock_repeater", { { 10, 0 }, { 10 * math.cos(math.rad(12)), 10 * math.sin(math.rad(12)) }, { 10 * math.cos(math.rad(12)), -10 * math.sin(math.rad(12)) } })
    attacker:FireWeapon(attacker.slots[1])
    local full = 26 * 0.85 -- ten units away is the middle of its range
    eq(#shots, 1); eq(mobs[1].hits[1], full); eq(#mobs[2].hits, 0)
    procs:AddPowerup("bonus_bullets")
    attacker:FireWeapon(attacker.slots[1])
    eq(#shots, 4); eq(mobs[1].hits[2], full); eq(#mobs[1].hits, 2)
    for i = 2, 3 do eq(string.format("%.6f", mobs[i].hits[1]), string.format("%.6f", full * 0.2)) end
    for copies, want in ipairs({ 3, 4, 5, 6, 6 }) do eq(1 + procs:GetExtraShots("Gun"), want) procs:AddPowerup("bonus_bullets") end
    eq(procs:GetExtraShots("Bow"), 0); eq(procs:GetExtraShots("Magic"), 0); eq(procs:GetExtraShots("Sword"), 0)
end)

test("extra bullets: from the third copy on, one of them can miss, more often with more of them, but never the first", function()
    local function fire(copies, rolls, weapon)
        local a, b = 10 * math.cos(math.rad(12)), 10 * math.sin(math.rad(12))
        if weapon == "hook_gun" then a, b = 5, 0 end
        local _, mobs, shots, attacker, procs = Range(weapon or "flintlock_repeater", { { weapon and 5 or 10, 0 }, { a, b }, { a, -b } })
        procs:AddPowerup("bonus_bullets", copies)
        local k = 1
        attacker.random = function() k = k + 1; return rolls[k - 1] or 0.99 end
        attacker:FireWeapon(attacker.slots[1])
        return #mobs[1].hits, #mobs[2].hits, #mobs[3].hits, #shots
    end
    local function same(want, ...) eq(table.concat({ ... }, " "), want) end
    same("1 1 1 5", fire(3, { 0.99, 0.14 }))         -- the first number is the jam, then the miss, then which one
    same("1 0 1 5", fire(3, { 0.99, 0.1399, 0 }))      -- it is still seen flying
    same("1 1 0 5", fire(3, { 0.99, 0.09, 0.3 }))
    same("1 1 1 5", fire(3, { 0.99, 0.09, 0.99 }))   -- a bullet that would have hit nobody
    same("1 1 1 4", fire(2, { 0.99, 0, 0 }))         -- two copies never miss
    same("1 1 0 6", fire(4, { 0.99, 0.1499, 0.3 }))
    same("1 1 1 6", fire(4, { 0.99, 0.1501, 0.3 }))
    same("4 4 4 5", fire(3, { 0.99, 0, 0 }, "hook_gun")) -- five blasts, one of them without damage
    local function text(copies) return CardText.Describe("powerup", "bonus_bullets", copies).body:match("(%d+)%% of the time one extra shot misses") end
    eq(text(1), nil); eq(text(2), "14"); eq(text(3), "15")
end)

test("extra bullets trigger on-hit skills half as often as the first one; a gun's extra blasts and fireballs too", function()
    local function shares(id, card)
        local _, _, _, attacker, procs = Range(id, { { 5, 0 } })
        local base, out = require("defs/weapons").WEAPONS[id].proc_coeff, {}
        function procs:DealDamage(_, opts) out[#out + 1] = opts.proc_coeff / base end
        procs:AddPowerup(card)
        local Shoot = attacker.ExtraTargets -- all of them at the same enemy
        function attacker:ExtraTargets(...) local t = Shoot(self, ...); for _, at in ipairs(t) do at.x, at.z, at.ux, at.uz = 5, 0, 1, 0 end return t end
        attacker:FireWeapon(attacker.slots[1])
        return table.concat(out, " ")
    end
    eq(shares("flintlock_repeater", "bonus_bullets"), "1 0.5 0.5"); eq(shares("black_powder_revolver", "bonus_bullets"), "1 0.5 0.5")
    eq(shares("hook_gun", "bonus_bullets"), "1 0.5 0.5"); eq(shares("fire_brigade_whistle", "echoing_fire_alarm"), "1 0.5")
end)

test("no fireball flies through an enemy: one behind another is left alone, and the extra one goes to a free one", function()
    local _, mobs, _, attacker, procs = Range("fire_brigade_whistle", { { 4, 0 }, { 8, 0.5 }, { 0, 10 } })
    procs:AddPowerup("echoing_fire_alarm")
    attacker:FireWeapon(attacker.slots[1])
    eq(#mobs[1].hits, 1); eq(#mobs[2].hits, 0); eq(#mobs[3].hits, 1) -- the second stands behind the first
    _, mobs, _, attacker, procs = Range("fire_brigade_whistle", { { 4, 0 }, { 8, 0.5 } })
    procs:AddPowerup("echoing_fire_alarm", 5)
    attacker:FireWeapon(attacker.slots[1])
    eq(#mobs[2].hits, 0); eq(#mobs[1].hits > 1, true) -- nobody else is free: next to the first one
end)

test("extra fireballs: two at first, up to six, each to another enemy; alone, next to the same one", function()
    local _, mobs, shots, attacker, procs = Range("fire_brigade_whistle", { { 5, 0 }, { 0, 9 }, { 0, -11 } })
    procs:AddPowerup("echoing_fire_alarm")
    attacker:FireWeapon(attacker.slots[1])
    eq(#shots, 2); eq(mobs[1].hits[1], 27); eq(mobs[2].hits[1], 27 * 0.4); eq(#mobs[3].hits, 0)
    procs:AddPowerup("echoing_fire_alarm")
    attacker:FireWeapon(attacker.slots[1])
    eq(#shots, 5); eq(#mobs[3].hits, 1)
    procs:AddPowerup("echoing_fire_alarm", 7); eq(1 + procs:GetExtraShots("Magic"), 6)
    _, mobs, shots, attacker, procs = Range("fire_brigade_whistle", { { 5, 0 } })
    procs:AddPowerup("echoing_fire_alarm")
    attacker:FireWeapon(attacker.slots[1])
    eq(#shots, 2); eq(#mobs[1].hits, 2)
end)

test("the sledgehammer and the hook gun hit everything near the target, the crossbow a whole line", function()
    for _, id in ipairs({ "sledgehammer", "hook_gun" }) do
        local _, mobs, _, attacker = Range(id, { { 4, 0 }, { 6, 0 }, { -3, 0 } })
        attacker:FireWeapon(attacker.slots[1])
        eq(#mobs[1].hits, 1); eq(#mobs[2].hits, 1); eq(#mobs[3].hits, 0)
    end
    local _, mobs, _, attacker = Range("crossbow", { { 2, 0 }, { 4, 0 }, { 6, 0 }, { 8, 0 }, { 10, 0 }, { 12, 0 } })
    attacker:FireWeapon(attacker.slots[1])
    eq(#mobs[5].hits, 1); eq(#mobs[6].hits, 0)
end)

test("wall of fire: burns enemies, teammates and the fort on its line just as much, but not its maker, and then goes out", function()
    local Firewall = require("firewall")
    local p, mobs, shots, _, procs = Range("fire_brigade_whistle", { { 8, 0 }, { 8, 4 }, { 8, 9 }, { 4, 0 } })
    eq(Firewall.Try(p, 0, 0, 8, 0, 0), false) -- without the skill
    procs:AddPowerup("unlicensed_firewall")
    eq(Firewall.Try(p, 0, 0, 8, 0, 0.051), false)
    local friend, far, wall = NewEntity(8, -3), NewEntity(3, 0), Pad(NewEntity(8, 2))
    for _, e in ipairs({ friend, far, p }) do e.components.health = NewHealth() end
    AllPlayers = { p, friend, far }
    wall:Setup(1, "GATE", nil, 1); wall.pieces = {}
    local gate = NewEntity(8, 2); gate.components.bastion_pad = wall
    TheWorld.bastion_pads = { gate }
    local burn, stopped
    TheWorld.DoPeriodicTask = function(_, every, fn) eq(every, 1); burn = fn; return { Cancel = function() stopped = true end } end
    local crit = { 0, 1 }
    procs.RollOvercrit = function() return crit[1], crit[2] end
    function procs:DealDamage(target, opts) target.hits[#target.hits + 1] = opts.base_damage * opts.crit[2] end
    eq(Firewall.Try(p, 0, 0, 8, 0, 0.049, 0.5), true) -- 9 units long
    eq(shots[1].id, "unlicensed_firewall_0"); eq(shots[1].x, 8); eq(math.abs(shots[1].z), 4.5)
    local hp = wall.hp
    for _ = 1, 4 do burn() end
    eq(stopped, nil); burn(); eq(stopped, true)
    eq(#mobs[1].hits, 5); eq(mobs[1].hits[1], 25); eq(#mobs[2].hits, 5); eq(#mobs[3].hits, 0); eq(#mobs[4].hits, 0)
    eq(friend.components.health.lost, 125); eq(far.components.health.lost, 0); eq(p.components.health.lost, 0)
    eq(hp - wall.hp, 125 * 1.5) -- hay burns well
    crit, wall.hp = { 1, 2 }, hp -- one roll for all of them
    eq(Firewall.Try(p, 0, 0, 8, 0, 0, 0.5), true); burn()
    eq(mobs[1].hits[6], 50); eq(friend.components.health.lost, 175); eq(hp - wall.hp, 75)
    crit = { 0, 1 }
    local length, damage, seconds = Firewall.Size(1, 0, 0); eq(length, 6); eq(damage, 25); eq(seconds, 5)
    eq((Firewall.Size(1, 0, 1)), 12)
    length, damage, seconds = Firewall.Size(2, 3, 1); eq(length, 18); eq(damage, 87.5); eq(seconds, 11)
    procs:AddPowerup("unlicensed_firewall", 9)
    eq(Firewall.Chance(procs:GetPower("unlicensed_firewall")), 0.2)
    procs:AddPowerup("friendly_fire_department") -- spares friends and the fort from now on
    local lost, left, burnt = friend.components.health.lost, wall.hp, #mobs[1].hits
    eq(Firewall.Try(p, 0, 0, 8, 0, 0), true); burn()
    eq(friend.components.health.lost, lost); eq(wall.hp, left); eq(#mobs[1].hits, burnt + 1)
end)

-- Wolfgang with his claws, an enemy on each side, and control over time and chance
local function Wolf()
    TheWorld.state.isnight = true
    local p, mobs, shots, attacker, procs = Range("sledgehammer", { { 3, 0 }, { -3, 0 } })
    local w = { p = p, mobs = mobs, shots = shots, attacker = attacker, procs = procs, now = 0, real = GetTime, roll = 0 }
    local on = {}
    GetTime = function() return w.now end
    p.ListenForEvent = function(_, name, fn) on[name] = fn end
    p.DoTaskInTime = function(_, t, fn) w.wait, w.later = t, fn; return { Cancel = function() end } end
    p.SoundEmitter = { PlaySound = function() end }
    p.components.auto_attacker = attacker
    p.components.colouradder = { PushColour = function() end, PopColour = function() end }
    p.Light = { on = false, SetRadius = function(self, r) self.radius = r end, SetFalloff = function() end, SetIntensity = function() end, SetColour = function() end, Enable = function(self, v) self.on = v end }
    w.wolf = require("components/bastion_werewolf")(p)
    w.wolf.random = function() return w.roll end
    p.components.bastion_werewolf = w.wolf
    function w.hurt(from, to, overtime) on.healthdelta(p, { oldpercent = from, newpercent = to, overtime = overtime }) end
    function w.kill() on.bastion_kill() end
    function w.die() on.death() end
    return w
end

test("werewolf: each hit below a quarter of his health has a 25% chance; fast, with claws, for half a minute, then a rest", function()
    local w = Wolf()
    local wolf, p, friend = w.wolf, w.p, NewEntity(2, 1)
    TheWorld.state.isnight = false; w.hurt(0.24, 0.2); eq(wolf.active, false); TheWorld.state.isnight = true -- only at night
    w.hurt(0.5, 0.25); eq(wolf.active, false)
    w.hurt(0.1, 0.2); eq(wolf.active, false) -- healed
    w.hurt(0.3, 0); eq(wolf.active, false) -- dead
    w.hurt(0.3, 0.2, true); eq(wolf.active, false) -- hunger is not a hit
    w.roll = 0.25; w.hurt(0.3, 0.24); eq(wolf.active, false) -- bad luck
    w.roll = 0.249; eq(p.Light.on, false); w.hurt(0.24, 0.2); eq(wolf.active, true); eq(p.Light.on, true); eq(p.Light.radius, 7); eq(p.components.locomotor.bastion_werewolf, 1.6); eq(w.wait, 30)
    friend.components.health = NewHealth()
    AllPlayers = { p, friend }
    w.attacker:OnUpdate(0.1)
    eq(w.shots[1].id, "werewolf"); eq(w.mobs[1].hits[1], 38); eq(w.mobs[2].hits[1], 38); eq(friend.components.health.lost, 5); eq(p.components.health.lost, 0) -- in front and behind
    w.attacker:OnUpdate(0.4); eq(#w.mobs[1].hits, 1)
    -- Every weapon is on hold: none attacks, mines, or can be picked up
    w.attacker:AddWeapon("iron_broadsword"); w.procs:AddPowerup("unnecessary_spin")
    eq(w.attacker:HoldWeapon("iron_broadsword"), false); eq(w.attacker.held, "sledgehammer"); eq(WeaponWork.Job(p), nil)
    for _ = 1, 100 do w.attacker:OnUpdate(0.1) end
    for _, shot in ipairs(w.shots) do eq(shot.id, "werewolf") end
    local food, healed = 0, 0
    p.components.hunger = { DoDelta = function(_, n) food = food + n end }
    p.components.health.DoDelta = function(_, n, _, cause) if cause == "werewolf" then healed = healed + n end end
    for _ = 1, 9 do w.kill() end
    eq(food, 0); eq(healed, 0)
    w.kill(); eq(food, 10); eq(healed, 10)
    for _ = 1, 10 do w.kill() end
    eq(food, 20); eq(healed, 20)
    w.now = 30; w.later()
    eq(wolf.active, false); eq(p.Light.on, false); eq(p.components.locomotor.bastion_werewolf, 1)
    w.attacker:OnUpdate(1); eq(w.shots[#w.shots].id, "sledgehammer"); eq(WeaponWork.Job(p).action, "MINE")
    eq(w.attacker:HoldWeapon("iron_broadsword"), true)
    w.roll = 0; w.hurt(0.3, 0.1); eq(wolf.active, false)
    w.now = 90; w.hurt(0.3, 0.1); eq(wolf.active, true)
    w.die(); eq(wolf.active, false)
    GetTime = w.real
end)

test("werewolf claws: long claws on both hands, put on again with every swipe, and his own gloves afterwards", function()
    local w, hand, skins = Wolf(), nil, {}
    w.p.AnimState.OverrideSymbol = function(_, symbol, build) if symbol == "hand" then hand = build end end
    w.p.AnimState.ClearOverrideSymbol = function(_, symbol) if symbol == "hand" then hand = nil end end
    w.p.components.skinner = { skin_name = "wolfgang_wrestler", SetSkinName = function(_, name) skins[#skins + 1] = name; hand = "his gloves" end }
    w.wolf.OwnsSkin = function() return false end
    w.attacker:OnUpdate(3); eq(hand, nil)
    w.hurt(0.3, 0.2); eq(hand, "st_werewolf_claws"); eq(#skins, 0)
    hand = nil; w.attacker:OnUpdate(0.1); eq(hand, "st_werewolf_claws")
    w.die(); eq(hand, "his gloves"); eq(skins[1], "wolfgang_wrestler"); eq(#skins, 1)
    GetTime = w.real
end)

test("werewolf claws: three swipes half a second apart, then a second of rest that attack speed shortens", function()
    local w = Wolf()
    w.hurt(0.3, 0.2)
    local function times(seconds)
        local out = {}
        for i = 1, seconds * 20 do
            local before = #w.mobs[1].hits
            w.attacker:OnUpdate(0.05)
            if #w.mobs[1].hits > before then out[#out + 1] = string.format("%.1f", (i - 1) * 0.05) end
        end
        return table.concat(out, " ")
    end
    eq(times(5), "0.0 0.5 1.0 2.0 2.5 3.0 4.0 4.5")
    w.attacker:SetForm(w.attacker.form); w.procs.attack_speed_bonus = 1
    eq(times(4), "0.0 0.5 1.0 1.5 2.0 2.5 3.0 3.5")
    w.attacker:SetForm(w.attacker.form); w.procs.attack_speed_bonus = 50
    eq(times(2), "0.0 0.5 1.0 1.2 1.8")
    GetTime = w.real
end)

test("werewolf upgrades: more swipes, a shorter rest, and kills that make his claws stronger until he changes back", function()
    local w = Wolf()
    local wolf, procs, DEF = w.wolf, w.procs, require("defs/forms").werewolf
    local function round(x) return string.format("%.2f", x) end
    for _, want in ipairs({ 3, 4, 5, 6, 6 }) do eq(procs:GetSwipes(DEF), want); procs:AddPowerup("paws_for_applause") end
    for _, want in ipairs({ "1.00", "0.85", "0.70", "0.55", "0.40", "0.40" }) do eq(round(procs:GetSwipeRest(DEF)), want); procs:AddPowerup("off_the_leash") end
    procs.attack_speed_bonus = 3; eq(round(procs:GetSwipeRest(DEF)), "0.25"); procs.attack_speed_bonus = 0
    procs:AddPowerup("whos_a_good_boy", 2)
    w.kill(); eq(procs:GetClawMultiplier(), 1) -- not as himself
    w.hurt(0.3, 0.2); eq(wolf.active, true)
    local before = w.p.components.health.lost
    for _ = 1, 10 do w.kill() end
    eq(round(procs:GetClawMultiplier()), "1.80"); eq(w.p.components.health.lost, before - 20 - 10) -- and 10 for every tenth kill
    for _ = 1, 50 do w.kill() end
    eq(round(procs:GetClawMultiplier()), "3.00")
    for swipe, want in ipairs({ "3.00", "3.90", "4.80" }) do w.attacker.form_swipes = swipe - 1; eq(round(procs:GetClawMultiplier()), want) end -- each swipe in a row is stronger
    wolf:End(); eq(procs:GetClawMultiplier(), 1)
    local gear = require("components/bastion_gear")(w.p)
    for _ = 1, 3 do gear:Apply(require("defs/gear").GEAR.studded_collar) end
    wolf.active, wolf.fed, w.attacker.form_swipes = true, 0, 0
    eq(round(procs:GetClawMultiplier()), "3.25"); eq(round(procs:GetSwipeRest(DEF)), "0.25")
    w.p.prefab = "wilson"; eq(gear:Craft("studded_collar"), false)
    GetTime = w.real
end)

test("muffin, socks and bee jar: copies raise only the chance, and the card stops coming up once it is certain", function()
    local p, mob, other = NewEntity(0, 0), NewEntity(2, 0), NewEntity(3, 0)
    TheWorld.components.spatial_grid = { QueryRadius = function() return { mob, other } end }
    for id, deals in pairs({ spontaneous_muffin = 28, volt_goat_socks = 18, angry_bee_jar = 24 }) do
        for _, copies in ipairs({ 1, 9 }) do
            local procs = ProcEngine(p)
            local hits = {}
            function procs:DealDamage(target, opts) hits[#hits + 1] = opts.base_damage end
            procs:AddPowerup(id, copies)
            mob.components.health, other.components.health = NewHealth(), NewHealth()
            local real = math.random; math.random = function() return 0 end; procs:TriggerOnHitProcs(mob, 1, 0); math.random = real
            eq(hits[1], deals)
        end
    end
    local Certain = require("draft").IsCertain
    eq(Certain("spontaneous_muffin", 5, { "flintlock_repeater" }), false); eq(Certain("spontaneous_muffin", 6, { "flintlock_repeater" }), true)
    eq(Certain("spontaneous_muffin", 6, { "flintlock_repeater", "black_powder_revolver" }), false); eq(Certain("spontaneous_muffin", 7, { "flintlock_repeater", "black_powder_revolver" }), true)
    eq(Certain("volt_goat_socks", 0, {}), false); eq(Certain("magnifying_glass", 99, {}), false)
    local function has(text, part) if not string.find(text, part, 1, true) then error(text) end end
    has(CardText.Describe("powerup", "spontaneous_muffin", 0).body, "a 16% chance to explode for 28 damage")
    has(CardText.Describe("powerup", "spontaneous_muffin", 2).body, "a 64% chance to explode for 28 damage") -- the third counts double
    has(CardText.Describe("powerup", "spontaneous_muffin", 8).body, "a 100% chance")
end)

test("werewolf bonuses lift everything he deals, on-hit skills too, and nothing once he is himself", function()
    local p, mob = NewEntity(0, 0), NewEntity(2, 0)
    local procs = ProcEngine(p)
    procs.crit_chance = 0
    procs:AddPowerup("overdue_manicure", 2)
    local function deals(id)
        mob.components.health = NewHealth()
        procs:DealDamage(mob, { base_damage = 38, weapon_id = id, proc_coeff = 0 })
        return mob.components.health.lost
    end
    eq(deals("sledgehammer"), 38)
    p.components.bastion_werewolf = { active = true, GetFrenzy = function() return 0 end }
    p.components.auto_attacker = { form_swipes = 0 }
    eq(deals("werewolf"), 114); eq(deals("spontaneous_muffin"), 114)
    p.components.bastion_werewolf.active = false
    eq(deals("spontaneous_muffin"), 38)
end)

test("ember staff: one attack in ten fails and sets its user on fire", function()
    local p, mobs, shots, attacker, procs = Range("ember_staff", { { 5, 0 } })
    local roll, health = 0.1, NewHealth()
    p.components.health = health
    local lit = 0
    p.components.bastion_burning = { Ignite = function(_, dps) lit = lit + 1; return true end }
    attacker.random = function() return roll end
    local function fire() attacker:FireWeapon(attacker.slots[1]) return lit end
    eq(fire(), 0); eq(#shots, 1)
    roll = 0.0999
    procs:AddPowerup("echoing_fire_alarm", 2)
    local hits = #mobs[1].hits
    eq(fire(), 1); eq(#shots, 2); eq(shots[2].id, "staff_burn"); eq(#mobs[1].hits, hits) -- once, whatever the number of fireballs, and nothing is cast
    local slot = attacker.slots[1]
    slot.cooldown = 0; attacker:OnUpdate(0)
    eq(string.format("%.2f", slot.cooldown - attacker:WaitAfter(slot)), "1.00")
    roll, slot.cooldown = 0.5, 0; attacker:OnUpdate(0)
    eq(slot.cooldown, attacker:WaitAfter(slot))
    for _, id in ipairs({ "fire_brigade_whistle", "halberd", "crossbow" }) do
        local q, _, _, arms = Range(id, { { 3, 0 } })
        q.components.health = NewHealth()
        q.components.bastion_burning = { Ignite = function() error("burns") end }
        arms.random = function() return 0 end
        arms:FireWeapon(arms.slots[1]); eq(q.components.health.lost, 0)
    end
    local text = CardText.Describe("weapon", "ember_staff", 0).body
    if not string.find(text, "10% of attacks fail: you catch fire, and the next one takes 1s longer.", 1, true) then error(text) end
end)

test("fire: Willow takes a tenth of the damage from a teammate's wall of fire, but all of it from claws", function()
    local function near(a, b) eq(math.abs(a - b) < 1e-6, true) end
    local FriendlyFire = require("friendly_fire")
    local source = NewEntity(0, 0)
    for who, want in pairs({ wilson = { 4, 8 }, willow = { 0.4, 4.4 } }) do
        local friend = NewEntity(1, 0)
        friend.prefab, friend.components.health = who, NewHealth()
        friend.components.proc_engine = ProcEngine(friend)
        AllPlayers = { source, friend }
        FriendlyFire.Hit(source, function() return true end, 4, 0, "unlicensed_firewall"); near(friend.components.health.lost, want[1])
        FriendlyFire.Hit(source, function() return true end, 4, 0, "werewolf"); near(friend.components.health.lost, want[2])
    end
end)

test("wilson: his guns jam half a percent less for every team level, others' do not", function()
    local p, _, _, attacker, procs = Range("black_powder_revolver", { { 5, 0 } })
    local function chance(gun) return string.format("%.3f", attacker:JamChance(require("defs/weapons").WEAPONS[gun or "flintlock_repeater"])) end
    TheWorld.bastion_level = 10
    p.prefab = "willow"; eq(chance(), "0.100")
    eq(chance("black_powder_revolver"), "0.200"); eq(chance("hook_gun"), "0.100")
    p.prefab = "wilson"; eq(chance(), "0.050"); eq(chance("black_powder_revolver"), "0.150")
    procs.jam_less = 0.03; eq(chance(), "0.020")
    TheWorld.bastion_level = 1; eq(chance(), "0.065")
    TheWorld.bastion_level = 50; eq(chance(), "0.000"); eq(chance("black_powder_revolver"), "0.000") -- never below nothing
end)

test("werewolf cards: more chance, damage and time, and a full moon that comes sooner and lasts longer with kills", function()
    local w = Wolf()
    local wolf, procs = w.wolf, w.procs
    for _, want in ipairs({ 0.25, 0.5, 0.75, 1, 1 }) do eq(wolf:Chance(), want); procs:AddPowerup("anger_mismanagement") end
    for _, want in ipairs({ 30, 40, 50, 60, 60 }) do eq(wolf:Seconds(), want); procs:AddPowerup("moonlight_savings_time") end
    procs:AddPowerup("overdue_manicure", 2); eq(procs:GetClawMultiplier(), 1)
    w.hurt(0.5, 0.39); eq(wolf.active, false)
    procs:AddPowerup("full_moon_subscription")
    w.hurt(0.5, 0.39); eq(wolf.active, true); eq(w.wait, 60); eq(procs:GetClawMultiplier(), 3)
    local friend = NewEntity(2, 1); friend.components.health = NewHealth(); AllPlayers = { w.p, friend }
    w.attacker:OnUpdate(0.1)
    eq(w.mobs[1].hits[1], 38); eq(friend.components.health.lost, 5) -- friends do not take more
    for _ = 1, 4 do w.kill() end
    w.now = 60; w.later(); eq(wolf.active, true); eq(w.wait, 2)
    for _ = 1, 100 do w.kill() end
    w.now = 62; w.later(); eq(wolf.active, true); eq(w.wait, 13)
    w.now = 75; w.later(); eq(wolf.active, false)
    GetTime = w.real
end)

test("spin: every fifth swing of a sword-type weapon also hits behind the player, harder with more copies", function()
    local _, mobs, shots, attacker, procs = Range("iron_broadsword", { { 3, 0 }, { -3, 0 } })
    for _ = 1, 10 do attacker:FireWeapon(attacker.slots[1]) end
    eq(#mobs[2].hits, 0)
    procs:AddPowerup("unnecessary_spin")
    for _ = 1, 4 do attacker:FireWeapon(attacker.slots[1]) end
    eq(#mobs[2].hits, 0)
    attacker:FireWeapon(attacker.slots[1])
    eq(#mobs[2].hits, 1); eq(mobs[2].hits[1], 28 * 0.6); eq(shots[#shots].id, "spin_iron_broadsword")
    procs:AddPowerup("unnecessary_spin", 2)
    for _ = 1, 5 do attacker:FireWeapon(attacker.slots[1]) end
    eq(#mobs[2].hits, 2); eq(mobs[2].hits[2], 28 * 1)
    attacker:AddWeapon("crossbow")
    for _ = 1, 10 do attacker:FireWeapon(attacker.slots[2]) end
    eq(#mobs[2].hits, 2) -- not with a bow
end)

test("arrow jumps: on to enemies it has not hit yet, one more per copy, at half damage", function()
    local _, mobs, shots, attacker, procs = Range("hunters_longbow", { { 6, 0 }, { 6, 5 }, { 6, 11 }, { 6, 30 } })
    attacker:FireWeapon(attacker.slots[1])
    eq(#mobs[1].hits, 1); eq(#mobs[2].hits, 0)
    procs:AddPowerup("commitment_issues")
    attacker:FireWeapon(attacker.slots[1])
    eq(#mobs[1].hits, 2); eq(#mobs[2].hits, 1); eq(mobs[2].hits[1], 16); eq(#mobs[3].hits, 0)
    procs:AddPowerup("commitment_issues", 3)
    attacker:FireWeapon(attacker.slots[1])
    eq(#mobs[1].hits, 3); eq(#mobs[2].hits, 2); eq(#mobs[3].hits, 1); eq(#mobs[4].hits, 0) -- never back, never too far
    eq(shots[#shots].id, "hunters_longbow"); eq(shots[#shots - 1].id, "commitment_issues"); eq(shots[#shots - 1].z, 11)
end)

test("beard insurance: a deadly hit takes the beard instead, once per beard", function()
    local p, gear = crafter({})
    local procs, health, shaved = p.components.proc_engine, p.components.health, 0
    p.components.beard = { callbacks = {}, EnableGrowth = function() end, Reset = function() shaved = shaved + 1 end }
    local beard = BastionBeard(p)
    beard:Grow(); beard:Grow(); eq(health.maxhealth, 170); eq(procs.armor, 5)
    eq(health.deltamodifierfn(p, -1000), -1000) -- without the skill
    procs:AddPowerup("beard_insurance")
    eq(health.deltamodifierfn(p, -5), -5); eq(health.deltamodifierfn(p, 5), 5); eq(shaved, 0)
    local change = health.deltamodifierfn(p, -1000)
    eq(health.currenthealth + change, 45); eq(health.maxhealth, 150); eq(procs.armor, 0); eq(beard.level, 0); eq(shaved, 1)
    eq(health.deltamodifierfn(p, -1000), -1000) -- no beard left
    beard:Grow(); eq(health.maxhealth, 160)
end)

test("holy smackdown: the oath's healing also hurts enemies close by, and cannot set itself off", function()
    local p, mobs, shots, _, procs = Range("halberd", { { 3, 0 }, { 20, 0 } })
    local kill
    p.ListenForEvent = function(_, name, fn) if name == "bastion_kill" then kill = fn end end
    p.components.health = NewHealth()
    AllPlayers = { p }
    require("components/bastion_paladin")(p)
    for _ = 1, 10 do kill() end
    eq(#mobs[1].hits, 0)
    procs:AddPowerup("holy_smackdown")
    local deal = procs.DealDamage
    function procs:DealDamage(...) deal(self, ...); for _ = 1, 20 do kill() end end
    for _ = 1, 10 do kill() end
    eq(#mobs[1].hits, 1); eq(mobs[1].hits[1], 50); eq(#mobs[2].hits, 0); eq(shots[#shots].id, "holy_smackdown")
end)

test("paladin skills: less damage and more healing, for teammates too, but only in the full paladin set", function()
    local p, mobs, shots, attacker, procs = Range("halberd", { { 3, 0 }, { 3, 1 }, { 3, -1 }, { -3, 0 }, { 30, 0 } })
    local real, now, on = GetTime, 100, {}
    GetTime = function() return now end
    p.ListenForEvent = function(_, name, fn) on[name] = fn end
    p.PushEvent = function(_, name, data) if on[name] then on[name](p, data) end end
    p.components.health = NewHealth()
    local friend, far = Range(nil, {}), Range(nil, {})
    friend.Transform.GetWorldPosition = function() return 5, 0, 0 end
    far.Transform.GetWorldPosition = function() return 50, 0, 0 end
    for _, one in ipairs({ friend, far }) do one.components.health = NewHealth() end
    TheWorld.components.spatial_grid = { QueryRadius = function(_, x, z, r)
        local found = {}
        for _, m in ipairs(mobs) do local mx, _, mz = m.Transform:GetWorldPosition(); if (mx - x) ^ 2 + (mz - z) ^ 2 <= r * r then found[#found + 1] = m end end
        return found
    end, FindNearest = function() return mobs[1] end }
    AllPlayers = { p, friend, far }
    p.components.auto_attacker = attacker
    p.prefab = "wurt"
    p.DoTaskInTime = function() end
    local worn = require("components/bastion_worn")(p)
    worn.pieces = { head = "st_bascinet", body = "st_knight_plate" }
    p.components.bastion_worn = worn
    local paladin = require("components/bastion_paladin")(p)
    p.components.bastion_paladin = paladin
    local function takes(one) return math.floor(one.components.proc_engine:DamageTaken(100) * 10 + 0.5) / 10 end
    eq(takes(p), 100)
    procs:AddPowerup("aura_of_personal_space", 2); eq(takes(p), 84); eq(takes(friend), 84); eq(takes(far), 100)
    procs:AddPowerup("more_the_mermier", 3); eq(takes(p), math.floor(840 * 0.88 + 0.5) / 10); eq(takes(friend), 84) -- four enemies close by
    procs:AddPowerup("lay_on_fins", 2); attacker:FireWeapon(attacker.slots[1]); eq(p.components.health.lost, -3) -- three in front, one behind
    procs:AddPowerup("generous_tithe", 2)
    for _ = 1, 10 do on.bastion_kill() end
    eq(p.components.health.lost, -19); eq(friend.components.health.lost, -16); eq(far.components.health.lost, 0)
    procs:AddPowerup("divine_snooze_button")
    local hurt = { oldpercent = 0.4, newpercent = 0.25 }
    local spawn_before = SpawnPrefab
    SpawnPrefab = (function(spawn) return function(name)
        local e, valid = spawn(name), true
        e.prefab = name
        e.IsValid = function() return valid end
        e.Remove = function() valid = false end
        if name == "forcefieldfx" then e.kill_fx = e.Remove end
        for _, var in ipairs({ "ring", "marked", "guards" }) do e[var] = { set = function(_, v) e[var].now = v end } end
        return e
    end end)(SpawnPrefab)
    paladin:UpdateEffects()
    local ring, mark = paladin.auras[p], paladin.auras[friend]
    eq(ring.prefab, "st_aura"); eq(ring.ring.now, true); eq(ring.guards.now, 2); eq(mark.marked.now, true); eq(paladin.auras[far], nil); eq(next(paladin.bubbles), nil)
    on.healthdelta(p, { oldpercent = 0.4, newpercent = 0.25, overtime = true }); eq(takes(p) > 0, true) -- hunger
    on.healthdelta(p, hurt); eq(takes(p), 0); eq(takes(friend), 0); eq(takes(far), 100)
    eq(paladin.bubbles[p].prefab, "forcefieldfx"); eq(paladin.bubbles[friend] ~= nil, true); eq(paladin.bubbles[far], nil)
    now = 104.1; eq(takes(friend), 84); paladin:UpdateEffects(); eq(next(paladin.bubbles), nil); eq(paladin.auras[p], ring) -- the same one, not a new one each time
    on.healthdelta(p, hurt); eq(takes(friend), 84) -- not ready yet
    now = 160.1; on.healthdelta(p, hurt); eq(takes(friend), 0)
    now = 300
    for slot, piece in pairs({ head = "st_bascinet", body = "st_knight_plate" }) do -- each piece counts
        worn.pieces[slot] = "st_houndskull"; eq(takes(p), 100); eq(takes(friend), 100); eq(paladin:Power(require("defs/powerups").generous_tithe), 0)
        paladin:UpdateEffects(); eq(next(paladin.auras), nil); eq(ring:IsValid(), false)
        worn.pieces[slot] = piece; eq(takes(friend), 84)
    end
    attacker:AddWeapon("black_powder_revolver"); attacker:HoldWeapon("black_powder_revolver")
    eq(takes(p), 100); eq(takes(friend), 100)
    local before = p.components.health.lost
    for _ = 1, 10 do on.bastion_kill() end
    eq(p.components.health.lost, before - 10) -- the oath itself works with every weapon
    on.healthdelta(p, hurt); eq(takes(p), 100)
    GetTime, SpawnPrefab = real, spawn_before
end)

test("courier pigeons: what monsters drop goes straight into storage", function()
    local p, Loot, spawned, spawn = crafter({}), require("loot"), 0, SpawnPrefab
    AllPlayers = { p }
    function TheWorld:QueueBastionAttack() end
    SpawnPrefab = function(name) spawned = spawned + 1; return spawn(name) end
    p.components.proc_engine:AddPowerup("courier_pigeons")
    local id = Loot.Drop("unique", 3, 4)
    eq(require("defs/rarity").UNIQUE_MATERIALS ~= nil and id ~= nil, true)
    eq(spawned, 0); eq(TheWorld.components.bastion_storage.counts[id], 1)
    SpawnPrefab = spawn
end)

test("trade-in: takes the unique material the team has most of, gives everyone cards, once a day", function()
    local _, gear = crafter({ minotaurhorn = 1, deerclops_eyeball = 2 })
    local counts, told = TheWorld.components.bastion_storage.counts, 0
    function TheWorld:PushEvent(name, source) if name == "bastion_bonus_cards" and source == "trade_in" then told = told + 1 end end
    TheWorld.st_today = nil
    eq(gear:Craft("curiosity_trade_in"), true); eq(told, 1); eq(counts.deerclops_eyeball, 1); eq(counts.minotaurhorn, 1)
    local ok, msg = gear:Craft("curiosity_trade_in")
    eq(ok, false); eq(msg, "We did that today. Again after the next dawn."); eq(counts.deerclops_eyeball, 1)
    TheWorld.st_today = nil
    gear:Craft("curiosity_trade_in"); TheWorld.st_today = nil; eq((gear:Craft("curiosity_trade_in")), true); TheWorld.st_today = nil
    ok, msg = gear:Craft("curiosity_trade_in")
    eq(ok, false); eq(msg, "We still need 1 unique material."); eq(TheWorld.st_today, nil); eq(told, 3)
    eq(CardText.Describe("gear", "curiosity_trade_in", 0).status, "1 unique material")
end)

test("cards: nobody is offered a skill they cannot use", function()
    local Draft = require("draft")
    local function suits(id, who, schools, copies) return Draft.Suits(POWERUPS[id], who, schools or {}, function(x) return copies and copies[x] or 0 end) end
    eq(suits("beard_insurance", "wilson"), true); eq(suits("beard_insurance", "willow"), false)
    for _, id in ipairs({ "full_moon_subscription", "anger_mismanagement", "overdue_manicure", "moonlight_savings_time", "whos_a_good_boy", "paws_for_applause", "off_the_leash" }) do eq(suits(id, "wolfgang"), true); eq(suits(id, "wurt"), false) end
    for _, id in ipairs({ "aura_of_personal_space", "more_the_mermier", "lay_on_fins", "generous_tithe", "divine_snooze_button" }) do eq(suits(id, "wurt"), true); eq(suits(id, "willow"), false) end
    eq(suits("holy_smackdown", "wurt"), true); eq(suits("holy_smackdown", "wilson"), false)
    eq(suits("unnecessary_spin", "wilson", { Gun = true }), false); eq(suits("unnecessary_spin", "wilson", { Gun = true, Sword = true }), true)
    eq(suits("friendly_fire_department", "willow", { Magic = true }), true); eq(suits("friendly_fire_department", "wilson", { Magic = true }), false) -- her explosions need it from the start
    eq(suits("courier_pigeons", "wilson"), true)
    local keep = NewEntity(0, 0); keep.components.bastion_pad = { pad_type = "CITADEL", tier = 3 }
    TheWorld.bastion_pads = { keep }
    eq(suits("morning_cleanup_crew", "wilson"), false) -- still a wooden Keep
    for tier = 4, 5 do keep.components.bastion_pad.tier = tier; eq(suits("morning_cleanup_crew", "wilson"), true) end
end)

test("limited skills: never more than their copies, none counts double, and only with a weapon they work with", function()
    local Draft, Rarity, ODDS = require("draft"), require("rarity"), require("defs/rarity").ODDS
    for id, most in pairs({ bonus_bullets = 4, echoing_fire_alarm = 5, unlicensed_firewall = 4 }) do
        eq(Rarity.Most(id), most); eq(Rarity.Power(id, 3), 3); eq(Rarity.Power(id, 99), most); eq(Rarity.IsDouble(id, 3), false)
        eq(CardText.Describe("powerup", id, most - 1).status, string.format("Copy %d of %d", most, most))
        for i = 0, 99 do
            local n = 0
            eq(Draft.Powerup(false, function(x) return x == id or x == "volt_goat_socks" end, function() n = n + 1 return n == 1 and 0.8 or i / 100 end, ODDS.level_up_cards,
                function(x) return x == id and most or 0 end).id, "volt_goat_socks")
        end
    end
end)

test("forge: a tool goes into the free hand if that is empty, otherwise into the inventory", function()
    local p, gear = crafter(plenty())
    gear:Craft("axe"); gear:Craft("pickaxe")
    eq(p.components.inventory.hands.prefab, "axe"); eq(p.components.inventory.given[1].prefab, "pickaxe")
end)

test("backpack: takes materials up to its size and leaves the rest; food, tools and healing items go to the inventory", function()
    local p = GivePack(NewEntity(0, 0))
    p.components.eater = { CanEat = function(_, item) return item.prefab == "berries" end }
    local function give(name, stack, extra)
        local e = SpawnPrefab(name)
        if stack then e.components.stackable = { StackSize = function() return stack end, SetStackSize = function(_, n) stack = n end } end
        if extra then e.components[extra] = {} end
        e.fitted = p.components.inventory:GiveItem(e)
        return e
    end
    eq(give("log", 20).removed, true); give("silk", 3)
    give("berries", 4); give("axe", nil, "equippable"); give("healingsalve", 2, "healer")
    local pack = p.components.bastion_backpack
    eq(pack.counts.log, 20); eq(pack.counts.silk, 3); eq(pack.counts.berries, nil)
    eq(#p.components.inventory.given, 3)
    local rocks = give("rocks", 10)
    eq(rocks.fitted, false); eq(rocks.removed, nil)
    eq(pack:GetTotal(), 30); eq(rocks.components.stackable:StackSize(), 3)
    eq(p.components.inventory.dropped, rocks)
    local copy = GivePack(NewEntity(0, 0))
    copy.components.bastion_backpack:OnLoad(pack:OnSave())
    eq(copy.components.bastion_backpack:GetTotal(), 30)
end)

test("weight: a full backpack of rocks slows by 40%, lighter loads by less, and never more", function()
    local function slow(counts) return math.floor(Materials.Slowdown(counts, { prefab = "wilson" }) * 1000 + 0.5) / 10 end
    eq(slow({}), 0); eq(slow({ rocks = 30 }), 40); eq(slow({ rocks = 15 }), 20)
    eq(slow({ twigs = 30 }), 8); eq(slow({ log = 30 }), 20); eq(slow({ rocks = 10, twigs = 20 }), 18.7)
    eq(slow({ rocks = 500 }), 40)
    eq(slow({ something_new = 30 }), 12)
    local p = GivePack(NewEntity(0, 0))
    p.components.bastion_backpack:Add("rocks", 30)
    eq(p.components.locomotor.bastion_backpack, 0.6)
    TheWorld.bastion_box = NewEntity(0, 0)
    p.components.bastion_backpack:TryDropOff()
    eq(p.components.locomotor.bastion_backpack, 1)
end)

test("storage: a backpack empties only next to the box, and pays first when its owner builds or crafts", function()
    TheWorld.bastion_gold = 0
    local p, x = NewEntity(0, 0), 20
    p.Transform.GetWorldPosition = function() return x, 0, 0 end
    GivePack(p, { log = 3 })
    TheWorld.bastion_box = NewEntity(0, 0)
    local pack, storage = p.components.bastion_backpack, TheWorld.components.bastion_storage
    pack:Add("log", 5)
    eq(pack:TryDropOff(), 0)
    local ok, msg = Materials.Pay({ log = 9 }, p)
    eq(ok, false); eq(msg, "We still need 1 log."); eq(pack.counts.log, 5); eq(storage.counts.log, 3)
    eq(Materials.Owned(p, "log"), 8)
    eq(Materials.Pay({ log = 4 }, p), true); eq(pack.counts.log, 1); eq(storage.counts.log, 3)
    eq(Materials.Pay({ log = 2 }, p), true); eq(pack.counts.log, 0); eq(storage.counts.log, 2)
    pack:Add("minotaurhorn", 1); storage:Add("deerclops_eyeball", 1)
    eq(Materials.Missing({ any_unique = 2 }, p, 0), nil); eq(Materials.Pay({ any_unique = 2 }, p), true)
    eq(pack.counts.minotaurhorn, 0); eq(storage.counts.deerclops_eyeball, 0)
    pack:Add("log", 5); x = 2
    eq(pack:TryDropOff(), 5); eq(pack:GetTotal(), 0); eq(storage.counts.log, 7)
    storage:OnLoad({ counts = { rocks = 7 } }); eq(storage.counts.rocks, 7)
end)

test("backpack: dying drops everything in it, and a torch never goes in", function()
    local p, on, lying = NewEntity(0, 0), {}, 0
    p.ListenForEvent = function(_, name, fn) on[name] = fn end
    GivePack(p)
    local pack, Spawn = p.components.bastion_backpack, SpawnPrefab
    pack:Add("log", 7); pack:Add("rocks", 3)
    SpawnPrefab = function(name)
        local e = NewEntity(0, 0)
        e.components.stackable = { maxsize = 40, SetStackSize = function(_, n) lying = lying + n end }
        e.components.inventoryitem = { OnDropped = function() end }
        return e
    end
    on.death()
    SpawnPrefab = Spawn
    eq(pack:GetTotal(), 0); eq(lying, 10)
    local torch = NewEntity(0, 0)
    torch.prefab, torch.components.stackable, torch.components.inventoryitem = "st_torch_stand_item", {}, {}
    torch.HasTag = function(_, tag) return tag == "st_placeable" end
    eq(pack:Takes(torch), false)
end)

test("respawn: a dead player returns at the Keep after 60 seconds, not before, and not starving", function()
    local p, dead, refill, hunger = NewEntity(0, 0), true, nil, 0
    p.HasTag = function() return dead end
    p.ListenForEvent = function(_, _, fn) refill = fn end
    p.components.hunger = { GetPercent = function() return hunger end, SetPercent = function(_, v) hunger = v end }
    local at
    p.Physics = { Teleport = function(_, x, _, z) at = { x, z } end }
    TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z = 100, 200
    local r = BastionRespawn(p)
    r:Tick(); eq(r.left, 60)
    for _ = 1, 59 do r:Tick() end
    eq(r.left, 1); eq(p.pushed.respawnfromcorpse, nil)
    r:Tick()
    eq(p.pushed.respawnfromcorpse, true)
    local spawn = require("defs/pads").FORTRESS.spawn
    eq(at[1], 100 + spawn.dx); eq(at[2], 200 + spawn.dz)
    eq(math.max(math.abs(spawn.dx), math.abs(spawn.dz)) > 3.55, true) -- the turrets reach 3.05 from the middle, and a player is 0.5 wide
    refill(); eq(hunger, 0.5)
    dead = false
    eq(r:Tick(), true); eq(r.left, nil); eq(r:Tick(), false)
end)

test("passives: each of the four characters has a full card", function()
    for _, id in ipairs({ "wilson", "willow", "wolfgang", "wurt" }) do
        local c = CardText.Describe("passive", id, 1, false, true)
        for _, field in ipairs({ "icon", "title", "tag", "colour", "body", "status" }) do eq(c[field] ~= nil, true) end
    end
    eq(CardText.Describe("passive", "wilson", 2).status, "Level 2 of 10")
end)

local function wearer(prefab)
    local listeners, worn = {}, {}
    local p = NewEntity(0, 0)
    p.prefab = prefab
    p.ListenForEvent = function(_, event, fn) listeners[event] = fn end
    p.DoTaskInTime = function(_, _, fn) fn(p) end
    p.components.proc_engine = { armor = 5 }
    p.components.inventory = { GetEquippedItem = function() end, Equip = function(_, item)
        worn[#worn + 1] = item.prefab
        listeners.equip(p, { item = item, eslot = item.prefab })
    end }
    require("components/bastion_worn")(p)
    return p, listeners, worn
end

test("worn armour: each piece counts while it is on, and everything else is ignored", function()
    local ARMOUR = require("defs/equipment").ARMOUR
    local p, on, worn = wearer("wilson")
    eq(#worn, 0)
    on.equip(p, { item = { prefab = "footballhat" }, eslot = "head" }); eq(p.components.proc_engine.armor, 5 + ARMOUR.footballhat.worn_armor)
    on.equip(p, { item = { prefab = "axe" }, eslot = "hands" }); on.unequip(p, { item = { prefab = "axe" }, eslot = "hands" })
    on.unequip(p, { item = { prefab = "strawhat" }, eslot = "body" })
    eq(p.components.proc_engine.armor, 5 + ARMOUR.footballhat.worn_armor)
    on.unequip(p, { item = { prefab = "footballhat" }, eslot = "head" }); eq(p.components.proc_engine.armor, 5)
end)

test("wurt: starts in the chest plate and helm, and every tenth kill heals living teammates nearby", function()
    local DEF, ARMOUR = require("defs/characters").wurt, require("defs/equipment").ARMOUR
    local p, on, worn = wearer("wurt")
    eq(worn[1], "st_knight_plate"); eq(worn[2], "st_bascinet")
    eq(p.components.proc_engine.armor, 5 + ARMOUR.st_knight_plate.worn_armor + ARMOUR.st_bascinet.worn_armor)
    eq(require("defs/weapons").CHARACTER_STARTERS.wurt, "halberd")
    eq(CardText.Describe("weapon", "halberd", 1).body:find("also chops trees", 1, true) ~= nil, true)
    eq(CardText.Describe("weapon", "iron_broadsword", 1).body:find("chops", 1, true), nil)
    local near, far = NewEntity(5, 0), NewEntity(50, 0)
    for _, one in ipairs({ p, near, far }) do one.components.health = NewHealth() end
    AllPlayers = { p, near, far }
    p.components.proc_engine.GetPower = function() return 0 end
    require("components/bastion_paladin")(p)
    for _ = 1, DEF.kills_per_heal - 1 do on.bastion_kill() end
    eq(p.components.health.lost, 0)
    on.bastion_kill()
    eq(DEF.oath_heal, 10); eq(p.components.health.lost, -DEF.oath_heal); eq(near.components.health.lost, -DEF.oath_heal); eq(far.components.health.lost, 0)
end)

test("wilson: each night survived adds health and armour, ten times at most, none while dead, and death takes it all", function()
    local p = crafter({})
    local grown, dead, on, shaved = {}, true, {}, 0
    p.ListenForEvent = function(_, name, fn) on[name] = fn end
    p.components.health.IsDead = function() return dead end
    p.components.beard = { EnableGrowth = function() end, callbacks = {}, Reset = function() shaved = shaved + 1 end }
    for size, day in ipairs({ 4, 8, 16 }) do p.components.beard.callbacks[day] = function() grown[#grown + 1] = size end end
    local b = BastionBeard(p)
    b:Grow(); eq(b.level, 0)
    dead = false
    local health, procs = p.components.health, p.components.proc_engine
    b:Grow(); eq(health.maxhealth, 160); eq(CardText.Describe("passive", "wilson", 1).body:match("^[^.]*%.[^.]*%."), "Every night you survive grows your beard: +10 health and 2% less damage taken, up to 10 times. Dying resets it.")
    for _ = 1, 11 do b:Grow() end
    eq(b.level, 10); eq(table.concat(grown, ","), "1,1,1,2,2,2,3,3,3,3")
    eq(health.maxhealth, 250); eq(procs:DamageTaken(100), 80)
    dead, health.currenthealth = true, 0
    on.death()
    eq(b.level, 0); eq(health.maxhealth, 150); eq(procs.armor, 0); eq(shaved, 1); eq(health.currenthealth, 0) -- and he stays dead
    on.death(); eq(health.maxhealth, 150); eq(shaved, 1)
    dead = false
    b:Grow(); eq(b.level, 1); eq(health.maxhealth, 160)
end)

test("wolfgang: every kill adds damage and a little weight, and calming down takes him back to normal, not below", function()
    local now, p = 0, NewEntity(0, 0)
    GetTime = function() return now end
    local strength, speed, on = 50, 1, {}
    p.ListenForEvent = function(_, name, fn) on[name] = fn end
    p.components.health = NewHealth()
    p.components.locomotor = { SetExternalSpeedMultiplier = function(_, _, _, m) speed = m end }
    p.components.proc_engine = ProcEngine(p)
    p.components.mightiness = {
        Pause = function() end, GetCurrent = function() return strength end,
        IsNormal = function() return strength >= 25 and strength < 75 end,
        DoDelta = function(_, d) strength = math.min(100, strength + d); on.mightinessdelta() end,
    }
    local procs, b = p.components.proc_engine, BastionBerserk(p)
    procs.crit_chance = 0
    local function hit()
        local mob = NewEntity(1, 0)
        mob.components.health = NewHealth()
        return (procs:DealDamage(mob, { base_damage = 100 }))
    end
    eq(hit(), 100)
    on.bastion_kill()
    eq(hit(), 105); eq(speed < 1, true)
    for _ = 1, 20 do on.bastion_kill() end
    eq(hit(), 160); eq(string.format("%.2f", speed), "0.85")
    now = 5.9; b:Tick(); eq(strength, 100)
    -- Hungry at half a stomach or less: half the extra damage, just as slow. Not as a werewolf.
    p.prefab = "wolfgang"
    local food = 0.5
    p.components.hunger = { GetPercent = function() return food end }
    on.hungerdelta(); eq(hit(), 130); eq(string.format("%.2f", speed), "0.85")
    p.components.bastion_werewolf = { active = true }; on.hungerdelta(); eq(procs.rage_bonus, 0.6)
    p.components.bastion_werewolf = nil; on.hungerdelta(); eq(hit(), 130)
    food = 0.51; on.hungerdelta(); eq(hit(), 160)
    eq(select(2, Materials.Slowdown({ rocks = 60 }, p)), 0.6); food = 0.2; eq(select(2, Materials.Slowdown({ rocks = 60 }, p)), 0.3)
    eq(Materials.WellFed({ prefab = "wilson", components = p.components }), 1)
    p.components.hunger = nil; on.hungerdelta()
    for t = 6, 60 do now = t; b:Tick() end
    eq(strength, 50); eq(speed, 1); eq(hit(), 100)
    -- A heavy backpack does the same, and both together stop at full strength
    p.prefab, p.components.bastion_berserk = "wolfgang", b
    GivePack(p)
    local pack = p.components.bastion_backpack
    pack:Add("rocks", 30); eq(hit(), 130); eq(string.format("%.3f", speed), "0.925"); eq(p.components.locomotor.bastion_backpack, nil)
    on.bastion_kill(); eq(hit(), 135)
    for _ = 1, 20 do on.bastion_kill() end
    eq(hit(), 160)
    strength = 50; on.mightinessdelta()
    pack:Add("rocks", 30); eq(hit(), 160); eq(string.format("%.2f", speed), "0.85"); eq(pack:GetTotal(), 60)
    eq(Materials.BackpackSize(p), 60); for who, size in pairs({ wilson = 20, willow = 15, wurt = 30, woodie = 30 }) do eq(Materials.BackpackSize({ prefab = who }), size) end
    eq(string.format("%.3f", Materials.Slowdown({ rocks = 20 }, { prefab = "wilson" })), "0.267"); eq(Materials.Slowdown({ rocks = 15 }, { prefab = "willow" }), 0.2)
    local stone = SpawnPrefab("rocks")
    p.components.inventory:GiveItem(stone); eq(pack:GetTotal(), 60); eq(stone.removed, nil) -- full
    -- Changing into the werewolf drops it all
    local Spawn, dropped = SpawnPrefab, {}
    SpawnPrefab = function(name)
        local e, n = Spawn(name), 1
        e.components.stackable = { maxsize = 40, SetStackSize = function(_, size) n = size end }
        e.components.inventoryitem = { OnDropped = function() dropped[#dropped + 1] = name .. n end }
        return e
    end
    pack:Add("log", 1)
    pack:DropAll()
    SpawnPrefab = Spawn
    table.sort(dropped)
    eq(table.concat(dropped, " "), "log1 rocks20 rocks40"); eq(pack:GetTotal(), 0); eq(speed, 1); eq(hit(), 100)
end)

test("cards: the first is a weapon, the second a skill, the third a fortress upgrade", function()
    local Draft, Fort = require("draft"), require("fort_upgrades")
    local DATA = require("defs/weapons")
    local function open() return true end
    local upgrades, new = 0, 0
    for i = 0, 999 do
        local n = 0
        local cards = Draft.Roll({ halberd = 2 }, "wurt", open, function() return 0 end, nil, function() n = n + 1 return ((i * 7 + n * 311) % 1000) / 1000 end)
        eq(#cards, 3)
        eq(cards[1].kind, "weapon"); eq(cards[2].kind, "powerup"); eq(cards[3].kind, "powerup")
        eq(Fort.Is(cards[2].id), false); eq(Fort.Is(cards[3].id), true)
        if cards[1].id == "halberd" then upgrades = upgrades + 1 else new = new + 1 end
    end
    eq(upgrades, 750); eq(new, 250)

    local function low() return 0 end
    eq(Draft.Weapon({ halberd = DATA.WEAPONS.halberd.max_level }, "wurt", low).id ~= "halberd", true) -- fully upgraded, so a new one
    for i = 0, 99 do eq(Draft.Weapon({ ham_bat = DATA.WEAPONS.ham_bat.max_level }, "wilson", function() return i / 100 end).id ~= "halberd", true) end -- only Wurt's
    local four = { halberd = 5, ham_bat = 6, battle_spear = 6, morning_star = 1 }
    eq(Draft.Weapon(four, "wurt", low).id, "morning_star") -- no free slot, so the last upgrade
    four.morning_star = 6
    eq(Draft.Weapon(four, "wurt", low).full, true)
    eq(CardText.Describe("weapon", "halberd", 5, true).body, "+10% damage with everything you have.")
    for i = 0, 99 do eq(Draft.Powerup(true, function(id) return id ~= "illegal_gate_spikes" end, function() return i / 100 end, nil, function() return 0 end).id ~= "illegal_gate_spikes", true) end
end)

test("cards: what a player turned down never comes back, and an empty place becomes materials", function()
    local Draft, DATA = require("draft"), require("defs/weapons")
    local function none() return 0 end
    local rejected = { halberd = true, ham_bat = true }
    for i = 0, 499 do
        local n = 0
        local function random() n = n + 1 return ((i * 7 + n * 311) % 1000) / 1000 end
        local cards = Draft.Roll({ halberd = 2, battle_spear = 1 }, "wurt", function(id) return not rejected[id] end, none, nil, random, rejected)
        eq(rejected[cards[1].id], nil); eq(#cards, 3)
    end
    for id in pairs(DATA.WEAPONS) do rejected[id] = true end
    local cards = Draft.Roll({ halberd = 2 }, "wurt", function() return false end, none, nil, function() return 0 end, rejected)
    eq(cards[1].full, true); eq(Draft.CanReject(cards[1]), false)
    for i = 2, 3 do eq(cards[i].kind, "supply"); eq(cards[i].amount, 10); eq(Draft.CanReject(cards[i]), false) end
    eq(Draft.CanReject({ kind = "weapon", id = "halberd" }), true); eq(Draft.CanReject({ kind = "powerup", id = "volt_goat_socks" }), true)
    eq(Draft.CanReject({ kind = "weapon", id = "halberd", slots_full = true }), false); eq(Draft.CanReject({ kind = "heal", id = "heal_card" }), false)
end)

-- Small repeatable random numbers, so that the shares below never change between runs
local function Seeded()
    local seed = 12345
    return function()
        seed = (seed * 16807) % 2147483647
        return seed / 2147483647
    end
end

test("cards: each tier comes up at its own chance, and the Butcher Mole has better odds", function()
    local Draft, Rarity, ODDS = require("draft"), require("rarity"), require("defs/rarity").ODDS
    local function open() return true end
    for _, source in ipairs({ "level_up_cards", "mole_cards" }) do
        for _, fortress in ipairs({ false, true }) do
            local seen, random = { common = 0, rare = 0, unique = 0 }, Seeded()
            for _ = 1, 20000 do
                local tier = Rarity.Of("powerup", Draft.Powerup(fortress, open, random, ODDS[source], function() return 0 end).id)
                seen[tier] = seen[tier] + 1
            end
            for tier, n in pairs(seen) do
                if math.abs(n / 20000 - ODDS[source][tier]) > 0.012 then error(source .. " " .. tier .. ": " .. n / 20000) end
            end
        end
    end
end)

test("cards: half of the time another copy of what you have; a unique one only once; bracelets only with teammates", function()
    local Draft, Rarity, ODDS = require("draft"), require("rarity"), require("defs/rarity").ODDS
    local players, random = AllPlayers, Seeded()
    local function open(id) return POWERUPS[id].only == nil and POWERUPS[id].after == nil end
    local have = { overcaffeinated_jellybeans = 1, impatient_war_horn = 1 }
    local function count(id) -- share of common cards, and how often a unique one came up
        local hits, common, unique, bracelets = 0, 0, 0, 0
        for _ = 1, 20000 do
            local got = Draft.Powerup(false, open, random, ODDS.level_up_cards, function(x) return have[x] or 0 end).id
            if Rarity.Of("powerup", got) == "common" then common = common + 1 end
            if got == id then hits = hits + 1 end
            if got == "impatient_war_horn" then unique = unique + 1 end
            if got == "best_friend_bracelets" then bracelets = bracelets + 1 end
        end
        return hits / common, unique, bracelets
    end
    AllPlayers = { NewEntity(0, 0) }
    local share, horn, bracelets = count("overcaffeinated_jellybeans")
    local commons = 0
    for id, def in pairs(POWERUPS) do if def.group == nil and open(id) and Rarity.Of("powerup", id) == "common" then commons = commons + 1 end end
    eq(math.abs(share - (0.5 + 0.5 / commons)) < 0.02, true) -- half, plus its fair part of the other half
    eq(horn, 0); eq(bracelets, 0)
    AllPlayers = { NewEntity(0, 0), NewEntity(0, 0) }
    share, horn, bracelets = count("overcaffeinated_jellybeans")
    eq(horn, 0); eq(bracelets > 0, true)
    AllPlayers = players
    eq(CardText.Describe("powerup", "overcaffeinated_jellybeans", 2).status, "You have 2, this one counts double!")
    eq(CardText.Describe("powerup", "overcaffeinated_jellybeans", 3, false, true).status, "You have 3, they work like 4")
    eq(CardText.Describe("powerup", "impatient_war_horn", 0).status, "One copy only")
    eq(CardText.Describe("powerup", "impatient_war_horn", 1, false, true).status, "You have 1")
end)

test("forge: a unique item costs a unique material and is made once per team", function()
    local pack = plenty(); pack.minotaurhorn = 2
    local p, gear = crafter(pack)
    TheWorld.st_made = nil
    eq(gear:Craft("houndskull"), true); eq(p.components.inventory.worn.head.prefab, "st_houndskull")
    eq(TheWorld.components.bastion_storage.counts.minotaurhorn, 1)
    p.components.inventory.worn.head = nil
    local ok, msg = gear:Craft("houndskull")
    eq(ok, false); eq(msg, "There can be only one of these, and our team has it.")
    eq(TheWorld.components.bastion_storage.counts.minotaurhorn, 1)
    TheWorld.st_made = nil
    eq(CardText.Describe("gear", "houndskull", 0).tag, "Unique armour")
    eq(CardText.Describe("gear", "houndskull", 0).status, "10 rocks, 6 flint, 3 iron, 1 Guardian's Horn")
end)

test("weapons stop at the highest level of their tier", function()
    local attacker = AutoAttacker(GivePack(NewEntity(0, 0)))
    for _ = 1, 5 do eq(attacker:AddWeapon("halberd"), true) end
    eq(attacker:AddWeapon("halberd"), false); eq(attacker:GetLevel("halberd"), 5)
    for _ = 1, 9 do attacker:AddWeapon("iron_broadsword"); attacker:AddWeapon("ham_bat") end
    eq(attacker:GetLevel("iron_broadsword"), 7); eq(attacker:GetLevel("ham_bat"), 6)
end)

test("fortress upgrades: the team's copies add up, and enemies are kicked straight away from the wall", function()
    local Fort = require("fort_upgrades")
    local players, world = AllPlayers, { bastion_anchor_x = 0, bastion_anchor_z = 0 }
    local real = TheWorld
    local function Owner(id, n)
        local p = NewEntity(0, 0)
        p.components.proc_engine = { GetStacks = function(_, asked) return asked == id and n or 0 end }
        return p
    end
    local function near(a, b) eq(math.abs(a - b) < 1e-6, true) end
    AllPlayers = { Owner("pointier_ammunition", 1), Owner("pointier_ammunition", 2) }
    near(Fort.TowerDamage(), 1.8); near(Fort.HealthMult(), 1); near(Fort.TowerRange(), 1)

    AllPlayers, TheWorld = { Owner("trampoline_battlements", 1) }, world
    local function kicked(x, z)
        local mob, kick = NewEntity(x, z), nil
        mob.components.health = { IsDead = function() return false end }
        mob.components.horde_unit = { ApplyKnockback = function(_, dx, dz, n) kick = string.format("%d %d %d", dx, dz, n) end }
        Fort.Kick(mob)
        return kick
    end
    eq(kicked(5, 13), "0 1 9"); eq(kicked(5, -13), "0 -1 9"); eq(kicked(-13, 2), "-1 0 9"); eq(kicked(13, 2), "1 0 9")
    eq(kicked(5, 10), "0 -1 9"); eq(kicked(-10, 2), "1 0 9") -- from the inside
    AllPlayers = {}
    eq(kicked(5, 13), nil)
    AllPlayers, TheWorld = players, real
end)

test("card texts: what a card says is what its copies do together", function()
    local function says(id, owned, part)
        local body = CardText.Describe("powerup", id, owned).body
        if not body:find(part, 1, true) then error(id .. " with " .. owned .. ": " .. body) end
    end
    says("weaponized_wet_goop", 0, "15% chance"); says("weaponized_wet_goop", 1, "30% chance"); says("weaponized_wet_goop", 2, "60% chance") -- the third counts double
    says("weaponized_wet_goop", 0, "up to 100% if it happens again")
    says("frozen_cannon_grease", 0, "20% slower"); says("frozen_cannon_grease", 1, "40% slower"); says("frozen_cannon_grease", 5, "60% slower")
    says("holy_smackdown", 0, "deals 50 damage"); says("holy_smackdown", 1, "deals 100 damage")
    says("illegal_gate_spikes", 0, "more damage"); says("pointier_ammunition", 0, "towers and the Keep")
end)
