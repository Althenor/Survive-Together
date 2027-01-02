-- scripts/components/xp_manager.lua
-- Centralized XP gem magnet & MAX_GEMS = 100 consolidation manager (zero per-gem timers).

local MAX_GROUND_GEMS = 100
local GEM_RANGE = require("defs/player").GATHERING.gem_range
local MAGPIE = require("defs/powerups").light_fingered_magpie
local PICKUP_RANGE_SQ = 1.44       -- 1.2 units squared
local PULL_STEP = 0.85
local FLY_STEP = 2.5               -- for gems that a card called

local XPManager = Class(function(self, inst)
    self.inst = inst
    self.gems = {} -- ordered list of active xp_gem entities (oldest first)
    self.update_timer = 0
    self.merge_timer = 0
    self.inst:StartUpdatingComponent(self)
end)

function XPManager:SpawnGem(x, z, xp_value)
    local gem = SpawnPrefab("xp_gem")
    if gem == nil then return nil end
    gem.Transform:SetPosition(x, 0, z)
    gem:SetXPValue(xp_value or 3)
    self.gems[#self.gems + 1] = gem
    return gem
end

-- How close a gem has to be before it comes to this player
function XPManager:Range(player)
    local procs = player.components.proc_engine
    return GEM_RANGE * (1 + (procs and procs:GetPower("light_fingered_magpie") or 0) * MAGPIE.gem_range_per_stack)
end

-- Every gem on the ground flies to this player
function XPManager:CallAll(player)
    for _, g in ipairs(self.gems) do g.called_by = player end
end

-- This share of all the experience on the ground flies to the middle of the fortress. Returns how many gems that is.
function XPManager:BringIn(share)
    local due, taken, count = 0, 0, 0
    for _, g in ipairs(self.gems) do
        if g:IsValid() then
            local xp = g.xp_value or 3
            due = due + share * xp
            if due - taken >= xp / 2 then taken, count, g.flies_home = taken + xp, count + 1, true end
        end
    end
    return count
end

function XPManager:ConsolidateOldest()
    -- Compact invalid entries first
    local live = {}
    for i = 1, #self.gems do
        local g = self.gems[i]
        if g ~= nil and g:IsValid() then
            live[#live + 1] = g
        end
    end
    self.gems = live

    if #self.gems <= MAX_GROUND_GEMS then
        return
    end

    -- Merge oldest 12 gems into index 1 as a high-value condensed gem
    local anchor = self.gems[1]
    local total_xp = anchor.xp_value or 3
    local merge_count = math.min(12, #self.gems)
    for i = 2, merge_count do
        local g = self.gems[i]
        total_xp = total_xp + (g.xp_value or 3)
        g:Remove()
    end

    local remaining = { anchor }
    for i = merge_count + 1, #self.gems do
        remaining[#remaining + 1] = self.gems[i]
    end
    self.gems = remaining
    anchor:SetXPValue(total_xp)
end

function XPManager:OnUpdate(dt)
    self.update_timer = self.update_timer + dt
    self.merge_timer = self.merge_timer + dt

    if self.merge_timer >= 0.75 then
        self.merge_timer = 0
        if #self.gems > MAX_GROUND_GEMS then
            self:ConsolidateOldest()
        end
    end

    if self.update_timer < 0.05 then return end
    self.update_timer = 0

    if #self.gems == 0 then return end

    -- Snapshot live players once per tick
    local players = {}
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p.components.health and not p.components.health:IsDead() then
            local px, _, pz = p.Transform:GetWorldPosition()
            players[#players + 1] = { x = px, z = pz, range2 = self:Range(p) ^ 2, who = p }
        end
    end

    local i = 1
    while i <= #self.gems do
        local g = self.gems[i]
        if g == nil or not g:IsValid() then
            table.remove(self.gems, i)
        else
            local gx, _, gz = g.Transform:GetWorldPosition()
            local best_px, best_pz, best_d2, step = nil, nil, 1e12, PULL_STEP
            if g.flies_home then -- also when nobody is alive
                best_px, best_pz, step = TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z, FLY_STEP
                best_d2 = (best_px - gx) ^ 2 + (best_pz - gz) ^ 2
            end
            for j = 1, g.flies_home and 0 or #players do
                local dx = players[j].x - gx
                local dz = players[j].z - gz
                local d2 = dx * dx + dz * dz
                local called = g.called_by ~= nil and g.called_by == players[j].who
                if called or d2 < best_d2 and d2 < players[j].range2 then
                    best_d2 = d2
                    best_px = players[j].x
                    best_pz = players[j].z
                    if called then step = FLY_STEP break end
                end
            end

            if best_px ~= nil then
                if best_d2 <= PICKUP_RANGE_SQ then
                    if TheWorld and TheWorld.AddBastionXP then
                        TheWorld:AddBastionXP(g.xp_value or 3)
                    end
                    g:Remove()
                    table.remove(self.gems, i)
                else
                    local d = math.sqrt(best_d2)
                    step = math.min(d, step)
                    g.Transform:SetPosition(gx + ((best_px - gx) / d) * step, 0, gz + ((best_pz - gz) / d) * step)
                    i = i + 1
                end
            else
                i = i + 1
            end
        end
    end
end

return XPManager
