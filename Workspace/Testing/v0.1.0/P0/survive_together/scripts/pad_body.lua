-- scripts/pad_body.lua
-- The solid part of walls, gates and towers, for players only. Enemies are stopped by horde_unit.lua.
-- A player's movement is worked out on their own computer as well as on the server, so both build these bodies.
-- A gate has only its two posts: players can always pass between them.

-- along: distance from the middle, in the direction of the wall. r: radius. Player radius is 0.5.
-- The tower is wide enough that nobody fits between it and the ends of the walls.
local SHAPES = {
    WALL  = { { along = -1.5, r = 0.5 }, { along = -0.5, r = 0.5 }, { along = 0.5, r = 0.5 }, { along = 1.5, r = 0.5 } },
    GATE  = { { along = -1.5, r = 0.5 }, { along = 1.5, r = 0.5 } },
    TOWER = { { along = 0, r = 1.4 } },
}
-- Squares that click-to-move must walk around: under each body, and for a tower also the gaps next to it
local TOWER_SQUARES = { { 0, 0 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }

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
    for i, shape in ipairs(SHAPES[kind]) do
        local px, pz = x + math.cos(angle) * shape.along, z - math.sin(angle) * shape.along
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
        for _, sq in ipairs(kind == "TOWER" and TOWER_SQUARES or { { 0, 0 } }) do
            body.squares[#body.squares + 1] = { px + sq[1], pz + sq[2] }
        end
    end
    for _, sq in ipairs(body.squares) do TheWorld.Pathfinder:AddWall(sq[1], 0, sq[2]) end
end

-- kind: "WALL", "GATE" or "TOWER" while it stands; anything else has no body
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
