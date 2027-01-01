-- scripts/prefabs/st_stall.lua
-- The sales stall from the card of that name. What it sells: market.lua. Drawing: Tools/draw_fort.py.

local FortView = require("fort_view")
local PadBody = require("pad_body")

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddNetwork()
    inst:AddTag("st_stall")
    inst:AddTag("structure")
    inst:AddTag("NOCLICK") -- opened with [E]
    inst.st_bought = net_string(inst.GUID, "st_stall.bought", "st_boughtdirty") -- today's purchases, e.g. "log:2;rocks:1"
    inst.st_level = net_tinybyte(inst.GUID, "st_stall.level")
    FortView.Attach(inst, "st_stall_stand", "stall", 8)
    inst:DoTaskInTime(0, function() PadBody.Set(inst, "STALL") end)

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst.persists = false -- like the fortress
    return inst
end

return Prefab("st_stall", fn, { Asset("ANIM", "anim/st_stall_stand.zip") })
