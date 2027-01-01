-- scripts/prefabs/st_aura.lua
-- Follows a player and tells every client which parts of a paladin's aura to draw there (aura_fx.lua).
-- Made and removed by components/bastion_paladin.lua.

local AuraFX = require("aura_fx")

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddNetwork()
    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst.ring = net_bool(inst.GUID, "st_aura.ring")
    inst.marked = net_bool(inst.GUID, "st_aura.marked")
    inst.guards = net_tinybyte(inst.GUID, "st_aura.guards") -- up to 7
    if not TheNet:IsDedicated() then AuraFX.Attach(inst) end

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst.persists = false
    return inst
end

return Prefab("st_aura", fn)
