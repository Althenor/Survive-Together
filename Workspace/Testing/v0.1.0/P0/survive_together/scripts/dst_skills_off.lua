-- scripts/dst_skills_off.lua
-- Switches off the bonuses of DST's own skill trees; the skill plan (widgets/st_plan.lua) takes their place.
-- The game asks each player's "skilltreeupdater" about skills, so it answers "none learned" here.
-- The player's real skills belong to their account and are used in their other worlds. On a hosted game this component
-- works on that saved data, so skills must not be removed either: both ActivateSkill and DeactivateSkill do nothing.

local function Nothing() end

local M = {
    METHODS = {
        IsActivated = function() return false end,
        CountSkillTag = function() return 0 end,
        HasSkillTag = function() return false end,
        GetActivatedSkills = Nothing,
        GetPlayerSkillSelection = function() return { 0 } end,  -- what other players see
        GetAvailableSkillPoints = function() return 0 end,      -- no "new skill" notice
        ActivateSkill = Nothing,
        DeactivateSkill = Nothing,
    },
}

function M.Apply(player)
    local updater = player.components.skilltreeupdater
    if updater == nil then return end
    for name, fn in pairs(M.METHODS) do updater[name] = fn end
end

return M
