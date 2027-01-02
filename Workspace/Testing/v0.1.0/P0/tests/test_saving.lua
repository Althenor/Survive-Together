-- What a player keeps when they leave and come back, and what the world keeps when the server is closed
local Kept, Run = require("components/bastion_kept"), require("components/bastion_run")

local function Keeper(slots)
    local p = NewEntity(0, 0)
    local arms = { slots = slots or {}, held = nil, RefreshHeld = function(self) self.refreshed = true end }
    function arms:GetLevel(id) for _, s in ipairs(self.slots) do if s.id == id then return s.level end end return 0 end
    function arms:AddWeapon(id)
        for _, s in ipairs(self.slots) do if s.id == id then s.level = s.level + 1; return end end
        self.slots[#self.slots + 1] = { id = id, level = 1 }
        self.held = self.held or id
    end
    p._st_frog_kissed = { on = false, value = function(self) return self.on end, set = function(self, v) self.on = v end }
    p.components = {
        auto_attacker = arms,
        proc_engine = { powerups = {}, AddPowerup = function(self, id, n) self.powerups[id] = n end, AddVeteran = function(self, n) self.veteran = n end },
        bastion_gear = { levels = {}, applied = 0, Apply = function(self) self.applied = self.applied + 1 end },
        bastion_unlocks = { best = {}, rejected = {} },
        health = { currenthealth = 150, maxhealth = 150, SetCurrentHealth = function(self, n) self.currenthealth = n end, ForceUpdateHUD = function() end },
    }
    p.components.bastion_kept = Kept(p)
    return p, p.components.bastion_kept
end

local function Back(saved, team_level)
    local p, kept = Keeper()
    kept:OnLoad(saved)
    return p, kept:Begin("halberd", team_level), kept
end

test("saving: a player who comes back has weapons, skills and Forge levels, and gets cards only for the levels they missed", function()
    local p, kept = Keeper()
    eq(kept:Begin("halberd", 3), false)
    eq(#p._bastion_drafts_waiting, 2); eq(p.st_cards_level, 3) -- somebody new: one pick for every level of the team
    p._bastion_drafts_waiting = {}
    local c = p.components
    c.auto_attacker:AddWeapon("halberd"); c.auto_attacker:AddWeapon("crossbow"); c.auto_attacker.held = "crossbow"
    c.proc_engine.powerups = { magnifying_glass = 4 }; c.proc_engine.veteran = 2
    c.bastion_gear.levels = { honed_edge = 2 }; c.bastion_unlocks.rejected = { ham_bat = true }
    c.health.currenthealth = 61; p._st_frog_kissed.on = true
    p._bastion_draft = { source = "level_up" }
    local b, known = Back(kept:OnSave(), 5)
    c = b.components
    eq(known, true); eq(#c.auto_attacker.slots, 2); eq(c.auto_attacker:GetLevel("halberd"), 2); eq(c.auto_attacker.held, "crossbow")
    eq(c.proc_engine.powerups.magnifying_glass, 4); eq(c.proc_engine.veteran, 2); eq(c.bastion_gear.applied, 2); eq(c.bastion_unlocks.rejected.ham_bat, true)
    eq(c.health.currenthealth, 61); eq(b._st_frog_kissed.on, true)
    eq(table.concat(b._bastion_drafts_waiting, " "), "level_up catch_up catch_up") -- the cards that were on the screen, then levels 4 and 5
end)

test("saving: the dead come back dead, things that no longer exist are left out, and nobody is without a weapon", function()
    local _, kept = Keeper({ { id = "gone", level = 3 } })
    kept:Begin("halberd", 1)
    local saved = kept:OnSave()
    saved.powerups, saved.gear, saved.held, saved.health = { gone = 2 }, { gone = 1 }, "gone", 0
    local b = Back(saved, 1)
    local c = b.components
    eq(#c.auto_attacker.slots, 1); eq(c.auto_attacker.held, "halberd"); eq(next(c.proc_engine.powerups), nil); eq(next(c.bastion_gear.levels), nil)
    eq(c.health.currenthealth, 0); eq(#b._bastion_drafts_waiting, 0)
end)

test("saving: leaving again before everything is back loses nothing", function()
    local saved = { slots = { { id = "halberd", level = 3 } } }
    local _, kept = Keeper()
    kept:OnLoad(saved)
    eq(kept:OnSave(), saved)
    local run = Run({})
    eq(run:OnSave(), nil); eq(run:Level(), 1)
    local world = { x = 5, z = 6, level = 9, pads = { { id = 2, type = "WALL", tier = 2 } } }
    run:OnLoad(world)
    run.inst.bastion_anchor_x = 5
    eq(run:OnSave(), world); eq(run:Level(), 9)
    eq(run:Pad(2, "WALL").tier, 2); eq(run:Pad(2, "GATE"), nil); eq(run:Pad(3, "WALL"), nil) -- the layout may have changed
end)
