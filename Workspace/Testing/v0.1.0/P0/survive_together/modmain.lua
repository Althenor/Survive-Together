-- modmain.lua
-- Entry point for Survive Together (DST Total Conversion Prototype v0.2)
-- Includes all 7 prototype bugfixes + Castle Story starter keep + Day/Dusk/Night pacing.

-- GLOBAL comes from Klei's mod environment (mods.lua); that environment has no _G.
local GLOBAL = GLOBAL
local require = GLOBAL.require
local SpawnPrefab = GLOBAL.SpawnPrefab
local TheNet = GLOBAL.TheNet
local AllPlayers = GLOBAL.AllPlayers
local TheSim = GLOBAL.TheSim
local tonumber = GLOBAL.tonumber -- not in the mod environment either

PrefabFiles = {
    "bastion_citadel",
    "bastion_pad",
    "horde_enemies",
    "st_armour",
    "xp_gem",
    "st_gift",
    "st_aura",
    "st_fires",
    "st_stall",
    "st_hearth",
    "st_site",
    "st_smoked",
    "st_tendril",
    "st_poison",
    "st_iron",
}

local WEAPON_DATA = require("defs/weapons")
local WEAPON_DEFS = WEAPON_DATA.WEAPONS
local CHARACTER_STARTERS = WEAPON_DATA.CHARACTER_STARTERS
local POWERUP_DEFS = require("defs/powerups")
local CardText = require("draft_card_text")
local AttackFX = require("attack_fx")
local WeaponPose = require("weapon_pose")
local WeaponWork = require("weapon_work")
local GEAR_DATA = require("defs/gear")
local RARITY_DATA = require("defs/rarity")
local Rarity = require("rarity")
local FORTRESS = require("defs/pads").FORTRESS
local PLAYER_DEFS = require("defs/player")
local CHARACTERS = require("defs/characters")
local FORMS = require("defs/forms")
local SPAWNING = require("defs/enemies").SPAWNING
local ENEMY_DEFS = require("defs/enemies").ENEMIES
local AMBUSH = require("defs/enemies").AMBUSH
local Waves = require("waves")
local Ambush = require("ambush")
local Draft = require("draft")
local Materials = require("materials")
local FortUpgrades = require("fort_upgrades")
local Frog = require("frog")
local Market = require("market")
local Smoking = require("smoking")
local Dread = require("dread")
local Lookout = require("lookout")
local Damage = require("damage")
local PadReach = require("pad_reach")
local Sites = require("building_sites")
local Wild = require("wild")
local Bosses = require("wave_bosses")
for id, def in pairs(require("defs/enemies").ENEMIES) do GLOBAL.STRINGS.NAMES[string.upper("horde_" .. id)] = def.name end

