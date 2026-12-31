-- scripts/skill_plan.lua
-- The weapons and powerups a player wants to look out for, one plan per character.
-- Saved on the player's own computer. It only marks cards with a star; it never changes which cards come up.

local M = {}
local plans = {}

local function FileName(character) return "survive_together_plan_" .. character end

-- Returns { ember_staff = true, ... }
function M.Get(character)
    local plan = plans[character]
    if plan == nil then
        plan = {}
        plans[character] = plan
        TheSim:GetPersistentString(FileName(character), function(ok, data)
            if not ok or data == nil then return end
            for id in string.gmatch(data, "[%w_]+") do plan[id] = true end
        end)
    end
    return plan
end

-- Returns true when the skill is on the plan afterwards
function M.Toggle(character, id)
    local plan, ids = M.Get(character), {}
    plan[id] = not plan[id] or nil
    for planned in pairs(plan) do ids[#ids + 1] = planned end
    table.sort(ids)
    TheSim:SetPersistentString(FileName(character), table.concat(ids, ","), false)
    return plan[id] == true
end

return M
