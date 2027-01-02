-- scripts/wall_fire.lua
-- The bite of a Crawling Horror sets hay and wood on fire, and the Horror disappears. A burning wall, gate or tower is lost, and when it falls its neighbours
-- take heavy damage. On the Keep the fire is weaker and goes out. Stone does not burn, and rain slows it all down. The numbers are in defs/enemies.lua.

local F = require("defs/enemies").WALL_FIRE
local BLOCKS = require("walls").BLOCKS
local Damage = require("damage")
local TICK, NEXT = 0.5, 6.5 -- NEXT: the middles of two neighbours are at most this far apart

local M = { STARTS = { crawling_horror = true } }

-- The share of its full health a piece loses each second, and the share its fall costs a neighbour. nil: it does not burn.
function M.Rates(pad)
    if BLOCKS[pad.pad_type] then
        if pad.tier == 1 then return F.hay_burn, F.hay_spread elseif pad.tier == 2 then return F.wood_burn, F.wood_spread end
    elseif pad.pad_type == "CITADEL" then -- hay, hay and wood, wood
        local rate = ({ F.hay_burn, (F.hay_burn + F.wood_burn) / 2, F.wood_burn })[pad.tier]
        return rate and rate * F.keep_burn, 0
    end
end

-- Each neighbour loses what its own material does
local function Spread(pad)
    local x, _, z = pad.inst.Transform:GetWorldPosition()
    for _, other in ipairs(TheWorld.bastion_pads) do
        local bp = other:IsValid() and other.components.bastion_pad
        if bp and bp ~= pad and BLOCKS[bp.pad_type] and bp.tier > 0 and not bp.is_destroyed then
            local ox, _, oz = other.Transform:GetWorldPosition()
            local _, share = M.Rates(bp)
            if share and (ox - x) ^ 2 + (oz - z) ^ 2 <= NEXT ^ 2 then bp:TakeDamage(bp.max_hp * share * Damage.Rain()) end
        end
    end
end

function M.Stop(pad)
    if pad.fire == nil then return end
    pad.fire:Cancel()
    pad.fire = nil
    pad:SetOnFire(false)
end

function M.Ignite(pad)
    if pad.is_destroyed or M.Rates(pad) == nil then return false end
    pad.fire_left = pad.pad_type == "CITADEL" and F.keep_seconds or nil -- another bite only starts the time over
    if pad.fire then return false end
    pad:SetOnFire(true)
    pad.fire = pad.inst:DoPeriodicTask(TICK, function()
        local rate = M.Rates(pad)
        if rate == nil or pad.is_destroyed then return M.Stop(pad) end
        pad:TakeDamage(pad.max_hp * rate * TICK * Damage.Rain())
        if pad.fire_left then pad.fire_left = pad.fire_left - TICK end
        if pad.is_destroyed then
            M.Stop(pad)
            if pad.pad_type ~= "CITADEL" then Spread(pad) end
        elseif pad.fire_left and pad.fire_left <= 0 then
            M.Stop(pad)
        end
    end)
    return true
end

-- Flames on both sides of the piece, which only exist on this computer. x runs along it.
local AT = { WALL = { 1.8, 0.75, 1.5 }, GATE = { 1.3, 0.6, 1.5 }, TOWER = { 0.9, 1.3, 1.7 }, CITADEL = { 1.9, 2.6, 2.6 } } -- x, z, size
function M.Draw(pad, kind, burning)
    if burning and pad.flames == nil then
        pad.flames = {}
        local x, z, size = unpack(AT[kind] or AT.WALL)
        for i, at in ipairs({ { -x, z }, { 0, z }, { x, z }, { -x, -z }, { 0, -z }, { x, -z } }) do
            local flame = CreateEntity()
            flame.entity:AddTransform()
            flame.entity:AddAnimState()
            flame:AddTag("FX")
            flame:AddTag("NOCLICK")
            flame.persists = false
            flame.entity:SetParent(pad.inst.entity)
            flame.Transform:SetPosition(at[1], 0.2, at[2])
            flame.Transform:SetScale(size, size, size)
            flame.AnimState:SetBank("campfire_fire")
            flame.AnimState:SetBuild("campfire_fire")
            flame.AnimState:PlayAnimation("level" .. (2 + i % 3), true)
            flame.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
            flame.AnimState:SetLightOverride(1)
            flame.AnimState:SetFinalOffset(2)
            pad.flames[i] = flame
        end
    elseif not burning and pad.flames then
        for _, flame in ipairs(pad.flames) do if flame:IsValid() then flame:Remove() end end
        pad.flames = nil
    end
end

return M
