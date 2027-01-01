-- scripts/loot.lua
-- Server only. What monsters leave behind besides XP and gold. The numbers are in defs/enemies.lua (LOOT).

local LOOT = require("defs/enemies").LOOT
local RARE = require("defs/materials").RARE
local STRUCTURES = require("defs/fortress").STRUCTURES

local M = {}

local function Sorted(set)
    local list = {}
    for id in pairs(set) do list[#list + 1] = id end
    table.sort(list)
    return list
end

-- Everything the fortress is built from, except gold
local building = {}
for _, def in pairs(STRUCTURES) do
    for _, cost in ipairs(def.costs) do
        for id in pairs(cost) do if id ~= "gold" then building[id] = true end end
    end
end
M.COMMON, M.RARE = Sorted(building), Sorted(RARE)

function M.Drop(list, x, z)
    local id = list[math.random(#list)]
    local item = SpawnPrefab(id)
    if item == nil then return end
    item.Transform:SetPosition(x, 0, z)
    if item.components.inventoryitem then item.components.inventoryitem:OnDropped(true) end
    return id, item
end

-- roll: 0 to 1, random unless given
function M.OnDeath(inst, roll)
    roll = roll or math.random()
    local x, _, z = inst.Transform:GetWorldPosition()
    if inst.components.horde_unit.stats.role ~= "ambusher" then
        return roll < LOOT.material_chance and M.Drop(M.COMMON, x, z) or nil
    end
    if roll < LOOT.mole_cards then
        TheNet:Announce("The Butcher Mole is dead! Everyone picks a card.")
        TheWorld:PushEvent("bastion_bonus_cards", "BUTCHER SLAIN!")
        return "cards"
    end
    local id = M.Drop(M.RARE, x, z)
    TheNet:Announce("The Butcher Mole is dead! It dropped something rare: " .. RARE[id] .. ".")
    return id
end

return M
