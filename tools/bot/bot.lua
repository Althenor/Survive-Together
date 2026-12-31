-- A simulated player for tools/playtest_bot.py. Runs inside a private test server, through the same RPC handlers
-- a real client uses. Prints "BOT PASS|FAIL|INFO <name>: <detail>" and finally "BOT DONE".
local world = TheWorld
local ax, az = world.bastion_anchor_x, world.bastion_anchor_z
local bot
local seen, kills, damage_taken = {}, 0, 0

local function say(kind, name, detail) print(string.format("BOT %s %s: %s", kind, name, tostring(detail or ""))) end
local function check(name, ok, detail) say(ok and "PASS" or "FAIL", name, detail) end
local function rpc(name, ...) return GetModRPCHandler("SurviveTogether", name)(bot, ...) end
local function in_pack(item) return bot.components.bastion_backpack.counts[item] or 0 end
local function stock(item, n) world.components.bastion_storage:Add(item, n) end
local function carried(item) return select(2, bot.components.inventory:Has(item, 1)) end
local function equip(prefab)
    local item = bot.components.inventory:FindItem(function(i) return i.prefab == prefab end)
    if item then bot.components.inventory:Equip(item) end
    return bot.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
end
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

local steps = {}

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
end

function steps.gather()
    stock("twigs", 1); stock("flint", 1)
    rpc("CraftGear", "axe")
    local weapon = bot.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    check("starting weapon is in hand", weapon ~= nil and weapon.st_weapon_id ~= nil, weapon)
    local axe = equip("axe")
    check("forge makes an axe", axe ~= nil and axe.prefab == "axe")
    if axe == nil or axe.prefab ~= "axe" or weapon == nil then return end
    check("the weapon waits in the inventory while the axe is out", carried(weapon.prefab) == 1)
    local x, _, z = bot.Transform:GetWorldPosition()
    local tree = TheSim:FindEntities(x, 0, z, 40, { "tree", "CHOP_workable" }, { "INLIMBO", "stump", "burnt" })[1]
    if tree == nil then return say("INFO", "chop a tree", "no tree within 40 units") end
    local kind = tree.prefab
    local felled = wait_until(function()
        if not tree:IsValid() or tree:HasTag("stump") then return true end
        if bot.bufferedaction == nil and bot.sg:HasStateTag("idle") then
            bot.components.locomotor:PushAction(BufferedAction(bot, tree, ACTIONS.CHOP, axe), true)
        end
    end, 30)
    check("chop a tree", felled, kind)
    Sleep(1.5)
    wait_until(function()
        if bot.bufferedaction ~= nil or not bot.sg:HasStateTag("idle") then return end
        x, _, z = bot.Transform:GetWorldPosition()
        for _, e in ipairs(TheSim:FindEntities(x, 0, z, 10, { "_inventoryitem" }, { "INLIMBO" })) do
            if e.prefab == "log" or e.prefab == "twigs" then -- a small twiggy tree drops no logs
                bot.components.locomotor:PushAction(BufferedAction(bot, e, ACTIONS.PICKUP), true)
                return
            end
        end
        return true
    end, 10)
    local wood = in_pack("log") + in_pack("twigs")
    check("picked up wood goes to the backpack", wood > 0 and carried("log") + carried("twigs") == 0, wood .. " logs and twigs")
    equip(weapon.prefab)
    check("the weapon is back in hand", bot.components.auto_attacker:GetEquippedId() == weapon.st_weapon_id)
    bot.components.inventory:DropItem(weapon)
    Sleep(0.3)
    check("a dropped weapon comes back", carried(weapon.prefab) == 1)
    equip(weapon.prefab)
end

