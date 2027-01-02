-- A simulated fight for Tools/balance.py. It runs the mod's own attack, skill and trait code; only the engine and the
-- way monsters walk and bite are stand-ins. The player stands still in the open, and starts again with full health after falling.

TheNet.IsDedicated = function() return true end -- no flames to draw
local Burning, Damage = require("components/bastion_burning"), require("damage")
local MOST_PUSH = require("defs/effects").most_push
local AutoAttacker, ProcEngine = require("components/auto_attacker"), require("components/proc_engine")
local CHARACTERS, FORMS, GEAR = require("defs/characters"), require("defs/forms"), require("defs/gear").GEAR

local STEP = 1 / 30 -- one frame of the game
local KNOCKBACK_TIME = 0.14 -- as in components/horde_unit.lua
local now, tasks, rt = 0, {}, {}
function GetTime() return now end

local function Every(seconds, fn)
    local task = { at = now + seconds, every = seconds, fn = fn }
    function task:Cancel() self.dead = true end
    tasks[#tasks + 1] = task
    return task
end

local function Entity(x, z)
    local e = NewEntity(0, 0)
    e.x, e.z, e.on = x, z, {}
    e.Transform.GetWorldPosition = function() return e.x, 0, e.z end
    e.DoPeriodicTask = function(_, seconds, fn) return Every(seconds, fn) end
    e.DoTaskInTime = function(_, seconds, fn) local t; t = Every(seconds, function() t:Cancel(); fn() end) return t end
    e.ListenForEvent = function(_, name, fn) e.on[name] = e.on[name] or {}; table.insert(e.on[name], fn) end
    e.PushEvent = function(_, name, data) for _, fn in ipairs(e.on[name] or {}) do fn(e, data) end end
    return e
end

local function Player(who, max_health)
    local p = Entity(0, 0)
    p.prefab = who
    p.components.health = {
        maxhealth = max_health, currenthealth = max_health, IsDead = function() return false end, ForceUpdateHUD = function() end,
        SetMaxHealth = function(self, n) self.maxhealth, self.currenthealth = n, n end, SetCurrentHealth = function(self, n) self.currenthealth = n end,
        GetPercent = function(self) return self.currenthealth / self.maxhealth end,
        DoDelta = function(self, d, overtime)
            local old = self:GetPercent()
            if d > 0 then rt.healed = rt.healed + d else rt.taken = rt.taken - d end
            self.currenthealth = math.min(self.maxhealth, self.currenthealth + d)
            if self.currenthealth <= 0 then self.currenthealth, rt.falls = self.maxhealth, rt.falls + 1 return end
            p:PushEvent("healthdelta", { oldpercent = old, newpercent = self:GetPercent(), overtime = overtime })
        end,
    }
    p.components.bastion_burning = Burning(p)
    p.components.locomotor = { SetExternalSpeedMultiplier = function() end }
    p.components.mightiness = { now = 50, Pause = function() end, GetCurrent = function(self) return self.now end, IsNormal = function() return true end,
        DoDelta = function(self, d) self.now = math.max(0, math.min(100, self.now + d)); p:PushEvent("mightinessdelta") end }
    p.components.beard = { callbacks = {}, EnableGrowth = function() end, Reset = function() end }
    p.components.inventory = NewInventory({})
    p.components.proc_engine = ProcEngine(p)
    p.components.bastion_gear = require("components/bastion_gear")(p)
    p.components.auto_attacker = AutoAttacker(p)
    p.DoTaskInTime = function() end -- only effects
    SpawnPrefab = function() local e = Entity(0, 0); e.entity.SetParent = function() end; e.kill_fx = function() end; return e end
    local trait = CHARACTERS[who] and CHARACTERS[who].component
    if trait then p.components[trait] = require("components/" .. trait)(p) end
    return p
end

-- kinds: { { health, speed, weight, bite damage, seconds between bites, reach, id }, ... }
local function Crowd(kinds, size)
    local mobs, total = {}, 0
    for _, k in ipairs(kinds) do total = total + k[3] end
    local function Place(m)
        local roll, kind = math.random() * total, kinds[#kinds]
        for _, k in ipairs(kinds) do
            roll = roll - k[3]
            if roll < 0 then kind = k break end
        end
        local angle, dist = math.random() * 2 * math.pi, 3 + 13 * math.random()
        m.x, m.z, m.hp, m.speed = math.cos(angle) * dist, math.sin(angle) * dist, kind[1], kind[2]
        m.components.health.currenthealth = m.hp
        m.bite, m.every, m.reach, m.ready = kind[4], kind[5], kind[6], 0
        m.components.horde_unit.id = kind[7]
        m.components.bastion_burning:Stop()
        m.stop = 1.6 + 3.4 * math.random() -- they stand in each other's way
        m.push, m.stun, m.slow, m.slow_until, m.bastion_vuln, m.bastion_vuln_until = 0, 0, 1, 0, nil, nil
    end
    for i = 1, size do
        local m = Entity(0, 0)
        mobs[i] = m
        m.components.health = { IsDead = function() return m.hp <= 0 end, DoDelta = function(_, d)
            rt.damage = rt.damage + math.min(m.hp, -d)
            m.hp = m.hp + d
            m.components.health.currenthealth = m.hp
            if m.hp <= 0 then rt.kills = rt.kills + 1 end
        end }
        m.components.horde_unit = { TriggerHitFlash = function() end,
            ApplyKnockback = function(_, dx, dz, speed) 
                speed = math.min(MOST_PUSH, math.max(0, speed)) * Damage.PushFactor(m.components.horde_unit.id)
                if m.push > 0 and speed < m.strength then return end
                m.push, m.strength, m.px, m.pz = KNOCKBACK_TIME, speed, dx * speed, dz * speed
            end,
            ApplyStun = function(_, s) m.stun = math.max(m.stun, now + s) end,
            ApplySlow = function(_, mult, s) m.slow, m.slow_until = math.min(m.slow_until > now and m.slow or 1, mult), math.max(m.slow_until, now + s) end }
        m.components.bastion_burning = Burning(m)
        Place(m)
    end
    return mobs, function(dt, player)
        for _, m in ipairs(mobs) do
            if m.hp <= 0 then
                Place(m) -- the next one; there is no end to them
            elseif m.push > 0 then
                m.x, m.z, m.push = m.x + m.px * dt, m.z + m.pz * dt, m.push - dt
            elseif m.stun <= now then
                local d = math.sqrt(m.x * m.x + m.z * m.z)
                if d > m.stop then
                    local go = math.min(d - m.stop, m.speed * (m.slow_until > now and m.slow or 1) * dt) / d
                    m.x, m.z = m.x - m.x * go, m.z - m.z * go
                end
                m.ready = m.ready - dt
                if d <= m.reach and m.ready <= 0 then
                    m.ready = m.every
                    player.components.health:DoDelta(-player.components.proc_engine:DamageTaken(m.bite, m.components.horde_unit.id))
                end
            end
        end
    end
end

-- One monster that cannot die, two steps away or as far as asked. It resists nothing, so it stands for all of them.
local function Dummy(away)
    local m = Entity(away or 2, 0)
    m.components.health = { currenthealth = 1e9, IsDead = function() return false end, DoDelta = function(_, d) rt.damage = rt.damage - d end }
    local function nothing() end
    m.components.horde_unit = { TriggerHitFlash = nothing, ApplyKnockback = nothing, ApplyStun = function(_, s) m.stun = math.max(m.stun or 0, now + s) end,
        ApplySlow = function(_, mult, s) m.slow, m.slow_until = math.min((m.slow_until or 0) > now and m.slow or 1, mult), math.max(m.slow_until or 0, now + s) end }
    m.components.bastion_burning = Burning(m)
    m.HasTag = function(_, tag) return tag == "epic" end -- it counts as a boss
    return { m }, function() end
end

-- loaded: Wolfgang carries a full backpack of rocks
-- o: who, health, weapon, level, powerups = { id = copies }, gear = { id = level }, armour, traits_grown, form, kinds (nil: one tough monster), away (how far it stands), size, seconds, seed
function Fight(o)
    math.randomseed(o.seed)
    now, tasks, rt.damage, rt.kills, rt.taken, rt.healed, rt.falls = 0, {}, 0, 0, 0, 0, 0
    NewWorld()
    TheWorld.state.isnight = true -- only then can Wolfgang change
    local mobs, Move
    if o.kinds then mobs, Move = Crowd(o.kinds, o.size) else mobs, Move = Dummy(o.away) end
    local grid = {}
    function grid:QueryRadius(x, z, r)
        local found, r2 = {}, r * r
        for i = 1, #mobs do
            local m = mobs[i]
            local dx, dz = m.x - x, m.z - z
            if dx * dx + dz * dz <= r2 and not m.components.health:IsDead() then found[#found + 1] = m end
        end
        return found
    end
    function grid:FindNearest(x, z, r)
        local best, best_d2
        for i = 1, #mobs do
            local m = mobs[i]
            local d2 = (m.x - x) ^ 2 + (m.z - z) ^ 2
            if d2 <= (best_d2 or r * r) and not m.components.health:IsDead() then best, best_d2 = m, d2 end
        end
        return best
    end
    TheWorld.components.spatial_grid = grid
    TheWorld.QueueBastionAttack = function() end
    TheWorld.DoPeriodicTask = function(_, seconds, fn) return Every(seconds, fn) end

    local p = Player(o.who, o.health)
    AllPlayers = { p }
    local procs, attacker = p.components.proc_engine, p.components.auto_attacker
    if o.traits_grown and p.components.bastion_beard then for _ = 1, CHARACTERS.wilson.levels do p:PushEvent("bastion_dawn"); p.components.bastion_beard:Grow() end end
    for id, level in pairs(o.gear or {}) do for _ = 1, level do p.components.bastion_gear:Apply(GEAR[id]) end end
    procs.armor = procs.armor + (o.armour or 0)
    for id, n in pairs(o.powerups or {}) do if n > 0 then procs:AddPowerup(id, n) end end
    for _ = 1, o.level do attacker:AddWeapon(o.weapon) end
    p.components.bastion_worn = { WearsOutfit = function() return true end, pieces = o.pieces } -- balance.py picks the armour
    if p.components.bastion_paladin then p.components.bastion_paladin.UpdateEffects = function() end end
    TheWorld.bastion_level = 1
    for _, n in pairs(o.powerups or {}) do TheWorld.bastion_level = TheWorld.bastion_level + n end -- one card for each level-up
    if o.form then
        local wolf = require("components/bastion_werewolf")(p)
        wolf.active, wolf.extra, wolf.ends_at = true, 0, 0
        p.components.bastion_werewolf = wolf
    end
    if o.form then attacker:SetForm(FORMS[o.form]) end

    if o.loaded and p.components.bastion_berserk then
        p.components.bastion_backpack = { counts = { rocks = require("materials").BackpackSize(p) } }
        p.components.bastion_berserk:Refresh()
    end

    local who_sees_weak_spots = p.components.bastion_overtime ~= nil
    local warm_up, frame = o.kinds and 5 or 0, 0 -- until the first wave is where it stays
    local start_damage, start_kills, start_taken, start_healed = 0, 0, 0, 0
    while now < o.seconds + warm_up do
        now, frame = now + STEP, frame + 1
        if start_damage == 0 and now >= warm_up then start_damage, start_kills, start_taken, start_healed = rt.damage + 1e-9, rt.kills, rt.taken, rt.healed end
        local due = false
        for i = 1, #tasks do
            local t = tasks[i]
            if not t.dead and t.at <= now then t.at = t.at + t.every; t.fn() end
            due = due or t.dead
        end
        if due then
            local left = {}
            for _, t in ipairs(tasks) do if not t.dead then left[#left + 1] = t end end
            tasks = left
        end
        if who_sees_weak_spots then
            for i = 1, #mobs do
                local m = mobs[i]
                local unit = m.components.horde_unit
                unit.stun_timer, unit.slow_mult = (m.stun or 0) - now, (m.slow_until or 0) > now and m.slow or 1
            end
        end
        procs:OnUpdate(STEP)
        attacker:OnUpdate(STEP)
        if frame % 3 == 0 then Move(3 * STEP, p) end
    end
    return { damage = (rt.damage - start_damage) / o.seconds, kills = (rt.kills - start_kills) / o.seconds, healed = (rt.healed - start_healed) / o.seconds, taken = (rt.taken - start_taken) / o.seconds,
        max_health = p.components.health.maxhealth, armor = procs.armor }
end
