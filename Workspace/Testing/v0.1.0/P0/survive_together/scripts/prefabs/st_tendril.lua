-- scripts/prefabs/st_tendril.lua
-- A tendril of The Other Side. Drawing: other_side() in Tools/draw_fort.py. What it does: components/bastion_tendril.lua.

-- The hole it comes from lies under whoever is held, so it is a picture of its own. Only on this computer.
local function DrawCrack(inst)
    local look = inst.st_look:value() or 0
    if look > 0 and inst.st_crack == nil then
        local e = CreateEntity()
        e.entity:AddTransform()
        e.entity:AddAnimState()
        e:AddTag("FX")
        e:AddTag("NOCLICK")
        e.persists = false
        e.entity:SetParent(inst.entity)
        e.AnimState:SetBank("st_tendril")
        e.AnimState:SetBuild("st_tendril")
        e.AnimState:PlayAnimation("crack_" .. (look - 1))
        e.AnimState:SetLayer(LAYER_BACKGROUND)
        e.AnimState:SetSortOrder(3)
        e.AnimState:SetLightOverride(0.25)
        inst.st_crack = e
    elseif look == 0 and inst.st_crack then
        inst.st_crack:Remove()
        inst.st_crack = nil
    end
end

return Prefab("st_tendril", function()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("st_tendril")
    inst.AnimState:SetBuild("st_tendril")
    inst.AnimState:PlayAnimation("grow_0")
    inst.AnimState:SetFinalOffset(2) -- in front of whoever it holds
    inst.AnimState:SetLightOverride(0.2)
    inst:AddTag("NOCLICK")
    inst:AddTag("st_tendril")

    inst.st_look = net_tinybyte(inst.GUID, "st_tendril.look", "st_lookdirty")
    if not TheNet:IsDedicated() then inst:ListenForEvent("st_lookdirty", DrawCrack) end

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end

    inst.persists = false
    inst:AddComponent("bastion_tendril")
    return inst
end, { Asset("ANIM", "anim/st_tendril.zip") })