function steps.backpack()
    local pack, storage = bot.components.bastion_backpack, world.components.bastion_storage
    bot.Transform:SetPosition(ax + 25, 0, az)
    local free = bot.components.locomotor:GetRunSpeed() / bot.components.locomotor:GetExternalSpeedMultiplier() -- without a load
    give("rocks", 40)
    local loaded = bot.components.locomotor:GetRunSpeed()
    check("a backpack full of rocks slows the player", loaded < free * 0.65 and loaded > free * 0.59, string.format("speed %.1f to %.1f", free, loaded))
    local x, _, z = bot.Transform:GetWorldPosition()
    local left = 0
    for _, e in ipairs(TheSim:FindEntities(x, 0, z, 6, { "_inventoryitem" }, { "INLIMBO" })) do
        if e.prefab == "rocks" then left = left + e.components.stackable:StackSize() end
    end
    check("the backpack holds 30 and leaves the rest on the ground", pack:GetTotal() == 30 and left == 40 - in_pack("rocks"),
        string.format("%d carried, %d rocks on the ground", pack:GetTotal(), left))
    local rocks = in_pack("rocks")
    Sleep(1)
    check("nothing is stored from far away", pack:GetTotal() == 30)
    local bx, _, bz = world.bastion_box.Transform:GetWorldPosition()
    bot.Transform:SetPosition(bx + 2, 0, bz)
    Sleep(1)
    check("the storage box takes it all", pack:GetTotal() == 0 and (storage.counts.rocks or 0) >= rocks, (storage.counts.rocks or 0) .. " rocks stored")
    check("and gives the speed back", bot.components.locomotor:GetRunSpeed() > free * 0.99)
end

-- A pickaxe has no trees or rocks to distract it, so it shows that tools fight too
function steps.tool_fight()
    local weapon = bot.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    stock("twigs", 2); stock("flint", 2)
    rpc("CraftGear", "pickaxe")
    equip("pickaxe")
    local x, _, z = bot.Transform:GetWorldPosition()
    local mob = SpawnPrefab("horde_swarmer")
    mob.components.health:SetMaxHealth(5000)
    mob.components.horde_unit:ApplyStun(30)
    mob.Transform:SetPosition(x + 2, 0, z)
    seen.atk = nil
    local hit = wait_until(function() return mob.components.health.currenthealth < 5000 and seen.atk end, 6)
    check("a pickaxe fights, with a swing", hit, string.format("%d damage dealt", 5000 - mob.components.health.currenthealth))
    mob:Remove()
    equip(weapon.prefab)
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
    for _, item in ipairs({ "log", "rocks", "cutgrass", "twigs", "flint" }) do stock(item, 40) end
    give("berries", 4)
    for _, id in ipairs({ "armour_padding", "stone_helmet", "honed_edge", "quickdraw_rig" }) do
        rpc("CraftGear", id)
        check("forge makes " .. id, bot.components.bastion_gear:GetLevel(id) == 1)
    end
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
    return furthest -- how close to the Citadel it got
end

function steps.doors()
    local d = run_straight(4, 14, 4, 0, 2)
    check("a wall stops the player", d > 10 and d < 12, string.format("%.1f units from the Citadel", d))
    d = run_straight(14, 14, 0, 0, 3)
    check("so does the corner with its tower", d > 7.5, string.format("%.1f units", d))
    local gate = find_pad("GATE", 0, 10)
    check("a gate is closed when nobody is near", not gate:IsOpen())
    d = run_straight(0, 14, 0, 0, 1)
    d = math.min(d, run_straight(0, 14, 0, 0, 2))
    check("the player runs in through a gate", d < 6, string.format("%.1f units", d))
    bot.Transform:SetPosition(ax, 0, az + 11.5)
    check("which opens for them", wait_until(function() return gate:IsOpen() end, 2))
    bot.Transform:SetPosition(ax + 4, 0, az + 14)
    Sleep(0.3)
    check("click to move finds the way through the gate", walk_to(ax + 4, az + 7, 10))
    local wall = find_pad("WALL", 4, 10)
    wall:TakeDamage(1000000)
    d = run_straight(4, 14, 4, 0, 2)
    check("a broken wall lets the player through", d < 7, string.format("%.1f units", d))
    wall:OnDawn()
end

