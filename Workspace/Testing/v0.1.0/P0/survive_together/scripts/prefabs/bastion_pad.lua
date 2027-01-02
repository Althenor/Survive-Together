-- scripts/prefabs/bastion_pad.lua
local PadArt = require("defs/pad_art")

local assets = {}
for _, name in ipairs(PadArt.ANIM_FILES) do
    assets[#assets + 1] = Asset("ANIM", "anim/" .. name .. ".zip")
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()
    inst.MiniMapEntity:SetEnabled(false) -- only the two boxes are on the map

    -- bastion_pad:RefreshVisuals picks the art once the pad knows its type and tier
    inst:AddTag("bastion_pad")
    inst:AddTag("NOCLICK") -- built with [U], so it must not block click-to-move
    inst:AddComponent("bastion_pad")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false
    return inst
end

return Prefab("bastion_pad", fn, assets)