Assets = {}
for _, list in ipairs({ AttackFX.ANIM_FILES, WeaponPose.ANIM_FILES, require("aura_fx").ANIM_FILES }) do
    for _, name in ipairs(list) do Assets[#Assets + 1] = Asset("ANIM", "anim/" .. name .. ".zip") end
end
for _, name in ipairs({ "st_halberd", "st_knight_sword", "st_bow", "st_crossbow", "st_factory_arbalest", "st_sledgehammer", "st_morning_star", "st_black_powder_gun", "st_black_powder_revolver", "st_hook_gun", "st_fire_brigade_whistle", "st_knight_plate", "st_bascinet", "st_houndskull", "st_cleaning_oil", "st_studded_collar", "st_torch_stand", "st_stall", "st_magnifying_glass", "st_maxwell_dice", "st_bee_jar", "st_pickles", "st_worn_shoes", "st_hearth", "st_flame_wall", "st_ember", "st_torch_bomb", "st_tendrils", "st_permit", "st_iron", "st_ballista", "st_ballista_hay", "st_ballista_wood", "st_bombard", "st_pylon", "st_sawkeep" }) do -- icons of our own drawings: art/README.md
    Assets[#Assets + 1] = Asset("ATLAS", "images/" .. name .. ".xml")
    Assets[#Assets + 1] = Asset("IMAGE", "images/" .. name .. ".tex")
    RegisterInventoryItemAtlas("images/" .. name .. ".xml", name .. ".tex")
end
for _, def in pairs(GEAR_DATA.GEAR) do
    if def.places then
        GLOBAL.STRINGS.NAMES[string.upper(def.places)] = def.name
        GLOBAL.STRINGS.NAMES[string.upper(def.places .. "_item")] = def.name
    end
end
GLOBAL.STRINGS.NAMES.ST_IRON = "Iron"
GLOBAL.STRINGS.NAMES.ST_HEARTH = "Cosy Hearth"
GLOBAL.STRINGS.NAMES.BASTION_CITADEL = "Keep"
for raw in pairs(Smoking.FOODS) do
    GLOBAL.STRINGS.NAMES[string.upper(Smoking.Name(raw))] = "Smoked " .. (GLOBAL.STRINGS.NAMES[string.upper(raw)] or "Food")
end
GLOBAL.STRINGS.NAMES.ST_KNIGHT_PLATE = "Knight's Plate"
GLOBAL.STRINGS.NAMES.ST_BASCINET = "Bascinet"
GLOBAL.STRINGS.NAMES.ST_HOUNDSKULL = "Houndskull Helmet"
AddStategraphState("wilson", WeaponPose.MakeState())
AddComponentPostInit("clock", require("long_night").Patch) -- dawn waits for a boss
AddComponentAction("SCENE", "workable", WeaponWork.SceneAction)
AddComponentPostInit("playercontroller", WeaponWork.PatchController)

-- Dropping a torch or campfire places it, like a right click
local DROP, DEPLOY = GLOBAL.ACTIONS.DROP, GLOBAL.ACTIONS.DEPLOY
local Drop = DROP.fn
DROP.fn = function(act)
    if act.invobject and act.invobject:HasTag("st_placeable") then return DEPLOY.fn(act) end
    return Drop(act)
end

-- "Kiss Frog"
local KISS = AddAction("ST_KISSFROG", "Kiss", function(act) return Frog.Kiss(act.doer, act.target) end)
KISS.priority = 4
for _, graph in ipairs({ "wilson", "wilson_client" }) do
    AddStategraphActionHandler(graph, GLOBAL.ActionHandler(KISS, "doshortaction"))
end
AddComponentAction("SCENE", "inspectable", Frog.SceneAction)
AddComponentPostInit("playeractionpicker", Frog.PatchPicker)
AddPrefabPostInit("frog", Frog.Calm)

-- "Climb" the Keep
AddComponentPostInit("locomotor", require("pad_body").PatchLocomotor)
local CLIMB = AddAction("ST_CLIMB", "Climb", function(act) return Lookout.Climb(act.doer, act.target) end)
CLIMB.priority = 4
CLIMB.strfn = function(act) return Lookout.IsUp(act.doer) and "DOWN" or "GENERIC" end
GLOBAL.STRINGS.ACTIONS.ST_CLIMB = { GENERIC = "Climb", DOWN = "Climb down" }
for _, graph in ipairs({ "wilson", "wilson_client" }) do
    AddStategraphActionHandler(graph, GLOBAL.ActionHandler(CLIMB, "doshortaction"))
end
AddComponentAction("SCENE", "inspectable", Lookout.SceneAction)
AddComponentPostInit("playeractionpicker", Lookout.PatchPicker)

-- Space picks up gems and gift boxes
local Grab = require("grab")
AddAction("ST_GRAB", "Pick up", function(act) return Grab.Grab(act.doer, act.target) end)
for _, graph in ipairs({ "wilson", "wilson_client" }) do
    AddStategraphActionHandler(graph, GLOBAL.ActionHandler(GLOBAL.ACTIONS.ST_GRAB, "doshortaction"))
end
AddComponentPostInit("playercontroller", Grab.PatchController)

local DRAFT_TIMEOUT = GetModConfigData("card_seconds") or 15

-- Every weapon and powerup. Which of them come up as cards: draft.lua
local DRAFT_POOL, LABELS = {}, {}
for id, w in pairs(WEAPON_DEFS) do
    DRAFT_POOL[#DRAFT_POOL + 1] = { kind = "weapon", id = id, label = "[Weapon] " .. w.name, only = w.only }
end
for id, p in pairs(POWERUP_DEFS) do
    DRAFT_POOL[#DRAFT_POOL + 1] = { kind = "powerup", id = id, label = p.name }
end
for _, entry in ipairs(DRAFT_POOL) do LABELS[entry.id] = entry.label end
LABELS.heal_card, LABELS.gem_card = PLAYER_DEFS.HEAL_CARD.name, PLAYER_DEFS.GEM_CARD.name

-- Copies a player has, or for a fortress upgrade the whole team
local function Copies(player, id)
    return FortUpgrades.Is(id) and FortUpgrades.Stacks(id) or player.components.proc_engine:GetStacks(id)
end

-- Powerups that sometimes do nothing, apart from those that need another weapon in hand. The reasons: INACTIVE in draft_card_text.lua
local INACTIVE = {
    best_friend_bracelets = function(player) return player._bastion_allies == 0 end,
    beard_insurance = function(player) return player.components.bastion_beard == nil or player.components.bastion_beard.level == 0 end,
}
for _, id in ipairs({ "overdue_manicure", "whos_a_good_boy", "paws_for_applause", "off_the_leash", "studded_collar" }) do
    INACTIVE[id] = function(player) return player.components.bastion_werewolf == nil or not player.components.bastion_werewolf.active end
end

for id, def in pairs(POWERUP_DEFS) do
    if def.needs_outfit then INACTIVE[id] = function(player) return not player.components.bastion_worn:WearsOutfit() end end
end

-- Tells one client everything its player owns, for the HUD and the Forge
local function SendBuild(player)
    local attacker, procs, gear = player.components.auto_attacker, player.components.proc_engine, player.components.bastion_gear
    if not player.userid or attacker == nil or procs == nil or gear == nil then return end
    local list = {}
    player._bastion_allies = procs:CountCoopBraceletAllies()
    if CHARACTERS[player.prefab] then
        local beard = player.components.bastion_beard
        list[1] = { kind = "passive", id = player.prefab, owned = beard and beard.level or 1 }
    end
    for id, def in pairs(FORMS) do
        if def.who == player.prefab then list[#list + 1] = { kind = "passive", id = id, owned = 1, inactive = not player.components["bastion_" .. id].active } end
    end
    for _, slot in ipairs(attacker:GetWeapons()) do
        list[#list + 1] = { kind = "weapon", id = slot.id, owned = slot.level, inactive = attacker.form ~= nil or slot.id ~= attacker.held }
    end
    for _, id in ipairs(GEAR_DATA.ORDER) do
        if gear:GetLevel(id) > 0 then list[#list + 1] = { kind = "gear", id = id, owned = gear:GetLevel(id), inactive = INACTIVE[id] ~= nil and INACTIVE[id](player) } end
    end
    for _, choice in ipairs(DRAFT_POOL) do
        local stacks = choice.kind == "powerup" and Copies(player, choice.id) or 0
        if stacks > 0 then
            local Inactive = INACTIVE[choice.id]
            list[#list + 1] = { kind = "powerup", id = choice.id, owned = stacks, inactive = Inactive ~= nil and Inactive(player) }
        end
    end
    GLOBAL.SendModRPCToClient(GLOBAL.GetClientModRPC("SurviveTogether", "BuildState"), player.userid, CardText.Pack(list))
end

local function SendUnlocks(player)
    local unlocks = player.components.bastion_unlocks
    if not player.userid or unlocks == nil then return end
    GLOBAL.SendModRPCToClient(GLOBAL.GetClientModRPC("SurviveTogether", "UnlockState"), player.userid, CardText.PackCounts(unlocks.best))
end

local function SendBackpack(player)
    if not player.userid then return end
    player.components.bastion_backpack.dirty = false
    GLOBAL.SendModRPCToClient(GLOBAL.GetClientModRPC("SurviveTogether", "BackpackState"), player.userid, CardText.PackCounts(player.components.bastion_backpack.counts))
end

local function SendStorage(player)
    if not player.userid then return end
    local storage = GLOBAL.TheWorld.components.bastion_storage
    player._bastion_storage_version = storage.version
    GLOBAL.SendModRPCToClient(GLOBAL.GetClientModRPC("SurviveTogether", "StorageState"), player.userid, CardText.PackCounts(storage.counts))
end

local function CheckGathering(player)
    local moved = player.components.bastion_backpack:TryDropOff()
    if moved > 0 then
        player.SoundEmitter:PlaySound("dontstarve/wilson/chest_open")
        if player.components.talker then player.components.talker:Say(string.format("%d items stored.", moved)) end
    end
    if player.components.bastion_backpack.dirty then SendBackpack(player) end
    if player._bastion_storage_version ~= GLOBAL.TheWorld.components.bastion_storage.version then SendStorage(player) end
end

local function CheckRespawn(player)
    local respawn = player.components.bastion_respawn
    if respawn:Tick() and player.userid then
        GLOBAL.SendModRPCToClient(GLOBAL.GetClientModRPC("SurviveTogether", "RespawnState"), player.userid, respawn.left or -1)
    end
end

-- Food fills the stomach as usual, and heals on top
local function OnEat(player, data)
    local edible = data and data.food and data.food.components.edible
    if edible and player.components.health and not player.components.health:IsDead() then
        local heal = edible:GetHunger(player) * PLAYER_DEFS.SURVIVAL.heal_per_hunger * (Smoking.IsWarm(data.food.prefab) and PLAYER_DEFS.SURVIVAL.cooked_heal or 1)
        if heal > 0 then player.components.health:DoDelta(heal, nil, data.food.prefab) end
    end
end

local function CheckUnlocks(player)
    CheckGathering(player)
    local changed, new = player.components.bastion_unlocks:Check()
    if changed then SendUnlocks(player) end
    if player.components.proc_engine:CountCoopBraceletAllies() ~= (player._bastion_allies or 0) then SendBuild(player) end
    if #new > 0 and player.components.talker then
        player.components.talker:Say("Unlocked: " .. table.concat(new, ", ") .. "!")
    end
end

local function IsUnlocked(player)
    -- Gathered what it asks for, and can make use of it
    local unlocks, schools, held = player.components.bastion_unlocks, {}, {}
    for _, slot in ipairs(player.components.auto_attacker:GetWeapons()) do
        schools[WEAPON_DEFS[slot.id].school] = true
        held[#held + 1] = slot.id
    end
    return function(id)
        return not unlocks.rejected[id] and not Draft.IsCertain(id, Copies(player, id), held) and Draft.Suits(POWERUP_DEFS[id], player.prefab, schools, function(other) return Copies(player, other) end) and unlocks:IsUnlocked(id)
    end
end

local function ApplyDraftChoice(player, choice, was_auto)
    if player == nil or not player:IsValid() or choice == nil then return end
    if choice.kind == "powerup" and Copies(player, choice.id) >= Rarity.Most(choice.id) then
        -- A teammate took the last copy of this fortress upgrade first: another one instead
        choice = Draft.Powerup(FortUpgrades.Is(choice.id), IsUnlocked(player), math.random, nil, function(id) return Copies(player, id) end) or choice
    end
    if choice.kind == "weapon" and player.components.auto_attacker then
        if choice.full or not player.components.auto_attacker:AddWeapon(choice.id) then
            -- Nothing left to upgrade: grant Might instead
            if player.components.proc_engine then player.components.proc_engine:AddVeteran(1) end
        end
    elseif choice.kind == "powerup" and player.components.proc_engine then
        player.components.proc_engine:AddPowerup(choice.id, 1)
    elseif choice.kind == "heal" and not player.components.health:IsDead() then
        player.components.health:DoDelta(player.components.health.maxhealth * PLAYER_DEFS.HEAL_CARD.heal_card_share, nil, "heal_card")
        player.components.hunger:DoDelta(player.components.hunger.max * PLAYER_DEFS.HEAL_CARD.heal_card_hunger)
    elseif choice.kind == "gems" then
        GLOBAL.TheWorld.components.xp_manager:CallAll(player)
    elseif choice.kind == "supply" then
        GLOBAL.TheWorld.components.bastion_storage:Add(choice.id, choice.amount)
    end
    if player.components.talker then
        local prefix = was_auto and "Auto-picked: " or "Picked: "
        player.components.talker:Say(prefix .. (choice.full and "Veteran" or choice.kind == "supply" and Materials.Text({ [choice.id] = choice.amount }) or LABELS[choice.id]))
    end
    SendBuild(player)
    if FortUpgrades.Is(choice.id) then -- counts for everyone
        for _, p in ipairs(AllPlayers) do
            if p ~= player and p:IsValid() then SendBuild(p) end
        end
    end
end

local StartPlayerDraft

-- reject: the player takes nothing, and this card never comes up for them again
local function ResolveDraft(player, index, was_auto, reject)
    local draft = player and player._bastion_draft
    if draft == nil then return end
    if draft.task ~= nil then
        draft.task:Cancel()
        draft.task = nil
    end
    -- index comes from the client, so anything that is not one of the offered cards becomes a random pick
    local chosen = (index ~= nil and draft.choices[index]) or draft.choices[math.random(1, #draft.choices)]
    player._bastion_draft = nil
    if reject then
        player.components.bastion_unlocks.rejected[chosen.id] = true
        if player.components.talker then player.components.talker:Say("Never again: " .. LABELS[chosen.id]) end
    else
        ApplyDraftChoice(player, chosen, was_auto)
    end

    if player.userid then
        local close_rpc = GLOBAL.GetClientModRPC("SurviveTogether", "DraftState")
        if close_rpc then
            GLOBAL.SendModRPCToClient(close_rpc, player.userid, false, "", 0)
        end
    end

    if player._bastion_drafts_waiting and #player._bastion_drafts_waiting > 0 then
        StartPlayerDraft(player, table.remove(player._bastion_drafts_waiting, 1))
    end
end

-- Adds what the player already has, so the cards can show "New" or the next level
local function DescribeOwned(player, choices)
    local attacker, procs = player.components.auto_attacker, player.components.proc_engine
    local out = {}
    for i, c in ipairs(choices) do
        local card = { kind = c.kind, id = c.id, owned = 0, slots_full = false }
        if c.kind == "weapon" and attacker then
            card.owned = attacker:GetLevel(c.id)
            card.slots_full = c.full == true
        elseif c.kind == "powerup" and procs then
            card.owned = Copies(player, c.id)
        elseif c.kind == "supply" then
            card.owned = c.amount
        end
        out[i] = card
    end
    return out
end

-- source: what the cards are for. The mole's cards have their own chances for each tier, and so have a gift box's.
local DRAFT_TITLES = { level_up_cards = "LEVEL UP!", mole_cards = "BUTCHER SLAIN!", gift_box = "A GIFT!", trade_in = "TRADE-IN!", boss_cards = "BOSS SLAIN!", catch_up = "CATCHING UP!" }
local DRAFT_ODDS = { level_up_cards = "level_up_cards", mole_cards = "mole_cards", gift_box = "gift_cards", trade_in = "mole_cards", boss_cards = "mole_cards", catch_up = "level_up_cards" }

function StartPlayerDraft(player, source)
    if player == nil or not player:IsValid() then return end
    source = source or "level_up_cards"
    -- Cards that arrive while others are open wait their turn, and so do all of them until the player's screen is there
    local loading = (player.userid or "") ~= "" and not player._st_hud
    if player._bastion_draft ~= nil or loading then
        player._bastion_drafts_waiting = player._bastion_drafts_waiting or {}
        table.insert(player._bastion_drafts_waiting, source)
        return
    end

    -- A weapon, a skill and a fortress upgrade (draft.lua)
    local levels = {}
    for _, slot in ipairs(player.components.auto_attacker:GetWeapons()) do levels[slot.id] = slot.level end
    local chosen = Draft.Roll(levels, player.prefab, IsUnlocked(player), function(id) return Copies(player, id) end, RARITY_DATA.ODDS[DRAFT_ODDS[source]], nil, player.components.bastion_unlocks.rejected)
    if source == "level_up_cards" or source == "gift_box" then Draft.AddExtras(chosen, GLOBAL.TheWorld.bastion_wave or 1, #GLOBAL.TheWorld.components.xp_manager.gems) end

    player._bastion_draft = {
        choices = chosen,
        source = source,
        task = player:DoTaskInTime(DRAFT_TIMEOUT, function(p)
            ResolveDraft(p, nil, true)
        end),
    }

    if player.userid then
        local open_rpc = GLOBAL.GetClientModRPC("SurviveTogether", "DraftState")
        if open_rpc then
            GLOBAL.SendModRPCToClient(
                open_rpc,
                player.userid,
                true,
                CardText.Pack(DescribeOwned(player, chosen)),
                DRAFT_TIMEOUT,
                DRAFT_TITLES[source]
            )
        end
    end
end

--------------------------------------------------------------------------------
-- 1. Client-Only Batched Attack FX (BUGFIX #4: 10 Hz proximity-filtered batch)
--------------------------------------------------------------------------------
AddClientModRPCHandler("SurviveTogether", "AttackBatchFX", function(packed)
    if type(packed) ~= "string" then return end
    for _, s in ipairs(AttackFX.Unpack(packed)) do
        AttackFX.Play(s.id, s.sx, s.sz, s.tx, s.tz)
    end
end)

AddClientModRPCHandler("SurviveTogether", "BuildState", function(packed)
    local p = GLOBAL.ThePlayer
    if p == nil then return end
    p._bastion_build = CardText.Unpack(packed)
    p:PushEvent("bastion_build_updated")
end)

AddClientModRPCHandler("SurviveTogether", "BackpackState", function(packed)
    local p = GLOBAL.ThePlayer
    if p == nil then return end
    p._bastion_backpack = CardText.UnpackCounts(packed)
    p:PushEvent("bastion_backpack_updated")
end)

AddClientModRPCHandler("SurviveTogether", "StorageState", function(packed)
    local p = GLOBAL.ThePlayer
    if p == nil then return end
    p._bastion_storage = CardText.UnpackCounts(packed)
    p:PushEvent("bastion_storage_updated")
end)

AddClientModRPCHandler("SurviveTogether", "RespawnState", function(seconds)
    local p = GLOBAL.ThePlayer
    if p == nil then return end
    p._bastion_respawn = seconds >= 0 and seconds or nil
end)

AddClientModRPCHandler("SurviveTogether", "UnlockState", function(packed)
    local p = GLOBAL.ThePlayer
    if p == nil then return end
    p._bastion_gathered = CardText.UnpackCounts(packed)
    p:PushEvent("bastion_unlocks_updated")
end)

-- The answer to RequestBuild (scripts/say_ready.lua)
AddClientModRPCHandler("SurviveTogether", "ScreenKnown", function()
    if GLOBAL.ThePlayer then GLOBAL.ThePlayer._st_screen_known = true end
end)

AddClientModRPCHandler("SurviveTogether", "DraftState", function(is_open, packed, timeout, title)
    local p = GLOBAL.ThePlayer
    if p == nil then return end
    p._bastion_draft_open = is_open == true
    p:PushEvent("bastion_draft_updated", {
        is_open = p._bastion_draft_open,
        choices = CardText.Unpack(packed),
        timeout = timeout or DRAFT_TIMEOUT,
        title = title,
    })
end)

--------------------------------------------------------------------------------
-- 2. Client -> Server RPCs (Draft Pick + Thronefall Build Pad Interaction)
--------------------------------------------------------------------------------
AddModRPCHandler("SurviveTogether", "PickDraftChoice", function(player, index)
    if player == nil or not player:IsValid() then return end
    if player._bastion_draft ~= nil then
        ResolveDraft(player, index, false)
    end
end)

AddModRPCHandler("SurviveTogether", "RejectDraftChoice", function(player, index)
    if player == nil or not player:IsValid() then return end
    local card = player._bastion_draft and player._bastion_draft.choices[index or 0]
    if card and Draft.CanReject(card) then ResolveDraft(player, index, false, true) end
end)

-- A client asks once its HUD exists, because anything sent before that is lost. It repeats this until the answer arrives.
AddModRPCHandler("SurviveTogether", "RequestBuild", function(player)
    if player ~= nil and player:IsValid() then
        SendBuild(player)
        SendUnlocks(player)
        SendBackpack(player)
        SendStorage(player)
        player._st_hud = true
        if (player.userid or "") ~= "" then GLOBAL.SendModRPCToClient(GLOBAL.GetClientModRPC("SurviveTogether", "ScreenKnown"), player.userid) end
        if player._bastion_draft == nil and #(player._bastion_drafts_waiting or {}) > 0 then StartPlayerDraft(player, table.remove(player._bastion_drafts_waiting, 1)) end
    end
end)

AddModRPCHandler("SurviveTogether", "HoldWeapon", function(player, id)
    if player == nil or not player:IsValid() or type(id) ~= "string" or player.components.auto_attacker == nil then return end
    if player.components.auto_attacker:HoldWeapon(id) then SendBuild(player) end
end)

AddModRPCHandler("SurviveTogether", "CraftGear", function(player, id)
    if player == nil or not player:IsValid() or type(id) ~= "string" or player.components.bastion_gear == nil then return end
    local ok, msg = player.components.bastion_gear:Craft(id)
    if ok then
        SendBuild(player)
    elseif msg and player.components.talker then
        player.components.talker:Say(msg)
    end
end)

AddModRPCHandler("SurviveTogether", "BuyMaterial", function(player, id)
    if player == nil or not player:IsValid() or type(id) ~= "string" then return end
    local ok, msg = Market.Buy(player, id)
    if not ok and msg and player.components.talker then player.components.talker:Say(msg) end
end)

AddModRPCHandler("SurviveTogether", "UpgradeStall", function(player)
    if player == nil or not player:IsValid() then return end
    local ok, msg = Market.Upgrade(player)
    if not ok and msg and player.components.talker then player.components.talker:Say(msg) end
end)

-- choice: an id from tower_plans.lua
AddModRPCHandler("SurviveTogether", "UpgradeTower", function(player, choice)
    if player == nil or not player:IsValid() or type(choice) ~= "string" or player.components.health:IsDead() then return end
    local tower = PadReach.Tower(player)
    if tower == nil then return end
    local ok, msg = tower:UpgradeTower(player, choice)
    if player.components.talker and (ok or msg) then
        player.components.talker:Say(ok and tower:GetName() .. "!" or msg)
    end
end)

AddModRPCHandler("SurviveTogether", "BuildNearestPad", function(player)
    if player == nil or not player:IsValid() then return end
    if player.components.health and player.components.health:IsDead() then return end
    local world = GLOBAL.TheWorld
    if world == nil or not world.ismastersim or world.bastion_pads == nil then return end

    local px, _, pz = player.Transform:GetWorldPosition()
    local best_pad, pad_distance = PadReach.Nearest(px, pz, world.bastion_pads)
    local site = Sites.Find(player, best_pad and pad_distance)
    if site ~= nil then -- the plan of a stall or hearth
        local ok, msg = Sites.Build(site, player)
        if player.components.talker and (ok or msg) then player.components.talker:Say(ok and "Worth every coin!" or msg) end
        return
    end

    if best_pad ~= nil then
        local ok, msg = best_pad.components.bastion_pad:TryBuildOrUpgrade(player)
        if player.components.talker then
            if ok then
                local bp = best_pad.components.bastion_pad
                player.components.talker:Say((msg or bp.tier == 1) and "Good as new!" or "Now it is a " .. bp:GetName() .. "!")
            elseif msg then
                player.components.talker:Say(msg)
            end
        end
    end
end)

-- Used by the number keys, clicking a card and right-clicking it (reject). Closes the cards at once, so a double press
-- cannot also answer the next draft.
local function PickDraft(index, reject)
    local player = GLOBAL.ThePlayer
    if player == nil or not player._bastion_draft_open then return end
    player._bastion_draft_open = false
    player._bastion_draft_picked_at = GLOBAL.GetTime()
    player:PushEvent("bastion_draft_updated", { is_open = false })
    SendModRPCToServer(GetModRPC("SurviveTogether", reject and "RejectDraftChoice" or "PickDraftChoice"), index)
end

if not TheNet:IsDedicated() then
    local Lobby = require("widgets/st_lobby")
    Lobby.PatchList(require("widgets/redux/characterselect"))
    AddClassPostConstruct("widgets/redux/characterselect", function(self) Lobby.PatchDetails(self.selectedportrait) end)
    AddClassPostConstruct("widgets/redux/characterbutton", Lobby.PatchButton)
    AddClassPostConstruct("widgets/redux/loadoutselect", function(self)
        require("widgets/st_plan").Attach(self)
    end)

    AddClassPostConstruct("widgets/controls", function(self)
        local Widget = require("widgets/widget")
        local DraftCards = require("widgets/draft_cards")
        local Forge = require("widgets/st_forge")
        local HUD = require("widgets/st_hud")
        local forge = self:AddChild(Forge(self.owner, function(id)
            SendModRPCToServer(GetModRPC("SurviveTogether", "CraftGear"), id)
        end))
        self.bastion_forge = forge
        self.bastion_market = self:AddChild(require("widgets/st_market")(self.owner, function(id)
            SendModRPCToServer(GetModRPC("SurviveTogether", "BuyMaterial"), id)
        end, function()
            SendModRPCToServer(GetModRPC("SurviveTogether", "UpgradeStall"))
        end))
        self.bastion_tower = self:AddChild(require("widgets/st_tower")(self.owner, function(choice)
            SendModRPCToServer(GetModRPC("SurviveTogether", "UpgradeTower"), choice)
        end))
        local middle = self:AddChild(require("widgets/widget")("st_middle"))
        middle:SetHAnchor(GLOBAL.ANCHOR_MIDDLE)
        middle:SetVAnchor(GLOBAL.ANCHOR_MIDDLE)
        middle:SetScaleMode(GLOBAL.SCALEMODE_PROPORTIONAL)
        middle:SetMaxPropUpscale(GLOBAL.MAX_HUD_SCALE)
        self.bastion_hud = self.top_root:AddChild(HUD(self.owner, self.left_root, self.right_root, self.bottom_root, function() forge:Toggle() end, middle))
        -- Bottom left corner. DST has no HUD root there, so this makes one that follows the HUD size setting.
        local corner = self:AddChild(Widget("st_bottomleft"))
        corner:SetScaleMode(GLOBAL.SCALEMODE_PROPORTIONAL)
        corner:SetHAnchor(GLOBAL.ANCHOR_LEFT)
        corner:SetVAnchor(GLOBAL.ANCHOR_BOTTOM)
        corner:SetMaxPropUpscale(GLOBAL.MAX_HUD_SCALE)
        corner = corner:AddChild(Widget("st_bottomleft_scale"))
        corner:SetScale(GLOBAL.TheFrontEnd:GetHUDScale())
        local SetHUDSize = self.SetHUDSize
        self.SetHUDSize = function(...)
            SetHUDSize(...)
            corner:SetScale(GLOBAL.TheFrontEnd:GetHUDScale())
        end
        corner:AddChild(require("widgets/st_minimap")(self.owner)):SetPosition(135, 80)
        self.chat_queue_root:SetPosition(-90, 810, 0) -- 45 higher than in DST, so that chat stays above the minimap
        self.bastion_draft_cards = self.bottom_root:AddChild(DraftCards(self.owner, PickDraft))

        -- Hide what this mode does not use. Ghosts and revives call Show() again, so that is disabled too.
        self.craftingmenu:Hide()
        self.craftingshown = false
        local sanity = self.status and self.status.brain
        if sanity then
            sanity:Hide()
            sanity.Show = function() end
        end
        local wet = self.status and self.status.moisturemeter -- the owner hid it for now: being wet hardly matters here
        if wet then
            wet:Hide()
            wet.Show, wet.SetValue = function() end, function() end -- SetValue also plays its sound
        end
        local owner = self.owner
        owner._st_screen_known = nil
        require("say_ready")(self.inst, function()
            SendModRPCToServer(GetModRPC("SurviveTogether", "RequestBuild"))
        end, function() return owner._st_screen_known end)
    end)

    -- 1/2/3 are also DST's hotkeys for the first inventory slots. While cards are up, or just after a pick,
    -- swallow them so choosing a card does not also eat your berries.
    AddClassPostConstruct("screens/playerhud", function(self)
        local OldOnControl = self.OnControl
        function self:OnControl(control, down)
            if control >= GLOBAL.CONTROL_INV_1 and control <= GLOBAL.CONTROL_INV_3 then
                local p = self.owner
                if p ~= nil and (p._bastion_draft_open or GLOBAL.GetTime() - (p._bastion_draft_picked_at or -1) < 0.3) then
                    return true
                end
            end
            -- U builds here. In DST it opens the whisper chat, unless the player has put that on another key.
            if control == GLOBAL.CONTROL_TOGGLE_WHISPER and GLOBAL.TheInput:GetLocalizedControl(0, control) == GLOBAL.STRINGS.UI.CONTROLSSCREEN.INPUTS[1][GLOBAL.KEY_U] then
                return true
            end
            return OldOnControl(self, control, down)
        end
    end)
end

if not TheNet:IsDedicated() and GLOBAL.TheInput ~= nil then
    -- [1] / [2] / [3] pick active Draft choices with strict priority over Pad hotkeys
    local draft_keys = { GLOBAL.KEY_1, GLOBAL.KEY_2, GLOBAL.KEY_3 }
    for idx, key in ipairs(draft_keys) do
        GLOBAL.TheInput:AddKeyDownHandler(key, function()
            local screen = GLOBAL.TheFrontEnd and GLOBAL.TheFrontEnd:GetActiveScreen()
            if screen ~= nil and screen.name == "HUD" then
                PickDraft(idx)
            end
        end)
    end

    GLOBAL.TheInput:AddKeyDownHandler(GLOBAL.KEY_U, function() -- E and Q turn the camera
        local player = GLOBAL.ThePlayer
        local screen = GLOBAL.TheFrontEnd and GLOBAL.TheFrontEnd:GetActiveScreen()
        if player ~= nil and screen ~= nil and screen.name == "HUD" then
            local controls = player.HUD ~= nil and player.HUD.controls or nil
            if controls ~= nil and controls.bastion_tower ~= nil and not GLOBAL.TheWorld.state.isnight and PadReach.Tower(player) ~= nil then return controls.bastion_tower:Toggle() end
            SendModRPCToServer(GetModRPC("SurviveTogether", "BuildNearestPad"))
        end
    end)

    GLOBAL.TheInput:AddKeyDownHandler(GLOBAL.KEY_B, function()
        local player = GLOBAL.ThePlayer
        local screen = GLOBAL.TheFrontEnd and GLOBAL.TheFrontEnd:GetActiveScreen()
        local controls = player ~= nil and player.HUD ~= nil and player.HUD.controls or nil
        if controls ~= nil and controls.bastion_market ~= nil and screen ~= nil and screen.name == "HUD" then
            controls.bastion_market:Toggle() -- opens only at the stall
        end
    end)

    GLOBAL.TheInput:AddKeyDownHandler(GLOBAL.KEY_C, function()
        local player = GLOBAL.ThePlayer
        local screen = GLOBAL.TheFrontEnd and GLOBAL.TheFrontEnd:GetActiveScreen()
        local controls = player ~= nil and player.HUD ~= nil and player.HUD.controls or nil
        if controls ~= nil and controls.bastion_forge ~= nil and screen ~= nil and screen.name == "HUD" then
            controls.bastion_forge:Toggle()
        end
    end)
end

--------------------------------------------------------------------------------
-- 3. Replicated World State on forest_network (BUGFIX #7)
--------------------------------------------------------------------------------
AddPrefabPostInit("forest_network", function(inst)
    inst:AddComponent("bastion_state")
end)

--------------------------------------------------------------------------------
-- 4. The Ruined Fortress (layout and prices: defs/pads.lua)
--------------------------------------------------------------------------------
-- Paves the fortress floor and removes trees and boulders that would stand inside its walls.
-- Near the coast it also fills in the water one tile around the walls.
local function PrepareGround(world, cx, cz)
    local n = FORTRESS.tiles
    for i = 0, n + 1 do
        for j = 0, n + 1 do
            local is_floor = i >= 1 and i <= n and j >= 1 and j <= n
            local x, z = cx + (i - (n + 1) / 2) * 4, cz + (j - (n + 1) / 2) * 4
            if is_floor or not world.Map:IsLandTileAtPoint(x, 0, z) then
                local tx, ty = world.Map:GetTileCoordsAtPoint(x, 0, z)
                world.Map:SetTile(tx, ty, GLOBAL.WORLD_TILES[FORTRESS.floor])
            end
        end
    end
    local blockers = TheSim:FindEntities(cx, 0, cz, FORTRESS.clear * 1.5, nil,
        { "INLIMBO", "structure", "irreplaceable", "player" }, { "CHOP_workable", "MINE_workable", "stump" })
    for _, ent in ipairs(blockers) do
        local x, _, z = ent.Transform:GetWorldPosition()
        if math.abs(x - cx) < FORTRESS.clear and math.abs(z - cz) < FORTRESS.clear then
            ent:Remove()
        end
    end
end

local function FindPassableSpawnNear(world, cx, cz, min_r, max_r)
    for _ = 1, 12 do
        local angle = math.random() * math.pi * 2
        local r = min_r + math.random() * (max_r - min_r)
        local sx = cx + math.cos(angle) * r
        local sz = cz + math.sin(angle) * r
        if world.Map and world.Map:IsPassableAtPoint(sx, 0, sz) then
            return sx, sz
        end
    end
    return nil, nil
end

local function DisableVanillaThreatSpawners(world)
    -- BUGFIX #6: Prevent vanilla hounds/bosses/shadow creatures from interfering
    local to_remove = { "hounded", "deerclopsspawner", "beargerspawner", "shadowcreaturespawner" }
    for _, comp in ipairs(to_remove) do
        if world.components[comp] ~= nil then
            world:RemoveComponent(comp)
        end
    end
end

local function XPForLevel(level)
    local l = PLAYER_DEFS.LEVELLING
    return math.floor(l.xp_base + l.xp_per_level * level + l.xp_curve * level ^ l.xp_power + 0.5)
end

local GameOver = require("game_over")

local function InitializeBastionArena(world)
    if not world.ismastersim then return end

    DisableVanillaThreatSpawners(world)

    -- BUGFIX #2: Anchor arena at multiplayer_portal's actual coordinates (never assume 0,0 is land!)
    local portal = TheSim:FindFirstEntityWithTag("multiplayer_portal")
    local cx, cz = 0, 0
    if portal ~= nil and portal:IsValid() then
        cx, _, cz = portal.Transform:GetWorldPosition()
    end
    -- Line the fortress up with the ground tiles it paves: its centre is the nearest point where four tiles meet.
    -- The Keep stands there. Players arrive in front of it; DST's portal is hidden.
    local tx, _, tz = world.Map:GetTileCenterPoint(cx, 0, cz)
    cx, cz = tx + (cx >= tx and 2 or -2), tz + (cz >= tz and 2 or -2)
    local run = world.components.bastion_run
    local saved = run.saved -- a run that goes on: components/bastion_run.lua
    if saved then cx, cz = saved.x, saved.z end -- the portal has been moved since
    local sx, sz = cx + FORTRESS.spawn.dx, cz + FORTRESS.spawn.dz
    if portal ~= nil then
        portal.Transform:SetPosition(sx, 0, sz)
        portal:AddTag("NOCLICK")
        portal:Hide()
        portal.MiniMapEntity:SetEnabled(false)
    end
    for _, e in pairs(GLOBAL.Ents) do
        if e.prefab == "spawnpoint_master" then e.Transform:SetPosition(sx, 0, sz) end
    end
    world.bastion_anchor_x = cx
    world.bastion_anchor_z = cz

    world.bastion_gold = saved and saved.gold or PLAYER_DEFS.ECONOMY.start_gold
    world.bastion_xp = saved and saved.xp or 0
    world.bastion_level = saved and saved.level or 1
    world.bastion_xp_next = XPForLevel(world.bastion_level)
    world.bastion_wave = saved and saved.wave or 1
    world.bastion_pads = {}
    world._attack_queue = {}

    local function SyncState()
        if world.net and world.net.components.bastion_state then
            local st = world.net.components.bastion_state
            st:SetGold(world.bastion_gold)
            st:SetXP(world.bastion_xp, world.bastion_xp_next, world.bastion_level)
            st:SetWave(world.bastion_wave)
        end
    end

    function world:AddBastionGold(delta)
        self.bastion_gold = math.max(0, (self.bastion_gold or 0) + delta)
        SyncState()
    end

    world:ListenForEvent("bastion_bonus_cards", function(_, source)
        for _, p in ipairs(AllPlayers) do StartPlayerDraft(p, source) end
    end)

    function world:AddBastionXP(amount)
        self.bastion_xp = (self.bastion_xp or 0) + amount
        while self.bastion_xp >= self.bastion_xp_next do
            self.bastion_xp = self.bastion_xp - self.bastion_xp_next
            self.bastion_level = self.bastion_level + 1
            self.bastion_xp_next = XPForLevel(self.bastion_level)
            TheNet:Announce(string.format("Team level %d!", self.bastion_level))
            for _, p in ipairs(AllPlayers) do
                if p:IsValid() and p.st_cards_level then -- somebody who has only just arrived catches up
                    p.st_cards_level = self.bastion_level
                    StartPlayerDraft(p)
                end
            end
        end
        SyncState()
    end

    -- BUGFIX #4: Queue attack visuals and flush at 10 Hz only to clients within 40 units
    -- must_show: something that stays dangerous and so may not be left out on a busy screen
    function world:QueueBastionAttack(id, sx, sz, tx, tz, must_show)
        if #self._attack_queue >= 32 and not must_show then return end
        self._attack_queue[#self._attack_queue + 1] = { id = id, sx = sx, sz = sz, tx = tx, tz = tz }
    end

    world:DoPeriodicTask(0.10, function()
        if #world._attack_queue == 0 then return end
        local shots = world._attack_queue
        world._attack_queue = {}
        local rpc = GLOBAL.GetClientModRPC("SurviveTogether", "AttackBatchFX")
        if rpc == nil then return end
        for _, p in ipairs(AllPlayers) do
            if p:IsValid() and p.userid then
                local px, _, pz = p.Transform:GetWorldPosition()
                local near = {}
                for _, s in ipairs(shots) do
                    local dx, dz = s.tx - px, s.tz - pz
                    if (dx * dx + dz * dz) <= 1600 then -- 40-unit visibility radius
                        near[#near + 1] = s
                    end
                end
                if #near > 0 then
                    GLOBAL.SendModRPCToClient(rpc, p.userid, AttackFX.Pack(near))
                end
            end
        end
    end)

    PrepareGround(world, cx, cz)

    -- Spawn the Keep at anchor
    local citadel = SpawnPrefab("bastion_citadel")
    if citadel then
        citadel.Transform:SetPosition(cx, 0, cz)
        local record = run:Pad(0, "CITADEL")
        citadel.components.bastion_pad:Setup(0, "CITADEL", "ballista", record and record.tier) -- now that it has its place: this also builds its solid part
        table.insert(world.bastion_pads, citadel)
        if record then citadel.components.bastion_pad:Resume(record) end
    end

    -- Spawn the ruined fortress
    for id, def in ipairs(FORTRESS.pads) do
        local px, pz = cx + def.dx, cz + def.dz
        local pad = SpawnPrefab("bastion_pad")
        if pad then
            pad.Transform:SetPosition(px, 0, pz)
            pad.Transform:SetRotation(def.rot or 0)
            local record = run:Pad(id, def.type)
            pad.components.bastion_pad:Setup(id, def.type, record and record.branch or def.branch, record and record.tier or FORTRESS.start_tier)
            if record then pad.components.bastion_pad:Resume(record) end
            table.insert(world.bastion_pads, pad)
        end
    end

    run:Finish()
    SyncState()

    -- Phase Announcements + Thronefall Dawn Rebuilds
    local last_phase = world.state.phase
    world:ListenForEvent("phasechanged", function(_, phase)
        if GameOver.IsOver() then return end
        local after_night = last_phase == "night"
        last_phase = phase
        if phase == "day" and after_night then -- the first day of a run is not a dawn
            if GameOver.OnNightSurvived(world.bastion_wave) then
                TheNet:Announce(string.format("The fortress has stood for %d nights. You have won!", world.bastion_wave))
                return
            end
            world.bastion_wave = world.bastion_wave + 1
            Market.Reset()
            local night, keep = world.bastion_wave - 1, citadel.components.bastion_pad
            local held = not keep.is_destroyed
            local paid, health, free = keep:Restore(night) -- first: without it the game can end
            local spent, back, ruins = keep.DawnForAll(world.bastion_pads)
            FortUpgrades.OnDawn(held)
            world:PushEvent("bastion_dawn")
            world.st_today = nil -- what the Forge does a limited number of times a day
            for _, p in ipairs(AllPlayers) do Frog.Ready(p) end
            SyncState()
            TheNet:Announce(string.format("Dawn (Day %d)! %s Treasury: %dg", world.bastion_wave,
                paid == 0 and health >= 1 and (ruins > 0 and "The Keep is whole." or "The fortress is repaired.") or string.format("Restoring the Keep cost %dg%s.", paid, health < 1 and string.format(", enough for %d%% of its health", math.floor(health * 100)) or ""), world.bastion_gold))
            if back > 0 then TheNet:Announce(string.format("Rebuilding what was destroyed cost %dg, for %d of %d pieces.", spent, back, back + ruins)) end
            if ruins > 0 then TheNet:Announce(string.format("Not enough gold: %s in ruins. Rebuild with U, for materials or gold.", ruins == 1 and "1 piece stays" or ruins .. " pieces stay")) end
            if keep.FreeDawn(night) and not keep.FreeDawn(night + 1) then TheNet:Announce("From tomorrow on, dawn rebuilds destroyed walls, gates, towers and boxes only for gold!") end
            if free then TheNet:Announce("There was no gold to put the Keep back up. It was patched up, but only this once: if it falls again, the game is over!") end
        elseif phase == "dusk" then
            TheNet:Announce("Dusk falls! Finish upgrading Gates & Towers before Night Siege!")
            local boss = Waves.Boss(world.bastion_wave)
            if boss then TheNet:Announce(string.format("Horror Night! The %s comes at nightfall, and there is no dawn until it falls.", ENEMY_DEFS[boss].name)) end
        elseif phase == "night" then
            TheNet:Announce(string.format("Night Siege Wave %d! Build locked — defend the Fortress!", world.bastion_wave))
            local new = Waves.NewIn(world.bastion_wave)
            if #new > 0 then TheNet:Announce("New monsters tonight: " .. table.concat(new, ", ") .. "!") end
            Bosses.Come(world.bastion_wave)
        end
    end)

    -- Day (calm sparse skirmishers outside Ring-0) vs Night (approaching siege waves)
    local horde_cap = GetModConfigData("horde_cap") or 250
    world:DoPeriodicTask(SPAWNING.interval, function()
        if #AllPlayers == 0 or GameOver.IsOver() then return end
        local grid = world.components.spatial_grid
        local active = (grid and grid:GetActiveCount() or 0) - #Bosses.Living()

        local is_night = world.state.isnight
        local is_dusk = world.state.isdusk
        local target_cap = is_night and horde_cap or (is_dusk and SPAWNING.dusk_cap or SPAWNING.day_cap) -- Small calm count during Day!
        if active >= target_cap then return end

        local progress = Waves.Progress(world.bastion_wave)
        local count = is_night and Waves.Count(progress, nil, Bosses.Others()) or 1
        for i = 1, math.min(count, target_cap - active) do
            local sx, sz = FindPassableSpawnNear(world, cx, cz, SPAWNING.min_distance, SPAWNING.max_distance)
            if sx and sz then
                local id = is_night and Waves.Pick(world.bastion_wave) or "swarmer" -- days stay calm
                Bosses.Mob(id, sx, sz, i, not is_night and "HUNTER" or nil)
            end
        end
    end)

    world:DoPeriodicTask(1, function()
        FortUpgrades.Tick(world)
        Dread.Tick(world)
    end)

    world:DoPeriodicTask(0.5, Wild.Tick)
    world:DoPeriodicTask(0.25, function()
        Bosses.Prey() -- ends a hunt in time
        if world.net and world.net.components.bastion_state then world.net.components.bastion_state:SetBoss(Bosses.Shown()) end
    end)

    -- The Butcher Mole: at random times, day or night, one at a time
    local calm = 0
    world:DoPeriodicTask(AMBUSH.check_every, function()
        local players = Ambush.Living(AllPlayers)
        if world._ambusher and world._ambusher:IsValid() then
            calm = 0
            return
        end
        if #players == 0 or GameOver.IsOver() then return end
        calm = calm + AMBUSH.check_every
        local day = Ambush.Today(world)
        if day.came < day.most and Ambush.Comes(world.bastion_wave, calm) then
            world._ambusher = Ambush.Start(players[math.random(#players)], Waves.Strength(Waves.Progress(world.bastion_wave)), Ambush.Growth(world.st_moles_beaten))
            if world._ambusher then day.came = day.came + 1 end
        end
    end)
end

-- Rotten food on the ground holds monsters up
local Bait = require("bait")
for _, id in ipairs(Bait.IDS) do
    AddPrefabPostInit(id, function(inst)
        if GLOBAL.TheWorld.ismastersim then Bait.Add(inst) end
    end)
end

-- Suspicious Marble scares monsters
local Scarecrow = require("scarecrow")
for _, id in ipairs(Scarecrow.IDS) do
    AddPrefabPostInit(id, function(inst)
        if GLOBAL.TheWorld.ismastersim then Scarecrow.Add(inst) end
    end)
end

-- The Forge's axe and pickaxe never wear out (DST: 100 and 33 uses). The mod's own weapons are not items.
for id in pairs(WEAPON_DATA.TOOLS) do
    AddPrefabPostInit(id, function(inst)
        if GLOBAL.TheWorld.ismastersim and inst.components.finiteuses then
            inst:RemoveComponent("finiteuses")
        end
    end)
end

-- Armour players can get never breaks. Against DST's own creatures it protects as much as against ours.
local ARMOUR = require("defs/equipment").ARMOUR
local obtainable = {}
for _, def in pairs(GEAR_DATA.GEAR) do
    if def.gives and ARMOUR[def.gives] then obtainable[def.gives] = true end
end
for _, def in pairs(CHARACTERS) do
    for _, id in ipairs(def.outfit or {}) do obtainable[id] = true end
end
for id in pairs(obtainable) do
    AddPrefabPostInit(id, function(inst)
        inst:AddTag("hide_percentage")
        if not GLOBAL.TheWorld.ismastersim then return end
        inst.components.armor:InitIndestructible(1 - 100 / (100 + ARMOUR[id].worn_armor))
        if ARMOUR[id].worn_speed then inst.components.equippable.walkspeedmult = ARMOUR[id].worn_speed end
    end)
end

AddPrefabPostInit("world", function(inst)
    if not inst.ismastersim then return end
    inst:AddComponent("spatial_grid")
    inst:AddComponent("xp_manager")
    inst:AddComponent("bastion_storage")
    inst:AddComponent("bastion_run")
    inst:DoTaskInTime(0.1, InitializeBastionArena)
end)

--------------------------------------------------------------------------------
-- 5. Player Initialization: Strip Survival Traps
--------------------------------------------------------------------------------
-- DST reads these for its texts, and sets the health of Wurt from them a moment after the start. Wilson's are left alone,
-- because every character starts from them.
for who, def in pairs(CHARACTERS) do
    if who ~= "wilson" then GLOBAL.TUNING[string.upper(who) .. "_HEALTH"] = def.base_health end
end

AddPlayerPostInit(function(inst)
    require("dst_skills_off").Apply(inst) -- on the server and on every client
    inst:AddComponent("bastion_burning") -- here too: clients draw the flames
    inst:AddComponent("bastion_hexed") -- and the webs
    inst._st_frog_kissed = GLOBAL.net_bool(inst.GUID, "st.frog_kissed")
    inst._st_lookout = GLOBAL.net_tinybyte(inst.GUID, "st.lookout", "st_lookoutdirty")

    if not GLOBAL.TheWorld or not GLOBAL.TheWorld.ismastersim then
        inst:ListenForEvent("st_lookoutdirty", Lookout.OnDirty)
        return
    end
    Lookout.Watch(inst)

    -- Hunger stays (owner's decision). Sanity, temperature and the darkness monster are switched off.
    if inst.components.sanity then
        inst.components.sanity.ignore = true -- its meter is hidden, so it must not drain either
    end
    if inst.components.temperature then
        inst.components.temperature.ignoretemp = true
    end
    if inst.components.grue then
        inst.components.grue:AddImmunity("bastion_mode")
    end
    -- Rain also halves what DST's own fire does to players
    local function OnRain(player) player.components.health.externalfiredamagemultipliers:SetModifier(player, Damage.Rain(), "st_rain") end
    inst:WatchWorldState("israining", OnRain)
    OnRain(inst)

    local passive = CHARACTERS[inst.prefab]
    if passive then inst.components.health:SetMaxHealth(passive.base_health) end -- before a saved game and the beard change it

    inst:AddComponent("proc_engine")
    inst:AddComponent("auto_attacker")
    inst:ListenForEvent("oneat", OnEat)

    inst:AddComponent("bastion_weakness")
    inst:AddComponent("bastion_backpack")
    inst:AddComponent("bastion_respawn")
    inst:DoPeriodicTask(1, CheckRespawn)
    inst:AddComponent("bastion_gear")
    inst:AddComponent("bastion_unlocks")
    inst:AddComponent("bastion_worn")
    inst:AddComponent("bastion_kept")
    if passive then
        inst:AddComponent(passive.component)
        inst:ListenForEvent("bastion_passive_changed", SendBuild)
    end
    for id, def in pairs(FORMS) do
        if def.who == inst.prefab then inst:AddComponent("bastion_" .. id) end
    end
    inst:DoPeriodicTask(0.5, CheckUnlocks)

    -- A moment later, when DST has loaded what it saved of this player
    inst:DoTaskInTime(0, function(player)
        if not player:IsValid() then return end
        local starter = CHARACTER_STARTERS[player.prefab] or "iron_broadsword"
        local back = player.components.bastion_kept:Begin(starter, GLOBAL.TheWorld.bastion_level or GLOBAL.TheWorld.components.bastion_run:Level())
        SendBuild(player)

        player:DoTaskInTime(0.6, function(p)
            if p:IsValid() and p.components.talker then
                p.components.talker:Say(back and "I am back!" or "Survive Together: gather wood and stone, and repair the fortress before night!")
            end
        end)
    end)
end)
