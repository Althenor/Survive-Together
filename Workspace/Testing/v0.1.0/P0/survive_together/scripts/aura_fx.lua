-- scripts/aura_fx.lua
-- What a client draws for the prefab st_aura, which follows a player: the paladin's golden ring and emblem, shields that
-- circle him, and a small emblem under every teammate the aura protects. The pieces exist only on this client.

local REACH = require("defs/characters").wurt.oath_radius
local MARKS = 20 -- pieces of the ring

local M = { ANIM_FILES = { "st_aura" } }

local function NewPiece(anim, flat)
    local piece = CreateEntity()
    piece.entity:AddTransform()
    piece.entity:AddAnimState()
    piece.entity:SetCanSleep(false)
    piece.persists = false
    piece:AddTag("FX")
    piece:AddTag("NOCLICK")
    piece.AnimState:SetBank("st_aura")
    piece.AnimState:SetBuild("st_aura")
    piece.AnimState:PlayAnimation(anim, true)
    piece.AnimState:SetLightOverride(0.7) -- can be seen at night
    if flat then
        piece.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
        piece.AnimState:SetLayer(LAYER_BACKGROUND)
        piece.AnimState:SetSortOrder(3)
    end
    return piece
end

local function Resize(list, n, anim, flat)
    while #list > n do table.remove(list):Remove() end
    while #list < n do list[#list + 1] = NewPiece(anim, flat) end
end

-- Returns a function that counts the pieces on screen, for the playtest bot
function M.Attach(inst)
    local age, emblem, ring, shields = 0, {}, {}, {}
    inst:DoPeriodicTask(0, function()
        age = age + FRAMES
        local own = inst.ring:value()
        Resize(emblem, (own or inst.marked:value()) and 1 or 0, "emblem", true)
        Resize(ring, own and MARKS or 0, "mark", true)
        Resize(shields, inst.guards:value(), "shield", false)

        local x, _, z = inst.Transform:GetWorldPosition()
        local glow = 0.7 + 0.2 * math.sin(age * 2)
        for _, piece in ipairs(emblem) do
            local scale = own and 1.5 or 0.9
            piece.Transform:SetPosition(x, 0.05, z)
            piece.Transform:SetRotation(age * 15)
            piece.Transform:SetScale(scale, scale, scale)
            piece.AnimState:SetMultColour(1, 1, 1, glow)
        end
        for i, piece in ipairs(ring) do
            local angle = 2 * math.pi * i / MARKS + age * 0.08
            piece.Transform:SetPosition(x + math.cos(angle) * REACH, 0.05, z + math.sin(angle) * REACH)
            piece.Transform:SetRotation(-math.deg(angle) - 90) -- drawn with its outer side up
            piece.Transform:SetScale(2, 2, 2)
            piece.AnimState:SetMultColour(1, 1, 1, glow)
        end
        for i, piece in ipairs(shields) do
            local angle = 2 * math.pi * i / #shields + age * 1.6
            piece.Transform:SetPosition(x + math.cos(angle) * 1.4, 0.8, z + math.sin(angle) * 1.4)
            piece.Transform:SetScale(0.9, 0.9, 0.9)
        end
    end)
    inst:ListenForEvent("onremove", function()
        for _, list in ipairs({ emblem, ring, shields }) do Resize(list, 0) end
    end)
    return function() return #emblem, #ring, #shields end
end

return M
