-- A simulated player for Tools/playtest_bot.py. Runs inside a private test server, through the same RPC handlers
-- a real client uses. Prints "BOT PASS|FAIL|INFO <name>: <detail>" and finally "BOT DONE".
local world = TheWorld
local ax, az = world.bastion_anchor_x, world.bastion_anchor_z
local bot
local seen, kills, damage_taken, damage_cause = {}, 0, 0, nil

local function say(kind, name, detail) print(string.format("BOT %s %s: %s", kind, name, tostring(detail or ""))) end
local function check(name, ok, detail) say(ok and "PASS" or "FAIL", name, detail) end
local function rpc(name, ...) return GetModRPCHandler("SurviveTogether", name)(bot, ...) end
local function in_pack(item) return bot.components.bastion_backpack.counts[item] or 0 end
local function stock(item, n) world.components.bastion_storage:Add(item, n) end
local function carried(item) return select(2, bot.components.inventory:Has(item, 1)) end
local function free_hand(player) return player.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS) end
local function shows(player, build) return player.AnimState:GetSymbolOverride("swap_object") == hash(build) end
local function give(item, n)
    while n > 0 do
        local e = SpawnPrefab(item)
        local size = e.components.stackable and math.min(n, e.components.stackable.maxsize) or 1
        if e.components.stackable then e.components.stackable:SetStackSize(size) end
        bot.components.inventory:GiveItem(e)
        n = n - size
    end
end
local function wait_until(fn, seconds)
    for _ = 1, seconds * 10 do
        if fn() then return true end
        Sleep(0.1)
    end
    return false
end
local function walk_to(x, z, seconds)
    bot.components.locomotor:GoToPoint(Vector3(x, 0, z), nil, true)
    return wait_until(function() return bot:GetDistanceSqToPoint(x, 0, z) < 4 end, seconds)
end

-- Runs fn with a stand-in camera, and always puts the real one back
local function with_camera(camera, fn)
    local real = TheCamera
    rawset(_G, "TheCamera", camera)
    local ok, err = pcall(fn)
    rawset(_G, "TheCamera", real)
    if not ok then error(err, 0) end
end

local steps = {}

-- Worlds are random: a direction from the Fortress with dry, empty ground at this distance, and this much room around it
local function open_ground(far, room)
    local dry_x, dry_z
    for i = 0, 31 do
        local dx, dz = math.cos(i * math.pi / 16), math.sin(i * math.pi / 16)
        local x, z, dry = ax + dx * far, az + dz * far, true
        for a = 0, 7 do
            for r = 0, room, 2 do dry = dry and world.Map:IsPassableAtPoint(x + math.cos(a * math.pi / 4) * r, 0, z + math.sin(a * math.pi / 4) * r) end
        end
        if dry then
            if #TheSim:FindEntities(x, 0, z, room, nil, { "INLIMBO", "FX" }, { "CHOP_workable", "MINE_workable", "blocker", "structure", "stump" }) == 0 then return dx, dz end
            dry_x, dry_z = dry_x or dx, dry_z or dz
        end
    end
    return dry_x or 0, dry_z or 1
end

local function find_pad(kind, dx, dz)
    for _, p in ipairs(world.bastion_pads) do
        local x, _, z = p.Transform:GetWorldPosition()
        if p.components.bastion_pad.pad_type == kind and (dx == nil or (math.abs(x - ax - dx) < 1 and math.abs(z - az - dz) < 1)) then
            return p.components.bastion_pad
        end
    end
end

function steps.fortress()
    local n, start = {}, require("defs/pads").FORTRESS.start_tier
    for _, p in ipairs(world.bastion_pads) do
        local bp = p.components.bastion_pad
        if bp.tier == start then n[bp.pad_type] = (n[bp.pad_type] or 0) + 1 end
    end
    check("the whole fortress stands at its starting level", n.GATE == 4 and n.WALL == 8 and n.TOWER == 4,
        string.format("level %d: %d gates, %d walls, %d towers", start, n.GATE or 0, n.WALL or 0, n.TOWER or 0))
    local floor = 0
    for i = 0, 5 do
        for j = 0, 5 do
            if world.Map:GetTileAtPoint(ax - 10 + i * 4, 0, az - 10 + j * 4) == WORLD_TILES.DESERT_DIRT then floor = floor + 1 end
        end
    end
    check("the fort has 36 floor tiles", floor == 36, floor)
    local portal = TheSim:FindFirstEntityWithTag("multiplayer_portal")
    check("players arrive in front of the Keep, where DST's portal is hidden", portal ~= nil and portal:GetDistanceSqToPoint(ax, 0, az - 5) < 0.01 and portal.entity:IsVisible() == false)
    check("the treasure box stands opposite the storage box", find_pad("TREASURY", -5, 5) ~= nil and find_pad("STORAGE", 5, -5) ~= nil and world.bastion_box == find_pad("STORAGE").inst)
end

