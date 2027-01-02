-- scripts/prefabs/st_site.lua
-- The plan of a building that the team has the card for but has not paid yet: its picture, pale and see-through. Nobody bumps into it.
-- Building it: building_sites.lua.

local FortView = require("fort_view")

local function Pale(anim)
    anim:SetMultColour(0.45, 0.62, 0.8, 0.5)
    anim:SetLightOverride(0.3) -- can be found at dusk
end

local function Site(name, draw)
    return Prefab(name, function()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()
        inst:AddTag("st_site")
        inst:AddTag("NOCLICK") -- built with [U]
        draw(inst)
        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end
        inst.persists = false -- like the fortress
        return inst
    end)
end

return Site("st_stall_site", function(inst)
        Pale(FortView.Attach(inst, "st_stall_stand", "stall", 8).AnimState)
    end),
    Site("st_hearth_site", function(inst)
        inst.AnimState:SetBank("st_smoker")
        inst.AnimState:SetBuild("st_smoker")
        inst.AnimState:PlayAnimation("smoker")
        Pale(inst.AnimState)
    end)
