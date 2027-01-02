-- scripts/lookout.lua
-- The roof of the Keep: up to four players climb it with a click and come down by walking. The numbers are in defs/fortress.lua.
-- Nobody can hurt them up there, but meanwhile every monster goes for the treasure box (components/horde_unit.lua).

local L = require("defs/fortress").LOOKOUT

local ROOF = 6.4     -- its height, the same at every level (Tools/draw_fort.py)
local SEATS = { { 0.8, 0.8 }, { -0.8, 0.8 }, { 0.8, -0.8 }, { -0.8, -0.8 } }
local EDGE = 4.6     -- from its middle: where they come down, clear of the corner turrets
local INSIDE = 2.4   -- closer than this is inside the stone
local FORWARD = 4    -- how far towards the camera they are drawn, so that the Keep does not hide them

local M = {}

-- Works on server and client: a netvar on every player holds their place, 1 to 4, or 0
function M.IsUp(player) return player ~= nil and player._st_lookout ~= nil and player._st_lookout:value() > 0 end

function M.Count()
    local n = 0
    for _, p in ipairs(AllPlayers) do if p:IsValid() and M.IsUp(p) then n = n + 1 end end
    return n
end

local keep
function M.Keep()
    if keep == nil or not keep:IsValid() then keep = TheSim:FindFirstEntityWithTag("bastion_citadel") end
    return keep
end

local function Standing(at)
    local pad = at and at.components.bastion_pad
    if pad == nil then return false end
    local tier, destroyed = pad:GetState()
    return tier > 0 and not destroyed, tier
end

-- The height a shot leaves from when its shooter is on the roof, or the Keep itself; nil elsewhere
function M.ShotHeight(x, z)
    local at = M.Keep()
    if not Standing(at) then return end
    local kx, _, kz = at.Transform:GetWorldPosition()
    return (kx - x) ^ 2 + (kz - z) ^ 2 < 1.5 ^ 2 and ROOF + 0.5 or nil
end

-- Range and damage of the Keep's own arrows, as factors
function M.KeepBonus()
    local n = M.Count()
    return 1 + n * L.keep_range_each, 1 + n * L.keep_damage_each
end

-- The weapon as it is for this player, and a factor for its damage. nil: it does not reach the ground from up there.
local raised = {}
function M.Weapon(player, def)
    if not M.IsUp(player) then return def, 1 end
    if def.school == "Sword" then return end
    if raised[def] == nil then
        raised[def] = {}
        for k, v in pairs(def) do raised[def][k] = v end
        raised[def].range = def.range * (1 + L.lookout_range)
    end
    return raised[def], 1 + L.lookout_damage
end

function M.CanClimb(player, target)
    return target ~= nil and target:HasTag("bastion_citadel") and player._st_lookout ~= nil and Standing(target)
        and not (player.replica.health and player.replica.health:IsDead())
end

