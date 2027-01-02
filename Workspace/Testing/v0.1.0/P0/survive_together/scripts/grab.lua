-- scripts/grab.lua
-- Holding space also picks up gems and gift boxes, like DST's own items. Both cannot be clicked, so DST skips them by itself.
-- Runs on the player's computer, which asks the server for the action, and on the server, which checks it again.

local Lookout = require("lookout")
local TAGS, NOT = { "xp_gem", "st_gift" }, { "INLIMBO" }
local FAR, CLOSE = 6, 3 -- units; the smaller one while the player walks by key, as DST does
local LATE = 3          -- how much further away the target may be for the server: both move meanwhile

local M = {}

function M.Is(thing) return thing:HasTag("xp_gem") or thing:HasTag("st_gift") end

function M.Nearest(player, range)
    local x, _, z = player.Transform:GetWorldPosition()
    local best, best_d2
    for _, thing in ipairs(TheSim:FindEntities(x, 0, z, range, nil, NOT, TAGS)) do
        local d2 = player:GetDistanceSqToInst(thing)
        if best == nil or d2 < best_d2 then best, best_d2 = thing, d2 end
    end
    return best, best_d2
end

-- The same conditions as DST's own
local function Free(controller)
    local player, on, hud_only = controller.inst, controller:IsEnabled()
    local inventory, health = player.replica.inventory, player.replica.health
    return (on or hud_only) and (controller.ismastersim or (controller.remote_controls[CONTROL_ACTION] or 0) <= 0)
        and not controller:IsBusy() and not controller:IsDoingOrWorking()
        and not Lookout.IsUp(player) and not (health and health:IsDead()) and not (inventory and inventory:IsHeavyLifting())
end

function M.PatchController(controller)
    local GetActionButtonAction = controller.GetActionButtonAction
    function controller:GetActionButtonAction(target)
        local range = self.directwalking and CLOSE or FAR
        if target ~= nil then -- what a client asked for
            if not M.Is(target) then return GetActionButtonAction(self, target) end
            if Free(self) and self.inst:GetDistanceSqToInst(target) <= (range + LATE) ^ 2 then return BufferedAction(self.inst, target, ACTIONS.ST_GRAB) end
            return
        end
        local act = GetActionButtonAction(self)
        if not Free(self) then return act end
        local thing, d2 = M.Nearest(self.inst, range)
        if thing and (act == nil or act.target ~= nil and d2 < self.inst:GetDistanceSqToInst(act.target)) then
            return BufferedAction(self.inst, thing, ACTIONS.ST_GRAB)
        end
        return act
    end
end

-- On the server, next to it. A gem flies to them, as when they walk past.
function M.Grab(player, thing)
    if thing == nil or not thing:IsValid() then return true end -- it came by itself on the way there
    if thing:HasTag("xp_gem") then thing.called_by = player elseif thing.Open and not thing.opened then thing:Open() end
    return true
end

return M
