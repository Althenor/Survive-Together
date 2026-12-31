-- scripts/prefabs/horde_swarmer.lua
-- Lightweight Brain-free horde enemy with NOCLICK so clicking never hijacks movement.

local assets = {
    Asset("ANIM", "anim/ds_spider_basic.zip"),
    Asset("ANIM", "anim/spider_build.zip"),
}

local function OnDeath(inst)
    if TheWorld and TheWorld.components.spatial_grid then
        TheWorld.components.spatial_grid:Unregister(inst)
    end
    local x, _, z = inst.Transform:GetWorldPosition()
    local xp_val = inst.components.horde_unit.xp_value
    if TheWorld and TheWorld.components.xp_manager then
        TheWorld.components.xp_manager:SpawnGem(x, z, xp_val)
    end
    -- Small chance to award Gold directly to shared Bastion Treasury
    local gold_chance = inst.components.horde_unit.gold_chance
    if TheWorld and TheWorld.AddBastionGold and math.random() < gold_chance then
        TheWorld:AddBastionGold(1)
    end
    RemovePhysicsColliders(inst) -- the body must not block the living
    if inst.components.horde_unit then
        inst.components.horde_unit:PlayDeath()
    end
    inst:DoTaskInTime(0.90, inst.Remove) -- length of the death animation
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddDynamicShadow()
    inst.entity:AddNetwork()

    MakeCharacterPhysics(inst, 10, 0.4)
    inst.Physics:ClearCollidesWith(COLLISION.SMALLOBSTACLES) -- fortress bodies are for the players; horde_unit stops enemies itself
    inst.DynamicShadow:SetSize(1.3, 0.6)
    inst.Transform:SetFourFaced()

    inst.AnimState:SetBank("spider")
    inst.AnimState:SetBuild("spider_build")
    inst.AnimState:PlayAnimation("idle", true)

    inst:AddTag("horde_enemy")
    inst:AddTag("monster")
    inst:AddTag("NOCLICK") -- Never intercept click-to-move!

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("health")
    inst.components.health:SetMaxHealth(require("defs/enemies").SWARMER.health)

    inst:AddComponent("horde_unit")
    inst:ListenForEvent("death", OnDeath)

    if TheWorld.components.spatial_grid then
        TheWorld.components.spatial_grid:Register(inst)
    end

    inst.persists = false
    return inst
end

return Prefab("horde_swarmer", fn, assets)
