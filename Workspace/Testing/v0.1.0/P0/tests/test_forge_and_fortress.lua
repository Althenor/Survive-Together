local GEAR_DATA = require("defs/gear")
local PAD_DATA = require("defs/pads")
local POWERUPS = require("defs/powerups")
local CardText = require("draft_card_text")
local Materials = require("materials")
local WeaponPose = require("weapon_pose")
local WEAPONS = require("defs/weapons").WEAPONS
local BastionGear = require("components/bastion_gear")
local BastionUnlocks = require("components/bastion_unlocks")
local ProcEngine = require("components/proc_engine")
local Pad = require("components/bastion_pad")

local function crafter(items)
    local p = NewEntity(0, 0)
    p.components.inventory = NewInventory(items)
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

test("forge: crafting takes materials, and refuses without them", function()
    local _, gear = crafter({ log = 5, cutgrass = 4 })
    eq(gear:Craft("log_suit"), true)
    eq(gear:GetLevel("log_suit"), 1)
    eq(gear.inst.components.inventory.items.log, 1)
    local ok, msg = gear:Craft("log_suit")
    eq(ok, false)
    eq(msg, "I still need 7 logs, 6 rocks.")
    eq(gear:GetLevel("log_suit"), 1)
    eq((gear:Craft("no_such_thing")), false)
end)

test("forge: armour, health, damage and speed do what their cards say, and stop at the top level", function()
    local p, gear = crafter(plenty())
    local procs, health = p.components.proc_engine, p.components.health
    gear:Craft("log_suit")
    eq(CardText.Describe("gear", "log_suit", 0).body, "You take 20% less damage.")
    eq(procs:DamageTaken(100), 80)
    gear:Craft("stone_helmet")
    eq(health.maxhealth, 175); eq(health.currenthealth, 125) -- not a free full heal
    gear:Craft("honed_edge"); eq(procs.might_bonus, 0.10)
    gear:Craft("quickdraw_rig"); eq(procs.attack_speed_bonus, 0.10)
    gear:Craft("healing_salve"); eq(health.currenthealth, 165)
    gear:Craft("log_suit"); gear:Craft("log_suit")
    eq((gear:Craft("log_suit")), false)
    eq(gear:GetLevel("log_suit"), 3)
    eq(CardText.Describe("gear", "log_suit", 3).status, "Fully upgraded")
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

test("fortress: 4 gates, 8 walls and a tower in each corner, all starting unbuilt", function()
    local count, corners = {}, {}
    for _, def in ipairs(PAD_DATA.FORTRESS.pads) do
        count[def.type] = (count[def.type] or 0) + 1
        if def.type == "TOWER" then corners[def.dx .. "," .. def.dz] = def.branch end
        local e = NewEntity(0, 0)
        local bp = Pad(e)
        bp:Setup(1, def.type, def.branch, 0)
        eq(bp.max_hp, 0)
        if def.type == "WALL" or def.type == "GATE" then eq(e.AnimState.now.PlayAnimation, "broken") end
    end
    eq(count.GATE, 4); eq(count.WALL, 8); eq(count.TOWER, 4)
    for _, c in ipairs({ "8,8", "8,-8", "-8,8", "-8,-8" }) do eq(corners[c] ~= nil, true) end
end)

test("pad hint: says what [E] does, the price, and what is missing", function()
    local bp = Pad(NewEntity(0, 0))
    bp:Setup(1, "WALL", nil, 0)
    eq(bp:GetHint(NewInventory({ log = 1 }), 0), "[E] Repair wall: 2 logs (missing 1 log)")
    eq(bp:GetHint(NewInventory({ log = 2 }), 0), "[E] Repair wall: 2 logs")
    bp:Setup(1, "TOWER", "bombard", 0)
    eq(bp:GetHint(NewInventory(plenty()), 0), "[E] Build Bombard Cannon: 4 logs, 4 rocks")
    bp:Setup(1, "WALL", nil, 3)
    eq(bp:GetHint(NewInventory({}), 0), "wall is fully upgraded.")
end)

test("pose: standing still plays the weapon's attack, walking does not, and a held tool stays in hand", function()
    for id in pairs(WEAPONS) do eq(WeaponPose.POSES[id] ~= nil, true) end
    local p = NewEntity(0, 0)
    local moving, state, anims = false, nil, nil
    p.components.inventory = NewInventory({})
    p.components.locomotor = { WantsToMoveForward = function() return moving end }
    p.sg = {
        HasStateTag = function(_, tag) return tag == "idle" end,
        GoToState = function(_, s, a) state, anims = s, a.anims end,
    }
    WeaponPose.Attack(p, "hunters_longbow", 5, 0)
    eq(state, WeaponPose.STATE); eq(anims[1], "dart")
    eq(p.AnimState.now.OverrideSymbol, "swap_object")
    state, moving = nil, true
    WeaponPose.Attack(p, "hunters_longbow", 5, 0)
    eq(state, nil)
    moving = false
    p.AnimState.now = {}
    p.components.inventory.hands = {}
    WeaponPose.Attack(p, "hunters_longbow", 5, 0)
    eq(p.AnimState.now.OverrideSymbol, nil); eq(anims[1], "atk_pre")
end)

test("pose: a sword swing may interrupt a shot, but nothing interrupts a swing", function()
    local p, state = NewEntity(0, 0), nil
    p.components.inventory = NewInventory({})
    p.components.locomotor = { WantsToMoveForward = function() return false end }
    p.sg = { statemem = {}, HasStateTag = function() return true end, GoToState = function(_, s) state = s end }
    WeaponPose.Attack(p, "ember_staff", 5, 0); eq(state, nil)
    WeaponPose.Attack(p, "iron_broadsword", 5, 0); eq(state, WeaponPose.STATE)
    state, p.sg.statemem.melee = nil, true
    WeaponPose.Attack(p, "iron_broadsword", 5, 0); eq(state, nil)
end)
