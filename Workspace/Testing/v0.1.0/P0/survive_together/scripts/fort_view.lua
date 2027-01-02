-- scripts/fort_view.lua
-- Client only: shows every piece of the fortress from the side the camera looks at, so that walls and towers look solid.
-- The pieces are local entities (components/bastion_pad.lua), so every player sees them from their own camera.

local INTERVAL = 0.05

local pads, wait = setmetatable({}, { __mode = "k" }), 0
local M = { heading = 45 } -- DST's camera starts at 45

function M.Register(pad) pads[pad] = true end

-- rot: how the piece is turned. View n is drawn with the wall running n * 45 degrees clockwise from the right of the screen.
function M.Index(rot, views, heading)
    return math.floor(((heading or M.heading) + rot + 90) / 45 + 0.5) % views
end

function M.Show(piece, rot)
    local anim = piece.st_anim .. "_" .. M.Index(rot + piece.st_turn, piece.st_views)
    if anim == piece.st_shown then return end
    piece.st_shown = anim
    piece.AnimState:PlayAnimation(anim)
    if piece.st_on_view then piece.st_on_view(anim) end
end

function M.ShowPad(pad)
    local rot = pad.inst.Transform:GetRotation() or 0
    for _, piece in ipairs(pad.pieces or {}) do M.Show(piece, rot) end
end

-- A drawing that turns with the camera, as a local part of an entity
function M.Attach(inst, build, anim, views)
    local piece = CreateEntity()
    piece.entity:AddTransform()
    piece.entity:AddAnimState()
    piece:AddTag("FX")
    piece:AddTag("NOCLICK")
    piece.persists = false
    piece.entity:SetParent(inst.entity)
    piece.AnimState:SetBank(build)
    piece.AnimState:SetBuild(build)
    piece.st_anim, piece.st_views, piece.st_turn = anim, views, 0
    inst.st_view = { inst = inst, pieces = { piece } } -- keeps it registered as long as the entity lives
    M.Register(inst.st_view)
    M.ShowPad(inst.st_view)
    return piece
end

function M.Update(dt)
    wait = wait - dt
    if wait > 0 or TheCamera == nil then return end
    wait = INTERVAL
    M.heading = TheCamera:GetHeading()
    for pad in pairs(pads) do
        if pad.inst:IsValid() then M.ShowPad(pad) end
    end
end

return M