function M.SceneAction(inst, doer, actions, right)
    if not right and M.CanClimb(doer, inst) then actions[#actions + 1] = ACTIONS.ST_CLIMB end
end

-- A click on the Keep climbs it, whatever is in the hand
function M.PatchPicker(picker)
    local GetLeftClickActions = picker.GetLeftClickActions
    function picker:GetLeftClickActions(position, target)
        local player = self.inst
        local controller = player.components.playercontroller
        if target ~= nil and M.CanClimb(player, target) and player.replica.inventory:GetActiveItem() == nil and not controller:IsControlPressed(CONTROL_FORCE_INSPECT) then
            return self:SortActionList({ ACTIONS.ST_CLIMB }, target)
        end
        return GetLeftClickActions(self, position, target)
    end
end

local function Say(player, text)
    if player.components.talker then player.components.talker:Say(text) end
    return true
end

local function Place(player, at)
    local seat = SEATS[player._st_lookout:value()]
    local x, _, z = at.Transform:GetWorldPosition()
    player.Transform:SetPosition(x + seat[1], ROOF, z + seat[2])
end

-- To the foot of the Keep, on the side they are walking to
local function PutDown(player, at)
    local x, _, z = at.Transform:GetWorldPosition()
    local angle = math.rad(-player.Transform:GetRotation())
    local dest = player.components.locomotor.dest
    if dest and dest:IsValid() then
        local dx, _, dz = dest:GetPoint()
        angle = math.atan2(dz - z, dx - x)
    end
    player.Physics:Teleport(x + math.cos(angle) * EDGE, 0, z + math.sin(angle) * EDGE)
end

function M.Down(player)
    if not M.IsUp(player) then return end
    player._st_lookout:set(0)
    player._st_came_down = GetTime()
    player:RemoveTag("notarget")
    player.Physics:SetActive(true)
    local at = M.Keep()
    if at then PutDown(player, at) end
end

-- What the action does, on the server: up, or down again
function M.Climb(player, at)
    if GetTime() - (player._st_came_down or -9) < 1 then return true end -- the click that made them walk also made them come down
    if M.IsUp(player) then
        M.Down(player)
        return true
    end
    if not M.CanClimb(player, at) then return false end
    if player.components.auto_attacker.form then return Say(player, "Grrr! No time for stairs!") end
    if player.components.rider and player.components.rider:IsRiding() then return Say(player, "Not with hooves.") end
    local taken, seat = {}, nil
    for _, p in ipairs(AllPlayers) do if p:IsValid() and M.IsUp(p) then taken[p._st_lookout:value()] = true end end
    for i = L.lookout_seats, 1, -1 do if not taken[i] then seat = i end end
    if seat == nil then return Say(player, "There is no more room up there.") end
    player._st_lookout:set(seat)
    player.components.locomotor:Stop()
    player.Physics:SetActive(false)
    player:AddTag("notarget") -- for DST's own creatures
    Place(player, at)
    return true
end

-- Server, four times a second for every player
function M.Check(player)
    local at = M.Keep()
    if at == nil then return end
    if M.IsUp(player) then
        if not Standing(at) or player.components.health:IsDead() or player.components.auto_attacker.form then return M.Down(player) end
        return Place(player, at) -- the roof rises with the Keep's level
    end
    if not Standing(at) or player.components.health:IsDead() then return end
    local x, _, z = player.Transform:GetWorldPosition()
    local kx, _, kz = at.Transform:GetWorldPosition()
    if (x - kx) ^ 2 + (z - kz) ^ 2 < INSIDE ^ 2 then PutDown(player, at) end -- it was rebuilt around them, or they come back to the game
end

function M.Watch(player)
    player:DoPeriodicTask(0.25, M.Check)
    player:ListenForEvent("death", M.Down)
    player:ListenForEvent("locomote", function()
        if M.IsUp(player) and player.components.locomotor.wantstomoveforward then M.Down(player) end
    end)
    -- What they drop lands at the foot, where it can be picked up
    player:ListenForEvent("dropitem", function(_, data)
        local at = M.IsUp(player) and M.Keep()
        if at and data and data.item and data.item.Physics then
            local x, _, z = at.Transform:GetWorldPosition()
            data.item.Physics:Teleport(x, 0, z - EDGE)
        end
    end)
end

-- Remote players: their own computer must not guess their movement while the server holds them on the roof
function M.OnDirty(player)
    if player == ThePlayer then player:EnableMovementPrediction(not M.IsUp(player) and Profile:GetMovementPredictionEnabled()) end
end

-- Client, every frame: in front of the Keep, seen from any side
function M.Draw()
    if TheCamera == nil then return end
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p._st_lookout ~= nil then
            if M.IsUp(p) then
                local down = TheCamera:GetDownVec()
                p.AnimState:SetSortWorldOffset(down.x * FORWARD, 0, down.z * FORWARD)
                p._st_forward = true
            elseif p._st_forward then
                p.AnimState:SetSortWorldOffset(0, 0, 0)
                p._st_forward = nil
            end
        end
    end
end

return M
