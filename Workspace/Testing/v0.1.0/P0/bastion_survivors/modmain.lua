-- modmain.lua
-- Entry point for Bastion Survivors (DST Total Conversion Prototype v0.2)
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
    "horde_swarmer",
    "xp_gem",
}

local WEAPON_DATA = require("defs/weapons")
local WEAPON_DEFS = WEAPON_DATA.WEAPONS
local CHARACTER_STARTERS = WEAPON_DATA.CHARACTER_STARTERS
local POWERUP_DEFS = require("defs/powerups")
local PRESTIGE = require("defs/prestige")

local DRAFT_TIMEOUT = GetModConfigData("draft_timeout") or 5

-- Build flat pool of draftable choices (4 Core Weapons + 12 Batch-1 Funny Powerups)
local DRAFT_POOL = {}
for id, w in pairs(WEAPON_DEFS) do
    DRAFT_POOL[#DRAFT_POOL + 1] = { kind = "weapon", id = id, label = "[Weapon] " .. w.name }
end
for id, p in pairs(POWERUP_DEFS) do
    DRAFT_POOL[#DRAFT_POOL + 1] = { kind = "powerup", id = id, label = p.name }
end

local function ApplyDraftChoice(player, choice, was_auto)
    if player == nil or not player:IsValid() or choice == nil then return end
    if choice.kind == "weapon" and player.components.auto_attacker then
        if not player.components.auto_attacker:AddWeapon(choice.id) then
            -- Fallback if all 4 weapon slots are full: grant +10% Might instead
            if player.components.proc_engine then
                player.components.proc_engine.might_bonus = player.components.proc_engine.might_bonus + 0.10
            end
        end
    elseif choice.kind == "powerup" and player.components.proc_engine then
        player.components.proc_engine:AddPowerup(choice.id, 1)
    end
    if player.components.talker then
        local prefix = was_auto and "Auto-picked (5s): " or "Picked: "
        player.components.talker:Say(prefix .. choice.label)
    end
end

local function ResolveDraft(player, index, was_auto)
    local draft = player and player._bastion_draft
    if draft == nil then return end
    if draft.task ~= nil then
        draft.task:Cancel()
        draft.task = nil
    end
    local idx = (type(index) == "number" and index >= 1 and index <= #draft.choices) and index or math.random(1, #draft.choices)
    local chosen = draft.choices[idx]
    player._bastion_draft = nil
    ApplyDraftChoice(player, chosen, was_auto)

    if player.userid then
        local close_rpc = GLOBAL.GetClientModRPC("BastionSurvivors", "DraftState")
        if close_rpc then
            GLOBAL.SendModRPCToClient(close_rpc, player.userid, false, "", "", "", 0)
        end
    end
end

local function StartPlayerDraft(player)
    if player == nil or not player:IsValid() then return end
    -- If a previous draft is still open, auto-resolve it so no level-up is ever lost
    if player._bastion_draft ~= nil then
        ResolveDraft(player, nil, true)
    end

    -- Roll 3 distinct options
    local chosen, used = {}, {}
    local attempts = 0
    while #chosen < 3 and attempts < 40 do
        attempts = attempts + 1
        local pick = DRAFT_POOL[math.random(1, #DRAFT_POOL)]
        if pick and not used[pick.id] then
            used[pick.id] = true
            chosen[#chosen + 1] = pick
        end
    end
    if #chosen == 0 then return end

    player._bastion_draft = {
        choices = chosen,
        task = player:DoTaskInTime(DRAFT_TIMEOUT, function(p)
            ResolveDraft(p, nil, true)
        end),
    }

    if player.userid then
        local open_rpc = GLOBAL.GetClientModRPC("BastionSurvivors", "DraftState")
        if open_rpc then
            GLOBAL.SendModRPCToClient(
                open_rpc,
                player.userid,
                true,
                chosen[1] and chosen[1].label or "",
                chosen[2] and chosen[2].label or "",
                chosen[3] and chosen[3].label or "",
                DRAFT_TIMEOUT
            )
        end
    end
end

--------------------------------------------------------------------------------
-- 1. Client-Only Batched Tracer FX (BUGFIX #4: 10 Hz proximity-filtered batch)
--------------------------------------------------------------------------------
AddClientModRPCHandler("BastionSurvivors", "TracerBatchFX", function(packed)
    if type(packed) ~= "string" then return end
    for x, z, r, g, b in string.gmatch(packed, "([^,;]+),([^,;]+),([^,;]+),([^,;]+),([^,;]+);?") do
        local nx, nz = tonumber(x), tonumber(z)
        if nx and nz then
            local fx = GLOBAL.CreateEntity()
            fx.entity:AddTransform()
            fx.entity:AddAnimState()
            fx:AddTag("FX")
            fx:AddTag("NOCLICK")
            fx.Transform:SetPosition(nx, 0.4, nz)
            fx.AnimState:SetBank("goldnugget")
            fx.AnimState:SetBuild("gold_nugget")
            fx.AnimState:PlayAnimation("idle")
            fx.AnimState:SetMultColour(tonumber(r) or 1, tonumber(g) or 0.9, tonumber(b) or 0.3, 0.9)
            fx.Transform:SetScale(0.45, 0.45, 0.45)
            fx:DoTaskInTime(0.11, fx.Remove)
        end
    end
end)

AddClientModRPCHandler("BastionSurvivors", "DraftState", function(is_open, l1, l2, l3, timeout)
    local p = GLOBAL.ThePlayer
    if p == nil then return end
    p._bastion_draft_open = is_open == true
    p:PushEvent("bastion_draft_updated", {
        is_open = p._bastion_draft_open,
        labels = { l1 or "", l2 or "", l3 or "" },
        timeout = timeout or 5,
    })
    if is_open and p.components.talker then
        -- Minimal placeholder prompt until lightweight HUD strip is attached
        p.components.talker:Say(string.format("LEVEL UP (%ds)! [1] %s | [2] %s | [3] %s", timeout or 5, l1 or "", l2 or "", l3 or ""))
    end
end)

--------------------------------------------------------------------------------
-- 2. Client -> Server RPCs (5s Draft Pick + Thronefall Build Pad Interaction)
--------------------------------------------------------------------------------
AddModRPCHandler("BastionSurvivors", "PickDraftChoice", function(player, index)
    if player == nil or not player:IsValid() then return end
    if player._bastion_draft ~= nil then
        ResolveDraft(player, index, false)
    end
end)

AddModRPCHandler("BastionSurvivors", "BuildNearestPad", function(player, branch_id)
    if player == nil or not player:IsValid() then return end
    local world = GLOBAL.TheWorld
    if world == nil or not world.ismastersim or world.bastion_pads == nil then return end

    local px, _, pz = player.Transform:GetWorldPosition()
    local best_pad, best_d2 = nil, 9.0 -- 3 units interact radius
    for _, pad in ipairs(world.bastion_pads) do
        if pad:IsValid() and pad.components.bastion_pad then
            local bx, _, bz = pad.Transform:GetWorldPosition()
            local dx, dz = bx - px, bz - pz
            local d2 = dx * dx + dz * dz
            if d2 < best_d2 then
                best_pad = pad
                best_d2 = d2
            end
        end
    end

    if best_pad ~= nil then
        local ok, msg = best_pad.components.bastion_pad:TryBuildOrUpgrade(player, branch_id)
        if player.components.talker then
            if ok then
                local bp = best_pad.components.bastion_pad
                player.components.talker:Say(string.format("Upgraded %s to Lv %d! (%dg left)", bp.pad_type, bp.tier, world.bastion_gold or 0))
            elseif msg then
                player.components.talker:Say(msg)
            end
        end
    end
end)

if not TheNet:IsDedicated() and GLOBAL.TheInput ~= nil then
    -- [1] / [2] / [3] pick active 5s Draft choices with strict priority over Pad hotkeys
    local draft_keys = { GLOBAL.KEY_1, GLOBAL.KEY_2, GLOBAL.KEY_3 }
    for idx, key in ipairs(draft_keys) do
        GLOBAL.TheInput:AddKeyDownHandler(key, function()
            local player = GLOBAL.ThePlayer
            local screen = GLOBAL.TheFrontEnd and GLOBAL.TheFrontEnd:GetActiveScreen()
            if player ~= nil and player._bastion_draft_open and screen ~= nil and screen.name == "HUD" then
                SendModRPCToServer(GetModRPC("BastionSurvivors", "PickDraftChoice"), idx)
            end
        end)
    end

    GLOBAL.TheInput:AddKeyDownHandler(GLOBAL.KEY_E, function()
        local player = GLOBAL.ThePlayer
        local screen = GLOBAL.TheFrontEnd and GLOBAL.TheFrontEnd:GetActiveScreen()
        if player ~= nil and screen ~= nil and screen.name == "HUD" then
            SendModRPCToServer(GetModRPC("BastionSurvivors", "BuildNearestPad"), "ballista")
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
-- 4. Castle Story / Thronefall Starter Keep Layout (Pre-built Starter Defenses!)
--------------------------------------------------------------------------------
local PAD_LAYOUT = {
    -- Pre-built Starter Lv 1 Cardinal Gates
    { id = 1,  type = "GATE",    dx = 0,   dz = 10,  start_tier = 1 },
    { id = 2,  type = "GATE",    dx = 10,  dz = 0,   start_tier = 1 },
    { id = 3,  type = "GATE",    dx = 0,   dz = -10, start_tier = 1 },
    { id = 4,  type = "GATE",    dx = -10, dz = 0,   start_tier = 1 },
    -- Pre-built Starter Lv 1 Corner Walls
    { id = 5,  type = "WALL",    dx = 7,   dz = 10,  start_tier = 1 },
    { id = 6,  type = "WALL",    dx = -7,  dz = 10,  start_tier = 1 },
    { id = 7,  type = "WALL",    dx = 7,   dz = -10, start_tier = 1 },
    { id = 8,  type = "WALL",    dx = -7,  dz = -10, start_tier = 1 },
    -- 2 Pre-built Starter Lv 1 Watchtowers + 2 Empty Tower Pads ready to build
    { id = 9,  type = "TOWER",   dx = 8,   dz = 7,   branch = "ballista", start_tier = 1 },
    { id = 10, type = "TOWER",   dx = -8,  dz = -7,  branch = "pylon",    start_tier = 1 },
    { id = 11, type = "TOWER",   dx = 8,   dz = -7,  branch = "bombard",  start_tier = 0 },
    { id = 12, type = "TOWER",   dx = -8,  dz = 7,   branch = "sawkeep",  start_tier = 0 },
    -- Inner Economy Pads (safe inside Keep)
    { id = 13, type = "ECONOMY", dx = 4,   dz = 4,   start_tier = 0 },
    { id = 14, type = "ECONOMY", dx = -4,  dz = -4,  start_tier = 0 },
    -- Exposed Outer Economy Pads (Ring 1 risk/reward)
    { id = 15, type = "ECONOMY", dx = 18,  dz = 6,   start_tier = 0 },
    { id = 16, type = "ECONOMY", dx = -18, dz = -6,  start_tier = 0 },
}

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

local function InitializeBastionArena(world)
    if not world.ismastersim then return end

    DisableVanillaThreatSpawners(world)

    -- BUGFIX #2: Anchor arena at multiplayer_portal's actual coordinates (never assume 0,0 is land!)
    local portal = TheSim:FindFirstEntityWithTag("multiplayer_portal")
    local cx, cz = 0, 0
    if portal ~= nil and portal:IsValid() then
        cx, _, cz = portal.Transform:GetWorldPosition()
    end
    world.bastion_anchor_x = cx
    world.bastion_anchor_z = cz

    world.bastion_gold = 12
    world.bastion_xp = 0
    world.bastion_level = 1
    world.bastion_xp_next = 43
    world.bastion_wave = 1
    world.bastion_pads = {}
    world._tracer_queue = {}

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

    function world:AddBastionXP(amount)
        self.bastion_xp = (self.bastion_xp or 0) + amount
        while self.bastion_xp >= self.bastion_xp_next do
            self.bastion_xp = self.bastion_xp - self.bastion_xp_next
            self.bastion_level = self.bastion_level + 1
            self.bastion_xp_next = math.floor(25 + 15 * self.bastion_level + 3.2 * (self.bastion_level ^ 1.65) + 0.5)
            TheNet:Announce(string.format("Team Level Up! Lv %d — Pick [1]/[2]/[3] within %ds!", self.bastion_level, DRAFT_TIMEOUT))
            for _, p in ipairs(AllPlayers) do
                if p:IsValid() then
                    StartPlayerDraft(p)
                end
            end
        end
        SyncState()
    end

    -- BUGFIX #4: Queue tracers and flush at 10 Hz only to clients within 40 units
    function world:QueueBastionTracer(x, z, r, g, b)
        if #self._tracer_queue >= 32 then return end
        self._tracer_queue[#self._tracer_queue + 1] = { x = x, z = z, r = r or 1, g = g or 0.9, b = b or 0.3 }
    end

    world:DoPeriodicTask(0.10, function()
        if #world._tracer_queue == 0 then return end
        local rpc = GLOBAL.GetClientModRPC("BastionSurvivors", "TracerBatchFX")
        if rpc == nil then
            world._tracer_queue = {}
            return
        end
        for _, p in ipairs(AllPlayers) do
            if p:IsValid() and p.userid then
                local px, _, pz = p.Transform:GetWorldPosition()
                local parts = {}
                for i = 1, #world._tracer_queue do
                    local t = world._tracer_queue[i]
                    local dx, dz = t.x - px, t.z - pz
                    if (dx * dx + dz * dz) <= 1600 then -- 40-unit visibility radius
                        parts[#parts + 1] = string.format("%.1f,%.1f,%.2f,%.2f,%.2f", t.x, t.z, t.r, t.g, t.b)
                    end
                end
                if #parts > 0 then
                    GLOBAL.SendModRPCToClient(rpc, p.userid, table.concat(parts, ";"))
                end
            end
        end
        world._tracer_queue = {}
    end)

    -- Spawn Central Citadel at anchor
    local citadel = SpawnPrefab("bastion_citadel")
    if citadel then
        citadel.Transform:SetPosition(cx, 0, cz)
        table.insert(world.bastion_pads, citadel)
    end

    -- Spawn Starter Keep Pads (Gates, Walls, Starter Towers, Economy)
    for _, def in ipairs(PAD_LAYOUT) do
        local px, pz = cx + def.dx, cz + def.dz
        if world.Map == nil or world.Map:IsPassableAtPoint(px, 0, pz) then
            local pad = SpawnPrefab("bastion_pad")
            if pad then
                pad.Transform:SetPosition(px, 0, pz)
                pad.components.bastion_pad:Setup(def.id, def.type, def.branch, def.start_tier)
                table.insert(world.bastion_pads, pad)
            end
        end
    end

    SyncState()

    -- Phase Announcements + Thronefall Dawn Rebuilds & Economy Payouts
    world:ListenForEvent("phasechanged", function(_, phase)
        if phase == "day" then
            world.bastion_wave = world.bastion_wave + 1
            for _, pad in ipairs(world.bastion_pads) do
                if pad:IsValid() and pad.components.bastion_pad then
                    pad.components.bastion_pad:OnDawn()
                end
            end
            SyncState()
            TheNet:Announce(string.format("Dawn (Day %d)! Destroyed structures rebuilt. Treasury: %dg", world.bastion_wave, world.bastion_gold))
        elseif phase == "dusk" then
            TheNet:Announce("Dusk falls! Finish upgrading Gates & Towers before Night Siege!")
        elseif phase == "night" then
            TheNet:Announce(string.format("Night Siege Wave %d! Build locked — defend the Keep!", world.bastion_wave))
        end
    end)

    -- Day (calm sparse skirmishers outside Ring-0) vs Night (approaching siege waves)
    local horde_cap = GetModConfigData("horde_cap") or 250
    world:DoPeriodicTask(1.8, function()
        if #AllPlayers == 0 then return end
        local grid = world.components.spatial_grid
        local active = grid and grid:GetActiveCount() or 0

        local is_night = world.state.isnight
        local is_dusk = world.state.isdusk
        local target_cap = is_night and horde_cap or (is_dusk and 28 or 14) -- Small calm count during Day!
        if active >= target_cap then return end

        local count = is_night and (4 + world.bastion_wave) or 1
        for i = 1, count do
            local sx, sz = FindPassableSpawnNear(world, cx, cz, 22, 34)
            if sx and sz then
                local mob = SpawnPrefab("horde_swarmer")
                if mob then
                    mob.Transform:SetPosition(sx, 0, sz)
                    if mob.components.horde_unit then
                        mob.components.horde_unit.role = (is_night and i % 2 == 0) and "SIEGER" or "HUNTER"
                    end
                end
            end
        end
    end)
end

AddPrefabPostInit("world", function(inst)
    if not inst.ismastersim then return end
    inst:AddComponent("spatial_grid")
    inst:AddComponent("xp_manager")
    inst:DoTaskInTime(0.1, InitializeBastionArena)
end)

--------------------------------------------------------------------------------
-- 5. Player Initialization: Strip Survival Traps & Deferred Prestige Sidegrades
--------------------------------------------------------------------------------
AddPlayerPostInit(function(inst)
    if not GLOBAL.TheWorld or not GLOBAL.TheWorld.ismastersim then
        return
    end

    -- BUGFIX #6: Strip vanilla survival traps (Hunger, Temp, Charlie/Grue)
    if inst.components.hunger then
        inst.components.hunger:Pause()
    end
    if inst.components.temperature then
        inst.components.temperature.ignoretemp = true
    end
    if inst.components.grue then
        inst.components.grue:AddImmunity("bastion_mode")
    end

    inst:AddComponent("proc_engine")
    inst:AddComponent("auto_attacker")

    -- BUGFIX #7: Defer skinner check 1 tick so lobby skin is fully applied!
    inst:DoTaskInTime(0, function(player)
        if not player:IsValid() then return end
        local prestige_def = PRESTIGE.ResolveEquippedPrestige(player)
        local starter = (prestige_def and prestige_def.starter_weapon) or CHARACTER_STARTERS[player.prefab] or "flintlock_repeater"
        player.components.auto_attacker:AddWeapon(starter)
        if prestige_def and prestige_def.bonuses then
            PRESTIGE.ApplyPrestigeBonuses(player, prestige_def.bonuses)
        end

        player:DoTaskInTime(0.6, function(p)
            if p:IsValid() and p.components.talker then
                local tag = prestige_def and (" [" .. prestige_def.title .. " — " .. (prestige_def.sidegrade_note or "Sidegrade") .. "]") or ""
                p.components.talker:Say("Bastion Survivors" .. tag .. ": Prepare during Day, press [E] on Build Pads!")
            end
        end)
    end)
end)