-- Every look of every part of the fort, in the real engine: the animation plays, and the build has its picture
function steps.fort_art()
    local PadArt, wrong, n, e = require("defs/pad_art"), {}, 0, CreateEntity()
    e.entity:AddTransform()
    e.entity:AddAnimState()
    for _, file in ipairs(PadArt.ANIM_FILES) do
        if resolvefilepath_soft("anim/" .. file .. ".zip") == nil then wrong[#wrong + 1] = "no file " .. file end
    end
    local function try(build, bank, anim)
        n = n + 1
        e.AnimState:SetBank(bank); e.AnimState:SetBuild(build); e.AnimState:PlayAnimation(anim)
        if e.AnimState:GetBuild() ~= build or not e.AnimState:IsCurrentAnimation(anim) or (build:find("^st_") and not e.AnimState:BuildHasSymbol(anim)) then
            wrong[#wrong + 1] = build .. " " .. anim
        end
    end
    for view = 0, 7 do try("st_keep_ring", "st_keep_ring", "keep_ring_" .. view) end
    for kind, pieces in pairs(PadArt.PIECES) do
        for _, piece in ipairs(pieces) do
            for _, branch in ipairs({ "ballista", "bombard", "pylon", "sawkeep" }) do
                for tier = 0, kind == "CITADEL" and 5 or 3 do
                    for state = 0, 3 do
                        local build, anim, views = PadArt.GetPiece(kind, piece, branch, tier, state == 2, state == 1, state == 3)
                        for view = 0, views - 1 do try(build, build, anim .. "_" .. view) end
                    end
                end
            end
        end
    end
    e:Remove()
    check("every part of the fort has a drawing for every camera direction", #wrong == 0, n .. " looks. " .. table.concat(wrong, ", "))
    -- The wall runs without a gap from the gates to the towers, along all four sides
    local gaps, along = {}, { {}, {}, {}, {} }
    for _, p in ipairs(world.bastion_pads) do
        for _, piece in ipairs(p.components.bastion_pad.pieces or {}) do
            local x, _, z = piece.Transform:GetWorldPosition()
            x, z = x - ax, z - az
            if not piece.st_def.tower then
                for i, side in ipairs({ { z, x, 12 }, { z, x, -12 }, { x, z, 12 }, { x, z, -12 } }) do
                    if math.abs(side[1] - side[3]) < 0.1 then table.insert(along[i], side[2]) end
                end
            end
        end
    end
    for i, at in ipairs(along) do
        table.sort(at)
        if #at ~= 17 or math.abs(at[1] + 9.6) > 0.05 or math.abs(at[17] - 9.6) > 0.05 then gaps[#gaps + 1] = string.format("side %d: %d pieces", i, #at) end
        for k = 2, #at do if at[k] - at[k - 1] > 1.55 then gaps[#gaps + 1] = string.format("side %d at %.1f", i, at[k]) end end
    end
    check("the wall runs up to the towers on all four sides", #gaps == 0, table.concat(gaps, ", "))
end

function steps.gather()
    local attacker = bot.components.auto_attacker
    check("the starting weapon is held, and not an item", attacker.held == "flintlock_repeater" and free_hand(bot) == nil and shows(bot, "st_black_powder_gun"))
    stock("twigs", 1); stock("flint", 1)
    rpc("CraftGear", "axe")
    local axe = free_hand(bot)
    check("the forge puts an axe in the free hand", axe ~= nil and axe.prefab == "axe")
    if axe == nil then return end
    check("the weapon stays visible and in use", attacker.held == "flintlock_repeater" and shows(bot, "st_black_powder_gun"))
    local x, _, z = bot.Transform:GetWorldPosition()
    local trees = TheSim:FindEntities(x, 0, z, 40, { "tree", "CHOP_workable" }, { "INLIMBO", "stump", "burnt" })
    if trees[1] == nil then return say("INFO", "chop a tree", "no tree within 40 units") end
    local trouble, kind, felled, axe_seen = "", nil, false, false
    for i = 1, math.min(3, #trees) do -- a tree or its wood can lie where nobody gets to
        local tree = trees[i]
        kind = tree.prefab
        local tx, _, tz = tree.Transform:GetWorldPosition()
        for turn = 0, 7 do -- next to it: this is about the axe and the wood, not about finding a way there
            local px, pz = tx + 2 * math.cos(turn * math.pi / 4), tz + 2 * math.sin(turn * math.pi / 4)
            if world.Map:IsPassableAtPoint(px, 0, pz) then bot.Transform:SetPosition(px, 0, pz) break end
        end
        felled = wait_until(function()
            axe_seen = axe_seen or shows(bot, "swap_axe")
            if not tree:IsValid() or tree:HasTag("stump") then return true end
            if bot.bufferedaction == nil and bot.sg:HasStateTag("idle") then
                bot.components.locomotor:PushAction(BufferedAction(bot, tree, ACTIONS.CHOP, axe), true)
            end
        end, 15)
        if not felled then trouble = trouble .. "; could not fell " .. kind end
        Sleep(1.5)
        local target, since, blocked = nil, 0, {}
        wait_until(function()
            if target and target:IsValid() and not target:HasTag("INLIMBO") and GetTime() - since > 3 then -- something stands in the way: try the next piece
                local tx, _, tz = target.Transform:GetWorldPosition()
                trouble = trouble .. string.format("; gave up on %s %.1f away, state %s, action %s, %s", target.prefab, math.sqrt(bot:GetDistanceSqToInst(target)), tostring(bot.sg.currentstate.name),
                    tostring(bot.bufferedaction), world.Map:IsPassableAtPoint(tx, 0, tz) and "on land" or "in the water")
                blocked[target], target = true, nil
                bot:ClearBufferedAction()
                bot.components.locomotor:Stop()
                return
            end
            if bot.bufferedaction ~= nil or not bot.sg:HasStateTag("idle") then return end
            x, _, z = bot.Transform:GetWorldPosition()
            for _, e in ipairs(TheSim:FindEntities(x, 0, z, 10, { "_inventoryitem" }, { "INLIMBO" })) do
                if (e.prefab == "log" or e.prefab == "twigs") and not blocked[e] then -- a small twiggy tree drops no logs
                    if e ~= target then target, since = e, GetTime() end
                    bot.components.locomotor:PushAction(BufferedAction(bot, e, ACTIONS.PICKUP), true)
                    return
                end
            end
            return true
        end, 15)
        if in_pack("log") + in_pack("twigs") > 0 then break end
    end
    check("chop a tree", felled, kind)
    check("the axe is seen while it chops, then the weapon again", axe_seen and shows(bot, "st_black_powder_gun"))
    local wood = in_pack("log") + in_pack("twigs")
    check("picked up wood goes to the backpack", wood > 0 and carried("log") + carried("twigs") == 0, wood .. " logs and twigs" .. trouble)
end

function steps.backpack()
    local pack, storage = bot.components.bastion_backpack, world.components.bastion_storage
    bot.Transform:SetPosition(ax + 25, 0, az)
    local free = TUNING.WILSON_RUN_SPEED -- without a load
    give("rocks", 40)
    local loaded = bot.components.locomotor:GetRunSpeed()
    local slower = require("materials").Slowdown(pack.counts, bot) -- it also holds the wood from before
    check("a backpack full of rocks slows the player", slower > 0.2 and math.abs(loaded / free - (1 - slower)) < 0.01, string.format("speed %.1f to %.1f", free, loaded))
    local x, _, z = bot.Transform:GetWorldPosition()
    local left = 0
    for _, e in ipairs(TheSim:FindEntities(x, 0, z, 6, { "_inventoryitem" }, { "INLIMBO" })) do
        if e.prefab == "rocks" then left = left + e.components.stackable:StackSize() end
    end
    check("Wilson's backpack holds 20 and leaves the rest on the ground", pack:GetTotal() == 20 and left == 40 - in_pack("rocks"),
        string.format("%d carried, %d rocks on the ground", pack:GetTotal(), left))
    local rocks = in_pack("rocks")
    Sleep(1)
    check("nothing is stored from far away", pack:GetTotal() == 20)
    local bx, _, bz = world.bastion_box.Transform:GetWorldPosition()
    local real, heard = bot.SoundEmitter, {}
    bot.SoundEmitter = setmetatable({ PlaySound = function(_, sound, ...) heard[sound] = true; return real:PlaySound(sound, ...) end },
        { __index = function(_, key) return function(_, ...) return real[key](real, ...) end end })
    bot.Transform:SetPosition(bx + 2, 0, bz)
    Sleep(1)
    bot.SoundEmitter = real
    check("the storage box takes it all", pack:GetTotal() == 0 and (storage.counts.rocks or 0) >= rocks, (storage.counts.rocks or 0) .. " rocks stored")
    check("with the sound of a chest", heard["dontstarve/wilson/chest_open"] == true)
    check("and gives the speed back", bot.components.locomotor:GetRunSpeed() > free * 0.99)
    local logs = storage.counts.log or 0
    give("livinglog", 2)
    Sleep(1)
    check("two Living Logs become twenty logs in storage", (storage.counts.log or 0) == logs + 20 and (storage.counts.livinglog or 0) == 0, (storage.counts.log or 0) - logs)
    give("twiggy_nut", 3)
    local cone = bot.components.inventory:FindItem(function(i) return i.prefab == "twiggy_nut" end)
    check("tree cones stay in the inventory and can be planted", cone ~= nil and cone.components.stackable:StackSize() == 3 and cone.components.deployable ~= nil and in_pack("twiggy_nut") == 0)
    if cone then cone:Remove() end
    storage.counts.twiggy_nut = nil
    storage:Add("twiggy_nut", 45)
    Sleep(1.5)
    local cones = 0
    for _, e in ipairs(TheSim:FindEntities(bx, 0, bz, 6, { "_inventoryitem" }, { "INLIMBO" })) do
        if e.prefab == "twiggy_nut" then cones = cones + e.components.stackable:StackSize(); e:Remove() end
    end
    check("cones stored before come back in front of the box", cones == 45 and storage.counts.twiggy_nut == 0, cones)
end

-- With a pickaxe in the free hand the weapon goes on fighting
function steps.tool_fight()
    stock("twigs", 2); stock("flint", 2)
    rpc("CraftGear", "pickaxe")
    local pick = bot.components.inventory:FindItem(function(i) return i.prefab == "pickaxe" end)
    local function state() return string.format("free hand %s, weapon %s, doing %s, %s, %s", tostring(free_hand(bot)), tostring(bot.components.auto_attacker.held), bot.sg.currentstate.name,
        bot.components.locomotor:WantsToMoveForward() and "on the move" or "standing", bot.components.health:IsDead() and "dead" or "alive") end
    bot:ClearBufferedAction()
    bot.components.locomotor:Stop() -- the pose is only shown while standing still
    check("a second tool waits in the inventory", pick ~= nil, state())
    if pick then bot.components.inventory:Equip(pick) end
    local x, _, z = bot.Transform:GetWorldPosition()
    local mob = SpawnPrefab("horde_swarmer")
    mob.components.health:SetMaxHealth(5000)
    mob.components.horde_unit:ApplyStun(30)
    mob.Transform:SetPosition(x + 2, 0, z)
    seen.dart = nil
    local hit = wait_until(function() return mob.components.health.currenthealth < 5000 and seen.dart end, 6)
    check("the gun fights while a pickaxe is in the free hand", hit and free_hand(bot) and free_hand(bot).prefab == "pickaxe", string.format("%d damage dealt, %s", 5000 - mob.components.health.currenthealth, state()))
    mob:Remove()
end

function steps.eat()
    local health, hunger = bot.components.health, bot.components.hunger
    health:SetCurrentHealth(50); hunger:SetPercent(0.5)
    local hunger_before = hunger.current
    Sleep(1)
    check("hunger drains", hunger.current < hunger_before)
    hunger_before = hunger.current
    give("berries", 1)
    check("food stays in the inventory", carried("berries") == 1)
    local berries = bot.components.inventory:FindItem(function(i) return i.prefab == "berries" end)
    bot.components.eater:Eat(berries)
    check("eating heals and feeds", health.currenthealth > 50 and hunger.current > hunger_before,
        string.format("%.1f health, %.1f hunger", health.currenthealth - 50, hunger.current - hunger_before))
    health:SetCurrentHealth(health.maxhealth)
end

function steps.craft()
    for _, item in ipairs({ "log", "rocks", "cutgrass", "twigs", "flint" }) do stock(item, 60) end
    stock("marble", 1); stock("st_iron", 8); stock("minotaurhorn", 2)
    give("berries", 5) -- one is for the Healing Salve
    for _, id in ipairs({ "armour_padding", "stone_helmet", "honed_edge", "quickdraw_rig" }) do
        rpc("CraftGear", id)
        check("forge makes " .. id, bot.components.bastion_gear:GetLevel(id) == 1)
    end
    bot.components.health:SetCurrentHealth(50)
    local _, fruit = bot.components.inventory:Has("berries", 1)
    give("red_cap", 1)
    rpc("CraftGear", "healing_salve")
    check("the Healing Salve takes a mushroom and a berry", bot.components.health.currenthealth >= 90 and carried("red_cap") == 0 and carried("berries") == fruit - 1,
        string.format("%.0f health, %d of %d berries left", bot.components.health.currenthealth, carried("berries"), fruit))
    bot.components.health:SetCurrentHealth(bot.components.health.maxhealth)
    local inv, procs, before = bot.components.inventory, bot.components.proc_engine, bot.components.proc_engine.armor
    local ARMOUR = require("defs/equipment").ARMOUR
    for _, id in ipairs({ "football_helmet", "log_suit", "marble_suit" }) do rpc("CraftGear", id) end
    local helm, suit = inv:GetEquippedItem(EQUIPSLOTS.HEAD), inv:GetEquippedItem(EQUIPSLOTS.BODY)
    local marble = inv:FindItem(function(i) return i.prefab == "armormarble" end)
    check("forge armour is put on", helm and helm.prefab == "footballhat" and suit and suit.prefab == "armorwood" and marble ~= nil
        and procs.armor == before + ARMOUR.footballhat.worn_armor + ARMOUR.armorwood.worn_armor, procs.armor .. " armour")
    local speed = bot.components.locomotor:GetRunSpeed()
    inv:Equip(marble)
    check("the marble suit protects more but slows", procs.armor == before + ARMOUR.footballhat.worn_armor + ARMOUR.armormarble.worn_armor
        and math.abs(bot.components.locomotor:GetRunSpeed() / speed - ARMOUR.armormarble.worn_speed) < 0.01, procs.armor .. " armour, speed " .. bot.components.locomotor:GetRunSpeed())
    local worn_out = {}
    for _, piece in ipairs({ helm, suit, marble }) do
        piece.components.armor:TakeDamage(100000)
        if not piece:IsValid() then worn_out[#worn_out + 1] = "one broke" end
    end
    check("forge armour never breaks", #worn_out == 0 and marble:HasTag("hide_percentage"))
    for _, piece in ipairs({ helm, suit, marble }) do piece:Remove() end
    rpc("CraftGear", "houndskull")
    local hound = inv:GetEquippedItem(EQUIPSLOTS.HEAD)
    check("the unique Houndskull can be made", hound and hound.prefab == "st_houndskull" and procs.armor == before + 25, procs.armor .. " armour")
    if hound then hound:Remove() end
    rpc("CraftGear", "houndskull")
    check("but only once per team", inv:GetEquippedItem(EQUIPSLOTS.HEAD) == nil and world.components.bastion_storage.counts.minotaurhorn == 1)
    Sleep(1)
    check("gathering unlocks a powerup", bot.components.bastion_unlocks:IsUnlocked("weaponized_wet_goop"))
end

function steps.upgrade()
    stock("log", 80); stock("rocks", 80)
    local left, start = 0, require("defs/pads").FORTRESS.start_tier
    for _, p in ipairs(world.bastion_pads) do
        local bp = p.components.bastion_pad
        if bp.pad_type == "WALL" or bp.pad_type == "GATE" then
            bot.Transform:SetPosition(p.Transform:GetWorldPosition())
            Sleep(0.1)
            rpc("BuildNearestPad")
            if bp.tier ~= start + 1 then left = left + 1 end
        end
    end
    check("upgrade every wall and gate", left == 0, left .. " not upgraded")
end

-- Runs in a straight line for some seconds, without looking for a way around
local function run_straight(x, z, tx, tz, seconds)
    bot.Transform:SetPosition(ax + x, 0, az + z)
    Sleep(0.3)
    local furthest = 1e9
    for _ = 1, seconds * 20 do
        local px, _, pz = bot.Transform:GetWorldPosition()
        bot.components.locomotor:RunInDirection(math.deg(math.atan2(pz - az - tz, ax + tx - px)))
        furthest = math.min(furthest, math.max(math.abs(px - ax), math.abs(pz - az)))
        Sleep(0.05)
    end
    bot.components.locomotor:Stop()
    return furthest -- how close to the Fortress it got
end

-- Click-to-move from eight sides to the opposite one. Returns how many of them get stuck.
local function walk_around(x, z, r)
    local stuck = {}
    for k = 0, 7 do
        local a = math.rad(k * 45 + 10)
        bot.components.locomotor:Stop()
        bot.Transform:SetPosition(x + math.cos(a) * r, 0, z + math.sin(a) * r)
        Sleep(0.1)
        local tx, tz = x - math.cos(a) * r, z - math.sin(a) * r
        bot.components.locomotor:GoToPoint(Vector3(tx, 0, tz), nil, true)
        if not wait_until(function() return bot:GetDistanceSqToPoint(tx, 0, tz) < 1 end, 3) then stuck[#stuck + 1] = k * 45 + 10 end
    end
    bot.components.locomotor:Stop()
    return #stuck, table.concat(stuck, " ")
end

function steps.doors()
    local d = run_straight(5, 16, 5, 0, 2)
    check("a wall stops the player", d > 12 and d < 14, string.format("%.1f units from the Fortress", d))
    d = run_straight(16, 16, 0, 0, 3)
    check("so does the corner with its tower", d > 9.5, string.format("%.1f units", d))
    d = math.min(run_straight(12.2, 15, 7, 7, 3), run_straight(15, 12.2, 7, 7, 3))
    check("and nobody slips past the side of the tower", d > 9, string.format("%.1f units", d))
    local gate = find_pad("GATE", 0, 12)
    check("a gate is closed when nobody is near", not gate:IsOpen())
    d = run_straight(0, 16, 0, 0, 1)
    d = math.min(d, run_straight(0, 16, 0, 0, 2))
    check("the player runs in through a gate", d < 6, string.format("%.1f units", d))
    bot.Transform:SetPosition(ax, 0, az + 13.5)
    check("which opens for them", wait_until(function() return gate:IsOpen() end, 2))
    check("and its door swings open", gate.pieces[1].st_shown:find("^open_") ~= nil, gate.pieces[1].st_shown)
    bot.Transform:SetPosition(ax + 5, 0, az + 16)
    Sleep(0.3)
    check("click to move finds the way through the gate", walk_to(ax + 5, az + 8, 10))
    local wall = find_pad("WALL", 5, 12)
    wall:TakeDamage(1000000)
    d = run_straight(5, 16, 5, 0, 2)
    check("a broken wall lets the player through", d < 9, string.format("%.1f units", d))
    wall:OnDawn()
end

-- Every fortress upgrade at work
function steps.fort_upgrades()
    local procs, wall, tower = bot.components.proc_engine, find_pad("WALL", 5, 12), find_pad("TOWER", 11, 11)
    bot.components.health:SetInvincible(false)
    bot.Transform:SetPosition(ax, 0, az + 4)
    local function monster(dx, dz)
        local mob = SpawnPrefab("horde_swarmer")
        mob.components.health:SetMaxHealth(5000)
        mob.components.horde_unit:ApplyStun(30)
        mob.Transform:SetPosition(ax + dx, 0, az + dz)
        return mob
    end
    for _, id in ipairs({ "trampoline_battlements", "beefalo_wool_insulation", "night_shift_masons", "pointier_ammunition", "frozen_cannon_grease", "explosive_rubble", "cosy_hearth", "pop_up_spikes" }) do
        procs:AddPowerup(id, 1)
    end
    world:PushEvent("ms_setphase", "day")
    Sleep(1.2)
    -- The card only brings the plan of the hearth
    local OTHER = require("defs/fortress").OTHER
    local plan, price = world.bastion_hearth_site, OTHER.cosy_hearth.build_cost.gold
    bot.Transform:SetPosition(ax - 7, 0, az - 2.5)
    world:AddBastionGold(price - 1 - world.bastion_gold)
    rpc("BuildNearestPad")
    local poor = world.bastion_hearth == nil and world.bastion_gold == price - 1
    world:AddBastionGold(6)
    rpc("BuildNearestPad")
    check("the hearth's card brings a plan, and gold builds it", plan ~= nil and poor and world.bastion_hearth ~= nil and world.bastion_gold == 5 and not plan:IsValid(), price .. " gold")
    bot.Transform:SetPosition(ax, 0, az + 4)
    check("insulation: more health", math.abs(wall.max_hp - 250 * 1.15) < 0.1 and math.abs(wall.hp - wall.max_hp) < 0.1, wall.hp)
    local whole = true
    for _, kind in ipairs({ "CITADEL", "TREASURY", "STORAGE" }) do
        local part = find_pad(kind)
        whole = whole and math.abs(part.max_hp - require("defs/fortress").STRUCTURES[kind].hp[part.tier] * 1.15) < 0.1
    end
    check("also for the Keep and both boxes", whole, find_pad("CITADEL").max_hp .. " for the Keep")
    bot:StopUpdatingComponent(bot.components.auto_attacker) -- a hit from the bot's gun would replace the kick with its weaker push
    local mob = monster(5, 14)
    wall:TakeDamage(200, mob)
    local low = wall.hp
    Sleep(0.3)
    local _, _, z = mob.Transform:GetWorldPosition()
    check("trampoline: the wall kicks a biter away", z - az > 14.8, string.format("%.1f units", z - az - 14))
    bot:StartUpdatingComponent(bot.components.auto_attacker)
    mob.Transform:SetPosition(ax + 5, 0, az + 13.6)
    local spikes = {} -- only what the spikes do: towers shoot this monster too
    mob:ListenForEvent("healthdelta", function(_, data)
        if data.cause == "gate_thorns" then spikes[#spikes + 1] = { at = GetTime(), damage = -data.amount } end
    end)
    bot.components.health:SetPercent(0.5)
    local before = bot.components.health.currenthealth
    Sleep(2.2)
    check("masons: a damaged wall repairs itself", wall.hp > low + 2, string.format("+%.1f", wall.hp - low))
    check("hearth: players inside heal", bot.components.health.currenthealth >= before + 1.9, string.format("+%.1f", bot.components.health.currenthealth - before))
    local _, _, pushed = mob.Transform:GetWorldPosition()
    mob.components.horde_unit.ApplyKnockback = function() end -- or the bot's gun pushes it out of reach
    mob.Transform:SetPosition(ax + 5, 0, az + 13.6)
    wait_until(function() return #spikes >= 2 end, 9)
    local gap = #spikes >= 2 and spikes[2].at - spikes[1].at or 0
    check("spikes: 13.5 damage every 4 seconds, without a bite", #spikes == 2 and spikes[1].damage == 13.5 and spikes[2].damage == 13.5 and math.abs(gap - 4) < 0.3,
        string.format("%d hits, %.1fs apart; gunfire had pushed it %.1f units", #spikes, gap, pushed - az - 13.6))
    mob:Remove()
    mob = monster(16, 10)
    local hit = wait_until(function() return mob.components.health.currenthealth < 5000 end, 4)
    local shot = require("defs/fortress").TOWERS[tower.branch_id].base_damage * 1.2
    local shots = (5000 - mob.components.health.currenthealth) / shot
    check("ammunition: towers hit 20% harder", hit and math.abs(shots - math.floor(shots + 0.5)) < 0.01, string.format("%.1f shots of %.0f", shots, shot))
    check("grease: and slow their target", mob.components.horde_unit.slow_mult < 1, mob.components.horde_unit.slow_mult)
    mob:Remove()
    mob = monster(5, 14)
    Sleep(0.3)
    before = mob.components.health.currenthealth
    wall:TakeDamage(99999)
    check("rubble: a breaking wall explodes", before - mob.components.health.currenthealth >= 180, before - mob.components.health.currenthealth)
    mob:Remove()
    procs.powerups = {}
    wall:OnDawn(); tower:OnDawn()
    Sleep(1.2)
    check("without them everything is as before", wall.max_hp == 250 and wall.hp == 250, wall.hp)
    -- The hearth stays, and smokes food
    local hearth = world.bastion_hearth
    check("the Cosy Hearth stands in the fort and burns", hearth ~= nil and hearth:GetDistanceSqToPoint(ax - 7, 0, az - 4.5) < 0.01 and hearth.Light:IsEnabled() and hearth.AnimState:IsCurrentAnimation("smoker"))
    give("berries", 1)
    bot.Transform:SetPosition(ax - 5, 0, az - 4.5)
    BufferedAction(bot, hearth, ACTIONS.COOK, bot.components.inventory:FindItem(function(i) return i.prefab == "berries" end)):Do()
    local smoked, cooked = bot.components.inventory:FindItem(function(i) return i.prefab == "st_smoked_berries" end), SpawnPrefab("berries_cooked")
    check("food cooked on it is smoked and keeps ten times as long", smoked ~= nil and math.abs(smoked.components.perishable.perishremainingtime / cooked.components.perishable.perishremainingtime - 10) < 0.1 and smoked:GetDisplayName() == "Smoked Berries",
        smoked and smoked:GetDisplayName())
    if smoked then
        bot.components.health:SetCurrentHealth(40)
        bot.components.eater:Eat(smoked)
        check("and heals like cooked food", bot.components.health.currenthealth - 40 >= 2 * require("defs/player").SURVIVAL.heal_per_hunger * cooked.components.edible:GetHunger() - 0.1, bot.components.health.currenthealth - 40)
    end
    cooked:Remove()
    local Smoking, bad = require("smoking"), {}
    for raw, done in pairs(Smoking.FOODS) do
        local a, b = SpawnPrefab(raw), SpawnPrefab(Smoking.Name(raw))
        if a == nil or a.components.cookable == nil or a.components.cookable.product ~= done and type(a.components.cookable.product) ~= "function" or b == nil or b.components.edible == nil then bad[#bad + 1] = raw end
        if a then a:Remove() end
        if b then b:Remove() end
    end
    check("every smoked food exists", #bad == 0, table.concat(bad, ", "))
    -- The stall
    local Market = require("market")
    procs:AddPowerup("sales_stall", 1)
    Sleep(1.2)
    local blueprint, price = world.bastion_stall_site, OTHER.sales_stall.build_cost.gold
    bot.Transform:SetPosition(ax + 7, 0, az + 2.5)
    world:AddBastionGold(price + 3 - world.bastion_gold)
    rpc("BuildNearestPad")
    check("so does the stall's", blueprint ~= nil and world.bastion_gold == 3 and not blueprint:IsValid(), price .. " gold")
    local stall, counts = world.bastion_stall, world.components.bastion_storage.counts
    check("the sales stall opens", stall ~= nil and stall:GetDistanceSqToPoint(ax + 7, 0, az + 4.5) < 0.01 and stall.st_level:value() == 1 and stall.st_view.pieces[1].AnimState:GetBuild() == "st_stall_stand")
    world:AddBastionGold(200 - world.bastion_gold)
    bot.Transform:SetPosition(ax + 7, 0, az + 2)
    local logs, price = counts.log or 0, Market.Price("log", world.bastion_wave, 0)
    rpc("BuyMaterial", "log"); rpc("BuyMaterial", "log"); rpc("BuyMaterial", "marble")
    local paid = 200 - world.bastion_gold
    check("it sells logs, dearer each time, and no marble yet", counts.log == logs + 10 and paid == price + Market.Price("log", world.bastion_wave, 1) and (counts.marble or 0) == 0, paid .. " gold for 10 logs")
    local LEVELS, all = require("defs/market").LEVEL_PRICES, 0
    for _, price in ipairs(LEVELS) do all = all + price end
    world:AddBastionGold(LEVELS[1] - 1 - world.bastion_gold)
    rpc("UpgradeStall")
    local poor = stall.st_level:value()
    world:AddBastionGold(all + 200 - world.bastion_gold)
    for _ = 1, #LEVELS + 1 do rpc("UpgradeStall") end -- once too often
    check("its levels cost gold", poor == 1 and stall.st_level:value() == 6 and world.bastion_gold == 200, string.format("%d gold for 5 levels", all))
    rpc("BuyMaterial", "marble"); rpc("BuyMaterial", "meat"); rpc("BuyMaterial", "berries")
    for _, name in ipairs({ "stall", "hearth" }) do
        local bx, _, bz = world["bastion_" .. name].Transform:GetWorldPosition()
        local stuck, where = walk_around(bx, bz, 2.2)
        check("click-to-move does not get stuck on the " .. name, stuck == 0, string.format("%d of 8 walks got stuck %s", stuck, where))
    end
    local fire = world.bastion_hearth
    bot.Transform:SetPosition(ax + 5, 0, az + 2.5)
    Sleep(0.2)
    bot.components.locomotor:GoToEntity(fire, nil, true)
    check("a click on the hearth leads around the Keep", wait_until(function() return bot:GetDistanceSqToInst(fire) < 3.2 ^ 2 end, 5), string.format("%.1f units away", math.sqrt(bot:GetDistanceSqToInst(fire))))
    bot.components.locomotor:Stop()
    check("higher levels bring marble and meat", stall.st_level:value() == 6 and counts.marble == 1 and carried("meat") == 1, string.format("level %d", stall.st_level:value()))
    -- The Keep shoots, and melee weapons do not reach through a wall
    local shots, Queue = {}, world.QueueBastionAttack
    world.QueueBastionAttack = function(self, id, ...) shots[id] = (shots[id] or 0) + 1; return Queue(self, id, ...) end
    procs.powerups = {}
    bot.Transform:SetPosition(ax + 5, 0, az + 10.8)
    bot.components.auto_attacker:AddWeapon("iron_broadsword")
    bot.components.auto_attacker:HoldWeapon("iron_broadsword")
    mob = monster(5, 13.4)
    mob.components.health:SetMaxHealth(1000000)
    mob.components.horde_unit.ApplyKnockback = function() end
    Sleep(2.5)
    local blocked = shots.iron_broadsword or 0
    check("the Keep shoots arrows", (shots.keep or 0) >= 1, tostring(shots.keep))
    wall:TakeDamage(99999)
    Sleep(2.5)
    check("a sword does not reach through a wall, only through a gap", blocked == 0 and (shots.iron_broadsword or 0) >= 1, string.format("%d swings, then %d", blocked, shots.iron_broadsword or 0))
    world.QueueBastionAttack = Queue
    mob:Remove()
    wall:OnDawn()
    -- The Crawling Horror
    bot.Transform:SetPosition(ax + 5, 0, az + 3)
    Sleep(1.2)
    local speed = bot.components.locomotor:GetRunSpeed()
    local horrors = { SpawnPrefab("horde_crawling_horror"), SpawnPrefab("horde_crawling_horror") }
    for i, h in ipairs(horrors) do h.components.horde_unit:ApplyStun(30); h.components.health:SetMaxHealth(1000000); h.Transform:SetPosition(ax + 5 + i, 0, az + 6) end
    Sleep(1.5)
    local slowed = bot.components.locomotor:GetRunSpeed() / speed
    for _, h in ipairs(horrors) do h:Remove() end
    Sleep(1.5)
    check("a Crawling Horror close by slows by 5%, two do not add up", math.abs(slowed - 0.95) < 0.001 and math.abs(bot.components.locomotor:GetRunSpeed() - speed) < 0.001, string.format("%.1f%%", (1 - slowed) * 100))
end

-- "Kiss Frog": heals once a day, and the frog runs
function steps.frog()
    local Frog, health, kissed = require("frog"), bot.components.health, nil
    health:SetMinHealth(0); health:SetInvincible(false); health:SetMaxHealth(150)
    local x, z = ax, az + 4
    local frog = SpawnPrefab("frog")
    frog.entity:SetCanSleep(false)
    bot.Transform:SetPosition(x, 0, z)
    frog.Transform:SetPosition(x + 2, 0, z)
    local Queue = world.QueueBastionAttack
    world.QueueBastionAttack = function(w, id, ...) if id == "frog_kiss" then kissed = true end return Queue(w, id, ...) end
    check("frogs do not attack first", not frog:HasTag("hostile") and frog.components.combat.targetfn == nil)
    check("a kiss at full health is saved", Frog.Kiss(bot, frog) and Frog.CanKiss(bot, frog))
    health:SetPercent(0.5)
    bot.components.locomotor:PushAction(BufferedAction(bot, frog, ACTIONS.ST_KISSFROG), true)
    check("kissing a frog heals from half to full", wait_until(function() return health:GetPercent() > 0.99 end, 8), health.currenthealth)
    check("with glowing hearts", kissed)
    local fx, _, fz = frog.Transform:GetWorldPosition()
    check("the player blows a kiss", wait_until(function() return bot.AnimState:IsCurrentAnimation("emoteXL_kiss") end, 3))
    Sleep(2.5)
    local far = math.sqrt(frog:GetDistanceSqToPoint(fx, 0, fz))
    check("the frog runs away", far > 6, -- inside the fort a wall can stop it
         string.format("%.1f units in about 3 seconds", far))
    local many, short = {}, {}
    for k = 1, 16 do -- from all around the Keep, where the boxes, the stall and the walls are in the way
        local f, a = SpawnPrefab("frog"), k * math.pi / 8
        f.entity:SetCanSleep(false)
        f.Transform:SetPosition(ax + math.cos(a) * 5, 0, az + math.sin(a) * 5)
        many[k] = { f, f:GetPosition() }
    end
    Sleep(0.2)
    for _, m in ipairs(many) do Frog.Flee(m[1]) end
    Sleep(2.8)
    for k, m in ipairs(many) do
        local d = math.sqrt(m[1]:GetDistanceSqToPoint(m[2]:Get()))
        if d < 4 then short[#short + 1] = string.format("%d: %.1f", k, d) end
        m[1]:Remove()
    end
    check("16 frogs all around the Keep get away", #short == 0, #short == 0 and "all of them" or table.concat(short, ", "))
    health:SetPercent(0.5)
    check("only once a day", not Frog.CanKiss(bot, frog) and not Frog.Kiss(bot, frog) and health:GetPercent() < 0.55)
    world:PushEvent("ms_setphase", "night"); Sleep(0.5)
    world:PushEvent("ms_setphase", "day"); Sleep(0.5)
    check("dawn brings a new kiss", Frog.CanKiss(bot, frog))
    world.QueueBastionAttack = Queue
    frog:Remove()
end

-- Runs once around the fort, close along the inside of the walls
function steps.ring()
    local corner, side = 8.3, 10.7
    local way = { { 6, side }, { corner, corner }, { side, 6 }, { side, -6 }, { corner, -corner }, { 6, -side }, { -6, -side },
        { -corner, -corner }, { -side, -6 }, { -side, 6 }, { -corner, corner }, { -6, side }, { 0, side } }
    bot.components.health:SetInvincible(true)
    bot.Transform:SetPosition(ax, 0, az + side)
    Sleep(0.3)
    local stuck
    for _, p in ipairs(way) do
        local there = wait_until(function()
            local px, _, pz = bot.Transform:GetWorldPosition()
            if (px - ax - p[1]) ^ 2 + (pz - az - p[2]) ^ 2 < 0.5 then return true end
            bot.components.locomotor:RunInDirection(math.deg(math.atan2(pz - az - p[2], ax + p[1] - px)))
        end, 5)
        if not there then stuck = string.format("stuck on the way to %.0f, %.0f", p[1], p[2]) break end
    end
    bot.components.locomotor:Stop()
    check("the player can walk around along the inside of the walls", stuck == nil, stuck)
end

function steps.siege()
    -- Too tough for the towers to kill, so only the walls can stop them
    bot.Transform:SetPosition(ax + 3, 0, az)
    -- At a gate with dry land outside: enemies cannot leave the sea, and some worlds have it right behind the wall
    local gx, gz
    for _, side in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
        local dry = true
        for far = 13, 20 do
            for across = -3, 3 do
                dry = dry and world.Map:IsPassableAtPoint(ax + side[1] * far + side[2] * across, 0, az + side[2] * far + side[1] * across)
            end
        end
        if dry and gx == nil then gx, gz = side[1], side[2] end
    end
    if gx == nil then return say("INFO", "siege", "the sea is behind every gate in this world, so this was not tested") end
    -- Nothing solid on their way, such as a boulder or a pond
    for _, e in ipairs(TheSim:FindEntities(ax + gx * 18, 0, az + gz * 18, 9, nil, { "INLIMBO", "player" })) do
        local x, _, z = e.Transform:GetWorldPosition()
        if e.Physics and e.components.bastion_pad == nil and e.components.horde_unit == nil and math.max(math.abs(x - ax), math.abs(z - az)) > 13 then e:Remove() end
    end
    local mobs = {}
    for i = 1, 6 do
        mobs[i] = SpawnPrefab("horde_swarmer")
        mobs[i].components.health:SetMaxHealth(1000000)
        mobs[i].components.horde_unit.role = i % 2 == 0 and "SIEGER" or "HUNTER"
        mobs[i].Transform:SetPosition(ax + gx * 18 + gz * (i * 0.5 - 1.5), 0, az + gz * 18 + gx * (i * 0.5 - 1.5))
    end
    local function inside()
        local n = 0
        for _, m in ipairs(mobs) do
            local x, _, z = m.Transform:GetWorldPosition()
            if math.max(math.abs(x - ax), math.abs(z - az)) < 11 then n = n + 1 end
        end
        return n
    end
    local gate, citadel = find_pad("GATE", gx * 12, gz * 12), find_pad("CITADEL")
    Sleep(5)
    local bitten = wait_until(function() return gate.hp < gate.max_hp end, 5)
    local where = {}
    for i, m in ipairs(mobs) do
        local x, _, z = m.Transform:GetWorldPosition()
        where[i] = string.format("%.0f,%.0f", x - ax, z - az)
    end
    check("an intact gate holds enemies back and takes the damage", inside() == 0 and bitten,
        string.format("%d inside, gate %d/%d", inside(), gate.hp, gate.max_hp) .. (bitten and "" or ", gate at " .. gx * 12 .. "," .. gz * 12 .. ", monsters at " .. table.concat(where, " ")))
    gate:TakeDamage(1000000)
    local box, store = find_pad("TREASURY"), find_pad("STORAGE")
    citadel.hp, box.hp, store.hp = citadel.max_hp, box.max_hp, store.max_hp
    check("they pour in through a broken gate and bite a box or the Keep", wait_until(function() return inside() > 0 and (citadel.hp < citadel.max_hp or box.hp < box.max_hp or store.hp < store.max_hp) end, 10),
        string.format("%d inside, Keep %d/%d, treasure box %d/%d, storage box %d/%d", inside(), citadel.hp, citadel.max_hp, box.hp, box.max_hp, store.hp, store.max_hp))
    world:AddBastionGold(40 - world.bastion_gold)
    box:TakeDamage(1000000)
    check("a broken treasure box costs all the gold", world.bastion_gold == 0 and box.pieces[1].st_shown:find("^treasury_ruin"), box.pieces[1].st_shown)
    stock("rocks", 7)
    store:TakeDamage(1000000)
    local left = 0
    for _, n in pairs(world.components.bastion_storage.counts) do left = left + n end
    check("a broken storage box costs all the materials", left == 0 and store.pieces[1].st_shown:find("^storage_ruin"), store.pieces[1].st_shown)
    check("then they go for the Keep", wait_until(function() return citadel.hp < citadel.max_hp end, 10), string.format("Keep %d/%d", citadel.hp, citadel.max_hp))
    local speed = bot.components.locomotor:GetRunSpeed()
    citadel:TakeDamage(1000000)
    check("a fallen fortress weakens the player", bot.components.proc_engine.fallen_mult < 1 and bot.components.locomotor:GetRunSpeed() < speed,
        string.format("speed %.1f to %.1f", speed, bot.components.locomotor:GetRunSpeed()))
    for _, m in ipairs(mobs) do m:Remove() end
end

-- Our own art (art/README.md): on the character, as an icon and, for what is an item, on the ground
local function check_drawing(holder, weapon, name, step, worn_as, symbol)
    symbol = symbol or name
    local held_build, held_symbol = holder.AnimState:GetSymbolOverride(worn_as or "swap_object") -- the engine answers with hashes
    local art = {
        ["held build"] = held_build == hash(name),
        ["held symbol"] = held_symbol == hash(symbol),
        ["drawing on the ground"] = weapon == nil or (weapon.AnimState:GetBuild() == name and weapon.AnimState:BuildHasSymbol(symbol)),
        ["ground animation"] = weapon == nil or weapon.AnimState:IsCurrentAnimation("idle"),
        ["icon"] = GetInventoryItemAtlas(name .. ".tex") == "images/" .. name .. ".xml" and resolvefilepath_soft("images/" .. name .. ".xml") ~= nil,
    }
    local wrong = {}
    for what, right in pairs(art) do if not right then wrong[#wrong + 1] = what end end
    check(step, #wrong == 0, #wrong > 0 and "wrong: " .. table.concat(wrong, ", ") or nil)
end
function steps.fight()
    bot.components.auto_attacker:AddWeapon("iron_broadsword"); bot.components.auto_attacker:AddWeapon("hunters_longbow")
    world:PushEvent("ms_setphase", "night")
    Sleep(0.5)
    local start_level, picks = world.bastion_level, 0
    local ticks, clock = 0, os.clock()
    local counter = world:DoPeriodicTask(0, function() ticks = ticks + 1 end)
    local most = 0
    for i = 1, 100 do
        if i == 50 then bot.components.auto_attacker:HoldWeapon("iron_broadsword") end -- the gun first, then the sword
        if i % 40 < 25 then
            local a = i * 0.16 -- run around outside the wall, then stand for a while
            bot.components.locomotor:GoToPoint(Vector3(ax + math.cos(a) * 17, 0, az + math.sin(a) * 17), nil, true)
        else
            bot.components.locomotor:Stop()
        end
        if bot._bastion_draft then rpc("PickDraftChoice", 1); picks = picks + 1 end
        most = math.max(most, world.components.spatial_grid:GetActiveCount())
        Sleep(0.2)
    end
    counter:Cancel()
    -- Where the fight goes is luck, so fetch the gems and take a bite on purpose
    local stuck_at, since, skip, skipped = nil, 0, {}, 0
    wait_until(function()
        local gem, best
        for _, g in ipairs(world.components.xp_manager.gems) do
            local d = g:IsValid() and not skip[g] and g:GetDistanceSqToInst(bot)
            if d and (best == nil or d < best) then gem, best = g, d end
        end
        if gem ~= stuck_at then stuck_at, since = gem, GetTime() end
        if gem and GetTime() - since > 3 then skip[gem] = true; skipped = skipped + 1; bot.Transform:SetPosition(gem.Transform:GetWorldPosition()) -- behind a wall
        elseif gem then bot.components.locomotor:GoToPoint(gem:GetPosition(), nil, true) end
        if bot._bastion_draft then rpc("PickDraftChoice", 1); picks = picks + 1 end
        return picks > 0
    end, 25)
    say("INFO", "gems", string.format("%d left on the ground, %d out of reach, %d XP", #world.components.xp_manager.gems, skipped, world.bastion_xp or -1))
    bot.components.locomotor:Stop()
    bot:StopUpdatingComponent(bot.components.auto_attacker)
    local biter = SpawnPrefab("horde_swarmer")
    biter.components.health:SetMaxHealth(5000)
    local x, _, z = bot.Transform:GetWorldPosition()
    biter.Transform:SetPosition(x + 1, 0, z)
    wait_until(function() return damage_taken > 0 end, 8)
    biter:Remove()
    bot:StartUpdatingComponent(bot.components.auto_attacker)
    -- Which weapon swung while standing still is luck too, so stand next to one more enemy with the sword
    if not seen.atk then
        bot.components.auto_attacker:HoldWeapon("iron_broadsword")
        local target = SpawnPrefab("horde_swarmer")
        target.components.health:SetMaxHealth(5000)
        target.Transform:SetPosition(x + 2, 0, z)
        wait_until(function() return seen.atk end, 8)
        target:Remove()
    end
    bot.components.auto_attacker:HoldWeapon("iron_broadsword")
    Sleep(0.1)
    check_drawing(bot, nil, "st_knight_sword", "the broadsword shows our own drawing")
    -- The other drawings in use
    for _, t in ipairs({ { "flintlock_repeater", "st_black_powder_gun" }, { "hunters_longbow", "st_bow" } }) do
        local id, art = t[1], t[2]
        bot.components.auto_attacker:HoldWeapon(id)
        Sleep(0.1)
        check_drawing(bot, nil, art, id .. " shows our own drawing")
    end
    local bow_target = SpawnPrefab("horde_swarmer")
    bow_target.components.health:SetMaxHealth(5000)
    local bx, _, bz = bot.Transform:GetWorldPosition()
    bow_target.Transform:SetPosition(bx + 5, 0, bz)
    wait_until(function() return seen.slingshot and bow_target.components.health.currenthealth < 5000 end, 8) -- other enemies may be closer at first
    check("the bow is drawn and loosed while standing", seen.slingshot and bow_target.components.health.currenthealth < 5000)
    bow_target:Remove()
    if not seen.dart then
        bot.components.auto_attacker:HoldWeapon("flintlock_repeater")
        local target = SpawnPrefab("horde_swarmer")
        target.components.health:SetMaxHealth(5000)
        target.Transform:SetPosition(bx + 3, 0, bz)
        wait_until(function() return seen.dart end, 8)
        target:Remove()
    end
    bot.components.auto_attacker:HoldWeapon("iron_broadsword")
    check("enemies die", kills > 0, kills .. " killed, up to " .. most .. " alive at once")
    check("enemies hurt the player", damage_taken > 0, string.format("%d damage taken", damage_taken))
    check("level up and pick cards", world.bastion_level > start_level and picks > 0,
        string.format("team level %d to %d, %d cards picked", start_level, world.bastion_level, picks))
    for _, a in ipairs({ "atk", "dart" }) do check("attack animation " .. a, seen[a]) end
    say("INFO", "server speed", string.format("%.0f updates per second with up to %d enemies (30 is full speed)", ticks / math.max(0.01, os.clock() - clock), most))
end

-- How many monsters the server can move at once. They chase a player who cannot die.
function steps.crowd()
    bot.components.health:SetInvincible(true)
    bot:StopUpdatingComponent(bot.components.auto_attacker)
    world.bastion_wave = 1
    local alive = {}
    for _, size in ipairs({ 100, 200, 300 }) do
        while #alive < size do
            local a = #alive * 2.4
            local mob = SpawnPrefab(#alive % 7 == 0 and "horde_hound" or "horde_swarmer")
            mob.entity:SetCanSleep(false)
            mob.components.health:SetMaxHealth(100000)
            mob.Transform:SetPosition(ax + math.cos(a) * (18 + #alive % 9), 0, az + math.sin(a) * (18 + #alive % 9))
            alive[#alive + 1] = mob
        end
        Sleep(1)
        local ticks, clock = 0, os.clock()
        local counter = world:DoPeriodicTask(0, function() ticks = ticks + 1 end)
        Sleep(6)
        counter:Cancel()
        local rate = ticks / math.max(0.01, os.clock() - clock)
        if size == 200 then check("the server keeps up with 200 monsters", rate >= 25, string.format("%.0f updates per second (30 is full speed)", rate))
        else say("INFO", "server speed with " .. size .. " monsters", string.format("%.0f updates per second (30 is full speed)", rate)) end
    end
    for _, mob in ipairs(alive) do mob:Remove() end
    bot.components.health:SetInvincible(false)
end

-- A late night: every kind of monster comes, at full strength, and each of them walks, bites and dies
-- The Butcher Mole: first against a player who stands still, then against one who steps aside
function steps.mole()
    local Ambush, RULES = require("ambush"), require("defs/enemies").AMBUSH
    local health, grid = bot.components.health, world.components.spatial_grid
    health:SetInvincible(false)
    health:SetMaxHealth(50000)
    bot.components.locomotor:Stop()
    local ox, oz = open_ground(24, 6)
    local hx, hz = ax + ox * 24, az + oz * 24
    local SPAWNING = require("defs/enemies").SPAWNING -- no other monsters, or they would bite the bot and leave gems
    local day, dusk = SPAWNING.day_cap, SPAWNING.dusk_cap
    SPAWNING.day_cap, SPAWNING.dusk_cap = 0, 0
    world:PushEvent("ms_setphase", "day") -- the step before this one leaves a night
    Sleep(0.3)
    for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end
    bot.Transform:SetPosition(hx, 0, hz) -- outside: it leaves everyone inside alone
    Sleep(0.3)
    local quiet, last = GetTime(), damage_taken -- something from the fight before this may still land
    wait_until(function()
        if damage_taken ~= last then quiet, last = GetTime(), damage_taken end
        return GetTime() - quiet > 1
    end, 10)
    local mole = Ambush.Start(bot, 1)
    check("a mole starts digging", mole ~= nil)
    if mole == nil then return end
    local digger, before = mole.components.bastion_burrower, damage_taken
    local function in_grid()
        local x, _, z = mole.Transform:GetWorldPosition()
        for _, unit in ipairs(grid:QueryRadius(x, z, 3)) do if unit == mole then return true end end
        return false
    end
    Sleep(0.3)
    mole.components.health:DoDelta(-50)
    check("nothing can hit it below ground", digger.state == "dig" and not in_grid() and mole.components.health.currenthealth == require("defs/enemies").ENEMIES.butcher_mole.health and mole.AnimState:IsCurrentAnimation("walk_loop"), digger.state)
    local warned = wait_until(function() return digger.state == "warn" end, 8)
    check("it digs to the player and warns first", warned and damage_taken == before, damage_taken > before and string.format("%.0f damage from %s", damage_taken - before, tostring(damage_cause)) or "")
    mole.components.health:SetMaxHealth(100000)
    wait_until(function() return digger.state == "burst" end, 3)
    local burst = damage_taken - before
    Sleep(0.2)
    check("it bursts out, hurts, and can be hit", burst > 0 and in_grid(), string.format("%.0f damage", burst))
    local slashed = wait_until(function() return mole.AnimState:IsCurrentAnimation("action") end, 3)
    wait_until(function() return digger.state == "dive" end, 8)
    check("it slashes, and your weapon hits it", slashed and damage_taken - before > burst + 14 and mole.components.health.currenthealth < 100000,
        string.format("%.0f damage taken, %.0f dealt", damage_taken - before, 100000 - mole.components.health.currenthealth))
    local again = wait_until(function() return digger.state == "warn" end, 8)
    check("then dives and comes again", again and not in_grid(), string.format("%s, %s", digger.state, in_grid() and "can be hit" or "cannot be hit"))
    bot.Transform:SetPosition(hx - oz * 5, 0, hz + ox * 5)
    before = damage_taken
    wait_until(function() return digger.state == "up" end, 3)
    check("stepping aside dodges it", damage_taken == before)
    check("and it follows", wait_until(function() return digger.state == "dig" end, 8)) -- it stays up for 5 seconds as long as it can throw stones
    check("it is calm while healthy", not digger.enraged)
    mole.components.health:SetVal(mole.components.health.maxhealth * 0.3)
    wait_until(function() return digger.state == "up" end, 8)
    check("and enraged when badly hurt", digger.enraged and digger:Rage() > 1)
    bot._bastion_draft = nil
    local beaten = world.st_moles_beaten or 0
    mole.components.health:SetVal(0)
    Sleep(0.3)
    check("killing it makes the next one stronger", world.st_moles_beaten == beaten + 1, world.st_moles_beaten)
    local gem = TheSim:FindEntities(hx, 0, hz, 25)
    local found
    for _, e in ipairs(gem) do if e.prefab == "xp_gem" then found = true end end
    Sleep(1.2)
    check("it dies and leaves XP", not mole:IsValid() and (found or world.bastion_xp > 0))
    -- Its two rewards, one after the other
    local Loot, DROPS = require("loot"), require("defs/rarity").DROPS
    local function reward(roll, tier_roll)
        bot._bastion_draft, bot._bastion_drafts_waiting = nil, nil
        local victim = SpawnPrefab("horde_butcher_mole")
        victim.Transform:SetPosition(ax + 4, 0, az - 4)
        local got = Loot.OnDeath(victim, roll, tier_roll, 1, 1)
        victim:Remove()
        return got
    end
    check("killing it can give everyone cards", reward(0) == "cards" and bot._bastion_draft ~= nil and #bot._bastion_draft.choices == 3 and bot._bastion_draft.source == "mole_cards")
    local rare = reward(0.99, 0)
    local item
    for _, e in ipairs(TheSim:FindEntities(ax + 4, 0, az - 4, 3)) do if e.prefab == rare then item = e end end
    local where = {} -- missing once on 2027-01-01 and never again in 920 drops: TODO-21
    for _, e in ipairs(item and {} or TheSim:FindEntities(ax, 0, az, 60)) do
        if e.prefab == rare then where[#where + 1] = string.format("%.1f,%.1f", e.Transform:GetWorldPosition() - ax, select(3, e.Transform:GetWorldPosition()) - az) end
    end
    check("or something unique", table.contains(DROPS.unique, rare) and bot._bastion_draft == nil and item ~= nil,
        item and rare or string.format("%s, not next to the body but at: %s, pack %d, draft %s", tostring(rare), table.concat(where, " "), in_pack(rare), tostring(bot._bastion_draft)))
    if item then
        local had = in_pack(rare)
        bot.components.inventory:GiveItem(item)
        check("which goes into the backpack", in_pack(rare) == had + 1, in_pack(rare))
    end
    bot._bastion_draft, bot._bastion_drafts_waiting = nil, nil
    local left, lying = Loot.Nuggets(ax + 4, az - 4, 0, 0.7), 0 -- the fifth of six numbers
    for _, e in ipairs(TheSim:FindEntities(ax + 4, 0, az - 4, 3)) do
        if e.prefab == "goldnugget" then lying = lying + e.components.stackable:StackSize(); e:Remove() end
    end
    check("and it can leave gold nuggets", left == 5 and lying == 5, lying)
    local first, later = Ambush.Start(bot, 1), Ambush.Start(bot, 1, Ambush.Growth(10))
    local u1, u2 = first.components.horde_unit, later.components.horde_unit
    check("after ten kills the mole is x1.28 stronger and worth more XP", later.components.health.maxhealth == 1024 and math.abs(u2.attack_damage / u1.attack_damage - 1.025 ^ 10) < 0.001 and u1.xp_value == 80 and u2.xp_value == 102,
        string.format("%d health, %.1f damage, %d XP", later.components.health.maxhealth, u2.attack_damage, u2.xp_value))
    first:Remove()
    later:Remove()
    local bx, _, bz = bot.Transform:GetWorldPosition()
    -- Holding space: the nearest gem or gift, as an action like DST's own
    for _, g in ipairs(world.components.xp_manager.gems) do if g:IsValid() then g:Remove() end end
    world.components.xp_manager.gems = {}
    bot:AddComponent("playeractionpicker") -- DST gives both only to players with a screen
    bot:AddComponent("playercontroller")
    local control = bot.components.playercontroller
    control.IsEnabled = function() return true end
    for _, e in ipairs(TheSim:FindEntities(bx, 0, bz, 12, nil, { "INLIMBO", "player" }, { "_inventoryitem", "pickable" })) do e:Remove() end -- a bush or something dropped may be closer
    local far_gem = world.components.xp_manager:SpawnGem(bx + 5, bz, 3)
    local act = control:GetActionButtonAction()
    check("space picks up a gem", act ~= nil and act.target == far_gem and act.action == ACTIONS.ST_GRAB, act and tostring(act.target) or "no action")
    local xp, level = world.bastion_xp, world.bastion_level
    if act then bot.components.locomotor:PushAction(act, true) end
    check("by walking to it", wait_until(function() return world.bastion_xp ~= xp or world.bastion_level ~= level end, 4))
    bot:RemoveComponent("playercontroller")
    bot:RemoveComponent("playeractionpicker")
    bot.components.locomotor:Stop()
    bot.Transform:SetPosition(bx, 0, bz)
    local gift = Loot.Gift(bx + 6, bz)
    Sleep(1)
    check("a gift box waits until someone comes close", gift:IsValid() and not gift.opened and gift.AnimState:IsCurrentAnimation("idle_large2") and bot._bastion_draft == nil)
    gift.Transform:SetPosition(bx + 1, 0, bz)
    check("then it opens and gives cards", wait_until(function() return bot._bastion_draft ~= nil end, 3) and bot._bastion_draft.source == "gift_box"
        and #bot._bastion_draft.choices == 3 and gift.AnimState:IsCurrentAnimation("unwrap"))
    Sleep(1)
    check("and is gone", not gift:IsValid())
    for _, list in pairs(DROPS) do
        for _, id in ipairs(list) do
            local piece = SpawnPrefab(id)
            check("loot " .. id .. " exists and fits the backpack", piece ~= nil and bot.components.bastion_backpack:Takes(piece))
            if piece then piece:Remove() end
        end
    end
    bot._bastion_draft = nil
    mole = Ambush.Start(bot, 1)
    mole.components.health:SetMaxHealth(100000)
    mole.components.bastion_burrower.rounds = RULES.ambush_rounds - 1
    check("it gives up in the end", wait_until(function() return not mole:IsValid() end, 20))
    bot.Transform:SetPosition(hx, 0, hz)
    mole = Ambush.Start(bot, 1)
    digger, before = mole.components.bastion_burrower, damage_taken
    Sleep(0.3)
    bot.Transform:SetPosition(ax + 4, 0, az + 8)
    local keep = find_pad("CITADEL")
    local keep_hp = keep.hp
    local function broken()
        local out = {}
        for _, p in ipairs(world.bastion_pads) do if p.components.bastion_pad.is_destroyed then out[#out + 1] = p.components.bastion_pad:GetName() end end
        return out
    end
    for _ = 1, 3 do
        if wait_until(function() return #broken() > 0 or not mole:IsValid() end, 14) and #broken() > 0 then break end
        if mole:IsValid() then mole:Remove() end -- it came up inside without crossing the line: once more from outside
        bot.Transform:SetPosition(hx, 0, hz)
        mole = Ambush.Start(bot, 1)
        digger = mole.components.bastion_burrower
        Sleep(0.3)
        bot.Transform:SetPosition(ax + 4, 0, az + 8)
    end
    check("it digs into the fortress and brings down what it digs under", #broken() > 0, table.concat(broken(), ", "))
    check("but it does not hurt the Keep", keep.hp == keep_hp, keep.hp)
    Sleep(1)
    require("lookout").Climb(bot, keep.inst)
    if mole:IsValid() then mole:Remove() end
    for _, p in ipairs(world.bastion_pads) do p.components.bastion_pad:OnDawn() end
    mole = Ambush.Start(bot, 1)
    digger, before, keep_hp = mole.components.bastion_burrower, damage_taken, keep.hp
    local up_at
    local stoned = wait_until(function()
        if digger.state == "up" and up_at == nil then local mx, _, mz = mole.Transform:GetWorldPosition(); up_at = math.max(math.abs(mx - ax), math.abs(mz - az)) end
        return keep.hp < keep_hp
    end, 25)
    check("with somebody on the Keep it stays outside the walls and throws stones at them and at the Keep", stoned and #broken() == 0 and up_at ~= nil and up_at > 12 and damage_taken > before,
        string.format("%.1f from the middle, Keep -%.0f, player -%.0f", up_at or -1, keep_hp - keep.hp, damage_taken - before))
    require("lookout").Down(bot)
    mole:Remove()
    bot.Transform:SetPosition(hx, 0, hz)
    Sleep(0.3)
    mole = Ambush.Start(bot, 1)
    digger = mole.components.bastion_burrower
    wait_until(function() return digger.state == "up" end, 12)
    bot.Transform:SetPosition(hx + ox * 10, 0, hz + oz * 10)
    before = damage_taken
    check("and at whoever runs away from it", wait_until(function() return damage_taken > before end, 5) and digger.state == "up", string.format("%.0f damage", damage_taken - before))
    mole:Remove()
    local visits = Ambush.Today(world)
    check("one to three moles in a wave", visits.wave == world.bastion_wave and visits.most >= 1 and visits.most <= 3, visits.most)
    for _, p in ipairs(world.bastion_pads) do p.components.bastion_pad:OnDawn() end
    -- The cards that work at once
    local function pick(card)
        bot._bastion_draft, bot._bastion_drafts_waiting = nil, nil
        world:PushEvent("bastion_bonus_cards", "gift_box")
        bot._bastion_draft.choices[1] = card
        rpc("PickDraftChoice", 1)
    end
    local stored = world.components.bastion_storage.counts
    local rocks = stored.rocks or 0
    health:SetPercent(0.3)
    bot.components.hunger:SetPercent(0.2)
    pick({ kind = "heal", id = "heal_card" })
    check("the healing card fills the stomach too", bot.components.hunger:GetPercent() > 0.99, string.format("%d%%", bot.components.hunger:GetPercent() * 100))
    pick({ kind = "supply", id = "rocks", amount = 25 })
    check("cards can heal at once and bring a stack of rocks", health:GetPercent() == 1 and stored.rocks == rocks + 25, string.format("%d%% health, %d rocks", health:GetPercent() * 100, stored.rocks - rocks))
    local gems = world.components.xp_manager
    for _, g in ipairs(gems.gems) do if g:IsValid() then g:Remove() end end
    gems.gems = {}
    local six = {}
    for i = 1, 6 do six[i] = gems:SpawnGem(hx + i, hz, 1) end
    local function Left() -- of these six: towers may kill something meanwhile, and that leaves gems too
        local n = 0
        for _, g in ipairs(six) do if g:IsValid() then n = n + 1 end end
        return n
    end
    Sleep(1)
    local waiting = Left()
    pick({ kind = "gems", id = "gem_card" })
    SPAWNING.day_cap, SPAWNING.dusk_cap = day, dusk
    check("a card calls every gem on the ground", waiting == 6 and wait_until(function() return Left() == 0 end, 4), string.format("%d of 6 left, %d others", Left(), #gems.gems - Left()))
    bot._bastion_draft, bot._bastion_drafts_waiting = nil, nil
end

-- Every weapon pushes enemies as far as its knockback says, and no further
function steps.knockback()
    local WEAPONS = require("defs/weapons").WEAPONS
    local short, ox, oz = {}, open_ground(30, 5)
    local function push(def, weaker)
        local mob = SpawnPrefab("horde_swarmer")
        mob.components.health:SetMaxHealth(100000)
        mob.Transform:SetPosition(ax + ox * 30, 0, az + oz * 30)
        Sleep(0.1)
        mob.components.horde_unit:ApplyStun(30)
        local x, _, z = mob.Transform:GetWorldPosition()
        mob.components.horde_unit:ApplyKnockback(0.6, 0.8, def.knockback)
        if weaker then Sleep(0.05); mob.components.horde_unit:ApplyKnockback(-0.8, 0.6, weaker) end
        Sleep(0.4)
        local far = math.sqrt(mob:GetDistanceSqToPoint(x, 0, z))
        mob:Remove()
        return far, far >= def.knockback * 0.1 and far <= def.knockback * 0.2
    end
    local both, whole = push(WEAPONS.sledgehammer, WEAPONS.flintlock_repeater.knockback)
    if not whole then both, whole = push(WEAPONS.sledgehammer, WEAPONS.flintlock_repeater.knockback) end
    check("a weaker push does not cut a stronger one short", whole, string.format("%.1f units", both))
    do -- a weak slow does not stretch a strong one
        local SKILLS = require("defs/powerups")
        local grease, goop = SKILLS.frozen_cannon_grease, SKILLS.weaponized_wet_goop
        local mob = SpawnPrefab("horde_swarmer")
        mob.components.health:SetMaxHealth(100000)
        mob.Transform:SetPosition(ax + ox * 30, 0, az + oz * 30)
        local unit, from = mob.components.horde_unit, GetTime()
        unit:ApplyStun(30)
        unit:ApplySlow(grease.slowest, grease.slow_duration)
        unit:ApplySlow(goop.slow_mult, goop.duration)
        unit.ApplySlow = function() end -- the cards picked before can make the towers slow it too
        local at_first = unit.slow_mult
        local over = wait_until(function() return unit.slow_mult == 1 end, goop.duration + 2)
        local lasted = GetTime() - from
        check("a weaker slow does not make a stronger one last longer", at_first == grease.slowest and over and math.abs(lasted - grease.slow_duration) < 0.3, string.format("%.1fs at %.0f%% speed", lasted, at_first * 100))
        mob:Remove()
    end
    for id, def in pairs(WEAPONS) do
        local far, good = push(def)
        if not good then -- an animal or a plant can be in the way, but not twice
            say("INFO", "push of " .. id .. " measured again", string.format("%.1f units", far))
            far, good = push(def)
        end
        short[#short + 1] = string.format("%s %.1f", id, far)
        if not good then short.bad = true end
    end
    local mob = SpawnPrefab("horde_swarmer")
    mob.components.health:SetMaxHealth(100000)
    mob.Transform:SetPosition(ax + ox * 30, 0, az + oz * 30)
    mob.Physics:SetMotorVelOverride(5, 0, 0)
    Sleep(0.1)
    mob.components.horde_unit:ApplyStun(30)
    Sleep(0.1)
    local sx, _, sz = mob.Transform:GetWorldPosition()
    Sleep(1)
    check("a stunned monster stays where it is", mob:GetDistanceSqToPoint(sx, 0, sz) < 0.01, string.format("moved %.2f", math.sqrt(mob:GetDistanceSqToPoint(sx, 0, sz))))
    mob:Remove()
    table.sort(short)
    check("every weapon pushes enemies, and the push ends", not short.bad, table.concat(short, ", "))
end

function steps.waves()
    local ENEMIES, wave = require("defs/enemies").ENEMIES, world.bastion_wave
    bot.components.health:SetMaxHealth(50000)
    -- By day monsters leave players near the fort alone, so stand well outside it
    local ox, oz = open_ground(27, 5)
    bot.Transform:SetPosition(ax + ox * 24, 0, az + oz * 24)
    bot:StopUpdatingComponent(bot.components.auto_attacker) -- every hit pushes them back, which can hold a slow one off for seconds
    for id, def in pairs(ENEMIES) do
        if def.role ~= "ambusher" then
        local mob = SpawnPrefab("horde_" .. id)
        local unit = mob.components.horde_unit
        local build, broken = mob.AnimState:GetBuild(), {}
        for _, anim in ipairs({ unit.anims.idle, unit.anims.walk, unit.anims.death or "death", unpack(unit.anims.bite) }) do
            mob.AnimState:PlayAnimation(anim)
            if mob.AnimState:GetCurrentAnimationLength() <= 0.1 and anim ~= "idle" then broken[#broken + 1] = anim end
        end
        unit.current_anim = nil
        bot.components.locomotor:Stop()
        local x, _, z = bot.Transform:GetWorldPosition()
        mob.components.health:SetMaxHealth(1000000)
        if def.spit_speed then unit.attack_range = 3 end -- or it would not have to walk; steps.newcomers has the full range
        mob.Transform:SetPosition(ax + (x - ax) * 1.25, 0, az + (z - az) * 1.25)
        local before = damage_taken
        local walked = wait_until(function() return mob.AnimState:IsCurrentAnimation(unit.anims.walk) end, 3)
        local started = GetTime()
        local bitten = wait_until(function() return unit.current_anim == "bite" and damage_taken > before end, 8)
        local took = GetTime() - started
        mob.components.health:Kill()
        Sleep(unit.dies_in + 0.3)
        check(def.name .. " walks, bites and dies", #broken == 0 and walked and bitten and not mob:IsValid(),
            string.format("build %s, walked %s, bitten %s after %.1fs, missing animations: %s", tostring(build), tostring(walked), tostring(bitten), took, table.concat(broken, " ")))
        end
    end
    bot:StartUpdatingComponent(bot.components.auto_attacker)
    local late = 21 -- all of them have appeared by then
    world.bastion_wave = late
    world:PushEvent("ms_setphase", "night")
    local Waves = require("waves")
    local seen_kinds = {}
    local function look()
        for _, mob in ipairs(TheSim:FindEntities(ax, 0, az, 60, { "horde_enemy" })) do
            local id = mob.prefab:sub(7)
            if not mob.bot_checked and not mob.components.health:IsDead() then
                mob.bot_checked = true
                if math.abs(mob.components.health.maxhealth / ENEMIES[id].health - Waves.Strength(Waves.Progress(late))) < 0.02 then seen_kinds[id] = (seen_kinds[id] or 0) + 1 end
            end
        end
        for id, def in pairs(ENEMIES) do if def.role ~= "ambusher" and not def.wave_boss and not seen_kinds[id] then return false end end
        return true
    end
    local WAVES = require("defs/enemies").WAVES
    local share, most = WAVES.new_share, WAVES.new_share_max
    WAVES.new_share, WAVES.new_share_max = 0.6, 0.6 -- many more of the rare ones, or this depends on luck
    local all = wait_until(look, 40)
    WAVES.new_share, WAVES.new_share_max = share, most
    local list = {}
    for id, n in pairs(seen_kinds) do list[#list + 1] = id .. " " .. n end
    table.sort(list)
    check("wave 21 brings every monster at its full strength", all, table.concat(list, ", "))
    for _, mob in ipairs(TheSim:FindEntities(ax, 0, az, 60, { "horde_enemy" })) do mob:Remove() end
    world.bastion_wave = wave
end

function steps.dawn()
    local wave, tower = world.bastion_wave, find_pad("TOWER")
    tower:TakeDamage(100)
    local wall = find_pad("WALL", -5, -12)
    wall.hp, wall.is_destroyed = wall.max_hp, false
    wall:TakeDamage(wall.max_hp * 0.6)
    check("a wall below half of its health looks damaged", wall.pieces[1].st_shown:find("^hurt_") and wall.pieces[5].st_shown:find("^hurt_"))
    local RULES, keep = require("defs/fortress").RULES, find_pad("CITADEL")
    local price, missing = RULES.restore_gold + RULES.restore_gold_per_wave * (wave - 1), 1 - keep.hp / keep.max_hp
    world:AddBastionGold(100 - world.bastion_gold)
    local AddGold, paid = world.AddBastionGold, 0
    world.AddBastionGold = function(w, n) -- only what is paid: towers may still bring in gold for a kill
        paid = paid + math.max(0, -n)
        return AddGold(w, n)
    end
    local procs, gems, mine = bot.components.proc_engine, world.components.xp_manager, {}
    local function scatter() -- eight gems far from everyone
        for _, g in ipairs(gems.gems) do if g:IsValid() then g:Remove() end end
        gems.gems, mine = {}, {}
        for i = 1, 8 do mine[i] = gems:SpawnGem(ax - 40 - i, az, 1) end
    end
    local function lying() local n = 0; for _, g in ipairs(mine) do if g:IsValid() then n = n + 1 end end return n end
    procs.powerups.morning_cleanup_crew = 2
    scatter()
    world:PushEvent("ms_setphase", "day")
    Sleep(1)
    world.AddBastionGold = AddGold
    check("the Keep is restored for gold", missing > 0 and keep.hp == keep.max_hp and paid == math.ceil(price * missing - 1e-6), string.format("%d gold for %.0f%% of its health", paid, missing * 100))
    check("the treasure box is rebuilt", not find_pad("TREASURY").is_destroyed)
    check("and so is the storage box", not find_pad("STORAGE").is_destroyed)
    check("and whole again at dawn", wall.pieces[1].st_shown:find("^full_"), wall.pieces[1].st_shown)
    check("dawn repairs what is damaged", tower.hp == tower.max_hp, tower.hp .. " health")
    check("dawn rebuilds the fortress and ends the weakness", not keep.is_destroyed and bot.components.proc_engine.fallen_mult == 1)
    check("Wilson's beard grows", bot.components.bastion_beard.level == 1, bot.components.health.maxhealth .. " maximum health")
    check("dawn starts the next wave", world.bastion_wave == wave + 1, "wave " .. world.bastion_wave)
    Sleep(2)
    check("no gems are swept up after a night in which the Keep fell", lying() == 8, lying() .. " of 8 left")
    world:PushEvent("ms_setphase", "night")
    Sleep(1)
    scatter()
    keep.hp = keep.max_hp
    world:PushEvent("ms_setphase", "day")
    check("after a good night the crew brings in three quarters of them", wait_until(function() return lying() == 2 end, 5), lying() .. " of 8 left")
    Sleep(1)
    check("and leaves the rest", lying() == 2, lying() .. " of 8 left")
    procs.powerups.morning_cleanup_crew = nil
    -- After night 10, dawn takes gold for what was destroyed
    local other, real = find_pad("WALL", 5, -12), world.bastion_wave
    local function night_of(n, gold)
        world:PushEvent("ms_setphase", "night")
        Sleep(0.5)
        world.bastion_wave = n
        keep.hp = keep.max_hp
        for _, w in ipairs({ wall, other }) do w:TakeDamage(1000000) end
        world:AddBastionGold(gold - world.bastion_gold)
        paid = 0
        world.AddBastionGold = function(w, g) paid = paid + math.max(0, -g); return AddGold(w, g) end
        world:PushEvent("ms_setphase", "day")
        Sleep(0.6)
        world.AddBastionGold = AddGold
        return (wall.is_destroyed and 0 or 1) + (other.is_destroyed and 0 or 1)
    end
    local cost = require("defs/fortress").STRUCTURES.WALL.rebuild_gold[wall.tier]
    local up = night_of(10, 0)
    check("the dawn after night 10 still rebuilds for free", up == 2 and paid == 0, up .. " of 2 walls")
    up = night_of(11, cost)
    check("the next one only as far as the gold goes", up == 1 and paid == cost, string.format("%d of 2 walls for %d gold", up, paid))
    local ruin = wall.is_destroyed and wall or other
    local rx, _, rz = ruin.inst.Transform:GetWorldPosition()
    bot.Transform:SetPosition(rx, 0, rz + 1.5)
    world:AddBastionGold(-world.bastion_gold)
    stock("cutgrass", 20); stock("log", 20); stock("rocks", 20)
    rpc("BuildNearestPad")
    check("and the ruin can be rebuilt with materials alone", not ruin.is_destroyed and ruin.hp == ruin.max_hp and world.bastion_gold == 0, ruin:GetName())
    world.bastion_wave = real
    local Draft, DEFS, tier = require("draft"), require("defs/powerups"), keep.tier
    local function offered(level) keep.tier = level; return Draft.Suits(DEFS.morning_cleanup_crew, bot.prefab, {}, function() return 0 end) end
    check("its card waits for a stone Keep", not offered(3) and offered(4) and offered(5))
    keep.tier = tier
end

-- Ends the run, so it has to be the last step of its part
function steps.game_over()
    local GameOver, keep = require("game_over"), find_pad("CITADEL")
    local state = world.net.components.bastion_state
    local function dawn()
        world:PushEvent("ms_setphase", "night"); Sleep(0.5)
        world:PushEvent("ms_setphase", "day"); Sleep(0.5)
    end
    world:AddBastionGold(500 - world.bastion_gold)
    keep:TakeDamage(1000000)
    dawn()
    check("with gold a fallen Keep is simply restored", not keep.is_destroyed and keep.hp == keep.max_hp and state:GetStage() == GameOver.FINE)
    keep:TakeDamage(1000000)
    world:AddBastionGold(-world.bastion_gold)
    dawn()
    check("without gold it gets a quarter of its health, once", not keep.is_destroyed and math.abs(keep.hp - keep.max_hp * 0.25) <= 1 and state:GetStage() == GameOver.LAST_STAND,
        string.format("%d/%d", keep.hp, keep.max_hp))
    world:AddBastionGold(500)
    world:PushEvent("ms_setphase", "night")
    local function monsters() return #TheSim:FindEntities(ax, 0, az, 100, { "horde_enemy" }) end
    check("the next night comes", wait_until(function() return monsters() > 0 end, 10), monsters() .. " monsters")
    keep:TakeDamage(1000000)
    Sleep(0.5)
    local wave, hp = world.bastion_wave, bot.components.health.currenthealth
    check("when it falls again the game is over, gold or not", state:GetStage() == GameOver.OVER and monsters() == 0 and bot.components.health:IsInvincible())
    Sleep(3)
    world:PushEvent("ms_setphase", "day"); Sleep(0.5)
    check("and nothing goes on after that", monsters() == 0 and world.bastion_wave == wave and keep.is_destroyed and bot.components.health.currenthealth == hp, "wave " .. world.bastion_wave)
end

function steps.cards()
    -- Two level-ups at once: the second set of cards must wait for the first
    while bot._bastion_draft do rpc("PickDraftChoice", 1) end
    local Fort, wrong = require("fort_upgrades"), nil
    for i = 1, 30 do
        world:AddBastionXP(world.bastion_xp_next)
        local c = bot._bastion_draft.choices
        local special = {}
        for k = 1, 3 do special[k] = c[k].kind == "heal" or c[k].kind == "gems" or c[k].kind == "supply" end
        if #c ~= 3 or not (special[1] or c[1].kind == "weapon") or not (special[2] or c[2].kind == "powerup" and not Fort.Is(c[2].id)) or not (special[3] or Fort.Is(c[3].id)) then wrong = i end
        rpc("PickDraftChoice", i % 3 + 1)
    end
    local Rarity, most, doubles = require("rarity"), 0, {}
    for id, n in pairs(bot.components.proc_engine.powerups) do
        if Rarity.IsUnique("powerup", id) then if n > 1 then doubles[#doubles + 1] = id end else most = math.max(most, n) end
    end
    check("no unique card comes up twice", #doubles == 0, string.format("%s; biggest stack %d", table.concat(doubles, ", "), most))
    bot.components.proc_engine.powerups = {}
    local levels = {}
    for _, slot in ipairs(bot.components.auto_attacker:GetWeapons()) do levels[#levels + 1] = slot.id .. " " .. slot.level end
    check("30 level-ups each offer a weapon, a skill and a fortress upgrade", wrong == nil, table.concat(levels, ", "))
    world:AddBastionXP(world.bastion_xp_next)
    world:AddBastionXP(world.bastion_xp_next)
    local first = bot._bastion_draft
    Sleep(6)
    check("cards stay up for more than 5 seconds", first ~= nil and bot._bastion_draft == first)
    rpc("PickDraftChoice", 1)
    check("a second level-up waits its turn", bot._bastion_draft ~= nil and bot._bastion_draft ~= first)
    rpc("PickDraftChoice", 1)

    world:AddBastionXP(world.bastion_xp_next)
    bot._bastion_draft.choices[1] = { kind = "heal", id = "heal_card" }
    rpc("RejectDraftChoice", 1)
    check("a healing card cannot be turned down", bot._bastion_draft ~= nil)
    bot._bastion_draft.choices[1] = { kind = "weapon", id = "morning_star" }
    bot._bastion_draft.choices[2] = { kind = "powerup", id = "volt_goat_socks" }
    local procs, had = bot.components.proc_engine, bot.components.auto_attacker:GetLevel("morning_star")
    local socks = procs:GetStacks("volt_goat_socks")
    rpc("RejectDraftChoice", 1)
    local closed = bot._bastion_draft == nil
    world:AddBastionXP(world.bastion_xp_next)
    bot._bastion_draft.choices[2] = { kind = "powerup", id = "volt_goat_socks" }
    rpc("RejectDraftChoice", 2)
    local seen = 0
    for _ = 1, 60 do
        world:AddBastionXP(world.bastion_xp_next)
        for _, c in ipairs(bot._bastion_draft.choices) do if c.id == "morning_star" or c.id == "volt_goat_socks" then seen = seen + 1 end end
        rpc("PickDraftChoice", 3)
    end
    check("a card that was turned down gives nothing and never comes back", closed and seen == 0 and bot._bastion_draft == nil
        and bot.components.auto_attacker:GetLevel("morning_star") == had and procs:GetStacks("volt_goat_socks") == socks, seen .. " times in 60 level-ups")
end

-- The review page shows DST's own health and hunger
function steps.stats()
    local wrong = {}
    for who, def in pairs(require("defs/characters")) do
        local w = SpawnPrefab(who)
        w.entity:SetCanSleep(false)
        Sleep(0.2) -- DST sets the hunger of Wurt a moment later
        local health, hunger = w.components.health.maxhealth, w.components.hunger
        local a_day = hunger.hungerrate * hunger.burnrate * hunger.burnratemodifiers:Get() * TUNING.TOTAL_DAY_TIME
        if health ~= def.base_health or w.components.health.currenthealth ~= health or hunger.max ~= def.dst_hunger or math.abs(a_day - 75) > 0.5 then
            wrong[#wrong + 1] = string.format("%s: %d health, %d hunger, %.1f used a day", who, health, hunger.max, a_day)
        end
        w:Remove()
    end
    check("the characters have the health and hunger on the review page", #wrong == 0, table.concat(wrong, "; "))
    local w = SpawnPrefab("wolfgang")
    w.entity:SetCanSleep(false)
    w.Transform:SetPosition(ax + 4, 0, az + 4)
    Sleep(0.3)
    local health, procs = w.components.health, w.components.proc_engine
    health:SetCurrentHealth(40)
    procs:AddPowerup("brine_pickled_cucumbers", 1)
    local most, now = health.maxhealth, health.currenthealth
    check("pickles: 15% more health and healed completely", most == 288 and now == 288, string.format("40 of 250 to %d of %d", now, most))
    health:DoDelta(-10000)
    procs:AddPowerup("brine_pickled_cucumbers", 1)
    check("pickles do not wake the dead", health:IsDead() and health.maxhealth == 325, string.format("%d of %d", health.currenthealth, health.maxhealth))
    w:Remove()
end

-- Willow's fire: burning enemies explode, which also hurts teammates until she has a card against it
function steps.firestarter()
    local w, friend, mobs = SpawnPrefab("willow"), SpawnPrefab("wilson"), {}
    for _, p in ipairs({ w, friend }) do p.entity:SetCanSleep(false) end
    w.Transform:SetPosition(ax + 30, 0, az)
    friend.Transform:SetPosition(ax + 38, 0, az + 1.5)
    for i = 1, 2 do
        mobs[i] = SpawnPrefab("horde_swarmer")
        mobs[i].entity:SetCanSleep(false)
        mobs[i].components.health:SetMaxHealth(1000000)
        mobs[i].components.horde_unit:ApplyStun(60)
        mobs[i].Transform:SetPosition(ax + 36 + i, 0, az)
    end
    Sleep(0.5)
    for _, p in ipairs({ w, friend }) do p:StopUpdatingComponent(p.components.auto_attacker) end
    for _, mob in ipairs(mobs) do mob.components.bastion_burning:Stop() end -- she may have lit one already
    local blasts, harm, trait = 0, 0, w.components.bastion_firestarter
    mobs[2]:ListenForEvent("healthdelta", function(_, d) if d.cause == "willow_blast" then blasts = blasts + 1 end end)
    friend:ListenForEvent("healthdelta", function(_, d) if d.cause == "willow_blast" then harm = harm - d.amount end end)
    trait.random = function() return 0 end
    local function light() require("damage").TryBurn(mobs[1], "fire_brigade_whistle", 100, w, 0, 100) end
    light()
    Sleep(4)
    check("enemies burning from Willow's fire explode, once a second", blasts == 3, blasts .. " times")
    check("the explosions hurt teammates", harm > 0, string.format("%.0f health", harm))
    w.components.proc_engine:AddPowerup("friendly_fire_department")
    blasts, harm = 0, 0
    light()
    Sleep(4)
    check("with the Friendly Fire Department only enemies", blasts == 3 and harm == 0, string.format("%d blasts, %.0f health", blasts, harm))
    for _, e in ipairs({ w, friend, mobs[1], mobs[2] }) do e:Remove() end
end

-- Weapons are not items: whatever happens to the inventory or the player, they stay, and the held one stays visible
function steps.keep_weapons()
    local w, hold = SpawnPrefab("wurt"), GetModRPCHandler("SurviveTogether", "HoldWeapon")
    w.entity:SetCanSleep(false)
    w.Transform:SetPosition(ax + 6, 0, az + 2)
    Sleep(0.3)
    local inv, attacker, poses = w.components.inventory, w.components.auto_attacker, require("weapon_pose").POSES
    local function intact(name, held)
        Sleep(0.3)
        local carried_weapon = inv:FindItem(function(i) return i.prefab:find("^st_weapon") ~= nil end)
        check("weapons stay: " .. name, #attacker.slots == 4 and attacker.held == held and shows(w, poses[held].build) and carried_weapon == nil, attacker.held)
    end
    for _, id in ipairs({ "morning_star", "battle_spear", "iron_broadsword" }) do attacker:AddWeapon(id) end
    intact("new ones wait", "halberd")
    for _, id in ipairs({ "iron_broadsword", "morning_star", "battle_spear" }) do
        hold(w, id)
        intact("switching to " .. id, id)
    end
    hold(w, "ham_bat")
    intact("one you do not own", "battle_spear")
    for _, tool in ipairs({ "axe", "pickaxe" }) do inv:Equip(SpawnPrefab(tool)) intact("with an " .. tool .. " in the free hand", "battle_spear") end
    for _ = 1, inv.maxslots do if not inv:IsFull() then inv:GiveItem(SpawnPrefab("strawhat")) end end
    hold(w, "halberd")
    intact("with a full inventory", "halberd")
    inv:DropEverything()
    intact("after dropping everything", "halberd")
    w.components.health:Kill()
    hold(w, "battle_spear")
    check("the dead do not switch weapons", attacker.held == "halberd")
    Sleep(4)
    w:PushEvent("respawnfromcorpse")
    wait_until(function() return not w.components.health:IsDead() and w.sg:HasStateTag("idle") end, 12)
    intact("after death", "halberd")
    w:Remove()
end

function steps.paladin()
    local w = SpawnPrefab("wurt")
    w.entity:SetCanSleep(false)
    w.Transform:SetPosition(ax + 4, 0, az - 4)
    Sleep(1)
    local inv, health, procs = w.components.inventory, w.components.health, w.components.proc_engine
    local attacker, helm, chest = w.components.auto_attacker, inv:GetEquippedItem(EQUIPSLOTS.HEAD), inv:GetEquippedItem(EQUIPSLOTS.BODY)
    check("Wurt starts with the halberd, plate armour and bascinet", attacker.held == "halberd" and free_hand(w) == nil and helm and helm.prefab == "st_bascinet"
        and chest and chest.prefab == "st_knight_plate", tostring(attacker.held) .. ", " .. tostring(helm) .. ", " .. tostring(chest))
    check_drawing(w, nil, "st_halberd", "the halberd shows our own drawing")
    check_drawing(w, chest, "st_knight_plate", "the plate armour shows our own drawing", "swap_body", "swap_body")
    check_drawing(w, helm, "st_bascinet", "the bascinet shows our own drawing", "swap_hat", "swap_hat")
    local visor = SpawnPrefab("st_houndskull")
    inv:Unequip(EQUIPSLOTS.HEAD):Remove()
    inv:Equip(visor)
    check_drawing(w, visor, "st_houndskull", "the houndskull shows our own drawing", "headbase_hat", "swap_hat")
    -- Trees through DST's own chop action: with the halberd alone, then together with an axe, then an axe without the halberd
    local function strokes(tool)
        local tree, n, felled = SpawnPrefab("evergreen_normal"), 0, false
        tree.Transform:SetPosition(ax + 6, 0, az - 2)
        tree:ListenForEvent("workfinished", function() felled = true end)
        local actions = {}
        tree:CollectActions("SCENE", w, actions, false)
        while not felled and n < 60 do
            local act = BufferedAction(w, tree, ACTIONS.CHOP, tool)
            if not act:TestForStart() then break end
            act:Do()
            n = n + 1
        end
        if tree:IsValid() then tree:Remove() end
        return felled and n or 0, table.contains(actions, ACTIONS.CHOP)
    end
    local alone, offered = strokes()
    check("the halberd chops down a tree, and clicking one offers it", alone > 0 and offered, alone .. " strokes")
    local axe = SpawnPrefab("axe")
    inv:Equip(axe)
    local both, offered_twice = strokes(axe)
    check("with an axe it takes half the strokes", both > 0 and both <= math.ceil(alone / 2) and not offered_twice, both .. " strokes")
    attacker:AddWeapon("battle_spear"); attacker:HoldWeapon("battle_spear")
    local plain = strokes(axe)
    check("an axe next to another weapon has no bonus", plain == alone, plain .. " strokes")
    inv:Unequip(EQUIPSLOTS.HANDS):Remove()
    check("and the spear alone cannot chop", not select(2, strokes()))
    attacker:HoldWeapon("halberd")
    -- The action button, with DST's checks for a real client switched off
    if w.components.playeractionpicker == nil then w:AddComponent("playeractionpicker") end
    if w.components.playercontroller == nil then w:AddComponent("playercontroller") end
    local controller, tree = w.components.playercontroller, SpawnPrefab("evergreen_normal")
    tree.Transform:SetPosition(ax + 6, 0, az - 4)
    controller.IsEnabled = function() return true end
    local act = controller:GetActionButtonAction(tree)
    check("the action button finds the tree", act ~= nil and act.action == ACTIONS.CHOP and act.target == tree, act)
    tree:Remove()
    -- What pointing at a frog offers, also with an axe in hand
    local frog = SpawnPrefab("frog")
    frog.Transform:SetPosition(ax + 6, 0, az - 2)
    inv:Equip(SpawnPrefab("axe"))
    local function offer()
        local list = w.components.playeractionpicker:GetLeftClickActions(frog:GetPosition(), frog)
        return list[1] and list[1]:GetActionString() .. " " .. frog:GetDisplayName() or "nothing"
    end
    local first = offer()
    w._st_frog_kissed:set(true)
    local second = offer()
    w._st_frog_kissed:set(false)
    check("pointing at a frog says Kiss Frog, once a day", first == "Kiss Frog" and second ~= first, first .. ", then " .. second)
    frog:Remove()
    -- The Forge's tools have no wear left, and show no percentage in the inventory
    for _, id in ipairs({ "axe", "pickaxe" }) do
        local tool = SpawnPrefab(id)
        inv:GiveItem(tool)
        Sleep(0.1)
        local shown = tool.replica.inventoryitem.classified and tool.replica.inventoryitem.classified.percentused:value()
        check("the " .. id .. " never wears out", tool.components.finiteuses == nil and (shown == nil or shown == 255), "shown: " .. tostring(shown))
        tool:Remove()
    end
    check("both pieces protect", procs.armor > 20, procs.armor .. " armour")
    -- The new weapons: each hits what its card says
    for _, t in ipairs({ { "battle_spear", 2, 4 }, { "ham_bat", 2, 3 }, { "morning_star", 2, -2 } }) do
        local id = t[1]
        attacker:AddWeapon(id)
        attacker:HoldWeapon(id)
        local mobs, px, _, pz = {}, w.Transform:GetWorldPosition()
        for i = 1, 2 do
            mobs[i] = SpawnPrefab("horde_swarmer")
            mobs[i].entity:SetCanSleep(false)
            mobs[i].components.health:SetMaxHealth(100000)
            mobs[i].Transform:SetPosition(px + t[i + 1], 0, pz)
        end
        Sleep(2.5)
        local hit = 0
        for i = 1, 2 do
            if mobs[i].components.health.currenthealth < 100000 then hit = hit + 1 end
            mobs[i]:Remove()
        end
        check(id .. " is held and hits both enemies", attacker.held == id and hit == 2, hit .. " hit")
    end
    -- Every piece in the equipment list exists, can be worn by Wurt, and counts only while worn
    local EQUIPMENT, wrong, pieces = require("defs/equipment"), {}, 0
    for _, slot in ipairs({ EQUIPSLOTS.HEAD, EQUIPSLOTS.BODY }) do inv:Unequip(slot):Remove() end
    check("taking the set off shows the character again", w.AnimState:GetSymbolOverride("headbase_hat") ~= hash("st_houndskull")
        and w.AnimState:GetSymbolOverride("swap_hat") ~= hash("st_bascinet")
        and w.AnimState:GetSymbolOverride("swap_body") ~= hash("st_knight_plate"))
    for id, piece in pairs(EQUIPMENT.ARMOUR) do
        pieces = pieces + 1
        local item = PrefabExists(id) and SpawnPrefab(id) or nil
        if item == nil then
            wrong[#wrong + 1] = id .. " missing"
        else
            inv:Equip(item)
            local expected = (piece.only == nil or piece.only == w.prefab) and piece.worn_armor or 0 -- DST limits a few pieces to one character
            if procs.armor ~= expected or item.components.equippable.equipslot ~= EQUIPSLOTS[string.upper(piece.slot)] then wrong[#wrong + 1] = id .. " gives " .. procs.armor end
            local off = inv:Unequip(item.components.equippable.equipslot)
            if off then off:Remove() end
            if procs.armor ~= 0 then wrong[#wrong + 1] = id .. " still counts when taken off" end
        end
    end
    check("every armour piece in the list works", #wrong == 0, pieces .. " pieces. " .. table.concat(wrong, ", "))
    wrong = {}
    for _, id in ipairs(EQUIPMENT.CANDIDATES) do if not PrefabExists(id) then wrong[#wrong + 1] = id end end
    check("every weapon in the list exists", #wrong == 0, #EQUIPMENT.CANDIDATES .. " weapons. " .. table.concat(wrong, ", "))
    check("no old bonus changes Wurt's stats", health.maxhealth == TUNING.WURT_HEALTH and procs.attack_speed_bonus == 0, health.maxhealth .. " health")
    health:SetCurrentHealth(50)
    for _ = 1, require("defs/characters").wurt.kills_per_heal do
        local mob = SpawnPrefab("horde_swarmer")
        mob.Transform:SetPosition(ax + 6, 0, az - 4)
        procs:DealDamage(mob, { base_damage = 100000, school = "Sword" })
    end
    check("ten kills heal by 10", health.currenthealth >= 59.5 and health.currenthealth <= 60.5, health.currenthealth .. " health")
    w:Remove()
end

-- The newest weapons, skills and the transformation, each on the characters who have them
function steps.new_weapons()
    local poses, WEAPONS = require("weapon_pose").POSES, require("defs/weapons").WEAPONS
    -- Earlier steps leave monsters behind, and a team above level 20 whose guns no longer jam for Wilson
    local level = world.bastion_level
    world.bastion_level = 1
    world:PushEvent("ms_setphase", "day")
    Sleep(0.3)
    for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end
    for who, id in pairs({ wilson = "flintlock_repeater", willow = "fire_brigade_whistle", wolfgang = "sledgehammer", wurt = "halberd", winona = "factory_arbalest" }) do
        local w = SpawnPrefab(who)
        w.entity:SetCanSleep(false)
        w.Transform:SetPosition(ax + 4, 0, az - 4)
        Sleep(0.5)
        check(who .. " starts with the " .. WEAPONS[id].name, w.components.auto_attacker.held == id)
        check_drawing(w, nil, poses[id].build, "and it shows our own drawing")
        if who == "wilson" then -- four enemies in a line, held in place
            local attacker, procs, hit, line = w.components.auto_attacker, w.components.proc_engine, {}, {}
            w:StopUpdatingComponent(attacker)
            local x, _, z = w.Transform:GetWorldPosition()
            for i = 1, 4 do
                local mob = SpawnPrefab("horde_swarmer")
                mob.entity:SetCanSleep(false)
                mob:StopUpdatingComponent(mob.components.horde_unit)
                mob.components.health:SetMaxHealth(100000)
                mob.Transform:SetPosition(x + 2 * i, 0, z)
                line[i] = mob
            end
            Sleep(0.2)
            local Deal = procs.DealDamage
            function procs:DealDamage(mob, ...) hit[mob] = true; return Deal(self, mob, ...) end
            for _ = 1, 20 do -- a shot can jam
                for i, mob in ipairs(line) do mob.Transform:SetPosition(x + 2 * i, 0, z) end -- things standing there nudge them aside
                attacker:FireWeapon(attacker.slots[1])
                if next(hit) then break end
            end
            check("one bullet goes through two enemies and stops", hit[line[1]] and hit[line[2]] and not hit[line[3]] and not hit[line[4]])
            for _, mob in ipairs(line) do mob:Remove() end
        end
        if who == "willow" then -- one enemy behind another, and one that nobody stands in front of
            local attacker, procs, hit, mobs = w.components.auto_attacker, w.components.proc_engine, {}, {}
            w:StopUpdatingComponent(attacker)
            procs:AddPowerup("echoing_fire_alarm")
            local x, _, z = w.Transform:GetWorldPosition()
            local spots = { { 3.5, 0 }, { 7, 0.3 }, { 0, 7.5 } }
            for i in ipairs(spots) do
                mobs[i] = SpawnPrefab("horde_swarmer")
                mobs[i].entity:SetCanSleep(false)
                mobs[i]:StopUpdatingComponent(mobs[i].components.horde_unit)
                mobs[i].components.health:SetMaxHealth(100000)
                mobs[i].Transform:SetPosition(x + spots[i][1], 0, z + spots[i][2])
            end
            Sleep(0.2)
            local Deal = procs.DealDamage
            function procs:DealDamage(mob, ...) hit[mob] = true; return Deal(self, mob, ...) end
            for i, at in ipairs(spots) do mobs[i].Transform:SetPosition(x + at[1], 0, z + at[2]) end
            attacker:FireWeapon(attacker.slots[1])
            check("no fireball flies through an enemy", hit[mobs[1]] and not hit[mobs[2]] and hit[mobs[3]],
                string.format("first %s, behind it %s, free %s", tostring(hit[mobs[1]]), tostring(hit[mobs[2]]), tostring(hit[mobs[3]])))
            for _, mob in ipairs(mobs) do mob:Remove() end
        end
        w:Remove()
    end
    local w = SpawnPrefab("wilson")
    w.entity:SetCanSleep(false)
    w.Transform:SetPosition(ax + 4, 0, az - 4)
    Sleep(0.5)
    local attacker, procs = w.components.auto_attacker, w.components.proc_engine
    w:StopUpdatingComponent(attacker)
    for _, id in ipairs({ "crossbow", "hook_gun", "black_powder_revolver" }) do attacker:AddWeapon(id) end
    local mob = SpawnPrefab("horde_swarmer")
    mob.components.health:SetMaxHealth(1000000)
    mob.components.horde_unit:ApplyStun(60)
    mob.Transform:SetPosition(ax + 8, 0, az - 4)
    Sleep(0.3)
    local real, shots = world.QueueBastionAttack, {}
    world.QueueBastionAttack = function(self, id, ...) shots[#shots + 1] = id return real(self, id, ...) end
    attacker.random = function() return 1 end -- no jams yet
    -- Guns are weak up close
    attacker:HoldWeapon("black_powder_revolver")
    local Deal, dealt = procs.DealDamage, {}
    procs.DealDamage = function(self, target, hit) if target == mob then dealt[#dealt + 1] = hit.base_damage end return Deal(self, target, hit) end
    local reach = WEAPONS.black_powder_revolver.range
    for _, far in ipairs({ 0.1, 0.35, 0.6, 0.99 }) do
        mob.Transform:SetPosition(ax + 4 + reach * far, 0, az - 4)
        Sleep(0.3)
        for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 60, { "horde_enemy" })) do if e ~= mob then e:Remove() end end -- nobody closer
        mob.Transform:SetPosition(ax + 4 + reach * far, 0, az - 4) -- the last shot was still pushing it
        attacker:FireWeapon(attacker:GetActiveSlot())
    end
    procs.DealDamage = Deal
    mob.Transform:SetPosition(ax + 8, 0, az - 4)
    Sleep(0.3)
    check("a gun deals half its damage next to you and all of it at full range", #dealt == 4 and math.abs(dealt[1] / dealt[4] - 0.5) < 0.02 and dealt[1] < dealt[2] and dealt[2] < dealt[3] and dealt[3] < dealt[4],
        table.concat(dealt, ", "))
    for _, slot in ipairs(attacker.slots) do
        attacker:HoldWeapon(slot.id)
        local before = mob.components.health.currenthealth
        attacker:FireWeapon(slot)
        check(slot.id .. " hits", mob.components.health.currenthealth < before, before - mob.components.health.currenthealth)
        check_drawing(w, nil, poses[slot.id].build, slot.id .. " shows our own drawing")
        Sleep(0.1)
        mob.components.horde_unit:ApplyStun(60)
    end
    shots = {}
    procs:AddPowerup("bonus_bullets")
    attacker:FireWeapon(attacker.slots[1])
    check("a gun with extra bullets fires three", #shots == 3, #shots)
    local mole, hits = SpawnPrefab("horde_butcher_mole"), {}
    mole.components.health:SetMaxHealth(1000000)
    mole.components.horde_unit:ApplyStun(60)
    mole.Transform:SetPosition(ax + 8, 0, az - 4)
    procs.DealDamage = function(_, target, hit) hits[#hits + 1] = hit.base_damage end
    attacker:Hit(mole, WEAPONS.black_powder_revolver, 100)
    hits[2] = 100 * attacker:CloseRange(WEAPONS.black_powder_revolver, mole)
    procs.DealDamage = Deal
    check("extra bullets make guns weaker against the Butcher Mole", math.abs(hits[1] / hits[2] - 0.8) < 0.001, string.format("%.1f instead of %.1f", hits[1], hits[2]))
    mole:Remove()
    procs:AddPowerup("bonus_bullets", 2)
    local volley, loud = {}, TheWorld.QueueBastionAttack
    for _, roll in ipairs({ 0.5, 0.05 }) do
        local n, k = 0, 0
        procs.DealDamage = function() n = n + 1 end
        attacker.random = function() k = k + 1; return k == 1 and 0.99 or k == 2 and roll or 0 end
        local aim = attacker.Shoot
        attacker.Shoot = function(...) volley[#volley] = volley[#volley] + 1; return aim(...) end
        volley[#volley + 1] = 0
        attacker:FireWeapon(attacker.slots[1])
        attacker.Shoot = aim
    end
    procs.DealDamage, TheWorld.QueueBastionAttack = Deal, loud
    check("with three copies one of five bullets can miss", volley[1] == 5 and volley[2] == 4, volley[1] .. " and " .. volley[2] .. " real bullets")
    shots = {}
    attacker.random = function() return 0 end
    local hp, _, lost = mob.components.health.currenthealth, attacker:FireWeapon(attacker.slots[1])
    world.bastion_level = level
    check("a gun can jam, and then hits nothing", lost == 2 and #shots == 1 and shots[1] == "gun_jam" and mob.components.health.currenthealth == hp)
    attacker.random = math.random
    w:Remove()
    for who, share in pairs({ wilson = 1, willow = 0.1 }) do
        local h = SpawnPrefab(who)
        h.entity:SetCanSleep(false)
        h.Transform:SetPosition(ax + 4, 0, az - 4)
        Sleep(0.3)
        local arms, health, lost = h.components.auto_attacker, h.components.health, 0
        h:StopUpdatingComponent(arms)
        arms:AddWeapon("ember_staff"); arms:HoldWeapon("ember_staff")
        h:ListenForEvent("healthdelta", function(_, d) if d.cause == "burning" then lost = lost - d.amount end end)
        mob.Transform:SetPosition(ax + 8, 0, az - 4)
        Sleep(0.2)
        arms.random = function() return 0 end
        shots = {}
        local wait
        for _, slot in ipairs(arms.slots) do if slot.id == "ember_staff" then _, wait = arms:FireWeapon(slot) end end
        local RULES = require("defs/effects")
        local want = RULES.burning_player_damage * RULES.burning_seconds * share
        local cast = #shots == 1 and shots[1] -- the towers fire too while it burns
        Sleep(RULES.burning_seconds + 0.5)
        check("the Ember Fire Staff can set " .. who .. " on fire, and then casts nothing", math.abs(lost - want) < 0.01 and wait == 1 and cast == "staff_burn", string.format("%.2f health", lost))
        h:Remove()
    end
    world.QueueBastionAttack = real
    mob:Remove()
end

function steps.damage_types()
    local ox, oz = open_ground(30, 5)
    local RULES, Damage = require("defs/effects"), require("damage")
    local function spawn(id, off)
        local mob = SpawnPrefab("horde_" .. id)
        mob.components.health:SetMaxHealth(1000000)
        mob.Transform:SetPosition(ax + ox * 30 + off, 0, az + oz * 30)
        mob.components.horde_unit:ApplyStun(60)
        mob.lost = {}
        mob:ListenForEvent("healthdelta", function(_, d) mob.lost[d.cause or "none"] = (mob.lost[d.cause or "none"] or 0) - (d.amount or 0) end)
        return mob
    end
    local procs, knight = bot.components.proc_engine, spawn("clockwork_knight", 0)
    local crit = procs.crit_chance
    procs.crit_chance = -100
    Sleep(0.2)
    local blade = procs:DealDamage(knight, { base_damage = 100, weapon_id = "halberd" })
    local blunt = procs:DealDamage(knight, { base_damage = 100, weapon_id = "sledgehammer" })
    procs.crit_chance = crit
    check("a hammer hurts the Clockwork Knight more than a blade", math.abs(blunt / blade - Damage.EnemyFactor(knight, "sledgehammer") / Damage.EnemyFactor(knight, "halberd")) < 0.05, string.format("%.0f against %.0f", blunt, blade))
    local spider, hound = spawn("swarmer", 2), spawn("hound", -2)
    Sleep(0.1)
    local lit = spider.components.bastion_burning:Ignite(10, bot) and hound.components.bastion_burning:Ignite(10, bot)
    local metal = knight.components.bastion_burning:Ignite(10, bot)
    local shown = spider.components.bastion_burning._on:value()
    Sleep(RULES.burning_seconds + 0.6)
    check("monsters burn for a while, spiders worse, and metal does not", lit and shown and not metal and math.abs((spider.lost.burning or 0) - 10 * RULES.burning_seconds * 1.2) < 0.1
        and math.abs((hound.lost.burning or 0) - 10 * RULES.burning_seconds * Damage.EnemyFactor(hound, "burning")) < 0.1 and knight.lost.burning == nil
        and not spider.components.bastion_burning:IsBurning(), string.format("%.1f to the spider, %.1f to the hound", spider.lost.burning or 0, hound.lost.burning or 0))
    spider.lost = {}
    world:PushEvent("ms_forceprecipitation", true)
    local raining = wait_until(function() return world.state.israining end, 10)
    spider.components.bastion_burning:Ignite(10, bot)
    Sleep(RULES.burning_seconds + 0.6)
    check("rain halves fire damage, and DST's own fire on players", raining and math.abs((spider.lost.burning or 0) - 10 * RULES.burning_seconds * 1.2 / 2) < 0.1
        and bot.components.health.externalfiredamagemultipliers:Get() == 0.5, string.format("%.1f to the spider", spider.lost.burning or 0))
    world:PushEvent("ms_forceprecipitation", false)
    check("and it ends with the rain", wait_until(function() return not world.state.israining end, 10) and bot.components.health.externalfiredamagemultipliers:Get() == 1)
    for _, m in ipairs({ spider, hound, knight }) do m:Remove() end
    local function pushed(id)
        local best = 0
        for _ = 1, 2 do -- an animal or a plant can be in the way, but not twice
            local mob = spawn(id, 0)
            Sleep(0.1)
            local x, _, z = mob.Transform:GetWorldPosition()
            mob.components.horde_unit:ApplyKnockback(0.6, 0.8, 14)
            Sleep(0.5)
            best = math.max(best, math.sqrt(mob:GetDistanceSqToPoint(x, 0, z)))
            mob:Remove()
        end
        return best
    end
    local light, heavy = pushed("swarmer"), pushed("clockwork_knight")
    check("a heavy monster is pushed less far", heavy > 0.1 and heavy < light * 0.6, string.format("spider %.1f, knight %.1f units", light, heavy))
end

function steps.fires()
    local GEAR, Damage, Fires = require("defs/gear").GEAR, require("damage"), require("fires")
    local ox, oz = open_ground(30, 6)
    local fx, fz = ax + ox * 30, az + oz * 30
    for _, item in ipairs({ "log", "twigs", "cutgrass" }) do stock(item, 30) end
    local function place(id, x, z)
        rpc("CraftGear", id)
        local item = bot.components.inventory:FindItem(function(i) return i.prefab == GEAR[id].places .. "_item" end)
        if item == nil then return end
        bot.Transform:SetPosition(x + 2, 0, z)
        local done = BufferedAction(bot, nil, ACTIONS.DEPLOY, item, Vector3(x, 0, z)):Do()
        for _, e in ipairs(world.bastion_fires or {}) do
            if e.prefab == GEAR[id].places and e:GetDistanceSqToPoint(x, 0, z) < 0.1 then
                e.entity:SetCanSleep(false)
                return done and not item:IsValid() and e or nil
            end
        end
    end
    rpc("CraftGear", "torch_stand"); rpc("CraftGear", "torch_stand")
    local held = bot.components.inventory:FindItem(function(i) return i.prefab == "st_torch_stand_item" end)
    check("Torch Stands stack, and have a picture", held ~= nil and held.components.stackable:StackSize() == 2 and held.components.stackable.maxsize == 10
        and tostring(held.components.inventoryitem.atlasname):find("st_torch_stand", 1, true) ~= nil, held and held.components.inventoryitem.atlasname)
    if held then
        local function burning() for _, e in ipairs(world.bastion_fires or {}) do if e:IsValid() and e.prefab == "st_torch_stand" and e.Light:IsEnabled() and e.st_flame ~= nil then return e end end end
        bot.Transform:SetPosition(fx + 3, 0, fz + 3)
        BufferedAction(bot, nil, ACTIONS.DROP, held, Vector3(fx + 3, 0, fz + 1)):Do()
        local dropped = burning()
        check("one that is dropped stands up and burns", dropped ~= nil)
        if dropped then dropped:Remove() end
        bot.components.inventory:ConsumeByName("st_torch_stand_item", 5)
    end
    local torch = place("torch_stand", fx, fz)
    check("the Forge makes a Torch Stand you can place", torch ~= nil and torch.Light:IsEnabled() and torch.st_flame ~= nil)
    if torch == nil then return end
    check("its flame follows the bowl as the drawing turns", torch.st_flame.Follower ~= nil)
    local home = function() bot.Transform:SetPosition(ax + 4, 0, az + 4) end
    home()
    local mob = SpawnPrefab("horde_hound")
    mob.components.health:SetMaxHealth(1000000)
    mob.components.horde_unit:ApplyStun(5)
    mob.Transform:SetPosition(fx + 4, 0, fz)
    Sleep(0.1)
    local near = Damage.HitEnemy(mob, 100, "ballista", nil, "bastion_tower", true)
    mob.Transform:SetPosition(fx + GEAR.torch_stand.light_radius + 3, 0, fz)
    local far = Damage.HitEnemy(mob, 100, "ballista", nil, "bastion_tower", true)
    check("towers hit harder in its light", math.abs(near / far - 1 - GEAR.torch_stand.tower_weakness) < 0.001, string.format("%.0f against %.0f", near, far))
    mob:Remove()
    local biter = SpawnPrefab("horde_swarmer")
    biter.components.health:SetMaxHealth(1000000)
    biter.Transform:SetPosition(fx - 5, 0, fz)
    biter.components.horde_unit.goes_for_fires = true
    torch.components.bastion_fire.hp = 15
    check("a monster can destroy it", wait_until(function() return not torch:IsValid() end, 20) and Fires.Nearest(fx, fz, 5) == nil, torch:IsValid() and torch.components.bastion_fire.hp or "gone")
    biter:Remove()

    -- Gunpowder-Filled Torches: a square of three squares in each direction
    local procs = bot.components.proc_engine
    for copies = 1, 3, 2 do
        torch = place("torch_stand", fx, fz)
        procs.powerups.gunpowder_torches = copies
        home()
        local mobs, lost = {}, {}
        for i, at in ipairs({ { 3.3, 3.3 }, { 4.2, 0 }, { 0.8, 0 } }) do
            mobs[i] = SpawnPrefab("horde_swarmer")
            mobs[i].components.health:SetMaxHealth(1000000)
            mobs[i].components.horde_unit:ApplyStun(5)
            mobs[i].Transform:SetPosition(fx + at[1], 0, fz + at[2])
        end
        Sleep(0.3)
        for i, m in ipairs(mobs) do lost[i] = m.components.health.currenthealth end
        torch.components.bastion_fire:TakeDamage(1000)
        for i, m in ipairs(mobs) do lost[i] = lost[i] - m.components.health.currenthealth; m:Remove() end
        local want = 150 * copies * Damage.EnemyFactor({ components = { horde_unit = { id = "swarmer" } } }, "gunpowder_torches")
        check("a destroyed torch explodes in a square", math.abs(lost[1] - want) < 1 and lost[2] == 0 and math.abs(lost[3] - want) < 1, string.format("%d copies: %.0f at the corner, %.0f outside, %.0f close by", copies, lost[1], lost[2], lost[3]))
    end
    procs.powerups.gunpowder_torches = nil

    local camp = place("campfire", fx, fz)
    check("the Forge makes a Campfire you can place", camp ~= nil and camp.Light:IsEnabled())
    if camp == nil then return end
    local walker, guest = SpawnPrefab("horde_hound"), SpawnPrefab("wilson")
    guest.entity:SetCanSleep(false)
    guest:StopUpdatingComponent(guest.components.auto_attacker)
    walker.components.health:SetMaxHealth(1000000)
    walker.components.horde_unit:ApplyStun(10)
    walker.Transform:SetPosition(fx + 0.3, 0, fz)
    guest.Transform:SetPosition(fx - 0.3, 0, fz)
    check("it burns a monster and a player who walk over it", wait_until(function() return walker.components.bastion_burning:IsBurning() and guest.components.bastion_burning:IsBurning() end, 3)
        and not bot.components.bastion_burning:IsBurning(), "monster " .. tostring(walker.components.bastion_burning:IsBurning()) .. ", player " .. tostring(guest.components.bastion_burning:IsBurning()))
    walker:Remove(); guest:Remove()
    local function meal(name)
        local food = bot.components.inventory:FindItem(function(i) return i.prefab == name end)
        if food == nil then return -1 end
        bot.components.health:SetCurrentHealth(40); bot.components.hunger:SetPercent(0.3)
        bot.components.eater:Eat(food)
        return bot.components.health.currenthealth - 40
    end
    give("berries", 2)
    local raw = bot.components.inventory:FindItem(function(i) return i.prefab == "berries" end)
    bot.Transform:SetPosition(fx + 2, 0, fz)
    local cooked = BufferedAction(bot, camp, ACTIONS.COOK, raw):Do()
    local plain, warm = meal("berries"), meal("berries_cooked")
    check("food cooked on it heals more", cooked and plain > 0 and warm > plain * 2, string.format("%.1f raw, %.1f cooked", plain, warm))
    bot.components.health:SetCurrentHealth(bot.components.health.maxhealth)
    camp:Remove()
    home()
end

function steps.firewall()
    local w, friend = SpawnPrefab("willow"), SpawnPrefab("wilson")
    local wall = find_pad("WALL", 5, -12)
    local wx, _, wz = wall.inst.Transform:GetWorldPosition()
    for _, p in ipairs({ w, friend }) do p.entity:SetCanSleep(false) end
    w.Transform:SetPosition(wx, 0, wz + 6)
    friend.Transform:SetPosition(wx + 2, 0, wz + 1.2)
    Sleep(0.5)
    for _, p in ipairs({ w, friend }) do p:StopUpdatingComponent(p.components.auto_attacker) end
    local mob = SpawnPrefab("horde_swarmer")
    mob.components.health:SetMaxHealth(1000000)
    mob.components.horde_unit:ApplyStun(60)
    mob.Transform:SetPosition(wx - 2, 0, wz + 1.2)
    w.components.proc_engine:AddPowerup("unlicensed_firewall")
    wall.hp = wall.max_hp
    local hp, own = friend.components.health.currenthealth, w.components.health.currenthealth
    local cast = require("firewall").Try(w, wx, wz + 6, wx, wz + 0.5, 0)
    Sleep(2.5)
    check("a wall of fire burns enemies, teammates and the fort, but not Willow", cast and mob.components.health.currenthealth < 1000000
        and friend.components.health.currenthealth < hp and wall.hp < wall.max_hp and w.components.health.currenthealth >= own - 1,
        string.format("%.0f to the enemy, %.0f to the teammate, %.0f to the wall", 1000000 - mob.components.health.currenthealth, hp - friend.components.health.currenthealth, wall.max_hp - wall.hp))
    Sleep(3.3)
    local burnt, others = 0, {} -- a tower or the bot may still hit this monster
    local function count(e) e:ListenForEvent("healthdelta", function(_, d)
        if d.cause == "unlicensed_firewall" then burnt = burnt + 1 elseif d.amount < 0 then others[#others + 1] = string.format("%s %.0f", tostring(d.cause), -d.amount) end
    end) end
    count(mob); count(friend)
    Sleep(1)
    check("and goes out", burnt == 0, string.format("%d burns; other damage: %s", burnt, table.concat(others, ", ")))
    for _, e in ipairs({ mob, w, friend }) do e:Remove() end
end

function steps.werewolf()
    local w, friend = SpawnPrefab("wolfgang"), SpawnPrefab("wilson")
    for _, p in ipairs({ w, friend }) do p.entity:SetCanSleep(false) end
    w.Transform:SetPosition(ax + 4, 0, az - 4)
    friend.Transform:SetPosition(ax + 6, 0, az - 3)
    Sleep(1)
    friend:StopUpdatingComponent(friend.components.auto_attacker)
    local wolf, health, skinner, attacker = w.components.bastion_werewolf, w.components.health, w.components.skinner, w.components.auto_attacker
    -- Rocks: the sledgehammer alone, then together with a pickaxe
    local function strokes(tool)
        local rock, n, actions = SpawnPrefab("rock1"), 0, {}
        rock.Transform:SetPosition(ax + 6, 0, az - 5)
        rock:CollectActions("SCENE", w, actions, false)
        while rock:IsValid() and n < 60 do -- DST removes a rock once it is mined
            local act = BufferedAction(w, rock, ACTIONS.MINE, tool)
            if not act:TestForStart() then break end
            act:Do()
            n = n + 1
        end
        local broken = not rock:IsValid()
        if not broken then rock:Remove() end
        return broken and n or 0, table.contains(actions, ACTIONS.MINE)
    end
    local alone, offered = strokes()
    local pick = SpawnPrefab("pickaxe")
    w.components.inventory:Equip(pick)
    local both = strokes(pick)
    w.components.inventory:Unequip(EQUIPSLOTS.HANDS):Remove()
    check("the sledgehammer mines a rock, and twice as fast with a pickaxe", alone > 0 and offered and both > 0 and both <= math.ceil(alone / 2), alone .. " strokes, then " .. both)

    local speed, skin = w.components.locomotor:GetRunSpeed(), skinner.skin_name
    if skin == "" then skin = "wolfgang_none" end -- DST's name for the plain look
    wolf.OwnsSkin = function() return true end -- the bot has no account; this only tests the change of look
    health:SetPercent(0.5)
    check("Wolfgang is himself at half health", not wolf.active)
    local function hurt() -- as if it were night, without the monsters of one
        world.state.isnight = true
        health:DoDelta(-health.maxhealth * 0.3)
        world.state.isnight = false
    end
    wolf.random = function() return 0 end
    health:DoDelta(-health.maxhealth * 0.3)
    check("by day he never changes", not wolf.active)
    health:SetPercent(0.5)
    wolf.random = function() return 0.99 end
    hurt()
    check("a hit below a quarter of his health does not always change him", not wolf.active)
    wolf.random = function() return 0 end
    health:SetPercent(0.5)
    local pack = w.components.bastion_backpack
    local function lying()
        local x, _, z = w.Transform:GetWorldPosition()
        local n = 0
        for _, e in ipairs(TheSim:FindEntities(x, 0, z, 12, { "_inventoryitem" }, { "INLIMBO" })) do
            if e.prefab == "rocks" or e.prefab == "log" then n = n + e.components.stackable:StackSize() end
        end
        return n
    end
    local before = lying()
    pack:Add("rocks", 45); pack:Add("log", 5)
    hurt()
    Sleep(0.3)
    check("everything in his backpack falls to the ground when he changes", pack:GetTotal() == 0 and lying() - before == 50 and math.abs(w.components.proc_engine.rage_bonus - 0.6 * w.components.bastion_berserk:GetRage()) < 0.001, string.format("%d items on the ground, %d left in it, +%.1f%% damage left, strength from kills and work %.1f", lying() - before, pack:GetTotal(), w.components.proc_engine.rage_bonus * 100, w.components.mightiness:GetCurrent()))
    check("badly hurt he becomes The Wolfman, fast and without his weapon", wolf.active and skinner.skin_name == "wolfgang_wolfman" and STRINGS.SKIN_NAMES.wolfgang_wolfman == "The Wolfman"
        and w.components.locomotor:GetRunSpeed() > speed * 1.4 and not shows(w, "st_sledgehammer"), string.format("speed %.1f to %.1f", speed, w.components.locomotor:GetRunSpeed()))
    local function glow() -- how bright it is, in complete darkness
        local x, _, z = w.Transform:GetWorldPosition()
        TheSim:SetAmbientColour(0, 0, 0)
        local out = {}
        for i, d in ipairs({ 0, 2, 4, 6, 9 }) do out[i] = TheSim:GetLightAtPoint(x + d, 0, z) end
        TheSim:SetAmbientColour(1, 1, 1)
        return out
    end
    w.Transform:SetPosition(ax + 60, 0, az) -- far from the light of the Keep
    Sleep(0.3)
    local lit = glow()
    w.Light:Enable(false)
    Sleep(0.3)
    local dark = glow()
    w.Light:Enable(true)
    w.Transform:SetPosition(ax + 4, 0, az - 4)
    Sleep(0.2)
    check("a faint glow around him lights up the dark", lit[1] > dark[1] + 0.1 and lit[3] > dark[3] + 0.03, string.format("at 0, 2, 4, 6 and 9 units: %.2f %.2f %.2f %.2f %.2f, without it %.2f", lit[1], lit[2], lit[3], lit[4], lit[5], dark[1]))
    local function claws() return w.AnimState:GetSymbolOverride("hand") == hash("st_werewolf_claws") end
    check("with long claws on both hands", claws(), tostring(w.AnimState:GetSymbolOverride("hand")))
    local mob = SpawnPrefab("horde_swarmer")
    mob.components.health:SetMaxHealth(1000000)
    mob.components.horde_unit:ApplyStun(60)
    mob.Transform:SetPosition(ax + 7, 0, az - 4)
    local behind = SpawnPrefab("horde_swarmer")
    behind.components.health:SetMaxHealth(1000000)
    behind.components.horde_unit:ApplyStun(60)
    behind.Transform:SetPosition(ax + 1, 0, az - 4)
    local hp = friend.components.health.currenthealth
    local punched = wait_until(function() return w.AnimState:IsCurrentAnimation("punch") end, 3)
    Sleep(1)
    attacker:AddWeapon("iron_broadsword")
    check("all his weapons are on hold", not attacker:HoldWeapon("iron_broadsword") and attacker.held == "sledgehammer" and require("weapon_work").Job(w) == nil)
    check("his claws hit enemies, and teammates too", punched and mob.components.health.currenthealth < 1000000 - 60 and friend.components.health.currenthealth < hp,
        string.format("%.0f to the enemy, %.0f to the teammate", 1000000 - mob.components.health.currenthealth, hp - friend.components.health.currenthealth))
    check("and enemies on both sides of him", behind.components.health.currenthealth < 1000000, 1000000 - behind.components.health.currenthealth)
    behind:Remove()
    local procs, mob_health = w.components.proc_engine, mob.components.health
    procs.crit_chance = 0
    for _ = 1, 3 do w.components.bastion_gear:Apply(require("defs/gear").GEAR.studded_collar) end
    procs:AddPowerup("paws_for_applause")
    local form = require("defs/forms").werewolf
    check("the collar and the cards make his swipes more and his rest shorter", procs:GetSwipes(form) == form.swipes + 1 and procs:GetSwipeRest(form) < form.swipe_rest, string.format("%d swipes, %.1fs rest", procs:GetSwipes(form), procs:GetSwipeRest(form)))
    w:StopUpdatingComponent(attacker)
    local function deals()
        attacker.form_swipes = 0
        mob.bastion_vuln_until = nil
        return (procs:DealDamage(mob, { base_damage = 100, proc_coeff = 0, weapon_id = "bot" }))
    end
    local changed = deals()
    wolf:End()
    local himself = deals()
    check("and everything he deals hurts more, until he is himself again", changed / himself > 3.1 and changed / himself < 3.4, string.format("%.0f, then %.0f", changed, himself))
    procs.powerups.spontaneous_muffin = 6 -- certain
    local left = mob_health.currenthealth
    procs:DealDamage(mob, { base_damage = 100, proc_coeff = 1, weapon_id = "bot" })
    local all = left - mob_health.currenthealth
    procs.powerups.spontaneous_muffin = nil
    check("six muffins explode every time, and no harder than one", all > himself * 1.2 and all < himself * 2, string.format("%.0f with the explosion, %.0f without", all, himself))
    mob:Remove()
    w:StartUpdatingComponent(attacker)
    Sleep(0.3)
    check("then he is himself again, sledgehammer in hand", skinner.skin_name == skin and not claws() and shows(w, "st_sledgehammer") and math.abs(w.components.locomotor:GetRunSpeed() - speed) < 0.5)
    health:SetPercent(0.5)
    hurt()
    check("and needs a rest", not wolf.active)
    wolf.ready_at = 0
    wolf.OwnsSkin = nil
    health:SetPercent(0.5)
    hurt()
    check("without the skin he keeps his own look, with claws", wolf.active and claws() and skinner.skin_name == skin, skinner.skin_name)
    wolf:End()
    check("and loses them again, and the glow", not w.Light:IsEnabled() and not claws() and skinner.skin_name == skin)
    w:Remove()
    friend:Remove()
end

-- The skills from Design/10-skill-ideas.md, in the real engine
function steps.new_skills()
    local dealt = {}
    local function hero(who, dx, dz)
        local p = SpawnPrefab(who)
        p.entity:SetCanSleep(false)
        p.Transform:SetPosition(ax + dx, 0, az + dz)
        Sleep(0.5)
        p:StopUpdatingComponent(p.components.auto_attacker)
        local procs = p.components.proc_engine
        local Deal = procs.DealDamage
        function procs:DealDamage(mob, opts) -- counts what players do; towers shoot these monsters too
            local damage, tier = Deal(self, mob, opts)
            dealt[mob] = (dealt[mob] or 0) + damage
            return damage, tier
        end
        return p, procs, p.components.auto_attacker, p.components.health
    end
    local function target(dx, dz)
        local mob = SpawnPrefab("horde_swarmer")
        mob.components.health:SetMaxHealth(1000000)
        mob.components.horde_unit:ApplyStun(60)
        mob.Transform:SetPosition(ax + dx, 0, az + dz)
        return mob
    end
    local function lost(mob) return dealt[mob] or 0 end

    local w, procs, attacker, health = hero("wilson", 5, 0)
    local top, beard = health.maxhealth, w.components.bastion_beard
    procs:AddPowerup("beard_insurance")
    beard:Grow(); beard:Grow()
    local grown = health.maxhealth
    health:DoDelta(-10000)
    check("Beard Insurance: a deadly hit takes the beard instead", not health:IsDead() and beard.level == 0 and grown == top + 2 * require("defs/characters").wilson.max_health_per_level and health.maxhealth == top and math.abs(health:GetPercent() - 0.3) < 0.01,
        string.format("%d of %d health left", health.currenthealth, health.maxhealth))
    health:SetPercent(1)

    for _, id in ipairs({ "iron_broadsword", "hunters_longbow" }) do attacker:AddWeapon(id) end
    local front, back = target(8, 0), target(2, 0)
    Sleep(0.3)
    procs:AddPowerup("unnecessary_spin")
    local before
    for i = 1, 5 do
        if i == 5 then before = lost(back) end
        front.Transform:SetPosition(ax + 7, 0, az); back.Transform:SetPosition(ax + 0.8, 0, az) -- the front one stays the nearest even when pushed
        Sleep(0.15)
        attacker:FireWeapon(attacker.slots[2])
    end
    check("Unnecessary Spin: the fifth swing also hits the enemy behind", before == 0 and lost(back) > 0 and lost(front) > 0, lost(back))
    front.Transform:SetPosition(ax + 9, 0, az); back.Transform:SetPosition(ax + 9, 0, az + 5)
    Sleep(0.3)
    before = lost(back)
    attacker:FireWeapon(attacker.slots[3])
    local without = lost(back) - before
    procs:AddPowerup("commitment_issues")
    front.Transform:SetPosition(ax + 9, 0, az); back.Transform:SetPosition(ax + 9, 0, az + 5)
    Sleep(0.3)
    attacker:FireWeapon(attacker.slots[3])
    check("Arrow with Commitment Issues: jumps to an enemy beside the line", without == 0 and lost(back) - before > 0, lost(back) - before)
    health:DoDelta(-10000)
    check("without a beard a deadly hit kills", health:IsDead())
    w:Remove(); front:Remove(); back:Remove()

    local willow, friend = hero("willow", 5, 0), hero("wilson", 9, 1)
    local mob = target(9, -1)
    Sleep(0.3)
    for _, id in ipairs({ "unlicensed_firewall", "friendly_fire_department" }) do willow.components.proc_engine:AddPowerup(id) end
    local hp = friend.components.health.currenthealth
    require("firewall").Try(willow, ax + 5, az, ax + 9, az, 0)
    Sleep(1.2)
    check("Friendly Fire Department: the fire burns enemies but not teammates", lost(mob) > 0 and friend.components.health.currenthealth >= hp - 0.5, string.format("%d to the enemy", lost(mob)))
    for _, e in ipairs({ willow, friend, mob }) do e:Remove() end

    local wurt, oath = hero("wurt", 5, 0)
    mob = target(8, 0)
    Sleep(0.3)
    oath:AddPowerup("holy_smackdown")
    for _ = 1, 10 do wurt:PushEvent("bastion_kill") end
    check("Holy Smackdown: the oath hurts enemies close by", lost(mob) > 0, lost(mob))
    -- His Halberd skills, with a teammate close by
    local pal, paladin = hero("wilson", 7, 1), wurt.components.bastion_paladin
    local arms, body = wurt.components.auto_attacker, wurt.components.health
    local function share(p) return p.components.proc_engine:DamageTaken(100) end
    local mine, theirs = share(wurt), share(pal)
    for id, n in pairs({ aura_of_personal_space = 4, more_the_mermier = 4, lay_on_fins = 4, generous_tithe = 2, divine_snooze_button = 1 }) do oath:AddPowerup(id, n) end
    -- The best aura counts, and a paladin that is not a real player is not in AllPlayers, so add Wurt for a moment
    table.insert(AllPlayers, wurt); table.insert(AllPlayers, pal)
    local near = { share(wurt) / mine, share(pal) / theirs }
    check("the paladin's aura: Wurt and a teammate take less damage", near[1] < 0.68 and math.abs(near[2] - 0.68) < 0.01, string.format("%.0f%% and %.0f%%", near[1] * 100, near[2] * 100))
    body:SetPercent(0.5)
    mob.Transform:SetPosition(ax + 8, 0, az)
    Sleep(0.5)
    local around, mark = paladin.auras[wurt], paladin.auras[pal]
    local pieces = around and require("aura_fx").Attach(around) -- this server has no screen, so draw it here
    Sleep(0.2)
    local emblems, marks, shields = 0, 0, 0
    if pieces then emblems, marks, shields = pieces() end
    check("the aura is drawn: a ring, an emblem, circling shields, and a mark under the teammate", emblems == 1 and marks == 20 and shields >= 1 and mark ~= nil and mark.marked:value(),
        string.format("%d, %d, %d", emblems, marks, shields))
    local hp = body.currenthealth
    arms:FireWeapon(arms.slots[1])
    check("Lay on Fins: a swing that hits heals", body.currenthealth > hp + 1.5, string.format("%.1f", body.currenthealth - hp))
    body:DoDelta(-body.maxhealth * 0.3)
    check("Divine Snooze Button: nothing hurts Wurt and the teammate", paladin:IsShielding() and share(wurt) == 0 and share(pal) == 0)
    check("both are inside a force field", paladin.bubbles[wurt] ~= nil and paladin.bubbles[pal] ~= nil)
    Sleep(4.5)
    check("for 4 seconds", share(pal) > 0)
    check("and then the force fields are gone", next(paladin.bubbles) == nil)
    local helm = wurt.components.inventory:Unequip(EQUIPSLOTS.HEAD)
    Sleep(0.4)
    check("no aura without the helm", math.abs(share(pal) - theirs) < 0.01 and next(paladin.auras) == nil)
    wurt.components.inventory:Equip(helm)
    Sleep(0.4)
    check("and it is back with it", share(pal) < theirs and paladin.auras[wurt] ~= nil)
    arms:AddWeapon("black_powder_revolver"); arms:HoldWeapon("black_powder_revolver")
    check("and no aura without the Halberd", math.abs(share(wurt) - mine) < 0.01 and math.abs(share(pal) - theirs) < 0.01)
    for i = #AllPlayers, 1, -1 do if AllPlayers[i] == wurt or AllPlayers[i] == pal then table.remove(AllPlayers, i) end end
    pal:Remove(); wurt:Remove(); mob:Remove()

    local wolfgang, rage, _, life = hero("wolfgang", 5, 0)
    local wolf = wolfgang.components.bastion_werewolf
    wolf.random = function() return 0.74 end
    rage:AddPowerup("anger_mismanagement", 2); rage:AddPowerup("moonlight_savings_time"); rage:AddPowerup("full_moon_subscription")
    life:SetPercent(0.6)
    world.state.isnight = true
    life:DoDelta(-life.maxhealth * 0.25)
    world.state.isnight = false
    local ends = wolf.ends_at
    wolfgang:PushEvent("bastion_kill")
    check("the werewolf cards: below 40%, a 75% chance, 40 seconds, longer with kills", wolf.active and math.abs(ends - GetTime() - 40) < 0.1 and wolf.ends_at == ends + 0.5,
        string.format("%.1f seconds", wolf.ends_at - GetTime()))
    wolfgang:Remove()

    local storage = world.components.bastion_storage
    bot.components.proc_engine:AddPowerup("courier_pigeons")
    local horns = storage.counts.minotaurhorn or 0
    require("loot").Drop("unique", ax + 30, az, "minotaurhorn")
    check("Courier Pigeons: a drop goes straight into storage", storage.counts.minotaurhorn == horns + 1)
    while bot._bastion_draft do rpc("PickDraftChoice", 1) end
    rpc("CraftGear", "curiosity_trade_in")
    local traded = bot._bastion_draft ~= nil and bot._bastion_draft.source == "trade_in" and storage.counts.minotaurhorn == horns
    while bot._bastion_draft do rpc("PickDraftChoice", 1) end
    stock("minotaurhorn", 1)
    rpc("CraftGear", "curiosity_trade_in")
    check("Curiosity Trade-In: a horn for a set of cards, once a day", traded and bot._bastion_draft == nil and storage.counts.minotaurhorn == horns + 1)
    world:PushEvent("ms_setphase", "night"); Sleep(0.5)
    world:PushEvent("ms_setphase", "day"); Sleep(0.5)
    horns = storage.counts.minotaurhorn -- a monster may have dropped another one meanwhile
    rpc("CraftGear", "curiosity_trade_in")
    check("and again after dawn", bot._bastion_draft ~= nil and storage.counts.minotaurhorn == horns - 1, string.format("%d horns, then %d", horns, storage.counts.minotaurhorn))
    while bot._bastion_draft do rpc("PickDraftChoice", 1) end
end

function steps.berserk()
    local w = SpawnPrefab("wolfgang")
    w.entity:SetCanSleep(false)
    w.Transform:SetPosition(ax + 4, 0, az - 4)
    Sleep(1)
    local berserk, procs, speed = w.components.bastion_berserk, w.components.proc_engine, w.components.locomotor:GetRunSpeed()
    for _ = 1, 13 do w:PushEvent("bastion_kill", {}) end
    check("Wolfgang gets stronger, bigger and slower with kills",
        berserk:GetRage() == 1 and w.components.mightiness:IsMighty() and w.components.locomotor:GetRunSpeed() < speed,
        string.format("+%d%% damage, speed %.1f to %.1f", procs.rage_bonus * 100, speed, w.components.locomotor:GetRunSpeed()))
    berserk.last_kill = -1000 -- skip the wait before it fades
    check("and calms down to normal", wait_until(function() return berserk:GetRage() == 0 and w.components.mightiness:IsNormal() end, 14))
    local pack = w.components.bastion_backpack
    for _ = 1, 2 do
        local rocks = SpawnPrefab("rocks")
        rocks.components.stackable:SetStackSize(35)
        w.components.inventory:GiveItem(rocks)
    end
    check("he carries 60 items, and a heavy backpack makes him just as strong", pack:GetTotal() == 60 and berserk:GetRage() == 0 and math.abs(procs.rage_bonus - 0.6) < 0.001
        and math.abs(w.components.locomotor:GetRunSpeed() / speed - 0.85) < 0.01, string.format("%d items, +%d%% damage, speed %.1f to %.1f", pack:GetTotal(), procs.rage_bonus * 100, speed, w.components.locomotor:GetRunSpeed()))
    for _ = 1, 13 do w:PushEvent("bastion_kill", {}) end
    check("kills on top of it add nothing more", math.abs(procs.rage_bonus - 0.6) < 0.001)
    local hunger = w.components.hunger
    hunger:SetPercent(0.4) -- ten kills as a werewolf do not bring him above half
    local weak = procs.rage_bonus
    w.components.bastion_werewolf:Begin()
    for _ = 1, 10 do w:PushEvent("bastion_kill", {}) end
    local wolf_bonus, fed = procs.rage_bonus, hunger.current - hunger.max * 0.4
    w.components.bastion_werewolf:End()
    local after = procs.rage_bonus
    hunger:SetPercent(0.8)
    check("hungry, he has half of the extra damage, but not as a werewolf, whose kills feed him", math.abs(weak - 0.3) < 0.001 and math.abs(wolf_bonus - 0.6) < 0.001 and fed > 9.5 and fed <= 10
        and math.abs(after - 0.3) < 0.001 and math.abs(procs.rage_bonus - 0.6) < 0.001, string.format("+%d%%, werewolf +%d%%, %.1f food, again +%d%%, fed +%d%%", weak * 100, wolf_bonus * 100, fed, after * 100, procs.rage_bonus * 100))
    w:Remove()
end

-- Builds the client's widgets around a stand-in player. Shows that they run, not that they look right.
-- Joins as DST does: the choice sent by the client, then the handshake that applies it
local function join_with_skills(off)
    local w, SKILL = SpawnPrefab("wolfgang"), "wolfgang_normal_coach"
    local updater, selection = w.components.skilltreeupdater, require("skilltreedata")()
    w.userid = "KU_bot"
    if not off then
        for name in pairs(require("dst_skills_off").METHODS) do updater[name] = nil end -- DST's own behaviour
    end
    updater.skilltree.skillxp.wolfgang = 100000
    selection.activatedskills.wolfgang = { [SKILL] = true }
    updater:SetPlayerSkillSelection(selection:GetPlayerSkillSelection("wolfgang"))
    updater.skilltreeblob = SKILL .. "|100000" -- as in a world saved before the skills were switched off
    updater:SendFromSkillTreeBlob(w)
    local active = updater:IsActivated(SKILL) or w:HasTag("wolfgang_coach")
    w:Remove()
    return active
end

function steps.dst_skills()
    check("DST's skill works when it is not switched off", join_with_skills(false))
    check("DST's skill does nothing in this mode", not join_with_skills(true))

    -- On a hosted game the player's component works on the account's saved skills. They must survive.
    local w, account = SpawnPrefab("wolfgang"), require("skilltreedata")()
    local real_tree, real_player = TheSkillTree, ThePlayer
    w.userid = "KU_bot"
    account.activatedskills = { wolfgang = { wolfgang_normal_coach = true }, wilson = { wilson_torch_1 = true } }
    account.skillxp = { wolfgang = 100000, wilson = 100000 }
    local updater = w.components.skilltreeupdater
    updater.skilltree, updater.skilltreeblob = account, "wolfgang_normal_coach|100000"
    TheSkillTree, ThePlayer = account, w
    local ok, err = pcall(function()
        account:OPAH_DoBackup()
        updater:SendFromSkillTreeBlob(w)
        account:OPAH_Ready()
        updater:DeactivateSkill("wolfgang_normal_coach")
        account:Save(true, "wolfgang") -- into the bot's own temporary folder
    end)
    TheSkillTree, ThePlayer = real_tree, real_player
    w:Remove()
    check("joining as the host runs", ok, err)
    local saved
    TheSim:GetPersistentString("skilltree", function(loaded, data) saved = loaded and json.decode(data) or false end)
    wait_until(function() return saved ~= nil end, 3)
    local skills = saved and saved.activatedskills or {}
    check("the account's saved skills are untouched", skills.wolfgang and skills.wolfgang.wolfgang_normal_coach and skills.wilson and skills.wilson.wilson_torch_1)
end

function steps.interface()
    local me = CreateEntity()
    me.entity:AddTransform()
    me.Transform:SetPosition(ax + 40, 0, az)
    me.replica = { inventory = { Has = function() return false, 1 end, GetEquippedItem = function() end } }
    local function hold(id)
        me._bastion_build = {
            { kind = "passive", id = "willow", owned = 1 }, { kind = "weapon", id = "iron_broadsword", owned = 2, inactive = id ~= "iron_broadsword" },
            { kind = "weapon", id = "ember_staff", owned = 1, inactive = id ~= "ember_staff" },
            { kind = "gear", id = "armour_padding", owned = 1 }, { kind = "powerup", id = "angry_bee_jar", owned = 3 },
        }
        me:PushEvent("bastion_build_updated")
    end
    hold("ember_staff")
    me._bastion_gathered = { cutgrass = 3 }
    local function try(name, fn)
        local ok, detail = pcall(fn)
        check("interface: " .. name, ok, detail)
    end
    try("HUD", function()
        local Widget = require("widgets/widget")
        local hud = require("widgets/st_hud")(me, Widget("left"), Widget("right"), Widget("bottom"), function() end)
        me._bastion_backpack = { log = 12, silk = 2, boards = 1, nitre = 5, cutstone = 3, flint = 1, rocks = 1, not_a_real_item = 1 }
        stock("silk", 2); stock("not_a_real_item", 1)
        for _, event in ipairs({ "backpack", "storage", "unlocks", "build" }) do me:PushEvent("bastion_" .. event .. "_updated") end
        for slot in pairs(hud.slots.children) do slot.button.ongainfocusfn(); slot.button.onlosefocusfn() end
        local function hint() hud.wait = 0; hud:OnUpdate(1); return hud.hint:GetString() end
        assert(hint() == "", "an unexpected hint: " .. hint())
        local function grey()
            local out = {}
            for _, slot in ipairs(hud.icons) do out[#out + 1] = slot.why and "grey" or "colour" end
            return table.concat(out, " ")
        end
        assert(grey() == "colour grey colour colour colour", "wrong icons with the staff: " .. grey())
        hud.icons[2].button.ongainfocusfn()
        assert(hud.details.status:GetString():find("Click to hold it"), "the card does not say the icon can be clicked")
        local sent
        local send = SendModRPCToServer
        rawset(_G, "SendModRPCToServer", function(rpc_id, id) sent = id end)
        hud.icons[1].button.onclick(); local passive = sent
        hud.icons[2].button.onclick()
        rawset(_G, "SendModRPCToServer", send)
        assert(passive == nil and sent == "iron_broadsword", "clicking the sword's icon asks for " .. tostring(sent))
        hold("iron_broadsword")
        assert(hud.details and not hud.details.status:GetString():find("Click to hold it"), "the open card closed or is out of date after a switch")
        hud.icons[2].button.onlosefocusfn()
        assert(grey() == "grey colour grey colour colour", "wrong icons with the broadsword: " .. grey())
        assert(not hud.icons[2].wash.shown and hud.icons[2].edge_colour[1] == hud.icons[2].colour[1], "the icon is still grey")
        me._bastion_backpack = { log = require("materials").BackpackSize(me) }
        me:PushEvent("bastion_backpack_updated")
        assert(hint():find("Backpack full"), "no warning about a full backpack")
        assert(hud.backpack_slower:GetString() == string.format("%d%% slower", math.floor(me._bastion_backpack.log * 2 / 3 + 0.5)), "wrong slowdown: " .. hud.backpack_slower:GetString())
        local who = me.prefab
        me.prefab, me._bastion_backpack = "wolfgang", { rocks = 30 }
        me:PushEvent("bastion_backpack_updated")
        me.prefab = who
        assert(not hud.backpack_full and hud.backpack_slower:GetString() == "8% slower" and hud.backpack_stronger:GetString() == "+30% damage", "wrong backpack for Wolfgang: " .. hud.backpack_slower:GetString())
        me._bastion_respawn = 42
        assert(hint():find("42 seconds"), "no respawn countdown")
        me._bastion_respawn = nil
        local Over, state, opened = require("widgets/st_game_over"), world.net.components.bastion_state, 0
        local open = Over.Open
        Over.Open = function() opened = opened + 1 end
        state:SetStage(1)
        assert(hint():find("the game is over") and hud.citadel_text:GetString():find("Last stand"), "no warning at the last stand")
        state:SetStage(2); hint(); hint()
        Over.Open = open
        state:SetStage(0)
        assert(opened == 1, "the end was shown " .. opened .. " times")
        local isdusk, isnight = world.state.isdusk, world.state.isnight
        world.state.isdusk, world.state.isnight = true, false
        hud:WarnOfBoss(9, 0.2); assert(not hud.horror.shown, "a warning without a boss")
        hud:WarnOfBoss(10, 0.2); assert(hud.horror.shown and hud.horror_text:GetString():find("Spider Queen"), "no Horror Night warning")
        assert(hud:GetHint(0, 0, 10):find("Horror Night"), "no hint about the Horror Night")
        for _ = 1, 50 do hud:WarnOfBoss(10, 0.2) end
        world.state.isdusk, world.state.isnight = isdusk, isnight
        assert(not hud.horror.shown, "the warning stays")
        me:AddTag("rooted"); local held = hint(); me:RemoveTag("rooted")
        assert(held:find("Tendrils hold you"), "no hint about tendrils")
        return hud.title:GetString()
    end)
    try("game over", function()
        local over = require("widgets/st_game_over")(3, 5)
        assert(not over.root.shown, "the words come before the black")
        over:OnUpdate(1); over:OnUpdate(1)
        local words = over.title:GetString() .. ": " .. over.note:GetString()
        local black = over.black.tint or {}
        over:Kill()
        assert(over.time > 1.5 and words:find("^Game Over: The fortress stood for 3 nights"), words)
        local won = require("widgets/st_game_over")(100, 30, true)
        words = words .. " / " .. won.title:GetString() .. ": " .. won.note:GetString()
        won:Kill()
        assert(words:find("Victory!: The fortress stood through all 100 nights", 1, true), words)
        return words .. " " .. tostring(black[4])
    end)
    try("minimap", function()
        -- A dedicated server has no map to draw, so this only runs the widget's own logic
        local real, zoom, visible = world.minimap, 5, false
        world.minimap = { MiniMap = {
            IsVisible = function() return visible end, ToggleVisibility = function() visible = not visible end, ResetOffset = function() end,
            GetZoom = function() return zoom end, Zoom = function(_, d) zoom = zoom + d end, GetTextureHandle = function() return 0 end,
            WorldPosToMapPos = function() return 3, 0.5 end,
        } }
        local map = require("widgets/st_minimap")(me)
        map:OnUpdate(1)
        world.minimap = real
        local at = map.fort:GetPosition()
        assert(math.abs(at.x) <= 120 and math.abs(at.y) <= 68, "the fort marker left the frame")
        return map.distance:GetString()
    end)
    try("sales stall", function()
        local panel = require("widgets/st_market")(me, function() end)
        panel:Toggle() -- nothing without a stall
        local stall = SpawnPrefab("st_stall")
        stall.Transform:SetPosition(me.Transform:GetWorldPosition())
        stall.st_level:set(2)
        panel:Toggle(); panel:OnUpdate(1)
        local cards = panel.cards
        local fine = cards ~= nil and #cards == #require("defs/market").ORDER and cards[7].status:GetString():find("gold") and cards[8].status:GetString() == "Not sold yet"
            and panel.upgrade.status:GetString() == require("defs/market").LEVEL_PRICES[2] .. " gold"
        stall.st_level:set(6); panel:OnUpdate(1)
        fine = fine and panel.upgrade.status:GetString() == "Done" and cards ~= panel.cards and panel.cards[#panel.cards].status:GetString():find("gold")
        panel:Toggle(); panel:Kill(); stall:Remove()
        if not fine then error("wrong cards") end
        -- A right-click buys, and a click beside the cards does not reach the ground
        local bought = {}
        stall = SpawnPrefab("st_stall")
        stall.Transform:SetPosition(me.Transform:GetWorldPosition())
        stall.st_level:set(1)
        panel = require("widgets/st_market")(me, function(id) bought[#bought + 1] = id end, function() bought[#bought + 1] = "level" end)
        panel:Toggle()
        for _, card in ipairs({ panel.cards[1], panel.upgrade }) do
            card.button.inst.DoTaskInTime = function(_, _, fn) fn() end
            assert(card.button:OnControl(CONTROL_SECONDARY, true), "right-click ignored")
        end
        panel:Kill(); stall:Remove()
        assert(bought[1] == require("market").ORDER[1] and bought[2] == "level" and #bought == 2, "right-click bought " .. table.concat(bought, ","))
    end)
    try("tower panel", function()
        local tower = find_pad("TOWER", 11, 11)
        local x, _, z = tower.inst.Transform:GetWorldPosition()
        local hx, _, hz = me.Transform:GetWorldPosition()
        me.Transform:SetPosition(x - 1, 0, z - 1)
        local phase = world.state.isnight
        local panel = require("widgets/st_tower")(me, function() end)
        panel:Toggle()
        local n, text = panel.cards and #panel.cards or 0, {}
        for _, card in ipairs(panel.cards or {}) do text[#text + 1] = card.status:GetString() end
        panel:Close(); panel:Kill()
        me.Transform:SetPosition(hx, 0, hz)
        assert(n == 1 and not text[1]:find("Locked"), n .. " cards: " .. table.concat(text, ", ") .. tostring(phase))
        return tower:GetName()
    end)
    try("Forge", function()
        local forge = require("widgets/st_forge")(me, function() end)
        forge:Toggle(); forge:OnUpdate(1); forge:Toggle()
    end)
    local turned_down
    try("cards", function()
        local plan = require("skill_plan")
        me.prefab = "st_bot_plan"
        if not plan.Get(me.prefab).ember_staff then plan.Toggle(me.prefab, "ember_staff") end
        local cards = require("widgets/draft_cards")(me, function(i, reject) turned_down = reject and i end)
        me:PushEvent("bastion_draft_updated", { is_open = true, timeout = 15, choices = {
            { kind = "weapon", id = "ember_staff", owned = 0 }, { kind = "powerup", id = "weaponized_wet_goop", owned = 1 } } })
        cards:OnUpdate(1)
        local header = cards.header:GetString()
        assert(cards.starred == 1, "the planned card has no star")
        for _, card in pairs(cards.root.children) do
            if card.button and card.star then card.button:OnControl(CONTROL_SECONDARY, true) end
        end
        return header
    end)
    Sleep(0.2)
    check("interface: a right-click turns a card down", turned_down == 1, tostring(turned_down))
    me:PushEvent("bastion_draft_updated", { is_open = false })
    try("see-through walls", function()
        local SeeThrough, behind, alpha, open, tower = require("see_through"), nil, nil, nil, nil
        local function look(x, z)
            me.Transform:SetPosition(ax + x, 0, az + z)
            for _ = 1, 20 do SeeThrough.Update(me, 1) end
            local n, lowest = 0, 1
            for _, alpha in pairs(SeeThrough.alphas) do n, lowest = n + 1, math.min(lowest, alpha) end
            return n, lowest
        end
        with_camera({ GetDownVec = function() return Vector3(0, 0, 1) end, GetRightVec = function() return Vector3(1, 0, 0) end }, function()
            behind, alpha = look(5, 10.7)
            open, tower = look(0, 0), look(11, 8.5)
        end)
        assert(behind >= 2 and behind <= 4 and alpha == SeeThrough.FADED, "behind a wall " .. behind .. " pieces fade to " .. alpha)
        assert(open == 0, open .. " pieces are still faded in the middle of the fort")
        assert(tower >= 1, "the tower does not fade")
        return behind .. " wall pieces fade"
    end)
    try("the fort turns with the camera", function()
        local FortView, wall = require("fort_view"), find_pad("WALL", 5, 12)
        local heading, shown = 0, {}
        with_camera({ GetHeading = function() return heading end }, function()
            for i = 0, 3 do
                heading = i * 45
                FortView.Update(1)
                shown[i + 1] = wall.pieces[1].st_shown
                assert(wall.pieces[1].AnimState:IsCurrentAnimation(shown[i + 1]), shown[i + 1] .. " is not playing")
            end
        end)
        assert(table.concat(shown, " ") == "full_2 full_3 full_0 full_1", table.concat(shown, " "))
        return table.concat(shown, ", ")
    end)
    try("character selection", function()
        local Lobby, clicked = require("widgets/st_lobby"), nil
        local CharacterSelect, CharacterButton = require("widgets/redux/characterselect"), require("widgets/redux/characterbutton")
        local Build = CharacterSelect._BuildCharactersList
        Lobby.PatchList(CharacterSelect)
        local buttons = {}
        local select_screen = CharacterSelect({ name = "bot" }, function(...)
            local button = CharacterButton(...)
            Lobby.PatchButton(button)
            buttons[#buttons + 1] = button
            return button
        end, 108, nil, nil, nil, function(hero) clicked = hero end, { "random" }, 12, require("widgets/redux/characterdetailswidget"))
        Lobby.PatchDetails(select_screen.selectedportrait)
        CharacterSelect._BuildCharactersList = Build
        local open, shut = {}, 0
        for _, button in ipairs(buttons) do
            clicked = nil
            if button.parent.data then
                button:ongainfocus(true)
                button.onclick()
                if clicked then open[#open + 1] = clicked else shut = shut + 1 end
                assert((clicked ~= nil) == (Lobby.READY[button.herocharacter] ~= nil), "wrong for " .. button.herocharacter)
            end
        end
        assert(table.concat(open, " ") == "wilson willow wolfgang winona wurt", "these can be picked: " .. table.concat(open, " "))
        assert(select_screen:GetCharacter() == "wurt", "a dark character took the portrait")
        local panel = select_screen.selectedportrait
        assert(not panel.inv.shown and not panel.sanity_status.shown, "DST's starting items or sanity are still there")
        for who, def in pairs(Lobby.READY) do
            panel:SetPortrait(who)
            assert(panel.perks_title:GetString() == def.lobby_title and string.find(panel.perks:GetString(), string.sub(def.lobby_text[1], 1, 20), 1, true), "not our text for " .. who .. ": " .. panel.perks:GetString())
        end
        return shut .. " are dark"
    end)
    local panels, titles = {}, 0
    local inventory = TheInventory
    try("skill plan", function()
        -- The real loadout panel needs a client, so this uses a stand-in for it
        local Widget = require("widgets/widget")
        local Plan = require("widgets/st_plan")
        local applied
        rawset(_G, "TheInventory", { HasSupportForOfflineSkins = function() return true end, CheckOwnership = function(_, skin) return skin == "wurt_shadow" or skin == "wilson_victorian" or skin == "willow_survivorp" or skin == "winona_factory" end })
        for _, character in ipairs({ "wilson", "willow", "wolfgang", "wurt", "winona" }) do
            local panel = Widget("panel")
            panels[#panels + 1] = panel
            function panel:ChangeTitle(str) if str == "Skill plan" then titles = titles + 1 end end
            local loadout = panel:AddChild(Widget("loadout"))
            loadout.currentcharacter = character
            loadout.loadout_root = loadout:AddChild(Widget("root"))
            loadout.loadout_root.wardrobe_root = loadout.loadout_root:AddChild(Widget("wardrobe"))
            loadout.portraitbutton = loadout.loadout_root:AddChild(Widget("view"))
            loadout.switch_context_button = loadout:AddChild(require("widgets/redux/templates").StandardButton(function() end, "", { 200, 50 }))
            function loadout:_ApplySkins(skins) applied = skins.base end
            Plan.Attach(loadout)
            assert(not loadout.loadout_root.wardrobe_root.shown and not loadout.switch_context_button.shown and not loadout.portraitbutton.shown, "part of the wardrobe is still there")
            assert(applied == ({ wurt = "wurt_shadow", wilson = "wilson_victorian", willow = "willow_survivorp", wolfgang = "wolfgang_none", winona = "winona_factory" })[character] and loadout.selected_skins.base == applied, "wrong skin: " .. tostring(applied))
            local plan = loadout.st_plan
            assert(plan.bottom > -190, character .. "'s skills run into the line below them: " .. plan.bottom)
            local starts = { wilson = "Flintlock Repeater", willow = "Fire Brigade Whistle", wolfgang = "Sledgehammer", wurt = "Halberd, Knight's Plate, Bascinet", winona = "Factory Arbalest" }
            assert(plan.start:GetString() == starts[character], character .. " starts with " .. plan.start:GetString())
            assert(plan.detail.status:GetString() == "You start with this", "the starting weapon's card is not open: " .. plan.detail.status:GetString())
            local first = plan.trait
            plan.trait.button.onclick()
            assert((plan.trait ~= first) == (character == "wolfgang"), "the trait card of " .. character)
            for _, tile in ipairs(plan.tiles) do
                tile.root.button.ongainfocusfn()
                local before = tile.star.shown
                tile.root.button.onclick()
                assert(tile.star.shown ~= before, "no star change on " .. tile.id)
                tile.root.button.onclick()
            end
        end
        for who, name in pairs({ wurt = "The Triumphant", wilson = "The Victorian", willow = "The Survivor", wolfgang = "The Giant", winona = "The Industrious" }) do
            local skin = require("defs/characters")[who].skin
            assert(PrefabExists(skin) and STRINGS.SKIN_NAMES[skin] == name, "wrong skin for " .. who .. ": " .. tostring(STRINGS.SKIN_NAMES[skin]))
        end
    end)
    rawset(_G, "TheInventory", inventory) -- also when the step above fails
    Sleep(0.1) -- the title is set a moment later; no Sleep inside try
    check("interface: the panel is called Skill plan", titles == 5, titles)
    for _, panel in ipairs(panels) do panel:Kill() end
    try("attack effects", function()
        local fx = require("attack_fx")
        for id in pairs(fx.FX) do fx.Play(id, ax, az, ax + 3, az + 1) end
        fx.Play("willow_blast", ax, az, ax, az)
    end)
    Sleep(1) -- lets the effects finish
end

-- No other monsters while something is being measured. Returns a function that lets them come again.
local function calm()
    local SPAWNING = require("defs/enemies").SPAWNING
    local day, dusk = SPAWNING.day_cap, SPAWNING.dusk_cap
    SPAWNING.day_cap, SPAWNING.dusk_cap = 0, 0
    world:PushEvent("ms_setphase", "day")
    Sleep(0.3)
    for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end
    return function() SPAWNING.day_cap, SPAWNING.dusk_cap = day, dusk end
end

local function dummy(prefab, x, z, stun)
    local mob = SpawnPrefab(prefab)
    mob.components.health:SetMaxHealth(1000000)
    if stun then mob.components.horde_unit:ApplyStun(stun) end
    mob.components.horde_unit.ApplyKnockback = function() end
    mob.Transform:SetPosition(x, 0, z)
    return mob
end

-- The Other Side: tendrils that hold monsters and players
function steps.other_side()
    local Tendrils, DEF = require("tendrils"), require("defs/powerups").the_other_side
    local again, arms, procs = calm(), bot.components.auto_attacker, bot.components.proc_engine
    bot:StopUpdatingComponent(arms)
    bot.components.health:SetMaxHealth(50000)
    local ox, oz = open_ground(30, 8)
    local bx, bz = ax + ox * 30, az + oz * 30
    bot.Transform:SetPosition(bx, 0, bz)
    local mob = dummy("horde_hound", bx + 7, bz, 0.3)
    local patch = Tendrils.Grow(bot, bx + 7, bz, 1, 0, "square", 9)
    for _, e in ipairs(patch) do e.entity:SetCanSleep(false) end -- or its animation stands still
    Sleep(1.2)
    local unit, t = mob.components.horde_unit, patch[1].components.bastion_tendril
    local x, _, z = mob.Transform:GetWorldPosition()
    Sleep(1)
    local x2, _, z2 = mob.Transform:GetWorldPosition()
    check("tendrils hold a monster", #patch == 9 and unit.tendril ~= nil and math.abs(x - x2) + math.abs(z - z2) < 0.05, string.format("%d grew, moved %.2f", #patch, math.abs(x - x2) + math.abs(z - z2)))
    check("and show our drawing", patch[1].AnimState:GetBuild() == "st_tendril" and patch[1].AnimState:IsCurrentAnimation("hold_" .. t.look), "look " .. tostring(t.look))
    local held = unit.tendril
    local before_hit = held.health
    mob.components.health:DoDelta(-10, nil, "bot", false, bot, true)
    check("a fifth of a hit on it goes to the tendril", before_hit - held.health >= 10 * DEF.tendril_share - 0.01, string.format("%.1f", before_hit - held.health))
    check("it bites its way out", held ~= nil and wait_until(function() return held.health < DEF.tendril_health end, 4), held and held.health)
    for _, e in ipairs(patch) do if e:IsValid() then e.components.bastion_tendril:Die() end end
    check("and then goes on", unit.tendril == nil and wait_until(function() return bot:GetDistanceSqToInst(mob) < 9 end, 6), string.format("%.1f away", math.sqrt(bot:GetDistanceSqToInst(mob))))
    mob:Remove()
    Sleep(0.6)
    check("they are gone", not patch[1]:IsValid() and #world.st_tendrils == 0, #world.st_tendrils)

    procs.powerups.the_other_side = 1
    bx, _, bz = bot.Transform:GetWorldPosition()
    patch = Tendrils.Try(bot, bx - 5, bz, bx, bz, function() return 0 end)
    check("a player is held too", patch ~= nil and #patch == 3 and wait_until(function() return bot:HasTag("rooted") end, 2) and bot.components.locomotor:GetRunSpeed() == 0, bot.components.locomotor:GetRunSpeed())
    local cuts = 0
    while bot:HasTag("rooted") and cuts < 20 do arms:FireWeapon(arms.slots[1]); cuts = cuts + 1; Sleep(0.1) end
    check("attacks cut them free, with no enemy near", cuts > 0 and cuts < 20 and bot.components.locomotor:GetRunSpeed() > 0, cuts .. " attacks")
    t = nil
    for _, e in ipairs(patch or {}) do if e:IsValid() and e.components.bastion_tendril:Alive() then t = e end end
    if t then
        local tx, _, tz = t.Transform:GetWorldPosition()
        require("components/bastion_hexed").FireAt(tx, tz)
        check("fire hurts them", t.components.bastion_tendril.health == DEF.tendril_health - DEF.tendril_fire, t.components.bastion_tendril.health)
    end
    bot.Transform:SetPosition(bx + 12, 0, bz)
    check("they wither when they hold nobody", wait_until(function() return #world.st_tendrils == 0 end, DEF.tendril_empty + 3), #world.st_tendrils)
    procs.powerups.the_other_side = nil
    bot:StartUpdatingComponent(arms)
    again()
end

-- The monsters of waves 11, 14 and 16
function steps.newcomers()
    local DEFS, Damage = require("defs/enemies").ENEMIES, require("damage")
    local again, attacker, health = calm(), bot.components.auto_attacker, bot.components.health
    bot:StopUpdatingComponent(attacker)
    health:SetMaxHealth(50000)
    local wall = find_pad("WALL", 12, 5)
    bot.Transform:SetPosition(ax + 9, 0, az + 5)
    world:PushEvent("ms_setphase", "night")
    Sleep(0.3)
    for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end
    world.components.spatial_grid.GetActiveCount = function() return 1000 end -- nothing else comes
    wall.hp = wall.max_hp
    local spitter = dummy("horde_spider_spitter", ax + 16, az + 5)
    local before = damage_taken
    check("a Spitter hits over the wall, and not the wall", wait_until(function() return damage_taken > before end, 8) and wall.hp == wall.max_hp,
        string.format("%.1f damage, wall %d/%d", damage_taken - before, wall.hp, wall.max_hp))
    spitter:Remove()

    local hider = dummy("horde_spider_hider", ax + 20, az + 20, 30)
    local open = Damage.EnemyFactor(hider, "morning_star")
    Damage.HitEnemy(hider, 10, "morning_star", bot, "bot", true)
    local shut = Damage.EnemyFactor(hider, "morning_star")
    hider.components.horde_unit.stun_timer = 0
    Sleep(0.8)
    local hidden = hider.AnimState:IsCurrentAnimation("hide_loop")
    check("a Cave Spider hides in its shell after a hit", hidden and math.abs(shut / open - 1 + DEFS.spider_hider.shell_less) < 0.01, string.format("takes %.2f, then %.2f", open, shut))
    check("and comes out again", wait_until(function() return hider.components.horde_unit.shell_timer <= 0 and Damage.EnemyFactor(hider, "morning_star") == open end, 4))
    hider:Remove()

    local chance = DEFS.firehound.embers_wall_chance
    DEFS.firehound.embers_wall_chance = 1
    bot.Transform:SetPosition(ax + 14.4, 0, az + 5)
    wall.hp = wall.max_hp
    local hound = dummy("horde_firehound", ax + 14, az + 5, 30)
    hound.components.health:Kill()
    local lit = wait_until(function() return bot.components.bastion_burning:IsBurning() end, 2)
    check("a dead Red Hound leaves embers: they burn a player and hay", lit and wait_until(function() return wall.hp < wall.max_hp end, 4), string.format("wall %d/%d", wall.hp, wall.max_hp))
    DEFS.firehound.embers_wall_chance = chance
    hound:Remove()

    -- A Rook against a stone wall, with the bot behind it
    local stone = find_pad("WALL", 12, 5)
    stone:Setup(stone.pad_id, "WALL", nil, 3)
    stone.hp, stone.is_destroyed = stone.max_hp, false
    bot.Transform:SetPosition(ax + 8, 0, az + 5)
    local rook = dummy("horde_rook", ax + 22, az + 5)
    rook.entity:SetCanSleep(false)
    local charger = rook.components.bastion_charger
    charger.wait = 0
    check("a Rook paws the ground", wait_until(function() return charger.state == "paw" end, 3) and rook.AnimState:GetBuild() == "rook_build", tostring(charger.state))
    local broke = wait_until(function() return stone.is_destroyed end, 5)
    local rx, _, rz = rook.Transform:GetWorldPosition()
    check("and breaks a stone wall with one charge", broke and charger.state == "dazed", string.format("wall %d/%d, %s, %.1f from the Keep", stone.hp, stone.max_hp, tostring(charger.state), math.max(math.abs(rx - ax), math.abs(rz - az))))
    check("it is dazed, and then goes on", wait_until(function() return charger.state == nil end, DEFS.rook.charge_daze + 1))
    rook:Remove()
    stone:Setup(stone.pad_id, "WALL", nil, 1)
    stone.hp, stone.is_destroyed = stone.max_hp, false
    stone:SyncNetVars(); stone:RefreshVisuals()

    local _, iron = require("loot").Drop("rare", ax + 8, az + 6, "st_iron")
    local pack = bot.components.bastion_backpack
    local had = pack.counts.st_iron or 0
    check("iron lies on the ground and goes into the backpack", iron ~= nil and iron.AnimState:GetBuild() == "st_iron_bar" and iron:GetDisplayName() == "Iron"
        and bot.components.inventory:GiveItem(iron) ~= false and (pack.counts.st_iron or 0) == had + 1, tostring(pack.counts.st_iron))
    pack.counts.st_iron = nil
    pack:Changed()
    world.components.spatial_grid.GetActiveCount = nil
    world:PushEvent("ms_setphase", "day")
    Sleep(0.5)
    bot:StartUpdatingComponent(attacker)
    again()
end

-- The Spider Queen and the Varg, when they come and what they do
function steps.bosses()
    local DEFS, Bosses = require("defs/enemies").ENEMIES, require("wave_bosses")
    local state, legs, health, wave = world.net.components.bastion_state, bot.components.locomotor, bot.components.health, world.bastion_wave
    local again = calm()
    bot:StopUpdatingComponent(bot.components.auto_attacker)
    health:SetMaxHealth(50000)
    bot.Transform:SetPosition(ax + 2, 0, az + 7)
    local function clear() for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 120, { "horde_enemy" })) do e:Remove() end end
    for at, id in pairs({ [10] = "spiderqueen", [20] = "warg" }) do
        world:PushEvent("ms_setphase", "day"); Sleep(0.3)
        world.bastion_wave = at
        world:PushEvent("ms_setphase", "night"); Sleep(1)
        local boss = Bosses.Living()[1]
        local x, _, z = 0, 0, 0
        if boss then x, _, z = boss.Transform:GetWorldPosition() end
        local which, share = state:GetBoss()
        check("the " .. DEFS[id].name .. " comes with wave " .. at, boss and boss.prefab == "horde_" .. id and boss.components.health.maxhealth == Bosses.Health(id, #AllPlayers) and which > 0 and share > 0.95,
            boss and string.format("%d health, bar %s at %.2f, %.0f away", boss.components.health.maxhealth, tostring(which), share or -1, math.sqrt((x - ax) ^ 2 + (z - az) ^ 2)))
        if boss then
            check("and walks to the Fortress", wait_until(function()
                local bx, _, bz = boss.Transform:GetWorldPosition()
                return (bx - ax) ^ 2 + (bz - az) ^ 2 < (x - ax) ^ 2 + (z - az) ^ 2 - 100
            end, 12))
            local clock = world.net.components.clock
            if id == "spiderqueen" then
                clock:LongUpdate(100000)
                Sleep(3)
                check("dawn waits while the boss lives", world.state.isnight and world.bastion_wave == at and clock:GetTimeUntilPhase("day") <= 2.1, string.format("%.1f s before dawn", clock:GetTimeUntilPhase("day")))
            end
            local gold = world.bastion_gold
            boss.components.health:Kill()
            Sleep(0.5)
            check("its death pays the team", world.bastion_gold >= gold + DEFS[id].boss_gold and state:GetBoss() == 0, string.format("%d gold", world.bastion_gold - gold))
            if id == "spiderqueen" then check("and then the day comes", wait_until(function() return not world.state.isnight end, 5), "wave " .. world.bastion_wave) end
        end
        clear()
    end
    world.bastion_wave = wave
    world:PushEvent("ms_setphase", "day"); Sleep(0.5)
    clear()

    local ox, oz = open_ground(30, 6)
    local bx, bz = ax + ox * 30, az + oz * 30
    bot.Transform:SetPosition(bx, 0, bz)
    local hexed, full = bot.components.bastion_hexed, legs:GetRunSpeed()
    local queen = Bosses.Spawn("spiderqueen", bx + 9, bz)
    queen.components.health:SetMaxHealth(1000000)
    queen.components.horde_unit.boss.web_in = 0
    queen.components.horde_unit.boss.brood_in = 99
    local warned = wait_until(function() return queen.AnimState:IsCurrentAnimation("taunt") end, 2)
    check("the Spider Queen warns, and her web slows the player to half speed", warned and wait_until(function() return hexed:IsWebbed() end, 4) and math.abs(legs:GetRunSpeed() / full - 0.5) < 0.02,
        string.format("speed %.1f to %.1f", full, legs:GetRunSpeed()))
    bot.components.bastion_burning:Ignite(0)
    check("fire frees them", wait_until(function() return not hexed:IsWebbed() end, 1) and legs:GetRunSpeed() > full * 0.98, string.format("%.1f", legs:GetRunSpeed()))
    queen.components.horde_unit.boss.web_in, queen.components.horde_unit.boss.brood_in = 99, 0
    local function spiders() return #TheSim:FindEntities(bx, 0, bz, 30, { "horde_enemy" }) - 1 end
    check("she lays a brood", wait_until(function() return spiders() >= DEFS.spiderqueen.brood_size end, 4), spiders() .. " spiders")
    queen.components.horde_unit.boss.brood_in = 99
    Sleep(2) -- until the brood is out
    local mind, kills = queen.components.horde_unit.boss, DEFS.spiderqueen
    hexed:Cure()
    health:SetPercent(1)
    mind.volleys, mind.web_in, mind.spike_in = kills.poison_volley - 1, 0, 99
    local function puddles() local n, e = 0, nil; for _, v in ipairs(TheSim:FindEntities(bx, 0, bz, 40, { "FX" })) do if v.prefab == "st_poison" then n, e = n + 1, v end end return n, e end
    check("her second volley leaves puddles of poison", wait_until(function() return puddles() == kills.poison_globs end, 5), puddles())
    mind.web_in = 99
    local _, puddle = puddles()
    if puddle then bot.Transform:SetPosition(puddle.Transform:GetWorldPosition()) end
    check("which poison who stands in them", wait_until(function() return hexed:IsPoisoned() end, 2))
    bot.Transform:SetPosition(bx - ox * 2, 0, bz - oz * 2 + 9)
    local sick, left_at = damage_taken, GetTime()
    wait_until(function() return not hexed:IsPoisoned() end, kills.poison_seconds + 3)
    check("for a while after they left", not hexed:IsPoisoned() and GetTime() - left_at > kills.poison_seconds - 1 and damage_taken > sick, string.format("%.1f seconds, %.0f damage", GetTime() - left_at, damage_taken - sick))
    check("and the puddles dry up", wait_until(function() return puddles() == 0 end, kills.poison_puddle_seconds + 2), puddles())
    local qx, _, qz = queen.Transform:GetWorldPosition()
    bot.Transform:SetPosition(qx + 2.5, 0, qz)
    local bitten, hardest, Delta = damage_taken, 0, health.DoDelta
    health.DoDelta = function(self, d, ...) hardest = math.max(hardest, -d); return Delta(self, d, ...) end
    local bit = wait_until(function() return hardest >= DEFS.spiderqueen.attack_damage * 0.5 end, 8)
    health.DoDelta = Delta
    check("and bites", bit, string.format("%.0f damage, the hardest %.0f", damage_taken - bitten, hardest))
    clear()
    -- Her spikes against the fortress
    local pieces, was = {}, {}
    for _, p in ipairs(world.bastion_pads) do local bp = p.components.bastion_pad; pieces[#pieces + 1] = bp; was[bp] = { bp.tier, bp.hp, bp.max_hp } end
    for _, bp in ipairs(pieces) do if bp.pad_type == "WALL" then bp.tier = 2; bp.max_hp = bp:ComputeMaxHP(2); bp.hp = bp.max_hp end end
    queen = Bosses.Spawn("spiderqueen", ax + 21, az + 6)
    queen.components.health:SetMaxHealth(1000000)
    mind = queen.components.horde_unit.boss
    mind.web_in, mind.brood_in, mind.spike_in = 99, 99, 0
    local hit = 0
    wait_until(function() hit = 0; for _, bp in ipairs(pieces) do if bp.hp < bp.max_hp - 50 then hit = hit + 1 end end return hit >= 2 end, 5)
    check("her spikes hit several pieces of the fortress at once", hit >= 2, hit)
    clear()
    -- An enemy that dies of its bite into a wooden wall
    for _, bp in ipairs(pieces) do
        if bp.pad_type == "WALL" and bp.tier == 2 then
            bp.hp = bp.max_hp
            local biter = SpawnPrefab("horde_swarmer")
            biter.components.health:SetVal(1)
            bp:TakeDamage(10, biter, "swarmer")
            check("an enemy that dies of its bite bites three times as hard once more", biter.components.health:IsDead() and math.abs(bp.max_hp - bp.hp - 40) < 0.1, string.format("%.0f damage", bp.max_hp - bp.hp))
            break
        end
    end
    for _, bp in ipairs(pieces) do bp.tier, bp.hp, bp.max_hp = unpack(was[bp]); bp.is_destroyed = false; bp:SyncNetVars(); bp:RefreshVisuals() end

    local varg = Bosses.Spawn("warg", bx + 9, bz)
    varg.components.health:SetMaxHealth(1000000)
    varg.components.horde_unit.boss.howl_in = 0
    local howled = wait_until(function() return varg.AnimState:IsCurrentAnimation("howl") end, 2)
    check("the Varg howls: hounds come, and hunt one player", howled and wait_until(function() return hexed:IsHunted() and spiders() >= DEFS.warg.howl_hounds end, 4), spiders() .. " hounds")
    check("the hunt ends", wait_until(function() return not hexed:IsHunted() and Bosses.Prey() == nil end, DEFS.warg.hunt_seconds + 2))
    clear()
    bot:StartUpdatingComponent(bot.components.auto_attacker)
    again()
end

-- Winona with her arbalest, and what the towers make of it
function steps.winona()
    local Overtime, TRAIT = require("components/bastion_overtime"), require("defs/characters").winona
    local again = calm()
    bot:StopUpdatingComponent(bot.components.auto_attacker)
    local w = SpawnPrefab("winona")
    w.entity:SetCanSleep(false)
    w.Transform:SetPosition(ax + 9, 0, az + 5)
    Sleep(0.5)
    local arms = w.components.auto_attacker
    w:StopUpdatingComponent(arms)
    check("Winona starts with the Factory Arbalest and 150 health", arms.held == "factory_arbalest" and w.components.health.maxhealth == TRAIT.base_health, w.components.health.maxhealth .. " health")
    check_drawing(w, nil, "st_factory_arbalest", "and it shows our own drawing")
    table.insert(AllPlayers, w)
    local tower = find_pad("TOWER", 11, 11)
    local x, _, z = tower.inst.Transform:GetWorldPosition()
    local near = Overtime.TowerSpeed(x, z)
    check("towers near her shoot faster, those far away do not", near == 1 + TRAIT.overtime_speed and Overtime.TowerSpeed(ax - 11, az - 11) == 1, near)
    -- A weak one right at the tower, a strong one further out: she hits the strong one, and then the Ballista does too
    local weak, strong = dummy("horde_swarmer", ax + 14, az + 14, 60), dummy("horde_swarmer", ax + 20, az + 9, 60)
    weak.components.health:SetMaxHealth(500000)
    local Queue, at_strong, at_weak = world.QueueBastionAttack, 0, 0
    world.QueueBastionAttack = function(self, id, sx, sz, tx, tz, ...)
        if id == "ballista" and math.abs(sx - x) < 1 and math.abs(sz - z) < 1 then
            if math.abs(tx - ax - 20) < 1.5 and math.abs(tz - az - 9) < 1.5 then at_strong = at_strong + 1 else at_weak = at_weak + 1 end
        end
        return Queue(self, id, sx, sz, tx, tz, ...)
    end
    Sleep(3)
    local first = at_strong
    arms:FireWeapon(arms.slots[1])
    local marked = Overtime.IsMarked(strong) and not Overtime.IsMarked(weak)
    at_strong, at_weak = 0, 0
    Sleep(3)
    world.QueueBastionAttack = Queue
    check("the bolt marks the enemy with the most health, and the Ballista changes to it", marked and first == 0 and at_strong >= 2 and at_weak == 0,
        string.format("before: %d shots at it, after: %d at it and %d at the other", first, at_strong, at_weak))
    for i = #AllPlayers, 1, -1 do if AllPlayers[i] == w then table.remove(AllPlayers, i) end end
    weak:Remove(); strong:Remove(); w:Remove()
    bot:StartUpdatingComponent(bot.components.auto_attacker)
    again()
end

-- Both boxes, built up with U
function steps.boxes()
    local again = calm()
    world:AddBastionGold(100 - world.bastion_gold)
    for _, t in ipairs({ { "TREASURY", -5, 5, "treasury_hut", "treasury_stone", "treasury_gold" }, { "STORAGE", 5, -5, "storage_barn", "storage_stone", "storage_gold" } }) do
        local box, x, z = find_pad(t[1]), ax + t[2], az + t[3]
        local stuck, where = walk_around(x, z, 2)
        check("click-to-move does not get stuck on a box", stuck == 0, string.format("%d of 8 walks got stuck %s", stuck, where))
        stock("log", 16); stock("rocks", 30); stock("goldnugget", 11); stock("marble", 4)
        bot.Transform:SetPosition(x + 1.2, 0, z)
        rpc("BuildNearestPad")
        Sleep(0.5)
        local hut = box.pieces[1].st_shown
        rpc("BuildNearestPad")
        Sleep(0.5)
        local stone = box.pieces[1].st_shown
        local middle = box.hp
        rpc("BuildNearestPad")
        Sleep(0.5)
        local gold = box.pieces[1].st_shown
        check("a box becomes a wooden, a stone and then a gilded building", middle == 1600 and box.tier == 4 and box.hp == 2600 and hut:find("^" .. t[4]) and stone:find("^" .. t[5]) and gold:find("^" .. t[6]),
            string.format("%s, %s, %s, %d and %d health", hut, stone, gold, middle, box.hp))
        local out = math.sqrt(bot:GetDistanceSqToPoint(x, 0, z))
        local near = 99
        bot.Transform:SetPosition(x, 0, z + 4.5)
        for _ = 1, 30 do
            bot.components.locomotor:RunInDirection(90)
            Sleep(0.05)
            near = math.min(near, math.sqrt(bot:GetDistanceSqToPoint(x, 0, z)))
        end
        bot.components.locomotor:Stop()
        check("it is solid, and whoever stood there is pushed out", out > 1.6 and near > 1.6, string.format("%.1f units, %.1f at the closest", out, near))
        if t[1] == "STORAGE" then
            stuck, where = walk_around(x, z, 2.5)
            check("nor around the large one", stuck == 0, string.format("%d of 8 walks got stuck %s", stuck, where))
        end
        box.tier = 1; box.max_hp = box:ComputeMaxHP(1); box.hp = box.max_hp
        box:SyncNetVars(); box:RefreshVisuals()
    end
    bot.Transform:SetPosition(ax + 4, 0, az + 4)
    again()
end

-- The Keep: solid, five levels, and room for four on its roof
function steps.climb()
    local Lookout, WEAPONS = require("lookout"), require("defs/weapons").WEAPONS
    local again, keep, attacker = calm(), find_pad("CITADEL"), bot.components.auto_attacker
    local furthest = math.min(run_straight(0, -9, 0, 0, 2), run_straight(8, 0, 0, 0, 2))
    check("nobody walks through the Keep", furthest > 2, string.format("%.1f units from its middle", furthest))
    world:AddBastionGold(500 - world.bastion_gold)
    for _, item in ipairs({ "log", "rocks", "goldnugget", "marble", "minotaurhorn" }) do stock(item, 100) end
    bot.Transform:SetPosition(ax, 0, az - 5)
    local seen_hp, looks = { keep.hp }, { keep.pieces[1].AnimState:GetBuild() }
    for i = 2, 5 do
        rpc("BuildNearestPad")
        seen_hp[i], looks[i] = keep.hp, keep.pieces[1].AnimState:GetBuild()
    end
    check("the Keep grows from hay to gold", table.concat(seen_hp, " ") == "500 1000 1500 2250 3000" and looks[1] == "st_keep_hay" and looks[2] == "st_keep_mixed" and looks[5] == "st_keep_gold", table.concat(seen_hp, " ") .. ", " .. table.concat(looks, " "))
    check("for gold and materials", world.bastion_gold == 500 - 110 and world.components.bastion_storage.counts.minotaurhorn == 99, 500 - world.bastion_gold .. " gold")
    -- A click
    local function height(p) return select(2, p.Transform:GetWorldPosition()) end
    local from, last = {}, { { 0, -9 }, { 9, 9 }, { -6, 7 }, { 6, -6 } } -- two of them from behind a box
    for _, at in ipairs(last) do
        bot.Transform:SetPosition(ax + at[1], 0, az + at[2])
        Sleep(1.1)
        bot.components.locomotor:GoToEntity(keep.inst, BufferedAction(bot, keep.inst, ACTIONS.ST_CLIMB), true)
        if not wait_until(function() return Lookout.IsUp(bot) and height(bot) > 6 end, 5) then from[#from + 1] = at[1] .. " " .. at[2] end
        if at ~= last[#last] then Lookout.Down(bot) end
    end
    check("a click on it takes you to the top, from behind a box too", #from == 0, #from == 0 and string.format("%.1f units up", height(bot)) or "not from " .. table.concat(from, ", "))
    Sleep(1.5)
    check("where you stay", Lookout.IsUp(bot) and height(bot) > 6, string.format("%.1f units up", height(bot)))
    local guests = {}
    for i = 1, 4 do
        guests[i] = SpawnPrefab("wilson")
        guests[i].entity:SetCanSleep(false)
        guests[i].Transform:SetPosition(ax + 5, 0, az - 5)
        Lookout.Climb(guests[i], keep.inst)
    end
    check("there is room for four", Lookout.Count() == 4 and not Lookout.IsUp(guests[4]), Lookout.Count() .. " on top")
    for _, g in ipairs(guests) do g:Remove() end
    Sleep(0.3)
    -- Shots reach further from up there, blades do not reach the ground
    local shots, Queue = {}, world.QueueBastionAttack
    world.QueueBastionAttack = function(self, id, ...) shots[id] = (shots[id] or 0) + 1; return Queue(self, id, ...) end
    for _, id in ipairs({ "flintlock_repeater", "iron_broadsword" }) do attacker:AddWeapon(id) end
    attacker:HoldWeapon("flintlock_repeater")
    local random = attacker.random
    attacker.random = function() return 1 end -- a jam on the first shot would take longer than the wait below
    local bx, _, bz = bot.Transform:GetWorldPosition()
    local mob = dummy("horde_swarmer", bx + WEAPONS.flintlock_repeater.range * 1.15, bz, 60)
    Sleep(3)
    attacker.random = random
    local far = shots.flintlock_repeater or 0
    mob.Transform:SetPosition(ax + 3.5, 0, az)
    attacker:HoldWeapon("iron_broadsword")
    Sleep(2.5)
    check("guns reach further from the roof, and swords do not reach the ground", far >= 1 and (shots.iron_broadsword or 0) == 0, string.format("%d shots, %d swings", far, shots.iron_broadsword or 0))
    world.QueueBastionAttack = Queue
    attacker:HoldWeapon("flintlock_repeater")
    mob:Remove()
    -- The price: everybody wants the treasure box
    local box = find_pad("TREASURY")
    mob = dummy("horde_swarmer", ax + 30, az)
    local wants = mob.components.horde_unit:PickTarget()
    check("by day too, monsters go for the treasure box", wants == box.inst, tostring(wants))
    local sx, _, sz = bot.Transform:GetWorldPosition()
    bot.components.locomotor:RunInDirection(0)
    check("walking brings you down", wait_until(function() return not Lookout.IsUp(bot) end, 3) and height(bot) < 0.5, string.format("%.1f units up", height(bot)))
    bot.components.locomotor:Stop()
    check("and then they calm down", mob.components.horde_unit:PickTarget() == nil, tostring(mob.components.horde_unit:PickTarget()))
    Sleep(1.2)
    Lookout.Climb(bot, keep.inst)
    keep:TakeDamage(1000000)
    check("nobody stays on a broken Keep", wait_until(function() return not Lookout.IsUp(bot) end, 2) and keep.pieces[1].st_shown:find("^keep_ruin") ~= nil, keep.pieces[1].st_shown)
    keep:Restore(1)
    mob:Remove()
    world.components.bastion_storage.counts.minotaurhorn = nil -- the Forge step counts them
    again()
end

-- All towers start as a hay Ballista. Cards and rare materials change them.
function steps.towers()
    local again, tower, procs = calm(), find_pad("TOWER", 11, 11), bot.components.proc_engine
    local wrong = {}
    for _, p in ipairs(world.bastion_pads) do
        local bp = p.components.bastion_pad
        if bp.pad_type == "TOWER" and (bp.branch_id ~= "ballista" or bp.tier ~= 1) then wrong[#wrong + 1] = bp:GetName() end
    end
    check("all towers start as a hay Ballista", #wrong == 0 and tower:GetName() == "Hay Ballista Spire" and tower.pieces[1].AnimState:GetBuild() == "st_tower_ballista_hay", table.concat(wrong, ", "))
    -- What the Ballistas shoot at, and whether the Keep does
    bot:StopUpdatingComponent(bot.components.auto_attacker)
    local Queue, shots = world.QueueBastionAttack, {}
    world.QueueBastionAttack = function(self, id, ...) shots[id] = (shots[id] or 0) + 1; return Queue(self, id, ...) end
    local function Shots(x, z, seconds)
        local mob = dummy("horde_swarmer", ax + x, az + z, 30)
        shots = {}
        Sleep(seconds)
        mob:Remove()
        return shots.ballista or 0, shots.keep or 0
    end
    local inside, keep = Shots(7, 7, 4)
    local outside = Shots(15, 15, 4)
    local beside = Shots(14, 0, 4)
    world.QueueBastionAttack = Queue
    bot:StartUpdatingComponent(bot.components.auto_attacker)
    check("Ballistas do not shoot at the inside, but the Keep does", inside == 0 and keep > 0, string.format("%d from Ballistas, %d from the Keep", inside, keep))
    check("and they cover the corner and the walls outside", outside >= 2 and beside >= 4, string.format("%d and %d shots in 4 seconds", outside, beside))
    for _, item in ipairs({ "log", "rocks", "goldnugget", "marble", "moonrocknugget" }) do stock(item, 100) end
    bot.Transform:SetPosition(ax + 9, 0, az + 9)
    procs:AddPowerup("pylon_plans", 1)
    rpc("UpgradeTower", "level")
    local wood = tower.pieces[1].AnimState:GetBuild()
    rpc("UpgradeTower", "pylon")
    check("only a stone one can become another type", tower.tier == 2 and tower.branch_id == "ballista" and wood == "st_tower_ballista_wood", tower:GetName())
    rpc("UpgradeTower", "level")
    local stone = tower.pieces[1].AnimState:GetBuild()
    rpc("UpgradeTower", "pylon")
    check("stone, and then a Moon Pylon", stone == "st_tower_ballista" and tower.tier == 3 and tower.branch_id == "pylon" and tower.pieces[1].AnimState:GetBuild() == "st_tower_pylon" and tower.hp == 900, string.format("%s, %d health", tower:GetName(), tower.hp))
    local mobs = {}
    for i = 1, 3 do mobs[i] = dummy("horde_swarmer", ax + 13 + i * 2, az + 13, 30) end
    bot:StopUpdatingComponent(bot.components.auto_attacker)
    check("which hits three enemies with one shot", wait_until(function()
        for _, m in ipairs(mobs) do if m.components.health.currenthealth == 1000000 then return false end end
        return true
    end, 6))
    bot:StartUpdatingComponent(bot.components.auto_attacker)
    for _, m in ipairs(mobs) do m:Remove() end
    -- Destroyed, at night, and put back up by hand
    local wall = find_pad("WALL", 12, 5)
    for _, item in ipairs({ "log", "cutgrass" }) do stock(item, 100) end
    bot.Transform:SetPosition(ax + 10.5, 0, az + 5)
    rpc("BuildNearestPad")
    world:PushEvent("ms_setphase", "night")
    Sleep(0.3)
    wall:TakeDamage(1000000)
    local logs = world.components.bastion_storage.counts.log
    local fallen = wall.is_destroyed
    rpc("BuildNearestPad")
    check("a destroyed wall can be rebuilt at night for its last upgrade", fallen and not wall.is_destroyed and wall.tier == 2 and wall.hp == wall.max_hp
        and logs - world.components.bastion_storage.counts.log == 4, string.format("%s, %d logs", wall:GetName(), logs - world.components.bastion_storage.counts.log))
    wall.tier = 1; wall.max_hp = wall:ComputeMaxHP(1); wall.hp = wall.max_hp -- as the next steps expect it
    world:PushEvent("ms_setphase", "day")
    Sleep(0.5) -- dawn puts the Keep back up; a walk planned before that would run into it
    procs.powerups = {}
    again()
end

-- Rotten food on the way of some monsters
function steps.bait()
    local again, Bait, RULES = calm(), require("bait"), require("defs/enemies").BAIT
    local ox, oz = open_ground(30, 10)
    local mx, mz = ax + ox * 30, az + oz * 30
    world:PushEvent("ms_setphase", "night")
    Sleep(0.3)
    bot:StopUpdatingComponent(bot.components.auto_attacker)
    local found = 0
    for _, id in ipairs(Bait.IDS) do if PrefabExists(id) then found = found + 1 end end
    for round, n in ipairs({ 1, 4 }) do
        for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end
        bot.Transform:SetPosition(mx + ox * 9, 0, mz + oz * 9)
        local food = SpawnPrefab("spoiled_food")
        food.components.stackable:SetStackSize(2)
        food.Transform:SetPosition(mx, 0, mz)
        local mobs = {}
        for i = 1, n do mobs[i] = dummy("horde_swarmer", mx - ox * 6 + oz * (i - 2.5) * 0.8, mz - oz * 6 - ox * (i - 2.5) * 0.8) end
        local function eating()
            for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do -- the night sends others, who would eat too
                if not table.contains(mobs, e) then e:Remove() end
            end
            local count = 0
            for _, m in ipairs(mobs) do if m.components.horde_unit.meal == food and not m.components.horde_unit.moving_forward then count = count + 1 end end
            return count
        end
        local all = math.min(n, 3)
        local there = wait_until(function() return eating() == all end, 8)
        local start = GetTime()
        local gone = wait_until(function() eating() return food.components.stackable:StackSize() == 1 end, 8)
        local took = GetTime() - start
        local want = n >= 3 and RULES.bait_seconds_full or RULES.bait_seconds
        check(n == 1 and "a monster stops for rotten food and eats for five seconds" or "three share a piece and are done sooner; the fourth walks on",
            found == 4 and there and gone and took > want - 1.2 and took < want + 0.6, string.format("%d eating, %.1f seconds", all, took))
        if round == 1 then
            check("then it goes on to the player and does not eat again", mobs[1].components.horde_unit.fed
                and wait_until(function() return mobs[1]:GetDistanceSqToInst(bot) < 3 ^ 2 end, 8) and food.components.stackable:StackSize() == 1)
        end
        for _, m in ipairs(mobs) do m:Remove() end
        if food:IsValid() then food:Remove() end
    end
    -- The Butcher Mole comes out of the ground for it, twice, and only then goes on to the player
    bot.components.health:SetInvincible(true) -- until steps.wild
    bot.Transform:SetPosition(mx + ox * 9, 0, mz + oz * 9)
    local meal = SpawnPrefab("spoiled_food")
    meal.components.stackable:SetStackSize(2)
    meal.Transform:SetPosition(mx, 0, mz)
    local mole = require("ambush").Start(bot, 1)
    mole.entity:SetCanSleep(false)
    mole.Transform:SetPosition(mx - ox * 4, 0, mz - oz * 4)
    mole.components.health:SetMaxHealth(100000)
    local digger, unit = mole.components.bastion_burrower, mole.components.horde_unit
    local out = wait_until(function() return digger.state == "feast" end, 6)
    local came, near_food = GetTime(), mole:GetDistanceSqToPoint(mx, 0, mz) < 2 ^ 2
    Sleep(1)
    local before = mole.components.health.currenthealth
    mole.components.health:DoDelta(-50)
    local hurt = math.abs(before - mole.components.health.currenthealth - 50) < 0.01
    local ate = wait_until(function() return not meal:IsValid() end, 10)
    local lasted = GetTime() - came
    check("rotten food brings the Butcher Mole out of the ground, for three seconds a piece", out and near_food and hurt and ate and unit.meals == 2 and lasted > 5.8 and lasted < 7.8, string.format("%s meals in %.1f seconds, out %s, at the food %s, hurt %s (%.1f), ate %s", tostring(unit.meals), lasted, tostring(out), tostring(near_food), tostring(hurt), before, tostring(ate)))
    check("then it goes on to the player", wait_until(function() return digger.state == "up" and mole:GetDistanceSqToInst(bot) < 3 ^ 2 end, 8), digger.state)
    mole:Remove()
    if meal:IsValid() then meal:Remove() end
    bot:StartUpdatingComponent(bot.components.auto_attacker)
    bot.Transform:SetPosition(ax + 4, 0, az + 4)
    again()
    world:PushEvent("ms_setphase", "day")
end

-- Ends the run, so it has to be the last step of its part
function steps.win()
    local GameOver, state = require("game_over"), world.net.components.bastion_state
    world.st_stage = nil
    local last = require("defs/enemies").WAVES.waves_to_win
    world.bastion_wave = last - 1
    world:PushEvent("ms_setphase", "night"); Sleep(0.5)
    world:PushEvent("ms_setphase", "day"); Sleep(0.5)
    check("the night before the last does not win yet", state:GetStage() == GameOver.FINE and world.bastion_wave == last, "wave " .. world.bastion_wave)
    world:PushEvent("ms_setphase", "night"); Sleep(4)
    local function monsters() return #TheSim:FindEntities(ax, 0, az, 100, { "horde_enemy" }) end
    local most, cap = monsters(), world.components.spatial_grid:GetActiveCount()
    world:PushEvent("ms_setphase", "day"); Sleep(0.5)
    check("surviving wave " .. last .. " wins the game", state:GetStage() == GameOver.WON and monsters() == 0 and bot.components.health:IsInvincible(), "stage " .. state:GetStage())
    Sleep(3)
    check("and nothing comes after it", monsters() == 0 and world.bastion_wave == last)
    check("the last wave keeps to the limit of monsters at a time", most > 0 and cap <= 250, cap .. " alive")
end

-- Suspicious Marble in front of a wall, and inside
function steps.marble()
    local again, Scarecrow = calm(), require("scarecrow")
    local R = require("defs/fortress").MARBLE.fear_radius
    local ox, oz = open_ground(30, 10)
    local mx, mz = ax + ox * 30, az + oz * 30
    bot.Transform:SetPosition(mx, 0, mz)
    local marble, found = SpawnPrefab("sculpture_knighthead"), 0
    for _, id in ipairs(Scarecrow.IDS) do if PrefabExists(id) then found = found + 1 end end
    bot.components.inventory:Equip(marble)
    check("carried marble scares nobody", found == 3 and marble.components.inventoryitem:IsHeld() and Scarecrow.Near(mx, mz) == nil)
    bot.components.inventory:DropItem(marble, true, false, Vector3(mx, 0, mz))
    marble.entity:SetCanSleep(false)
    Sleep(0.5)
    local lx, _, lz = marble.Transform:GetWorldPosition()
    mx, mz = lx, lz
    check("put down, it does", Scarecrow.Near(mx + 3, mz) ~= nil and Scarecrow.Near(mx + R + 1, mz) == nil)
    world:PushEvent("ms_setphase", "night")
    Sleep(0.3)
    for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end
    bot:StopUpdatingComponent(bot.components.auto_attacker)
    bot.Transform:SetPosition(mx, 0, mz + 1.5)
    local mob, before = dummy("horde_hound", mx + 2, mz + 2), damage_taken
    local function dist() return math.sqrt(mob:GetDistanceSqToPoint(mx, 0, mz)) end
    local ran = wait_until(function() return dist() > R - 0.3 end, 6)
    local back = 99
    for _ = 1, 20 do Sleep(0.1); back = math.min(back, dist()) end
    check("a monster runs from it, stays away and leaves the player alone", ran and back > R - 1 and mob.components.horde_unit:PickTarget() ~= bot, string.format("%.1f units at the closest", back))
    mob:Remove()
    for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end
    -- On the way to somebody behind it
    bot.Transform:SetPosition(mx + ox * 9, 0, mz + oz * 9)
    mob = dummy("horde_hound", mx - ox * 9, mz - oz * 9)
    local closest = 99
    local there = wait_until(function()
        closest = math.min(closest, dist())
        return mob:GetDistanceSqToInst(bot) < 3 ^ 2
    end, 10)
    check("and it walks around it", there and closest > R - 1, string.format("%.1f units at the closest", closest))
    mob:Remove()
    marble.Transform:SetPosition(ax + 7, 0, az)
    check("inside the walls it does nothing", Scarecrow.Near(ax + 13, az) == nil and Scarecrow.Near(ax + 8, az) == nil)
    marble:Remove()
    bot:StartUpdatingComponent(bot.components.auto_attacker)
    bot.Transform:SetPosition(ax + 4, 0, az + 4)
    again()
    world:PushEvent("ms_setphase", "day")
end

-- A Crawling Horror at a wall of hay, wood and stone
function steps.wall_fire()
    local again, F = calm(), require("defs/enemies").WALL_FIRE
    local wall, gate, tower = find_pad("WALL", 5, 12), find_pad("GATE", 0, 12), find_pad("TOWER", 11, 11)
    local WallFire = require("wall_fire")
    bot.Transform:SetPosition(ax, 0, az - 6)
    world:PushEvent("ms_setphase", "night")
    Sleep(0.3)
    for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end
    local horror = dummy("horde_crawling_horror", ax + 5, az + 13.8)
    horror.components.horde_unit.PickTarget = function() return wall.inst, 0 end
    check("its bite sets hay on fire", wait_until(function() return wall.fire ~= nil end, 5) and wall._net_fire:value(), wall.hp)
    local start = GetTime()
    local killed = false
    horror:ListenForEvent("death", function() killed = true end)
    check("and the Horror that lit it disappears", wait_until(function() return not horror:IsValid() end, 3) and not killed, string.format("after %.1f seconds", GetTime() - start))
    if horror:IsValid() then horror:Remove() end
    wait_until(function()
        for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end -- their bites would count too
        return wall.is_destroyed
    end, 9)
    check("the wall burns down in about five seconds", wall.is_destroyed and GetTime() - start < 1 / F.hay_burn + 1 and not wall._net_fire:value(), string.format("%.1f seconds", GetTime() - start))
    wait_until(function()
        for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 90, { "horde_enemy" })) do e:Remove() end
        for _, e in ipairs(world.bastion_pads) do if e.components.bastion_pad.fire then return false end end
        return true
    end, 9)
    local burnt, whole = 0, 0
    for _, e in ipairs(world.bastion_pads) do
        local bp = e.components.bastion_pad
        if require("walls").BLOCKS[bp.pad_type] then
            if bp.is_destroyed or bp.hp < bp.max_hp * 0.25 then burnt = burnt + 1 elseif bp.hp == bp.max_hp then whole = whole + 1 end
        end
    end
    check("the fire runs over more than a whole side of the fortress", burnt == 9 and whole == 7, string.format("%d pieces burnt, %d whole", burnt, whole))
    check("and the next pieces are badly damaged, but stand", not gate.is_destroyed and not tower.is_destroyed and math.abs(gate.hp - gate.max_hp * (1 - F.hay_spread)) < 1 and math.abs(tower.hp - tower.max_hp * (1 - F.hay_spread)) < 1 and not gate.fire, string.format("gate %d/%d, tower %d/%d", gate.hp, gate.max_hp, tower.hp, tower.max_hp))
    local other = find_pad("WALL", -5, -12)
    WallFire.Draw(other, "WALL", true) -- a server without a player does not draw them itself
    local drawn = other.flames and #other.flames
    WallFire.Draw(other, "WALL", false)
    check("everyone sees six flames, until it is out", drawn == 6 and other.flames == nil, drawn)
    WallFire.Stop(other); other.is_destroyed = false
    other.tier = 2; other.max_hp = other:ComputeMaxHP(2); other.hp = other.max_hp
    WallFire.Ignite(other)
    Sleep(4)
    check("wood lasts longer", not other.is_destroyed and other.hp < other.max_hp * 0.75, string.format("%d/%d after 4 seconds", other.hp, other.max_hp))
    world:PushEvent("ms_setphase", "day")
    Sleep(1)
    check("dawn puts the fire out and repairs everything", other.fire == nil and other.hp == other.max_hp and not wall.is_destroyed and gate.hp == gate.max_hp)
    other.tier = 1; other.max_hp = other:ComputeMaxHP(1); other.hp = other.max_hp
    again()
end

-- DST's own creatures
function steps.wild()
    local again, ox, oz = calm(), open_ground(30, 8)
    local x, z = ax + ox * 30, az + oz * 30
    bot.Transform:SetPosition(x, 0, z)
    bot.components.health:SetInvincible(false)
    local cow = SpawnPrefab("beefalo")
    cow.entity:SetCanSleep(false)
    cow.Transform:SetPosition(x + 3, 0, z)
    Sleep(2)
    check("a calm beefalo is left alone", cow.components.health:GetPercent() == 1)
    local ent = SpawnPrefab("leif")
    ent.entity:SetCanSleep(false)
    ent.Transform:SetPosition(x - 4, 0, z)
    ent.components.combat:SetTarget(bot)
    local hit = wait_until(function() return ent.components.health:GetPercent() < 1 end, 6)
    check("a Treeguard that attacks is shot", hit, string.format("%d/%d", ent.components.health.currenthealth, ent.components.health.maxhealth))
    local full = ent.components.health.currenthealth
    Sleep(1.5)
    check("and the beefalo still is not", cow.components.health:GetPercent() == 1 and ent.components.health.currenthealth <= full)
    ent.components.health:Kill()
    Sleep(1)
    check("its death causes no trouble", ent.components.health:IsDead())
    cow:Remove()
    bot.Transform:SetPosition(ax + 4, 0, az + 4)
    again()
end

function steps.respawn()
    bot.components.health:SetMinHealth(0)
    bot.components.hunger:SetPercent(0)
    bot.Transform:SetPosition(ax + 20, 0, az)
    local beard, procs, DEF = bot.components.bastion_beard, bot.components.proc_engine, require("defs/characters").wilson
    for _ = 1, 4 do beard:Grow() end
    local nights, top, armour = beard.level, bot.components.health.maxhealth, procs.armor
    local pack = bot.components.bastion_backpack
    pack:DropAll()
    for _, e in ipairs(TheSim:FindEntities(ax + 20, 0, az, 12, { "_inventoryitem" }, { "INLIMBO" })) do if e.prefab == "flint" then e:Remove() end end
    pack:Add("flint", 7)
    bot.components.health:DoDelta(-10000)
    Sleep(0.5)
    local lying = 0
    for _, e in ipairs(TheSim:FindEntities(ax + 20, 0, az, 12, { "_inventoryitem" }, { "INLIMBO" })) do if e.prefab == "flint" then lying = lying + e.components.stackable:StackSize() end end
    check("death drops everything in the backpack", pack:GetTotal() == 0 and lying == 7, lying .. " flint on the ground")
    local respawn = bot.components.bastion_respawn
    check("a dead player gets a timer", wait_until(function() return respawn.left end, 12), respawn.left)
    respawn.left = 2 -- skip most of the minute
    local back = wait_until(function() return not bot.components.health:IsDead() and bot.sg:HasStateTag("idle") end, 15)
    check("the player returns at the Fortress", back and bot:GetDistanceSqToPoint(ax, 0, az) < 36 and bot.components.hunger:GetPercent() > 0.4,
        string.format("%d health, %d%% hunger", bot.components.health.currenthealth, bot.components.hunger:GetPercent() * 100))
    check("death takes Wilson's beard", nights >= 4 and beard.level == 0 and bot.components.beard.bits == 0 and bot.components.health.maxhealth == top - nights * DEF.max_health_per_level
        and math.abs(procs.armor - (armour - nights * DEF.armor_per_level)) < 0.001, string.format("%d nights, %d to %d maximum health", nights, top, bot.components.health.maxhealth))
    local held = bot.components.auto_attacker.held
    check("and still holds the weapon", held ~= nil and shows(bot, require("weapon_pose").POSES[held].build), held)
end

-- A run that is saved here, and looked at again by steps.save_back after the server has started anew with the same world
function steps.save_out()
    local record = {}
    calm()
    world:PushEvent("ms_setphase", "day")
    bot:StopUpdatingComponent(bot.components.auto_attacker)
    -- A player who leaves and comes back. DST does this with GetSaveRecord and SpawnSaveRecord too
    local w = SpawnPrefab("wilson")
    w.entity:SetCanSleep(false)
    w.Transform:SetPosition(ax + 5, 0, az + 5)
    Sleep(0.3)
    local function State(p)
        local c, skills, arms = p.components, {}, {}
        for id, n in pairs(c.proc_engine.powerups) do skills[#skills + 1] = id .. " " .. n end
        for _, slot in ipairs(c.auto_attacker.slots) do arms[#arms + 1] = slot.id .. " " .. slot.level end
        table.sort(skills)
        return string.format("%s, holds %s, %s, beard %d, health %.0f/%.0f, armour %.1f, might %.2f, sword %d, rejected %s, kissed %s, %d rocks",
            table.concat(arms, ", "), c.auto_attacker.held, table.concat(skills, ", "), c.bastion_beard.level, c.health.currenthealth, c.health.maxhealth, c.proc_engine.armor,
            c.proc_engine.might_bonus, c.bastion_gear:GetLevel("honed_edge") + c.bastion_gear:GetLevel("cleaning_oil"), tostring(c.bastion_unlocks.rejected.ham_bat), tostring(p._st_frog_kissed:value()),
            c.bastion_backpack.counts.rocks or 0)
    end
    local c, GEAR = w.components, require("defs/gear").GEAR
    for _ = 1, 2 do c.auto_attacker:AddWeapon("flintlock_repeater") end
    c.auto_attacker:AddWeapon("crossbow"); c.auto_attacker:HoldWeapon("crossbow")
    c.proc_engine:AddPowerup("magnifying_glass", 3); c.proc_engine:AddPowerup("cowards_shoes", 2); c.proc_engine:AddPowerup("brine_pickled_cucumbers", 4); c.proc_engine:AddVeteran(2)
    for id, def in pairs(GEAR) do if def.levels and (def.only or "wilson") == "wilson" then c.bastion_gear.levels[id] = 1; c.bastion_gear:Apply(def) end end
    for _ = 1, 3 do c.bastion_beard:Grow() end
    c.bastion_unlocks.rejected.ham_bat = true
    w._st_frog_kissed:set(true)
    c.bastion_backpack:Add("rocks", 4)
    c.health:SetCurrentHealth(c.health.maxhealth - 37)
    local before, speed = State(w), c.locomotor:GetRunSpeed()
    local level = world.bastion_level
    world.bastion_level = level + 3
    w.st_cards_level = level + 1 -- two levels have gone by without them
    w._bastion_drafts_waiting = { "gift_box" }
    record = w:GetSaveRecord()
    w:Remove()
    Sleep(0.1)
    w = SpawnSaveRecord(record)
    w.entity:SetCanSleep(false)
    Sleep(0.3)
    check("a player who comes back has everything", State(w) == before and math.abs(w.components.locomotor:GetRunSpeed() - speed) < 0.01, before .. " -> " .. State(w))
    check("and picks cards for what the team reached meanwhile", table.concat(w._bastion_drafts_waiting, " ") == "gift_box catch_up catch_up" and w.st_cards_level == level + 3, table.concat(w._bastion_drafts_waiting, " "))
    GetModRPCHandler("SurviveTogether", "RequestBuild")(w)
    check("as soon as their screen is there", w._bastion_draft ~= nil and w._bastion_draft.source == "gift_box" and #w._bastion_drafts_waiting == 2)
    local open = w._bastion_draft
    GetModRPCHandler("SurviveTogether", "RequestBuild")(w)
    check("a screen that says so twice changes nothing", w._bastion_draft == open and #w._bastion_drafts_waiting == 2)
    -- Dead when they left: dead when they come back, and then the usual minute
    w.components.health:DoDelta(-10000)
    Sleep(1)
    record = w:GetSaveRecord()
    w:Remove()
    w = SpawnSaveRecord(record)
    w.entity:SetCanSleep(false)
    local respawn = w.components.bastion_respawn
    local lies = wait_until(function() return respawn.left end, 12)
    respawn.left = 2
    check("a dead player comes back dead, and returns after the usual time", lies and wait_until(function() return not w.components.health:IsDead() and w.sg:HasStateTag("idle") end, 15)
        and w.components.auto_attacker:GetLevel("crossbow") == 1, w.components.health.currenthealth .. " health")
    w:Remove()
    local late = SpawnPrefab("willow")
    Sleep(0.3)
    check("somebody new gets a pick for every level", #late._bastion_drafts_waiting == level + 2, #late._bastion_drafts_waiting)
    late:Remove()

    -- The world
    world:AddBastionGold(333 - world.bastion_gold)
    world.bastion_level, world.bastion_xp, world.bastion_wave = 4, 5, 7
    world.st_moles_beaten, world.st_made, world.st_stage = 6, { bot_made = true }, 1
    local wall, gate, tower, keep = find_pad("WALL", 12, 5), find_pad("GATE", 0, 12), find_pad("TOWER", 11, 11), find_pad("CITADEL")
    wall.tier = 2; wall.max_hp = wall:ComputeMaxHP(2); wall.hp = wall.max_hp / 2
    gate:TakeDamage(1000000)
    tower.tier, tower.branch_id = 3, "pylon"; tower.max_hp = tower:ComputeMaxHP(3); tower.hp = tower.max_hp
    keep.tier = 3; keep.max_hp = keep:ComputeMaxHP(3); keep.hp = keep.max_hp * 0.75
    world.components.bastion_storage:Clear()
    stock("rocks", 12)
    local Sites = require("building_sites")
    for _, b in ipairs(Sites.LIST) do Sites.Resume(world, b, b.card == "sales_stall") end
    world.bastion_stall.st_level:set(3); world.bastion_stall.st_bought:set("log:2")
    local torch = SpawnPrefab("st_torch_stand")
    torch.Transform:SetPosition(ax + 20, 0, az)
    torch.components.bastion_fire.hp = 11
    world.components.xp_manager:SpawnGem(ax + 30, az, 9)
    local boss = require("wave_bosses").Spawn("warg", ax + 40, az, 5000)
    boss.components.health:SetCurrentHealth(2500)
    boss:StopUpdatingComponent(boss.components.horde_unit)
    local hound = require("wave_bosses").Mob("hound", ax + 45, az + 5, 1)
    hound.components.horde_unit:SetStrength(1.2)
    hound.components.health:SetCurrentHealth(hound.components.health.maxhealth / 2)
    hound:StopUpdatingComponent(hound.components.horde_unit)
    local mole = require("ambush").Resume({ x = ax + 50, z = az, strength = 1.1, xp = 77, health = 321, growth = 1.1, rounds = 2 })
    mole:StopUpdatingComponent(mole.components.horde_unit)
    check("the world has something to save", world.components.bastion_run:OnSave().level == 4)
end

function steps.save_back()
    local state = world.net.components.bastion_state
    check("the run goes on: gold, level, wave and experience", world.bastion_gold == 333 and world.bastion_level == 4 and world.bastion_xp >= 5 and world.bastion_wave == 7 and state:GetWave() == 7 and state:GetGold() == 333,
        string.format("%d gold, level %d, wave %d", world.bastion_gold, world.bastion_level, world.bastion_wave))
    check("what the team made, and the last stand", world.st_moles_beaten == 6 and world.st_made ~= nil and world.st_made.bot_made and state:GetStage() == 1)
    local portal = TheSim:FindFirstEntityWithTag("multiplayer_portal")
    check("the Fortress stands where it was, once", portal:GetDistanceSqToPoint(ax, 0, az - 5) < 0.01 and #TheSim:FindEntities(ax, 0, az, 3, { "bastion_citadel" }) == 1
        and #world.bastion_pads == 1 + #require("defs/pads").FORTRESS.pads, #world.bastion_pads .. " pieces")
    local wall, gate, tower, keep = find_pad("WALL", 12, 5), find_pad("GATE", 0, 12), find_pad("TOWER", 11, 11), find_pad("CITADEL")
    local function Share(p) return p.hp / p.max_hp end
    check("with the same pieces", wall.tier == 2 and math.abs(Share(wall) - 0.5) < 0.05 and gate.is_destroyed and tower.branch_id == "pylon" and tower.tier == 3 and keep.tier == 3 and math.abs(Share(keep) - 0.75) < 0.05
        and tower.pieces[1].AnimState:GetBuild() == "st_tower_pylon", string.format("%s %.2f, %s destroyed %s, %s, %s %.2f", wall:GetName(), Share(wall), gate:GetName(), tostring(gate.is_destroyed), tower:GetName(), keep:GetName(), Share(keep)))
    check("the storage box", world.components.bastion_storage.counts.rocks == 12, world.components.bastion_storage.counts.rocks)
    local stalls, fires = TheSim:FindEntities(ax, 0, az, 30, { "st_stall" }), TheSim:FindEntities(ax, 0, az, 30, { "st_fire" })
    check("the stall, the plan of the hearth and the torch", #stalls == 1 and stalls[1].st_level:value() == 3 and stalls[1].st_bought:value() == "log:2" and world.bastion_hearth_site ~= nil and world.bastion_hearth == nil
        and #fires == 1 and fires[1].components.bastion_fire.hp == 11, string.format("%d stalls, %d torches", #stalls, #fires))
    local boss = require("wave_bosses").Living()[1]
    check("the boss with his wounds, and the gem", boss ~= nil and boss.prefab == "horde_warg" and boss.components.health.maxhealth == 5000 and boss.components.health.currenthealth <= 2500 and #world.components.xp_manager.gems >= 1,
        boss and boss.components.health.currenthealth)
    if boss then boss:Remove() end
    local hounds = {}
    for _, e in ipairs(TheSim:FindEntities(ax, 0, az, 200, { "horde_enemy" })) do if e.prefab == "horde_hound" then hounds[#hounds + 1] = e end end
    local unit, health = hounds[1] and hounds[1].components.horde_unit, hounds[1] and hounds[1].components.health
    check("an ordinary monster, as strong and as hurt as before", #hounds == 1 and math.abs(unit.attack_damage / unit.stats.attack_damage - 1.2) < 0.01 and math.abs(health:GetPercent() - 0.5) < 0.03,
        unit and string.format("%d of them, %.2f strong, %.2f of its health", #hounds, unit.attack_damage / unit.stats.attack_damage, health:GetPercent()))
    local mole = world._ambusher
    check("and the Butcher Mole", mole ~= nil and mole:IsValid() and mole.components.health.currenthealth == 321 and mole.components.horde_unit.xp_value == 77 and mole.components.bastion_burrower.rounds >= 2
        and mole.components.bastion_burrower.growth == 1.1, mole and mole.components.health.currenthealth)
    if mole then mole:Remove() end
end

world:StartThread(function()
    bot = SpawnPrefab("wilson")
    bot.entity:SetCanSleep(false)
    bot.Transform:SetPosition(ax + 4, 0, az + 4)
    bot.components.health:SetMinHealth(1) -- the bot must survive to finish the list
    bot:ListenForEvent("healthdelta", function(_, d) if d.amount and d.amount < 0 then damage_taken, damage_cause = damage_taken - d.amount, d.cause end end)
    bot:DoPeriodicTask(0.05, function()
        for _, a in ipairs({ "atk", "dart", "slingshot" }) do if bot.AnimState:IsCurrentAnimation(a) then seen[a] = true end end
    end)
    world:ListenForEvent("entity_death", function(_, d) if d.inst and d.inst.prefab and d.inst.prefab:find("^horde_") then kills = kills + 1 end end)
    -- Without a real client nearby, DST puts everything to sleep and nothing would move
    world:ListenForEvent("entity_spawned", function(_, e)
        if e and e.prefab and (e.prefab:find("^horde_") or e.prefab == "xp_gem") then e.entity:SetCanSleep(false) end
    end)
    Sleep(1.5)
    -- Every part of this test plays in its own random world, some of them at the coast
    local n, wet = { WALL = 0, GATE = 0, TOWER = 0 }, 0
    for _, p in ipairs(world.bastion_pads) do
        local kind, x, _, z = p.components.bastion_pad.pad_type, p.Transform:GetWorldPosition()
        if n[kind] then
            n[kind] = n[kind] + 1
            if not world.Map:IsPassableAtPoint(x, 0, z) then wet = wet + 1 end
        end
    end
    check("this world has the whole fortress, on dry land", n.WALL == 8 and n.GATE == 4 and n.TOWER == 4 and wet == 0,
        string.format("%d walls, %d gates, %d towers, %d of them in the water", n.WALL, n.GATE, n.TOWER, wet))
    world:PushEvent("ms_forceprecipitation", false) -- rain would change every fire number
    for name in string.gmatch(rawget(_G, "BOT_STEPS"), "[%w_]+") do
        steps[name]()
    end
    print("BOT DONE")
end)
