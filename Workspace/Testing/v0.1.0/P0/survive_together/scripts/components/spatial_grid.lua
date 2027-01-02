-- scripts/components/spatial_grid.lua
-- Fast 2D cell-hash spatial grid replacing expensive TheSim:FindEntities queries.
-- The cells are rebuilt 15 times a second; a unit that left in between (a mole that dived) is no longer found.

local CELL_SIZE = 4
local HASH_STRIDE = 10000
local REBUILD_INTERVAL = 0.066 -- ~15 Hz grid refresh

local function CellKey(cx, cz)
    return cx * HASH_STRIDE + cz
end

local SpatialGrid = Class(function(self, inst)
    self.inst = inst
    self.units = {}       -- [inst] = true
    self.cells = {}       -- [cell_key] = { unit1, unit2, ... }
    self.timer = 0
    self.inst:StartUpdatingComponent(self)
end)

function SpatialGrid:Register(unit)
    if unit ~= nil and unit:IsValid() then
        self.units[unit] = true
    end
end

function SpatialGrid:Unregister(unit)
    if unit ~= nil then
        self.units[unit] = nil
    end
end

function SpatialGrid:Rebuild()
    for k in pairs(self.cells) do
        self.cells[k] = nil
    end

    for unit in pairs(self.units) do
        if unit:IsValid() and (unit.components.health == nil or not unit.components.health:IsDead()) then
            local x, _, z = unit.Transform:GetWorldPosition()
            local cx = math.floor(x / CELL_SIZE)
            local cz = math.floor(z / CELL_SIZE)
            local key = CellKey(cx, cz)
            local bucket = self.cells[key]
            if bucket == nil then
                bucket = {}
                self.cells[key] = bucket
            end
            bucket[#bucket + 1] = unit
        else
            self.units[unit] = nil
        end
    end
end

function SpatialGrid:OnUpdate(dt)
    self.timer = self.timer + dt
    if self.timer >= REBUILD_INTERVAL then
        self.timer = 0
        self:Rebuild()
    end
end

function SpatialGrid:QueryRadius(x, z, radius, filter_fn)
    local results = {}
    local r2 = radius * radius
    local min_cx = math.floor((x - radius) / CELL_SIZE)
    local max_cx = math.floor((x + radius) / CELL_SIZE)
    local min_cz = math.floor((z - radius) / CELL_SIZE)
    local max_cz = math.floor((z + radius) / CELL_SIZE)

    for cx = min_cx, max_cx do
        for cz = min_cz, max_cz do
            local bucket = self.cells[CellKey(cx, cz)]
            if bucket ~= nil then
                for i = 1, #bucket do
                    local unit = bucket[i]
                    if self.units[unit] and unit:IsValid() and (unit.components.health == nil or not unit.components.health:IsDead()) then
                        local ux, _, uz = unit.Transform:GetWorldPosition()
                        local dx = ux - x
                        local dz = uz - z
                        if (dx * dx + dz * dz) <= r2 then
                            if filter_fn == nil or filter_fn(unit) then
                                results[#results + 1] = unit
                            end
                        end
                    end
                end
            end
        end
    end

    return results
end

function SpatialGrid:FindNearest(x, z, radius, filter_fn)
    local candidates = self:QueryRadius(x, z, radius, filter_fn)
    local best, best_d2 = nil, radius * radius + 1
    for i = 1, #candidates do
        local unit = candidates[i]
        local ux, _, uz = unit.Transform:GetWorldPosition()
        local dx = ux - x
        local dz = uz - z
        local d2 = dx * dx + dz * dz
        if d2 < best_d2 then
            best = unit
            best_d2 = d2
        end
    end
    return best, math.sqrt(best_d2)
end

-- Our own monsters, for the limit on how many there may be
function SpatialGrid:GetActiveCount()
    local count = 0
    for unit in pairs(self.units) do
        if unit:IsValid() and not unit.st_wild then
            count = count + 1
        end
    end
    return count
end

return SpatialGrid
