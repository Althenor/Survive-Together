-- scripts/components/bastion_tendril.lua
-- One tendril of The Other Side: catches monsters and players who touch it, and holds them until it is destroyed.
-- Held monsters bite it (horde_unit.lua), held players cut it with every attack (auto_attacker.lua), and fire hurts it (tendrils.lua).
-- It also feels a share of every hit on what it holds.

local DEF = require("defs/powerups").the_other_side
local Lookout = require("lookout")

local CHECK = 0.2
local GROWN = 0.5   -- seconds until it can hold something
local GONE = 0.45   -- and until it has withered
local LOOKS = 3
local GROW = { "dontstarve/characters/walter/slingshot/stretch", "turnoftides/common/together/boat/creak" } -- a rope pulled tight around wood
local PULL = "turnoftides/common/together/boat/creak"
local SNAP = { "rifts4/rope_bridge/break", "dontstarve/creatures/leif/foley" } -- it tears, and bark with it

local Tendril = Class(function(self, inst)
    self.inst = inst
    self.held = {} -- entity = what listens to its hits
    self.health, self.empty, self.creaked = 1, 0, -9
end)

function Tendril:Alive() return not self.dead and self.inst:IsValid() end

function Tendril:Grow(health, delay)
    self.health, self.max_health = health, health
    self.look = math.random(LOOKS) - 1
    TheWorld.st_tendrils = TheWorld.st_tendrils or {}
    table.insert(TheWorld.st_tendrils, self.inst)
    self.inst:Hide()
    self.inst:DoTaskInTime(delay or 0, function()
        self.inst:Show()
        self.inst.st_look:set(self.look + 1)
        self.inst.AnimState:PlayAnimation("grow_" .. self.look)
        self.inst.AnimState:PushAnimation("hold_" .. self.look, true)
        for _, sound in ipairs(GROW) do self.inst.SoundEmitter:PlaySound(sound) end
    end)
    self.inst:DoTaskInTime((delay or 0) + GROWN, function()
        self.task = self.inst:DoPeriodicTask(CHECK, function() self:Check() end, 0)
    end)
end

-- e is held from now on
function Tendril:Take(e)
    self.held[e] = function(_, data)
        if data and data.amount and data.amount < 0 then self:TakeDamage(-data.amount * DEF.tendril_share) end
    end
    self.inst:ListenForEvent("healthdelta", self.held[e], e)
end

function Tendril:CatchMonsters(x, z)
    for _, e in ipairs(TheWorld.components.spatial_grid:QueryRadius(x, z, DEF.hold_radius)) do
        local unit = e.components.horde_unit
        if unit and unit:Hold(self) then self:Take(e) end
    end
end

function Tendril:CatchPlayers(x, z)
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p.st_tendril == nil and not p.components.health:IsDead() and not Lookout.IsUp(p) and GetTime() >= (p.st_free_until or 0) then
            local px, _, pz = p.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 <= DEF.hold_radius ^ 2 then
                self:Take(p)
                p.st_tendril = self
                if p.components.rooted == nil then p:AddComponent("rooted") end -- DST's own: no walking, no sliding
                p.components.rooted:AddSource(self.inst)
                if p.components.talker then p.components.talker:Say("It's got me! Cut it! Burn it!") end
            end
        end
    end
end

function Tendril:Release(e)
    if self.held[e] then self.inst:RemoveEventCallback("healthdelta", self.held[e], e) end
    self.held[e] = nil
    local unit = e.components.horde_unit
    if unit then
        if unit.tendril == self then unit.tendril = nil end
    elseif e.st_tendril == self then
        e.st_tendril, e.st_free_until = nil, GetTime() + DEF.player_safe_seconds
        if e:IsValid() and e.components.rooted then e.components.rooted:RemoveSource(self.inst) end
    end
end

function Tendril:Check()
    for e in pairs(self.held) do
        if not e:IsValid() or e.components.health:IsDead() or e.components.horde_unit == nil and Lookout.IsUp(e) then self:Release(e) end
    end
    local x, _, z = self.inst.Transform:GetWorldPosition()
    self:CatchMonsters(x, z)
    self:CatchPlayers(x, z)
    self.empty = next(self.held) == nil and self.empty + CHECK or 0
    if self.empty >= DEF.tendril_empty then self:Die() end
end

function Tendril:TakeDamage(damage)
    if not self:Alive() then return end
    self.health = self.health - damage
    if self.health <= 0 then return self:Die() end
    if GetTime() - self.creaked > 0.8 then
        self.creaked = GetTime()
        self.inst.SoundEmitter:PlaySound(PULL)
    end
end

function Tendril:Die()
    if self.dead then return end
    self.dead = true
    if self.task then self.task:Cancel() end
    local held = {}
    for e in pairs(self.held) do held[#held + 1] = e end
    for _, e in ipairs(held) do self:Release(e) end
    for i, t in ipairs(TheWorld.st_tendrils or {}) do if t == self.inst then table.remove(TheWorld.st_tendrils, i) break end end
    self.inst.st_look:set(0)
    self.inst.AnimState:PlayAnimation("die_" .. (self.look or 0))
    for _, sound in ipairs(SNAP) do self.inst.SoundEmitter:PlaySound(sound) end
    self.inst:DoTaskInTime(GONE, self.inst.Remove)
end

return Tendril
