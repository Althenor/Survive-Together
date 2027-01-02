-- scripts/prefabs/st_fires.lua
-- The Torch Stand and the Campfire from the Forge: the item in the inventory, the standing one, and DST's placing preview.
-- Numbers: defs/gear.lua. Health and burning: components/bastion_fire.lua. Drawing of the torch: Tools/draw_fort.py.

local GEAR = require("defs/gear").GEAR
local FortView = require("fort_view")

local BOWL = -238 -- where the torch's fire sits in the drawing: 2.1 units up, seen from 41 degrees above, at 150 points a unit
local LOOKS = {
    torch_stand = { bank = "st_torch", build = "st_torch", item_anim = "torch_0", item_scale = 0.5, image = "st_torch_stand", atlas = "images/st_torch_stand.xml",
                    files = { "st_torch", "campfire_fire" }, flame = "level2", flame_y = 0, flame_scale = 0.62 },
    campfire    = { bank = "campfire", build = "campfire", anim = "idle", item_anim = "idle", item_scale = 0.7, image = "campfire",
                    files = { "campfire", "campfire_fire" }, flame = "level3", flame_y = 0, flame_scale = 1 },
}

-- Part of the picture that only exists on this computer
local function Child(inst)
    local e = CreateEntity()
    e.entity:AddTransform()
    e.entity:AddAnimState()
    e:AddTag("FX")
    e:AddTag("NOCLICK")
    e.persists = false
    e.entity:SetParent(inst.entity)
    return e
end

local function Draw(inst, look)
    local torch
    if look.build == "st_torch" then -- turns with the camera, like the towers
        local piece = Child(inst)
        piece.AnimState:SetBank("st_torch")
        piece.AnimState:SetBuild("st_torch")
        piece.st_anim, piece.st_views, piece.st_turn = "torch", 8, 0
        torch = piece
        inst.st_view = { inst = inst, pieces = { piece } }
        FortView.Register(inst.st_view)
        FortView.ShowPad(inst.st_view)
    end
    local flame = Child(inst)
    flame.Transform:SetPosition(0, look.flame_y, 0)
    flame.Transform:SetScale(look.flame_scale, look.flame_scale, look.flame_scale)
    flame.AnimState:SetBank("campfire_fire")
    flame.AnimState:SetBuild("campfire_fire")
    flame.AnimState:PlayAnimation(look.flame, true)
    flame.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    flame.AnimState:SetLightOverride(1)
    flame.AnimState:SetFinalOffset(1)
    inst.st_flame = flame
    if torch then -- tied to the drawing, or it would slide off the bowl away from the middle of the screen
        flame.entity:AddFollower()
        torch.st_on_view = function(view) flame.Follower:FollowSymbol(torch.GUID, view, 0, BOWL, 0) end -- the symbol is named like the view
        torch.st_on_view(torch.st_shown)
    end
end

local function MakeStanding(id, def, look, assets)
    return Prefab(def.places, function()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddSoundEmitter()
        inst.entity:AddLight()
        if look.anim then
            inst.entity:AddAnimState()
            inst.AnimState:SetBank(look.bank)
            inst.AnimState:SetBuild(look.build)
            inst.AnimState:PlayAnimation(look.anim)
        end
        inst.entity:AddNetwork()

        inst.Light:SetRadius(def.light_radius)
        inst.Light:SetFalloff(0.5)
        inst.Light:SetIntensity(0.8)
        inst.Light:SetColour(1, 0.8, 0.5)
        inst.Light:Enable(true)
        inst:AddTag("st_fire")
        if def.walk_burn then
            inst:AddTag("cooker")
            inst:SetPhysicsRadiusOverride(def.walk_burn_radius + 0.3) -- cooks stop before they step into it
        else
            inst:AddTag("NOCLICK")
        end
        Draw(inst, look)

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end

        inst.persists = false -- like the fortress
        inst:AddComponent("bastion_fire")
        inst.components.bastion_fire:Setup(id)
        if def.walk_burn then
            inst:AddComponent("cooker")
            inst:AddComponent("inspectable")
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/campfire", "fire")
        inst.SoundEmitter:SetParameter("fire", "intensity", 0.5)
        return inst
    end, assets, { "collapse_small" })
end

local function MakeItem(def, look, assets)
    return Prefab(def.places .. "_item", function()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()
        MakeInventoryPhysics(inst)
        inst:AddTag("st_placeable") -- stays out of the backpack for materials, and dropping it places it
        inst.AnimState:SetBank(look.bank)
        inst.AnimState:SetBuild(look.build)
        inst.AnimState:PlayAnimation(look.item_anim)
        inst.Transform:SetScale(look.item_scale, look.item_scale, look.item_scale)

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end

        inst:AddComponent("inspectable")
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.imagename = look.image
        if look.atlas then inst.components.inventoryitem.atlasname = look.atlas end -- only DST's own icons are found by name alone
        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_LARGEITEM -- 10
        inst:AddComponent("deployable")
        inst.components.deployable:SetDeployMode(DEPLOYMODE.ANYWHERE)
        inst.components.deployable.ondeploy = function(item, pt)
            local fire = SpawnPrefab(def.places)
            fire.Transform:SetPosition(pt:Get())
            fire.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
            item:Remove()
        end
        inst.persists = false
        return inst
    end, assets)
end

local prefabs = {}
for id, look in pairs(LOOKS) do
    local def, assets = GEAR[id], {}
    for _, file in ipairs(look.files) do assets[#assets + 1] = Asset("ANIM", "anim/" .. file .. ".zip") end
    prefabs[#prefabs + 1] = MakeStanding(id, def, look, assets)
    prefabs[#prefabs + 1] = MakeItem(def, look, assets)
    prefabs[#prefabs + 1] = MakePlacer(def.places .. "_item_placer", look.bank, look.build, look.anim or look.item_anim)
end
return unpack(prefabs)
