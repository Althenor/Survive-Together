-- scripts/components/bastion_run.lua
-- On the world: a run that goes on after the server was closed. DST saves at every dawn and when the host leaves; this is our part
-- of it. Monsters, except bosses, are not saved. What players own: components/bastion_kept.lua. Materials: bastion_storage.lua.

local Sites = require("building_sites")
local GEAR = require("defs/gear").GEAR
local GameOver = require("game_over")
local Bosses = require("wave_bosses")

local Run = Class(function(self, inst)
    self.inst = inst
    self.saved = nil -- what was loaded, until the fortress stands again (modmain.lua)
end)

local function Round(n) return math.floor(n * 1000 + 0.5) / 1000 end

local function At(inst)
    local x, _, z = inst.Transform:GetWorldPosition()
    return Round(x), Round(z)
end

function Run:OnSave()
    local w = self.inst
    if w.bastion_anchor_x == nil or self.saved then return self.saved end -- saved before it began, or before it was put back
    local data = {
        x = w.bastion_anchor_x, z = w.bastion_anchor_z, gold = w.bastion_gold, xp = w.bastion_xp, level = w.bastion_level, wave = w.bastion_wave,
        stage = w.st_stage, ambushes = w.st_ambushes, made = w.st_made, today = w.st_today, pads = {}, sites = {}, fires = {}, gems = {}, bosses = {},
    }
    for _, inst in ipairs(w.bastion_pads) do
        if inst:IsValid() then table.insert(data.pads, inst.components.bastion_pad:Record()) end
    end
    for _, b in ipairs(Sites.LIST) do
        data.sites[b.card] = w[b.key] and "built" or w[b.key .. "_site"] and "plan" or nil
    end
    if w.bastion_stall then data.stall_level, data.stall_bought = w.bastion_stall.st_level:value(), w.bastion_stall.st_bought:value() end
    for _, inst in ipairs(w.bastion_fires or {}) do
        local fire, x, z = inst.components.bastion_fire, At(inst)
        table.insert(data.fires, { id = fire.id, hp = fire.hp, x = x, z = z })
    end
    for _, gem in ipairs(w.components.xp_manager.gems) do
        if gem:IsValid() then
            local x, z = At(gem)
            table.insert(data.gems, { xp = gem.xp_value, x = x, z = z })
        end
    end
    for _, boss in ipairs(Bosses.Living()) do
        local x, z = At(boss)
        table.insert(data.bosses, { id = boss.components.horde_unit.id, x = x, z = z, health = boss.components.health.currenthealth, most = boss.components.health.maxhealth })
    end
    return data
end

function Run:OnLoad(data)
    if data and data.x then self.saved = data end
end

-- The team's level, for players who are there before the fortress is
function Run:Level() return self.saved and self.saved.level or 1 end

-- What a piece of the fortress was, or nil. The layout may have changed since, so the type has to fit too.
function Run:Pad(id, pad_type)
    for _, record in ipairs(self.saved and self.saved.pads or {}) do
        if record.id == id and record.type == pad_type then return record end
    end
end

-- Everything that stands on the ground besides the fortress itself. Last, because it ends the loading.
function Run:Finish()
    local w, data = self.inst, self.saved
    self.saved = nil
    if data == nil then return end
    w.st_ambushes, w.st_made, w.st_today = data.ambushes, data.made, data.today
    for _, b in ipairs(Sites.LIST) do
        if data.sites[b.card] then Sites.Resume(w, b, data.sites[b.card] == "built") end
    end
    if w.bastion_stall then
        w.bastion_stall.st_level:set(data.stall_level or 1)
        w.bastion_stall.st_bought:set(data.stall_bought or "")
    end
    for _, fire in ipairs(data.fires) do
        if GEAR[fire.id] and GEAR[fire.id].places then
            local inst = SpawnPrefab(GEAR[fire.id].places)
            inst.Transform:SetPosition(fire.x, 0, fire.z)
            inst.components.bastion_fire.hp = fire.hp
        end
    end
    for _, gem in ipairs(data.gems) do w.components.xp_manager:SpawnGem(gem.x, gem.z, gem.xp) end
    if data.stage then GameOver.Resume(data.stage) end
    for _, boss in ipairs(GameOver.IsOver() and {} or data.bosses) do
        if Bosses.Is(boss.id) then Bosses.Spawn(boss.id, boss.x, boss.z, boss.most).components.health:SetCurrentHealth(boss.health) end
    end
end

return Run
