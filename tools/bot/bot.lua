-- A simulated player for tools/playtest_bot.py. Runs inside a private test server, through the same RPC handlers
-- a real client uses. Prints "BOT PASS|FAIL|INFO <name>: <detail>" and finally "BOT DONE".
local world = TheWorld
local ax, az = world.bastion_anchor_x, world.bastion_anchor_z
local bot
local seen, kills, damage_taken = {}, 0, 0

local function say(kind, name, detail) print(string.format("BOT %s %s: %s", kind, name, tostring(detail or ""))) end
local function check(name, ok, detail) say(ok and "PASS" or "FAIL", name, detail) end
local function rpc(name, ...) return GetModRPCHandler("SurviveTogether", name)(bot, ...) end
local function count(item) return select(2, bot.components.inventory:Has(item, 1)) end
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

function steps.fortress()
    local n = {}
    for _, p in ipairs(world.bastion_pads) do
        local bp = p.components.bastion_pad
        if bp.tier == 0 then n[bp.pad_type] = (n[bp.pad_type] or 0) + 1 end
    end
    check("fortress starts in ruins", n.GATE == 4 and n.WALL == 8 and n.TOWER == 4,
        string.format("%d gates, %d walls, %d tower sites", n.GATE or 0, n.WALL or 0, n.TOWER or 0))
end

function steps.gather()
    give("twigs", 1); give("flint", 1)
    rpc("CraftGear", "axe")
    local axe = bot.components.inventory:FindItem(function(i) return i.prefab == "axe" end)
    check("forge makes an axe", axe ~= nil)
    if axe == nil then return end
    bot.components.inventory:Equip(axe)
    local x, _, z = bot.Transform:GetWorldPosition()
    local tree = TheSim:FindEntities(x, 0, z, 40, { "tree", "CHOP_workable" }, { "INLIMBO", "stump", "burnt" })[1]
    if tree == nil then return say("INFO", "chop a tree", "no tree within 40 units") end
    local felled = wait_until(function()
        if not tree:IsValid() or tree:HasTag("stump") then return true end
        if bot.bufferedaction == nil and bot.sg:HasStateTag("idle") then
            bot.components.locomotor:PushAction(BufferedAction(bot, tree, ACTIONS.CHOP, axe), true)
        end
    end, 30)
    check("chop a tree", felled)
    Sleep(1.5)
    wait_until(function()
        if bot.bufferedaction ~= nil or not bot.sg:HasStateTag("idle") then return end
        x, _, z = bot.Transform:GetWorldPosition()
        for _, e in ipairs(TheSim:FindEntities(x, 0, z, 10, { "_inventoryitem" }, { "INLIMBO" })) do
            if e.prefab == "log" then
                bot.components.locomotor:PushAction(BufferedAction(bot, e, ACTIONS.PICKUP), true)
                return
            end
        end
        return true
    end, 10)
    check("pick up logs", count("log") > 0, count("log") .. " logs")
    bot.components.inventory:Unequip(EQUIPSLOTS.HANDS)
end

function steps.craft()
    for _, item in ipairs({ "log", "rocks", "cutgrass", "twigs", "flint" }) do give(item, 40) end
    give("berries", 4)
    for _, id in ipairs({ "log_suit", "stone_helmet", "honed_edge", "quickdraw_rig" }) do
        rpc("CraftGear", id)
        check("forge makes " .. id, bot.components.bastion_gear:GetLevel(id) == 1)
    end
    Sleep(1)
    check("gathering unlocks a powerup", bot.components.bastion_unlocks:IsUnlocked("weaponized_wet_goop"))
end

function steps.repair()
    give("log", 40); give("rocks", 40)
    for _, p in ipairs(world.bastion_pads) do
        local bp = p.components.bastion_pad
        if bp.tier == 0 and bp.pad_type ~= "ECONOMY" then
            bot.Transform:SetPosition(p.Transform:GetWorldPosition())
            Sleep(0.1)
            rpc("BuildNearestPad")
        end
    end
    local left = 0
    for _, p in ipairs(world.bastion_pads) do
        local bp = p.components.bastion_pad
        if bp.tier == 0 and bp.pad_type ~= "ECONOMY" then left = left + 1 end
    end
    check("repair walls and gates, build towers", left == 0, left .. " still unbuilt")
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
    bot.components.locomotor:Stop()
    check("enemies die", kills > 0, kills .. " killed, up to " .. most .. " alive at once")
    check("enemies hurt the player", damage_taken > 0, string.format("%d damage taken", damage_taken))
    check("level up and pick cards", world.bastion_level > start_level and picks > 0,
        string.format("team level %d to %d, %d cards picked", start_level, world.bastion_level, picks))
    for _, a in ipairs({ "atk", "dart" }) do check("attack animation " .. a, seen[a]) end
    say("INFO", "server speed", string.format("%.0f updates per second with up to %d enemies (30 is full speed)", ticks / math.max(0.01, os.clock() - clock), most))
end

function steps.dawn()
    local wave = world.bastion_wave
    world:PushEvent("ms_setphase", "day")
    Sleep(1)
    check("dawn starts the next wave", world.bastion_wave == wave + 1, "wave " .. world.bastion_wave)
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
    world:ListenForEvent("entity_death", function(_, d) if d.inst and d.inst.prefab == "horde_swarmer" then kills = kills + 1 end end)
    -- Without a real client nearby, DST puts everything to sleep and nothing would move
    world:ListenForEvent("entity_spawned", function(_, e)
        if e and (e.prefab == "horde_swarmer" or e.prefab == "xp_gem") then e.entity:SetCanSleep(false) end
    end)
    Sleep(1.5)
    for _, name in ipairs({ "fortress", "gather", "craft", "repair", "fight", "dawn" }) do
        steps[name]()
    end
    print("BOT DONE")
end)
