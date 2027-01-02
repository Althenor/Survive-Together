-- scripts/components/bastion_boss.lua
-- What a wave boss does besides walking and biting: horde_unit.lua calls Update first, and leaves him alone while it returns true.

local DEFS = require("defs/enemies")
local RULES = DEFS.BOSSES
local Ambush = require("ambush")
local Bosses = require("wave_bosses")
local Shots = require("enemy_shots")
local Lookout = require("lookout")
local Walls = require("walls")

local GLOBS_APART = 3

local BROOD_TIME, HATCH_AT = 2.0, 1.0 -- seconds the Queen needs for a brood, and when the spiders are there
local HOWL_TIME = 1.7

local Boss = Class(function(self, inst)
    self.inst = inst
    self.unit = inst.components.horde_unit
    self.unit.boss = self
    self.id, self.def = self.unit.id, self.unit.stats
    self.busy = 0 -- seconds he still stands for what he is doing
    self.web_in = self.def.web_every
    self.brood_in = self.def.brood_every and self.def.brood_every / 2
    self.howl_in = self.def.howl_every and self.def.howl_every / 2
    self.spike_in, self.volleys = self.def.spike_every and self.def.spike_every / 2, 0
    self.brood = {}
end)

function Boss:Sound(name)
    local sounds = self.unit.sounds
    if sounds and sounds[name] and self.inst.SoundEmitter then self.inst.SoundEmitter:PlaySound(sounds[name]) end
end

-- Stands still and plays these, one after the other
function Boss:Act(seconds, anims, sound)
    self.busy = seconds
    self.unit:Halt()
    self.unit.moving_forward, self.unit.current_anim = false, "act"
    self.inst.AnimState:SetDeltaTimeMultiplier(1)
    self.inst.AnimState:PlayAnimation(anims[1])
    for i = 2, #anims do self.inst.AnimState:PushAnimation(anims[i], false) end
    self:Sound(sound)
end

-- The nearest living player, on the Keep too
function Boss:Nearest(range)
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local best, best_d2, bx, bz = nil, range ^ 2, nil, nil
    for _, p in ipairs(Ambush.Living(AllPlayers)) do
        local px, _, pz = p.Transform:GetWorldPosition()
        local d2 = (px - x) ^ 2 + (pz - z) ^ 2
        if d2 <= best_d2 then best, best_d2, bx, bz = p, d2, px, pz end
    end
    return best, bx, bz
end

-- Spider Queen: a fan of webs towards where her target stood when she reared up
function Boss:Spit()
    local def, x, _, z = self.def, self.inst.Transform:GetWorldPosition()
    local aim = math.atan2(self.aim_z - z, self.aim_x - x)
    for i = 1, def.web_shots do
        local angle = aim + math.rad(def.web_spread) * (i - (def.web_shots + 1) / 2)
        Shots.Fire({ fx = "web_shot", x = x, z = z, ux = math.cos(angle), uz = math.sin(angle), speed = def.web_speed, range = def.web_range,
            OnHit = function(player) if player.components.bastion_hexed then player.components.bastion_hexed:Web(def) end end })
    end
    self.volleys = self.volleys + 1
    if self.volleys % def.poison_volley == 0 then
        for i = 1, def.poison_globs do
            local side = GLOBS_APART * (i - (def.poison_globs + 1) / 2)
            self:SpitPoison(self.aim_x - math.sin(aim) * side, self.aim_z + math.cos(aim) * side)
        end
    end
    self:Sound("spit")
end

-- One glob: a puddle where it lands, or under the player it hits
function Boss:SpitPoison(tx, tz)
    local def, x, _, z = self.def, self.inst.Transform:GetWorldPosition()
    local way = math.max(0.1, math.sqrt((tx - x) ^ 2 + (tz - z) ^ 2))
    local ux, uz, dist = (tx - x) / way, (tz - z) / way, math.min(way, def.web_range)
    local function Puddle(px, pz)
        local puddle = SpawnPrefab("st_poison")
        puddle.Transform:SetPosition(px, 0, pz)
        puddle:Spread(def)
    end
    Shots.Fire({ fx = "queen_poison", x = x, z = z, ux = ux, uz = uz, speed = def.web_speed, range = dist,
        OnHit = function(player)
            if player.components.bastion_hexed then player.components.bastion_hexed:Poison(def) end
            local px, _, pz = player.Transform:GetWorldPosition()
            if not Lookout.IsUp(player) then Puddle(px, pz) end
        end,
        OnEnd = function() Puddle(x + ux * dist, z + uz * dist) end })
end