function steps.siege()
    -- Too tough for the towers to kill, so only the walls can stop them
    bot.Transform:SetPosition(ax + 3, 0, az)
    local mobs = {}
    for i = 1, 6 do
        mobs[i] = SpawnPrefab("horde_swarmer")
        mobs[i].components.health:SetMaxHealth(1000000)
        mobs[i].components.horde_unit.role = i % 2 == 0 and "SIEGER" or "HUNTER"
        mobs[i].Transform:SetPosition(ax - 1.5 + i * 0.5, 0, az + 16)
    end
    local function inside()
        local n = 0
        for _, m in ipairs(mobs) do
            local x, _, z = m.Transform:GetWorldPosition()
            if math.max(math.abs(x - ax), math.abs(z - az)) < 9 then n = n + 1 end
        end
        return n
    end
    local gate, citadel = find_pad("GATE", 0, 10), find_pad("CITADEL")
    Sleep(5)
    check("an intact gate holds enemies back and takes the damage", inside() == 0 and gate.hp < gate.max_hp,
        string.format("%d inside, gate %d/%d", inside(), gate.hp, gate.max_hp))
    gate:TakeDamage(1000000)
    citadel.hp = citadel.max_hp
    check("they pour in through a broken gate and bite the Citadel", wait_until(function() return inside() > 0 and citadel.hp < citadel.max_hp end, 10),
        string.format("%d inside, Citadel %d/%d", inside(), citadel.hp, citadel.max_hp))
    local speed = bot.components.locomotor:GetRunSpeed()
    citadel:TakeDamage(1000000)
    check("a fallen fortress weakens the player", bot.components.proc_engine.fallen_mult < 1 and bot.components.locomotor:GetRunSpeed() < speed,
        string.format("speed %.1f to %.1f", speed, bot.components.locomotor:GetRunSpeed()))
    for _, m in ipairs(mobs) do m:Remove() end
end

