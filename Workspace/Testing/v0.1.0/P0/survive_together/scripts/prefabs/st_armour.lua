-- scripts/prefabs/st_armour.lua
-- Armour with our own drawings (art/README.md). How much it protects is in defs/equipment.lua;
-- components/bastion_worn.lua and modmain.lua apply it.

local function Dress(owner, piece)
    owner.AnimState:OverrideSymbol("swap_body", piece.st_art, "swap_body")
end

local function Undress(owner)
    owner.AnimState:ClearOverrideSymbol("swap_body")
end

-- The layers DST shows and hides for an open and for a full helmet (_onequip and fullhelm_onequip in prefabs/hats.lua)
local LAYERS = { "HAT", "HAIR_HAT", "HAIR_NOHAT", "HAIR", "HEAD", "HEAD_HAT", "HEAD_HAT_NOHELM", "HEAD_HAT_HELM" }
local FACE = { "face", "swap_face", "beard", "cheeks" }
local BARE = { HAIR_NOHAT = true, HAIR = true, HEAD = true }
local OPEN = { HAT = true, HAIR_HAT = true, HEAD_HAT = true, HEAD_HAT_NOHELM = true }
local CLOSED = { HEAD_HAT = true, HEAD_HAT_HELM = true }

local function ShowOnly(anim, layers)
    for _, layer in ipairs(LAYERS) do
        if layers[layer] then anim:Show(layer) else anim:Hide(layer) end
    end
end

local function PutOnOpenHelm(owner, piece)
    owner.AnimState:OverrideSymbol("swap_hat", piece.st_art, "swap_hat")
    ShowOnly(owner.AnimState, OPEN)
end

-- A closed helmet takes the place of the head
local function PutOnClosedHelm(owner, piece)
    local anim = owner.AnimState
    anim:OverrideSymbol("headbase_hat", piece.st_art, "swap_hat")
    ShowOnly(anim, CLOSED)
    for _, symbol in ipairs(FACE) do anim:HideSymbol(symbol) end
    anim:UseHeadHatExchange(true)
end

local function TakeOffHelm(owner, piece)
    local anim = owner.AnimState
    anim:ClearOverrideSymbol("swap_hat")
    anim:ClearOverrideSymbol("headbase_hat")
    ShowOnly(anim, BARE)
    if piece.st_closed then
        for _, symbol in ipairs(FACE) do anim:ShowSymbol(symbol) end
        anim:UseHeadHatExchange(false)
    end
end

local function MakePiece(name, slot, on, off, tags)
    return Prefab(name, function()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()
        MakeInventoryPhysics(inst)
        inst.AnimState:SetBank(name)
        inst.AnimState:SetBuild(name)
        inst.AnimState:PlayAnimation("idle")
        for _, tag in ipairs(tags) do inst:AddTag(tag) end
        inst.st_art = name
        inst.st_closed = on == PutOnClosedHelm
        inst.foleysound = "dontstarve/movement/foley/metalarmour"

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end

        inst:AddComponent("inventoryitem")
        inst:AddComponent("armor") -- modmain.lua makes it unbreakable
        inst:AddComponent("equippable")
        inst.components.equippable.equipslot = slot
        inst.components.equippable:SetOnEquip(function(_, owner) on(owner, inst) end)
        inst.components.equippable:SetOnUnequip(function(_, owner) off(owner, inst) end)
        return inst
    end, { Asset("ANIM", "anim/" .. name .. ".zip") })
end

return MakePiece("st_knight_plate", EQUIPSLOTS.BODY, Dress, Undress, { "metal", "hardarmor" }),
    MakePiece("st_bascinet", EQUIPSLOTS.HEAD, PutOnOpenHelm, TakeOffHelm, { "metal", "hardarmor", "hat" }),
    MakePiece("st_houndskull", EQUIPSLOTS.HEAD, PutOnClosedHelm, TakeOffHelm, { "metal", "hardarmor", "hat" }) -- nobody gets it yet
