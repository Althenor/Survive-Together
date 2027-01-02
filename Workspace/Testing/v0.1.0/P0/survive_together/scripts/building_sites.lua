-- scripts/building_sites.lua
-- The sales stall and the Cosy Hearth: their card puts a plan on their place in the fortress, and the team builds them there for
-- gold, with U. Prices: defs/fortress.lua. The plans: prefabs/st_site.lua.

local OTHER = require("defs/fortress").OTHER
local FORTRESS = require("defs/pads").FORTRESS
local Materials = require("materials")

local M = { REACH = 3 }

-- at: the place in defs/pads.lua. key: where the finished building is kept in TheWorld
M.LIST = {
    { card = "sales_stall", prefab = "st_stall", at = "stall", key = "bastion_stall", says = "A sales stall opens in the fortress!" },
    { card = "cosy_hearth", prefab = "st_hearth", at = "hearth", key = "bastion_hearth", says = "A cosy hearth burns in the fortress!" },
}

local function Cost(b) return OTHER[b.card].build_cost end

local function Put(world, b, prefab)
    local spot, inst = FORTRESS[b.at], SpawnPrefab(prefab)
    inst.Transform:SetPosition(world.bastion_anchor_x + spot.dx, 0, world.bastion_anchor_z + spot.dz)
    return inst
end

-- Server only, once a second. A plan stays, even when the player who picked the card leaves.
function M.Plan(world, has_card)
    for _, b in ipairs(M.LIST) do
        if world[b.key] == nil and world[b.key .. "_site"] == nil and has_card(b.card) then
            world[b.key .. "_site"] = Put(world, b, b.prefab .. "_site")
            TheNet:Announce(string.format("The plan for a %s lies in the fortress. Stand at it and press U to build it for %s.", OTHER[b.card].name, Materials.Text(Cost(b))))
        end
    end
end

-- A saved run: the building or its plan is back where it was
function M.Resume(world, b, built)
    local inst = Put(world, b, built and b.prefab or b.prefab .. "_site")
    world[built and b.key or b.key .. "_site"] = inst
end

-- Works on server and client. The nearest plan within reach that is closer than the given distance
function M.Find(player, closer_than)
    local x, _, z = player.Transform:GetWorldPosition()
    local best, best_d = nil, math.min(M.REACH, closer_than or M.REACH)
    for _, site in ipairs(TheSim:FindEntities(x, 0, z, M.REACH, { "st_site" })) do
        local sx, _, sz = site.Transform:GetWorldPosition()
        local d = math.sqrt((sx - x) ^ 2 + (sz - z) ^ 2)
        if d < best_d then best, best_d = site, d end
    end
    return best
end

local function Of(site)
    for _, b in ipairs(M.LIST) do if b.prefab .. "_site" == site.prefab then return b end end
end

-- One line for the HUD
function M.Hint(site, player, gold)
    if TheWorld.state.isnight then return "No building during the night siege." end
    local b = Of(site)
    local missing = Materials.Missing(Cost(b), player, gold)
    return string.format("[U] Build %s: %s", OTHER[b.card].name, Materials.Text(Cost(b))) .. (missing and " (missing " .. missing .. ")" or "")
end

-- Server only. Returns ok, message.
function M.Build(site, player)
    local world, b = TheWorld, Of(site)
    if world[b.key .. "_site"] ~= site then return false end
    if world.state.isnight then return false, "I cannot build during the night siege!" end
    local paid, msg = Materials.Pay(Cost(b), player)
    if not paid then return false, msg end
    world[b.key .. "_site"] = nil
    site:Remove()
    local inst = Put(world, b, b.prefab)
    if inst.st_level then inst.st_level:set(1) end -- the stall; market.lua raises it
    world[b.key] = inst
    local puff = SpawnPrefab("collapse_small")
    if puff then puff.Transform:SetPosition(inst.Transform:GetWorldPosition()) end
    TheNet:Announce(b.says)
    return true
end

return M
