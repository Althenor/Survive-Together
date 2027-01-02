-- scripts/components/bastion_kept.lua
-- On every player: what they keep when they leave and come back, and when the world is loaded again. DST saves it with the
-- player. The backpack saves itself, and DST saves the inventory, hunger and the place where they stood.

local WEAPONS = require("defs/weapons")
local POWERUPS = require("defs/powerups")
local GEAR = require("defs/gear").GEAR

local Kept = Class(function(self, inst)
    self.inst = inst
    self.saved = nil -- what was loaded, until Begin
    self.begun = false
end)

local function Copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

function Kept:OnSave()
    if not self.begun then return self.saved end
    local p, slots, waiting = self.inst, {}, {}
    local arms, c = p.components.auto_attacker, p.components
    for i, slot in ipairs(arms.slots) do slots[i] = { id = slot.id, level = slot.level } end
    if p._bastion_draft then waiting[1] = p._bastion_draft.source end -- the cards on the screen come up again, newly dealt
    for _, source in ipairs(p._bastion_drafts_waiting or {}) do waiting[#waiting + 1] = source end
    return {
        slots = slots, held = arms.held, powerups = Copy(c.proc_engine.powerups), veteran = c.proc_engine.veteran, gear = Copy(c.bastion_gear.levels),
        best = Copy(c.bastion_unlocks.best), rejected = Copy(c.bastion_unlocks.rejected), beard = c.bastion_beard and c.bastion_beard.level or nil,
        cards_level = p.st_cards_level, waiting = waiting, health = c.health.currenthealth, kissed = p._st_frog_kissed:value() or nil,
        own_skin = c.bastion_werewolf and c.bastion_werewolf.own_skin or nil, -- he left as a werewolf: DST saves that look
    }
end

function Kept:OnLoad(data)
    if data and data.slots then self.saved = data end
end

-- Once, a moment after the player appears. starter: the weapon of somebody new. team_level: one pick of cards is due for every
-- level the team reached without this player. Returns whether they are back.
function Kept:Begin(starter, team_level)
    local p, data, c = self.inst, self.saved, self.inst.components
    self.begun, self.saved = true, nil
    p._bastion_drafts_waiting = p._bastion_drafts_waiting or {}
    if data then
        for _, slot in ipairs(data.slots) do
            if WEAPONS.WEAPONS[slot.id] then for _ = 1, slot.level do c.auto_attacker:AddWeapon(slot.id) end end
        end
        for id, n in pairs(data.powerups) do if POWERUPS[id] then c.proc_engine:AddPowerup(id, n) end end
        if data.veteran then c.proc_engine:AddVeteran(data.veteran) end
        for id, level in pairs(data.gear) do
            if GEAR[id] and GEAR[id].levels then
                c.bastion_gear.levels[id] = math.min(level, GEAR[id].levels)
                for _ = 1, c.bastion_gear.levels[id] do c.bastion_gear:Apply(GEAR[id]) end
            end
        end
        c.bastion_unlocks.best, c.bastion_unlocks.rejected = data.best, data.rejected
        if c.bastion_beard and data.beard then c.bastion_beard:Resume(data.beard) end
        if data.own_skin then c.skinner:SetSkinName(data.own_skin, true) end
        if data.kissed then p._st_frog_kissed:set(true) end
        for _, source in ipairs(data.waiting) do table.insert(p._bastion_drafts_waiting, source) end
        -- All of the above changed the most health there can be. The dead stay dead: their time to come back starts over.
        if data.health <= 0 then c.health.currenthealth = 0 else c.health:SetCurrentHealth(math.min(data.health, c.health.maxhealth)) end
        c.health:ForceUpdateHUD(true)
    end
    if #c.auto_attacker.slots == 0 then c.auto_attacker:AddWeapon(starter) end
    if data and data.held and c.auto_attacker:GetLevel(data.held) > 0 then
        c.auto_attacker.held = data.held
        c.auto_attacker:RefreshHeld()
    end
    for _ = (data and data.cards_level or 1) + 1, team_level do table.insert(p._bastion_drafts_waiting, "catch_up") end
    p.st_cards_level = team_level
    return data ~= nil
end

return Kept
