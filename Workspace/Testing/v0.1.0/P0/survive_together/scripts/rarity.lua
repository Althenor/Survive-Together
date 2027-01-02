-- scripts/rarity.lua
-- Common, rare, unique and epic: what tier something has, what its copies are worth, and how a tier is rolled.
-- The numbers and the tier of every item are in defs/rarity.lua. Epic is only for the characters' traits so far, so it is never rolled.

local DATA = require("defs/rarity")
local POWERUPS = require("defs/powerups")

local M = {
    ORDER = { "common", "rare", "unique" },
    NAME = { common = "Common", rare = "Rare", unique = "Unique", epic = "Epic" },
    COLOUR = { common = { 0.62, 0.66, 0.62, 1 }, rare = { 0.80, 0.45, 0.95, 1 }, unique = { 1.00, 0.62, 0.12, 1 }, epic = { 0.25, 0.85, 0.85, 1 } },
}

-- kind: "weapon", "powerup" or "gear"
function M.Of(kind, id) return DATA.TIER[kind][id] end
function M.IsUnique(kind, id) return M.Of(kind, id) == "unique" end
function M.Rank(kind, id)
    for i, tier in ipairs(M.ORDER) do if M.Of(kind, id) == tier then return i end end
end

-- How many copies of a powerup there can be
function M.Most(id) return M.IsUnique("powerup", id) and 1 or POWERUPS[id].max_copies or math.huge end

-- Mastery: this copy counts double. Not for powerups with a limited number of copies.
function M.IsDouble(id, copy) return M.Most(id) == math.huge and DATA.MASTERY_EVERY > 0 and copy > 0 and copy % DATA.MASTERY_EVERY == 0 end

-- How many copies of a powerup these work like
function M.Power(id, copies)
    if M.Most(id) < math.huge then return math.min(M.Most(id), copies) end
    return copies + (DATA.MASTERY_EVERY > 0 and math.floor(copies / DATA.MASTERY_EVERY) or 0)
end

-- Rolls one of the three tiers. odds: { common, rare, unique }, adding up to 1.
function M.Roll(odds, random)
    local r = random()
    return r < odds.common and "common" or r < odds.common + odds.rare and "rare" or "unique"
end

-- Rolls a tier that has something to offer: if not the rolled one, then the next lower one, and above it only when nothing is left below.
-- pools: { common = { ids }, rare = { ids }, unique = { ids } }. Returns the tier, or nil when all are empty.
function M.Pick(odds, pools, random)
    local rolled, at = M.Roll(odds, random), nil
    for i, tier in ipairs(M.ORDER) do if tier == rolled then at = i end end
    for i = at, 1, -1 do if #pools[M.ORDER[i]] > 0 then return M.ORDER[i] end end
    for i = at + 1, #M.ORDER do if #pools[M.ORDER[i]] > 0 then return M.ORDER[i] end end
end

return M