-- Our own art (art/README.md): in the hand, on the ground and as an icon
local function check_drawing(holder, weapon, name, step, worn_as, symbol)
    symbol = symbol or name
    local held_build, held_symbol = holder.AnimState:GetSymbolOverride(worn_as or "swap_object") -- the engine answers with hashes
    local art = {
        ["held build"] = held_build == hash(name),
        ["held symbol"] = held_symbol == hash(symbol),
        ["drawing on the ground"] = weapon ~= nil and weapon.AnimState:GetBuild() == name and weapon.AnimState:BuildHasSymbol(symbol),
        ["ground animation"] = weapon ~= nil and weapon.AnimState:IsCurrentAnimation("idle"),
        ["icon"] = GetInventoryItemAtlas(name .. ".tex") == "images/" .. name .. ".xml" and resolvefilepath_soft("images/" .. name .. ".xml") ~= nil,
    }
    local wrong = {}
    for what, right in pairs(art) do if not right then wrong[#wrong + 1] = what end end
    check(step, #wrong == 0, #wrong > 0 and "wrong: " .. table.concat(wrong, ", ") or nil)
end
function steps.fight()
    bot.components.auto_attacker:AddWeapon("iron_broadsword")
    world:PushEvent("ms_setphase", "night")
    Sleep(0.5)
    local start_level, picks = world.bastion_level, 0
    local ticks, clock = 0, os.clock()
    local counter = world:DoPeriodicTask(0, function() ticks = ticks + 1 end)
    local most = 0
    for i = 1, 100 do
        if i == 50 then equip("st_weapon_iron_broadsword") end -- the gun first, then the sword
        if i % 40 < 25 then
            local a = i * 0.16 -- run around outside the wall, then stand for a while
            bot.components.locomotor:GoToPoint(Vector3(ax + math.cos(a) * 14, 0, az + math.sin(a) * 14), nil, true)
        else
            bot.components.locomotor:Stop()
        end
        if bot._bastion_draft then rpc("PickDraftChoice", 1); picks = picks + 1 end
        most = math.max(most, world.components.spatial_grid:GetActiveCount())
        Sleep(0.2)
    end
    counter:Cancel()
    -- Where the fight goes is luck, so fetch the gems and take a bite on purpose
    wait_until(function()
        local gem = world.components.xp_manager.gems[1]
        if gem and gem:IsValid() then bot.components.locomotor:GoToPoint(gem:GetPosition(), nil, true) end
        if bot._bastion_draft then rpc("PickDraftChoice", 1); picks = picks + 1 end
        return picks > 0
    end, 15)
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
        equip("st_weapon_iron_broadsword")
        local target = SpawnPrefab("horde_swarmer")
        target.components.health:SetMaxHealth(5000)
        target.Transform:SetPosition(x + 2, 0, z)
        wait_until(function() return seen.atk end, 8)
        target:Remove()
    end
    check_drawing(bot, equip("st_weapon_iron_broadsword"), "st_knight_sword", "the broadsword shows our own drawing")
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
            mob.Transform:SetPosition(ax + math.cos(a) * (14 + #alive % 9), 0, az + math.sin(a) * (14 + #alive % 9))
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
function steps.waves()
    local ENEMIES, wave = require("defs/enemies").ENEMIES, world.bastion_wave
    bot.components.health:SetMaxHealth(50000)
    -- By day monsters leave players near the fort alone, so stand well outside it
    for i = 0, 31 do
        local dx, dz = math.cos(i * math.pi / 16), math.sin(i * math.pi / 16)
        if world.Map:IsPassableAtPoint(ax + dx * 24, 0, az + dz * 24) and world.Map:IsPassableAtPoint(ax + dx * 30, 0, az + dz * 30) then
            bot.Transform:SetPosition(ax + dx * 24, 0, az + dz * 24)
            break
        end
    end
    for id, def in pairs(ENEMIES) do
        local mob = SpawnPrefab("horde_" .. id)
        local unit = mob.components.horde_unit
        local build, broken = mob.AnimState:GetBuild(), {}
        for _, anim in ipairs({ unit.anims.idle, unit.anims.walk, "death", unpack(unit.anims.bite) }) do
            mob.AnimState:PlayAnimation(anim)
            if mob.AnimState:GetCurrentAnimationLength() <= 0.1 and anim ~= "idle" then broken[#broken + 1] = anim end
        end
        unit.current_anim = nil
        bot.components.locomotor:Stop()
        local x, _, z = bot.Transform:GetWorldPosition()
        mob.components.health:SetMaxHealth(1000000)
        mob.Transform:SetPosition(ax + (x - ax) * 1.25, 0, az + (z - az) * 1.25)
        local before = damage_taken
        local walked = wait_until(function() return mob.AnimState:IsCurrentAnimation(unit.anims.walk) end, 3)
        local bitten = wait_until(function() return unit.current_anim == "bite" and damage_taken > before end, 8)
        mob.components.health:Kill()
        Sleep(1.2)
        check(def.name .. " walks, bites and dies", #broken == 0 and walked and bitten and not mob:IsValid(),
            string.format("build %s, walked %s, bitten %s, missing animations: %s", tostring(build), tostring(walked), tostring(bitten), table.concat(broken, " ")))
    end
    world.bastion_wave = 11
    world:PushEvent("ms_setphase", "night")
    local seen_kinds, strongest = {}, require("waves").Strength(11)
    local function look()
        for _, mob in ipairs(TheSim:FindEntities(ax, 0, az, 60, { "horde_enemy" })) do
            local id = mob.prefab:sub(7)
            if not mob.bot_checked and not mob.components.health:IsDead() then
                mob.bot_checked = true
                if math.abs(mob.components.health.maxhealth - ENEMIES[id].health * strongest) < 1 then seen_kinds[id] = (seen_kinds[id] or 0) + 1 end
            end
        end
        for id in pairs(ENEMIES) do if not seen_kinds[id] then return false end end
        return true
    end
    local all = wait_until(look, 40)
    local list = {}
    for id, n in pairs(seen_kinds) do list[#list + 1] = id .. " " .. n end
    table.sort(list)
    check("wave 11 brings every monster at its full strength", all, table.concat(list, ", "))
    for _, mob in ipairs(TheSim:FindEntities(ax, 0, az, 60, { "horde_enemy" })) do mob:Remove() end
    world.bastion_wave = wave
end

function steps.dawn()
    local wave, tower = world.bastion_wave, find_pad("TOWER")
    tower:TakeDamage(100)
    world:PushEvent("ms_setphase", "day")
    Sleep(1)
    check("dawn repairs what is damaged", tower.hp == tower.max_hp, tower.hp .. " health")
    check("dawn rebuilds the fortress and ends the weakness", not find_pad("CITADEL").is_destroyed and bot.components.proc_engine.fallen_mult == 1)
    check("Wilson's beard grows", bot.components.bastion_beard.level == 1, bot.components.health.maxhealth .. " maximum health")
    check("dawn starts the next wave", world.bastion_wave == wave + 1, "wave " .. world.bastion_wave)
end

function steps.cards()
    -- Two level-ups at once: the second set of cards must wait for the first
    while bot._bastion_draft do rpc("PickDraftChoice", 1) end
    world:AddBastionXP(world.bastion_xp_next)
    world:AddBastionXP(world.bastion_xp_next)
    local first = bot._bastion_draft
    Sleep(6)
    check("cards stay up for more than 5 seconds", first ~= nil and bot._bastion_draft == first)
    rpc("PickDraftChoice", 1)
    check("a second level-up waits its turn", bot._bastion_draft ~= nil and bot._bastion_draft ~= first)
    rpc("PickDraftChoice", 1)
end

function steps.firestarter()
    local w = SpawnPrefab("willow")
    w.entity:SetCanSleep(false)
    w.Transform:SetPosition(ax + 4, 0, az - 4)
    local mobs = {}
    for i = 1, 2 do
        mobs[i] = SpawnPrefab("horde_swarmer")
        mobs[i].components.health:SetMaxHealth(5000) -- so that a tower cannot kill it first
        mobs[i].Transform:SetPosition(ax + 6 + i * 0.5, 0, az - 4)
    end
    Sleep(0.5)
    local full = mobs[2].components.health.currenthealth
    w.components.proc_engine:DealDamage(mobs[1], { base_damage = 100000, school = "Magic" })
    check("Willow's fire kills explode", not mobs[2]:IsValid() or mobs[2].components.health.currenthealth < full)
    w:Remove()
end

-- Whatever happens, every weapon a player has earned stays with them
function steps.keep_weapons()
    local HANDS = EQUIPSLOTS.HANDS
    local function try(name, act)
        local w = SpawnPrefab("wurt")
        w.entity:SetCanSleep(false)
        w.Transform:SetPosition(ax + 6, 0, az + 6)
        Sleep(0.3)
        local inv, attacker = w.components.inventory, w.components.auto_attacker
        local function item(id) return inv:FindItem(function(i) return i.st_weapon_id == id end) end
        act(w, inv, attacker, item)
        Sleep(2.5)
        local lost = {}
        for _, slot in ipairs(attacker.slots) do
            local held, n = inv:GetEquippedItem(HANDS), 0
            for _, i in pairs(inv.itemslots) do if i.st_weapon_id == slot.id then n = n + 1 end end
            if held and held.st_weapon_id == slot.id then n = n + 1 end
            if inv.activeitem and inv.activeitem.st_weapon_id == slot.id then n = n + 1 end
            if n ~= 1 then lost[#lost + 1] = slot.id .. " x" .. n end
        end
        check("weapons stay: " .. name, #lost == 0, table.concat(lost, ", "))
        w:Remove()
    end
    local NEW = { "morning_star", "battle_spear", "iron_broadsword" }
    local function fill(inv)
        for _ = 1, inv.maxslots do if not inv:IsFull() then inv:GiveItem(SpawnPrefab("strawhat")) end end
    end
    try("swapping by click", function(w, inv, attacker, item)
        for _, id in ipairs(NEW) do
            attacker:AddWeapon(id)
            inv:Equip(item(id))
            Sleep(0.1)
            inv:Equip(item("halberd"))
        end
    end)
    try("swapping with the icons on the left", function(w, inv, attacker)
        local hold = GetModRPCHandler("SurviveTogether", "HoldWeapon")
        for _, id in ipairs(NEW) do attacker:AddWeapon(id) end
        fill(inv)
        for _, id in ipairs({ "iron_broadsword", "halberd", "morning_star", "battle_spear" }) do
            hold(w, id)
            check("an icon puts the weapon in hand: " .. id, attacker:GetEquippedId() == id)
            Sleep(0.1)
        end
        hold(w, "ham_bat") -- not owned
        check("an icon cannot give a weapon you do not own", attacker:GetEquippedId() == "battle_spear")
        w.components.health:Kill()
        hold(w, "halberd")
        check("the dead do not swap weapons", attacker:GetEquippedId() ~= "halberd")
    end)
    try("swapping with the weapon on the cursor", function(w, inv, attacker, item)
        for _, id in ipairs(NEW) do
            attacker:AddWeapon(id)
            inv:SetActiveItem(inv:RemoveItem(item(id), true))
            inv:EquipActiveItem()
            Sleep(0.1)
            if inv.activeitem then inv:DropActiveItem() end
        end
    end)
    try("new weapons with a full inventory", function(w, inv, attacker)
        fill(inv)
        for _, id in ipairs(NEW) do attacker:AddWeapon(id) Sleep(0.1) end
    end)
    try("dropping one with a full inventory", function(w, inv, attacker, item)
        attacker:AddWeapon("iron_broadsword")
        fill(inv)
        inv:Equip(item("iron_broadsword"))
        local halberd = item("halberd")
        inv:DropItem(halberd, true, true)
        fill(inv)
    end)
    try("swapping with a full inventory", function(w, inv, attacker, item)
        attacker:AddWeapon("morning_star")
        attacker:AddWeapon("battle_spear")
        fill(inv)
        for _ = 1, 3 do
            for _, id in ipairs({ "morning_star", "battle_spear", "halberd" }) do
                inv:SetActiveItem(inv:RemoveItem(item(id), true))
                fill(inv) -- something else was picked up into the free slot
                inv:EquipActiveItem()
                Sleep(0.1)
                if inv.activeitem then inv:DropActiveItem() end
                Sleep(0.1)
                if item(id) == nil and inv:GetEquippedItem(HANDS).st_weapon_id ~= id then return end
            end
        end
    end)
    try("putting one into a chest, and losing another", function(w, inv, attacker, item)
        for _, id in ipairs(NEW) do attacker:AddWeapon(id) end
        local chest = SpawnPrefab("treasurechest")
        chest.Transform:SetPosition(w.Transform:GetWorldPosition())
        chest.components.container:GiveItem(inv:RemoveItem(item("morning_star"), true))
        item("battle_spear"):Remove()
        w:DoTaskInTime(2, function() chest:Remove() end)
    end)
    try("dropping all of them", function(w, inv, attacker)
        for _, id in ipairs(NEW) do attacker:AddWeapon(id) end
        inv:DropEverything()
    end)
    try("dying", function(w, inv, attacker, item)
        for _, id in ipairs(NEW) do attacker:AddWeapon(id) end
        inv:Equip(item("battle_spear"))
        w.components.health:Kill()
        Sleep(3)
    end)
    try("new weapons while dead", function(w, inv, attacker)
        w.components.health:Kill()
        Sleep(3)
        for _, id in ipairs(NEW) do attacker:AddWeapon(id) end
    end)
end

function steps.paladin()
    local w = SpawnPrefab("wurt")
    w.entity:SetCanSleep(false)
    w.Transform:SetPosition(ax + 4, 0, az - 4)
    Sleep(1)
    local inv, health, procs = w.components.inventory, w.components.health, w.components.proc_engine
    local weapon, helm, chest = inv:GetEquippedItem(EQUIPSLOTS.HANDS), inv:GetEquippedItem(EQUIPSLOTS.HEAD), inv:GetEquippedItem(EQUIPSLOTS.BODY)
    check("Wurt starts with the halberd, plate armour and bascinet", weapon and weapon.st_weapon_id == "halberd" and helm and helm.prefab == "st_bascinet"
        and chest and chest.prefab == "st_knight_plate", tostring(weapon) .. ", " .. tostring(helm) .. ", " .. tostring(chest))
    check_drawing(w, weapon, "st_halberd", "the halberd shows our own drawing")
    check_drawing(w, chest, "st_knight_plate", "the plate armour shows our own drawing", "swap_body", "swap_body")
    check_drawing(w, helm, "st_bascinet", "the bascinet shows our own drawing", "swap_hat", "swap_hat")
    local visor = SpawnPrefab("st_houndskull")
    inv:Unequip(EQUIPSLOTS.HEAD):Remove()
    inv:Equip(visor)
    check_drawing(w, visor, "st_houndskull", "the houndskull shows our own drawing", "headbase_hat", "swap_hat")
    -- The halberd fells a real tree through DST's own chop action
    local tree = SpawnPrefab("evergreen_short")
    tree.Transform:SetPosition(ax + 6, 0, az - 4)
    local felled = false
    tree:ListenForEvent("workfinished", function() felled = true end)
    for _ = 1, 30 do
        if felled or not tree:IsValid() then break end
        local act = BufferedAction(w, tree, ACTIONS.CHOP, weapon)
        if act:TestForStart() then act:Do() end
    end
    check("the halberd chops down a tree", felled)
    check("the halberd stays after chopping", weapon:IsValid() and inv:GetEquippedItem(EQUIPSLOTS.HANDS) == weapon)
    if tree:IsValid() then tree:Remove() end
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
    local attacker = w.components.auto_attacker
    for _, t in ipairs({ { "battle_spear", 2, 4 }, { "ham_bat", 2, 3 }, { "morning_star", 2, -2 } }) do
        local id = t[1]
        attacker:AddWeapon(id)
        local item = inv:FindItem(function(i) return i.st_weapon_id == id end)
        if item then inv:Equip(item) end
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
        check(id .. " is held and hits both enemies", attacker:GetEquippedId() == id and hit == 2, hit .. " hit")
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
    check("ten kills heal", health.currenthealth > 50, health.currenthealth .. " health")
    w:Remove()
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
    local held
    local me = CreateEntity()
    me.entity:AddTransform()
    me.Transform:SetPosition(ax + 40, 0, az)
    me.replica = { inventory = { Has = function() return false, 1 end, GetEquippedItem = function() return held end } }
    me._bastion_build = {
        { kind = "passive", id = "wolfgang", owned = 1 }, { kind = "weapon", id = "iron_broadsword", owned = 2 },
        { kind = "gear", id = "armour_padding", owned = 1 }, { kind = "powerup", id = "angry_bee_jar", owned = 3 },
    }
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
        assert(hint():find("not attacking"), "no warning without a weapon")
        held = bot.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        assert(hint() == "", "a warning with a weapon in hand: " .. hint())
        local function grey()
            local out = {}
            for _, slot in ipairs(hud.icons) do out[#out + 1] = slot.why and "grey" or "colour" end
            return table.concat(out, " ")
        end
        local real = held -- passive, broadsword, padding, bee jar
        assert(grey() == "colour grey colour colour", "wrong icons with the starting weapon: " .. grey())
        held = nil; hint()
        assert(grey() == "grey grey colour grey", "wrong icons with empty hands: " .. grey())
        hud.icons[2].button.ongainfocusfn()
        assert(hud.details.status:GetString():find("Click to hold it"), "the card does not say the icon can be clicked")
        held = SpawnPrefab("st_weapon_iron_broadsword"); hint()
        assert(not hud.details.status:GetString():find("Click to hold it"), "the open card is out of date after a swap")
        hud.icons[2].button.onlosefocusfn()
        assert(grey() == "colour colour colour colour", "wrong icons with the broadsword: " .. grey())
        assert(not hud.icons[1].wash.shown and hud.icons[2].edge_colour[1] == hud.icons[2].colour[1], "the icon is still grey")
        held:Remove(); held = real; hint()
        local sent
        local send = SendModRPCToServer
        rawset(_G, "SendModRPCToServer", function(rpc_id, id) sent = id end)
        hud.icons[1].button.onclick(); local passive = sent
        hud.icons[2].button.onclick()
        rawset(_G, "SendModRPCToServer", send)
        assert(passive == nil and sent == "iron_broadsword", "clicking the sword's icon asks for " .. tostring(sent))
        me._bastion_backpack = { log = 30 }
        me:PushEvent("bastion_backpack_updated")
        assert(hint():find("Backpack full"), "no warning about a full backpack")
        assert(hud.backpack_slower:GetString() == "20% slower", "wrong slowdown: " .. hud.backpack_slower:GetString())
        me._bastion_respawn = 42
        assert(hint():find("42 seconds"), "no respawn countdown")
        me._bastion_respawn = nil
        return hud.title:GetString()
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
    try("Forge", function()
        local forge = require("widgets/st_forge")(me, function() end)
        forge:Toggle(); forge:OnUpdate(1); forge:Toggle()
    end)
    try("cards", function()
        local plan = require("skill_plan")
        me.prefab = "st_bot_plan"
        if not plan.Get(me.prefab).ember_staff then plan.Toggle(me.prefab, "ember_staff") end
        local cards = require("widgets/draft_cards")(me, function() end)
        me:PushEvent("bastion_draft_updated", { is_open = true, timeout = 15, choices = {
            { kind = "weapon", id = "ember_staff", owned = 0 }, { kind = "powerup", id = "weaponized_wet_goop", owned = 1 } } })
        cards:OnUpdate(1)
        local header = cards.header:GetString()
        assert(cards.starred == 1, "the planned card has no star")
        me:PushEvent("bastion_draft_updated", { is_open = false })
        return header
    end)
    try("skill plan", function()
        -- The real lobby needs a client, so this uses a stand-in for its loadout panel
        local Widget = require("widgets/widget")
        local Plan = require("widgets/st_plan")
        for _, character in ipairs({ "wilson", "willow", "wolfgang", "wurt", "wendy" }) do
            local loadout = Widget("loadout")
            loadout.is_screen = true
            loadout.currentcharacter = character
            loadout.loadout_root = loadout:AddChild(Widget("root"))
            loadout.loadout_root.wardrobe_root = loadout.loadout_root:AddChild(Widget("wardrobe"))
            loadout.switch_context_button = loadout:AddChild(require("widgets/redux/templates").StandardButton(function() end, "", { 200, 50 }))
            Plan.Attach(loadout)
            loadout:SwitchContext()
            local screen = loadout.st_plan
            for _, tile in ipairs(screen.tiles) do
                tile.root.button.ongainfocusfn()
                local before = tile.star.shown
                tile.root.button.onclick()
                assert(tile.star.shown ~= before, "no star change on " .. tile.id)
                tile.root.button.onclick()
            end
            loadout:SwitchContext()
            assert(loadout.st_plan == nil and loadout.loadout_root.wardrobe_root.shown, "the skins did not come back")
            loadout:Kill()
        end
    end)
    try("attack effects", function()
        local fx = require("attack_fx")
        for id in pairs(fx.FX) do fx.Play(id, ax, az, ax + 3, az + 1) end
        fx.Play("willow_blast", ax, az, ax, az)
    end)
    Sleep(1) -- lets the effects finish
end

function steps.respawn()
    bot.components.health:SetMinHealth(0)
    bot.components.hunger:SetPercent(0)
    bot.Transform:SetPosition(ax + 20, 0, az)
    bot.components.health:DoDelta(-10000)
    local respawn = bot.components.bastion_respawn
    check("a dead player gets a timer", wait_until(function() return respawn.left end, 12), respawn.left)
    respawn.left = 2 -- skip most of the minute
    local back = wait_until(function() return not bot.components.health:IsDead() and bot.sg:HasStateTag("idle") end, 15)
    check("the player returns at the Citadel", back and bot:GetDistanceSqToPoint(ax, 0, az) < 36 and bot.components.hunger:GetPercent() > 0.4,
        string.format("%d health, %d%% hunger", bot.components.health.currenthealth, bot.components.hunger:GetPercent() * 100))
    local held = bot.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    check("and still holds a weapon", held ~= nil and held.st_weapon_id ~= nil, held)
end

world:StartThread(function()
    bot = SpawnPrefab("wilson")
    bot.entity:SetCanSleep(false)
    bot.Transform:SetPosition(ax + 4, 0, az + 4)
    bot.components.health:SetMinHealth(1) -- the bot must survive to finish the list
    bot:ListenForEvent("healthdelta", function(_, d) if d.amount and d.amount < 0 then damage_taken = damage_taken - d.amount end end)
    bot:DoPeriodicTask(0.05, function()
        for _, a in ipairs({ "atk", "dart" }) do if bot.AnimState:IsCurrentAnimation(a) then seen[a] = true end end
    end)
    world:ListenForEvent("entity_death", function(_, d) if d.inst and d.inst.prefab and d.inst.prefab:find("^horde_") then kills = kills + 1 end end)
    -- Without a real client nearby, DST puts everything to sleep and nothing would move
    world:ListenForEvent("entity_spawned", function(_, e)
        if e and e.prefab and (e.prefab:find("^horde_") or e.prefab == "xp_gem") then e.entity:SetCanSleep(false) end
    end)
    Sleep(1.5)
    for name in string.gmatch(rawget(_G, "BOT_STEPS"), "[%w_]+") do
        steps[name]()
    end
    print("BOT DONE")
end)
