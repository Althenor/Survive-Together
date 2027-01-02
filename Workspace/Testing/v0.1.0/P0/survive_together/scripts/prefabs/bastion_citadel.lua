-- scripts/prefabs/bastion_citadel.lua
local assets = { Asset("ANIM", "anim/st_keep_ring.zip") }

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    -- The Keep. bastion_pad draws it and the ring of cobbles around it, and modmain.lua sets it up once it has its place.
    inst.Light:Enable(true)
    inst.Light:SetRadius(15)
    inst.Light:SetFalloff(0.7)
    inst.Light:SetIntensity(0.85)
    inst.Light:SetColour(1.0, 0.85, 0.45)

    inst:AddTag("bastion_pad")
    inst:AddTag("bastion_citadel")
    inst:SetPhysicsRadiusOverride(4.2) -- whoever clicks it walks up to its side, and climbs: lookout.lua
    inst:AddComponent("bastion_pad")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst.components.inspectable:SetDescription("Our Keep. The view from the top must be great.")
    inst.persists = false
    return inst
end

return Prefab("bastion_citadel", fn, assets)
