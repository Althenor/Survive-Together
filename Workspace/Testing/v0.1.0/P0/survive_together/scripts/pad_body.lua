-- scripts/pad_body.lua
-- The solid part of walls, gates and towers, for players only. Enemies are stopped by horde_unit.lua.
-- A player's movement is worked out on their own computer as well as on the server, so both build these bodies.
-- A gate has only its two posts: players can always pass between them.

-- x: along the wall. z: across it. r: radius. Player radius is 0.5.
-- A tower comes with the wall pieces that run up to it from both sides.
local SHAPES = {
    WALL  = { { x = -2.5, r = 0.5 }, { x = -1.5, r = 0.5 }, { x = -0.5, r = 0.5 }, { x = 0.5, r = 0.5 }, { x = 1.5, r = 0.5 }, { x = 2.5, r = 0.5 } },
    GATE  = { { x = -1.5, r = 0.5 }, { x = 1.5, r = 0.5 } },
    TOWER = { { x = 0, r = 1.4 }, { x = -1.4, z = 1, r = 0.5 }, { x = -2.4, z = 1, r = 0.5 }, { x = 1, z = -1.4, r = 0.5 }, { x = 1, z = -2.4, r = 0.5 } },
}
SHAPES.CITADEL = { { x = 0, r = 2.1 } }
SHAPES.TREASURY = { { x = 0, r = 0.8 } }
SHAPES.STALL = { { x = -0.9, r = 0.7 }, { x = 0, r = 0.7 }, { x = 0.9, r = 0.7 } }
SHAPES.HEARTH = { { x = 0, r = 0.9 } }
-- Squares that click-to-move must walk around: under each body
local TOWER_SQUARES = { { -0.5, -0.5 }, { 0.5, -0.5 }, { -0.5, 0.5 }, { 0.5, 0.5 }, { -1.5, -0.5 }, { -0.5, -1.5 }, { 1, 1 },
    { 0.5, 1 }, { -0.5, 1 }, { -1.5, 1 }, { -2.5, 1 }, { 1, 0.5 }, { 1, -0.5 }, { 1, -1.5 }, { 1, -2.5 } }
local KEEP_SQUARES = {}
for _, a in ipairs({ -1.5, -0.5, 0.5, 1.5 }) do for _, b in ipairs({ -1.5, -0.5, 0.5, 1.5 }) do KEEP_SQUARES[#KEEP_SQUARES + 1] = { a, b } end end
local SQUARES = { TOWER = TOWER_SQUARES, CITADEL = KEEP_SQUARES } -- the others: one under each body

local M = {}

local function Clear(inst)
    if inst._st_body == nil then return end
    for _, piece in ipairs(inst._st_body.pieces) do piece:Remove() end
    for _, sq in ipairs(inst._st_body.squares) do TheWorld.Pathfinder:RemoveWall(sq[1], 0, sq[2]) end
    inst._st_body = nil
end

local function Build(inst, kind)
    local x, _, z = inst.Transform:GetWorldPosition()
    local angle = math.rad(inst.Transform:GetRotation() or 0)
    local body = { kind = kind, pieces = {}, squares = {} }
    inst._st_body = body
    local function Turned(sx, sz)
        return x + math.cos(angle) * sx + math.sin(angle) * sz, z - math.sin(angle) * sx + math.cos(angle) * sz
    end
    for i, shape in ipairs(SHAPES[kind]) do
        local px, pz = Turned(shape.x, shape.z or 0)
        local piece = CreateEntity()
        piece.entity:AddTransform()
        piece.entity:AddPhysics()
        piece.entity:SetCanSleep(false) -- a sleeping body stops nobody
        piece:AddTag("NOCLICK")
        piece.persists = false
        piece.Physics:SetMass(0)
        piece.Physics:SetCollisionGroup(COLLISION.SMALLOBSTACLES)
        piece.Physics:SetCollisionMask(COLLISION.CHARACTERS)
        piece.Physics:SetCapsule(shape.r, 2)
        piece.Transform:SetPosition(px, 0, pz)
        body.pieces[i] = piece
        if SQUARES[kind] == nil then body.squares[i] = { px, pz } end
    end
    for i, sq in ipairs(SQUARES[kind] or {}) do body.squares[i] = { Turned(sq[1], sq[2]) } end
    for _, sq in ipairs(body.squares) do TheWorld.Pathfinder:AddWall(sq[1], 0, sq[2]) end
end

-- kind: an entry of SHAPES while it stands; anything else has no body
function M.Set(inst, kind)
    kind = SHAPES[kind] and kind or nil
    if inst._st_kind == kind then return end
    if inst._st_kind == nil and not inst._st_body_watched then
        inst._st_body_watched = true
        inst:ListenForEvent("onremove", Clear)
    end
    inst._st_kind = kind
    if TheWorld.ismastersim then
        Clear(inst)
        if kind then Build(inst, kind) end
    else
        inst:DoTaskInTime(0, function() -- by then the piece has its place on this client
            Clear(inst)
            if inst._st_kind then Build(inst, inst._st_kind) end
        end)
    end
end

return M