-- The nearest pieces of the fortress that still stand, nearest first
function Boss:Pieces(range, most)
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local found = {}
    for _, pad in ipairs(TheWorld.bastion_pads or {}) do
        local bp = pad:IsValid() and pad.components.bastion_pad
        if bp and bp.tier > 0 and not bp.is_destroyed then
            local px, _, pz = pad.Transform:GetWorldPosition()
            local d = math.sqrt((px - x) ^ 2 + (pz - z) ^ 2)
            if d <= range then found[#found + 1] = { pad = pad, d = d, x = px, z = pz } end
        end
    end
    table.sort(found, function(a, b) return a.d < b.d end)
    while #found > most do table.remove(found) end
    return found
end

-- Large spikes at the walls. Who stands in the way takes one instead
function Boss:Spikes()
    local def, x, _, z = self.def, self.inst.Transform:GetWorldPosition()
    for _, at in ipairs(self:Pieces(def.spike_range, def.spike_count)) do
        local way = math.max(0.1, at.d)
        Shots.Fire({ fx = "queen_spike", x = x, z = z, ux = (at.x - x) / way, uz = (at.z - z) / way, speed = def.spike_speed, range = way,
            Catches = function(player) return not Lookout.IsUp(player) end,
            OnHit = function(player) self.unit:Hurt(player, def.spike_player_damage, "queen_spike") end,
            OnEnd = function()
                local bp = at.pad:IsValid() and at.pad.components.bastion_pad
                if bp then bp:TakeDamage(def.spike_damage * (Walls.IsStone(bp) and def.spike_stone_share or 1), nil, "queen_spike") end
            end })
    end
    self:Sound("spit")
end

function Boss:Hatch()
    local alive = {}
    for _, spider in ipairs(self.brood) do
        if spider:IsValid() and not spider.components.health:IsDead() then alive[#alive + 1] = spider end
    end
    self.brood = alive
    local x, _, z = self.inst.Transform:GetWorldPosition()
    local n = math.min(self.def.brood_size + math.max(0, #AllPlayers - 1), self.def.brood_most - #alive)
    for i = 1, n do
        local a = 2 * math.pi * i / n
        alive[#alive + 1] = Bosses.Mob("swarmer", x + math.cos(a) * 2, z + math.sin(a) * 2, i)
    end
    return n
end

-- Varg: hounds from all around, and one player they are all after
function Boss:Howl()
    local def, x, _, z = self.def, self.inst.Transform:GetWorldPosition()
    for i = 1, def.howl_hounds + 2 * math.max(0, #AllPlayers - 1) do
        local hx, hz = Ambush.FindLand(x, z, 5, 12)
        if hx then Bosses.Mob("hound", hx, hz, i) end
    end
    local players = Ambush.Hunted(AllPlayers)
    if #players > 0 then
        Bosses.Hunt(players[math.random(#players)], def.hunt_seconds)
        self.hunting = true
    end
end

function Boss:Update(dt)
    local def = self.def
    if self.web_in then self.web_in = self.web_in - dt * (self.inst.components.health:GetPercent() < 0.5 and 2 or 1) end
    if self.brood_in then self.brood_in = self.brood_in - dt end
    if self.spike_in then self.spike_in = self.spike_in - dt end
    if self.howl_in then self.howl_in = self.howl_in - dt end

    if self.busy > 0 then
        self.busy = self.busy - dt
        if self.next_at and self.busy <= self.next_at then
            local Next = self.Next
            self.next_at, self.Next = nil, nil
            Next(self)
        end
        if self.busy <= 0 then self.unit.current_anim = nil end
        return true
    end
    if self.hunting then -- he watches the hunt: the moment to hit him
        if Bosses.Prey() then
            self.unit:Halt()
            self.unit:PlayLoop(self.unit.anims.idle)
            return true
        end
        self.hunting = nil
    end

    if self.web_in and self.web_in <= 0 then
        local target, x, z = self:Nearest(def.web_range)
        if target then
            self.web_in, self.aim_x, self.aim_z = def.web_every, x, z
            self.inst:FacePoint(x, 0, z)
            self:Act(math.max(1, def.web_windup + 0.2), { "taunt" }, "warn")
            self.next_at, self.Next = self.busy - def.web_windup, self.Spit
            return true
        end
    end
    if self.spike_in and self.spike_in <= 0 then
        local piece = self:Pieces(def.spike_range, 1)[1]
        if piece then
            self.spike_in = def.spike_every
            self.inst:FacePoint(piece.x, 0, piece.z)
            self:Act(math.max(1, def.spike_windup + 0.2), { "taunt" }, "warn")
            self.next_at, self.Next = self.busy - def.spike_windup, self.Spikes
            return true
        end
    end
    if self.brood_in and self.brood_in <= 0 then
        self.brood_in = def.brood_every
        self:Act(BROOD_TIME, { "poop_pre", "poop_loop", "poop_pst" }, "brood")
        self.next_at, self.Next = BROOD_TIME - HATCH_AT, self.Hatch
        return true
    end
    if self.howl_in and self.howl_in <= 0 then
        self.howl_in = def.howl_every
        self:Act(HOWL_TIME, { "howl" }, "howl")
        self.next_at, self.Next = HOWL_TIME / 2, self.Howl
        return true
    end
    return false
end

return Boss
