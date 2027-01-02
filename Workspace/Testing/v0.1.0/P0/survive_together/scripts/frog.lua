-- scripts/frog.lua
-- Kissing a frog heals, once a day for each player. The frog then runs off. The numbers are in defs/player.lua.

local RULES = require("defs/player").FROG

local M = {}

-- _st_frog_kissed: a netvar on every player, so that their own computer knows whether to offer the kiss
function M.CanKiss(player, target)
    return target ~= nil and target.prefab == "frog" and target:IsValid() and player._st_frog_kissed ~= nil and not player._st_frog_kissed:value()
        and not (player.replica.health and player.replica.health:IsDead()) and not (target.replica.health and target.replica.health:IsDead())
end

function M.Ready(player)
    if player._st_frog_kissed then player._st_frog_kissed:set(false) end
end

function M.SceneAction(inst, doer, actions, right)
    if not right and M.CanKiss(doer, inst) then actions[#actions + 1] = ACTIONS.ST_KISSFROG end
end

-- "Kiss" comes before everything else DST would offer for a click on a frog, such as attacking it with the axe in hand
function M.PatchPicker(picker)
    local GetLeftClickActions = picker.GetLeftClickActions
    function picker:GetLeftClickActions(position, target)
        local player = self.inst
        local controller = player.components.playercontroller
        if M.CanKiss(player, target) and player.replica.inventory:GetActiveItem() == nil
            and not controller:IsControlPressed(CONTROL_FORCE_ATTACK) and not controller:IsControlPressed(CONTROL_FORCE_INSPECT) then
            return self:SortActionList({ ACTIONS.ST_KISSFROG }, target)
        end
        return GetLeftClickActions(self, position, target)
    end
end

-- In this mode frogs never attack first, or nobody could get close enough
function M.Calm(frog)
    frog:RemoveTag("hostile")
    if frog.components.combat then frog.components.combat:SetRetargetFunction(nil, nil) end
end

-- How far the way is free in one direction: no water, and nothing that blocks paths, such as the Keep, a box or a wall
local function Free(x, z, angle)
    local rad, free = math.rad(angle), 0
    for far = 1, 18 do
        local px, pz = x + math.cos(rad) * far, z - math.sin(rad) * far
        if not TheWorld.Map:IsPassableAtPoint(px, 0, pz) then break end
        if not TheWorld.Pathfinder:HasWall(px, 0, pz) then
            free = far
        elseif far > 1 then -- the first step may be out of a blocked square that the frog already sits in
            break
        end
    end
    return free
end

-- A random direction among the ones that lead furthest
local function Way(frog)
    local x, _, z = frog.Transform:GetWorldPosition()
    local start, ways, best = math.random() * 360, {}, 0
    for k = 0, 23 do
        local angle = (start + k * 15) % 360
        local free = Free(x, z, angle)
        ways[#ways + 1] = { angle, free }
        best = math.max(best, free)
    end
    local good = {}
    for _, way in ipairs(ways) do if way[2] >= best * 0.8 then good[#good + 1] = way[1] end end
    return good[math.random(#good)]
end

-- Hops away. When something is in the way, such as the Keep or a wall, it tries another direction.
function M.Flee(frog)
    local angle, ticks, last = Way(frog), 0, frog:GetPosition()
    if frog.components.sleeper and frog.components.sleeper:IsAsleep() then frog.components.sleeper:WakeUp() end
    frog.components.combat:SetTarget(nil)
    frog:StopBrain("st_kissed")
    frog.components.locomotor:SetExternalSpeedMultiplier(frog, "st_kissed", RULES.frog_run_speed)
    local run = frog:DoPeriodicTask(0.1, function()
        if frog.components.health:IsDead() then return end
        ticks = ticks + 1
        if ticks % 5 == 0 then
            local now = frog:GetPosition()
            if now:DistSq(last) < 0.5 ^ 2 then angle = Way(frog) end
            last = now
        end
        frog.components.locomotor:RunInDirection(angle)
    end, 0)
    frog:DoTaskInTime(RULES.frog_run_seconds, function()
        run:Cancel()
        frog.components.locomotor:RemoveExternalSpeedMultiplier(frog, "st_kissed")
        frog.components.locomotor:Stop()
        frog:RestartBrain("st_kissed")
    end)
end

local function Say(player, text)
    if player.components.talker then player.components.talker:Say(text) end
end

-- What the action does, on the server
function M.Kiss(player, frog)
    if not M.CanKiss(player, frog) then return false end
    local health = player.components.health
    if health:GetPercent() >= 1 then
        Say(player, "I feel fine. I'll save that kiss for later.")
        return true
    end
    player._st_frog_kissed:set(true)
    health:DoDelta(health.maxhealth * RULES.frog_heal, false, "frog_kiss")
    local x, _, z = player.Transform:GetWorldPosition()
    if TheWorld.QueueBastionAttack then TheWorld:QueueBastionAttack("frog_kiss", x, z, x, z) end
    if player.components.colouradder then
        player.components.colouradder:PushColour("st_frog_kiss", 0.35, 0.22, 0.12, 0)
        player:DoTaskInTime(1.2, function() player.components.colouradder:PopColour("st_frog_kiss") end)
    end
    Say(player, "Mwah! Not a prince, but I feel better.")
    -- Once the bending down is over
    player:DoTaskInTime(0.5, function() player:PushEvent("emote", { anim = "emoteXL_kiss", fx = false }) end)
    M.Flee(frog)
    return true
end

return M
