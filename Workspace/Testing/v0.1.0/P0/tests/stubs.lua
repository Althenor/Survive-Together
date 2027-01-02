-- Minimal stand-ins for the DST engine. They only cover what the tests touch.
local function noop() end

function Class(ctor)
    local c = {}
    c.__index = c
    return setmetatable(c, { __call = function(_, ...)
        local o = setmetatable({}, c)
        ctor(o, ...)
        return o
    end })
end

local function netvar()
    local v
    return { set = function(_, x) v = x end, value = function() return v end }
end
net_tinybyte, net_smallbyte, net_byte, net_bool, net_string = netvar, netvar, netvar, netvar, netvar

function GetTime() return 0 end
AllPlayers = {}
TheNet = { Announce = noop, IsDedicated = function() return false end }

function NewWorld()
    AllPlayers = {}
    TheWorld = {
        Pathfinder = { AddWall = noop, RemoveWall = noop },
        ismastersim = true, state = { isnight = false }, components = {},
        bastion_gold = 100, bastion_pads = {}, PushEvent = noop,
        AddBastionGold = function(self, d) self.bastion_gold = self.bastion_gold + d end,
    }
end

-- Remembers the last value of each setter, so tests can check what an entity looks like
function NewAnimState()
    return setmetatable({ now = {} }, { __index = function(_, method)
        return function(self, value) self.now[method] = value end
    end })
end
ACTIONS = { CHOP = "CHOP", MINE = "MINE" }
COLLISION = { SMALLOBSTACLES = 8192, CHARACTERS = 1024 }
Bodies = 0 -- solid pieces standing in the test world
function CreateEntity()
    local e = NewEntity(0, 0)
    e.Physics = setmetatable({}, { __index = function() return noop end })
    e.entity.AddPhysics = function() Bodies = Bodies + 1; e.solid = true end
    e.Remove = function() if e.solid then Bodies = Bodies - 1 end end
    return e
end
EQUIPSLOTS = { HANDS = "hands", HEAD = "head", BODY = "body" }

-- items: { log = 3 }
function NewInventory(items)
    return {
        items = items, given = {}, worn = {}, itemslots = {}, maxslots = 15,
        IsHeavyLifting = function() return false end,
        Has = function(self, item, n) local have = self.items[item] or 0; return have >= n, have end,
        ConsumeByName = function(self, item, n) self.items[item] = self.items[item] - n end,
        GiveItem = function(self, item) self.given[#self.given + 1] = item end,
        GetEquippedItem = function(self, slot) if slot == "head" or slot == "body" then return self.worn[slot] end return self.hands end,
        FindItem = function(self, fn) for _, item in ipairs(self.given) do if fn(item) then return item end end end,
        Equip = function(self, item)
            local piece = require("defs/equipment").ARMOUR[item.prefab]
            if piece then self.worn[piece.slot] = item else self.hands = item end
        end,
        DropItem = function(self, item) self.dropped = item end,
    }
end

-- A player with a real backpack, next to the team's real storage. stored: { log = 3 }
function GivePack(player, stored)
    player.components.inventory = player.components.inventory or NewInventory({})
    player.components.health = player.components.health or NewHealth()
    player.components.locomotor = player.components.locomotor or { SetExternalSpeedMultiplier = function(self, _, key, mult) self[key] = mult end, RemoveExternalSpeedMultiplier = function(self, _, key) self[key] = nil end }
    player.components.bastion_backpack = require("components/bastion_backpack")(player)
    TheWorld.components.bastion_storage = require("components/bastion_storage")(TheWorld)
    for item, n in pairs(stored or {}) do TheWorld.components.bastion_storage:Add(item, n) end
    return player
end

-- An item as SpawnPrefab would return it
function SpawnPrefab(name)
    local e = NewEntity(0, 0)
    e.prefab = name
    e.HasTag = function(_, tag) return tag == "CHOP_tool" and name == "axe" or tag == "MINE_tool" and name == "pickaxe" end
    e.Remove = function(self) self.removed = true end
    e.Spread = noop
    e.components.inventoryitem = { OnPickup = noop }
    return e
end

ANIM_ORIENTATION = { Default = 0, OnGround = 1 }
LAYER_BACKGROUND, LAYER_WORLD = 4, 6

function NewEntity(x, z)
    return {
        GUID = 1, components = {}, pushed = {},
        IsValid = function() return true end,
        StartUpdatingComponent = noop, DoPeriodicTask = noop, ListenForEvent = noop, WatchWorldState = noop, FacePoint = noop,
        PushEvent = function(self, e) self.pushed[e] = true end,
        ForceFacePoint = noop, AddTag = noop, Remove = noop,
        entity = setmetatable({}, { __index = function() return noop end }),
        Transform = setmetatable({ GetWorldPosition = function() return x, 0, z end }, { __index = function() return noop end }),
        AnimState = NewAnimState(),
    }
end

function NewHealth()
    return { IsDead = function() return false end, lost = 0, currenthealth = 100,
        DoDelta = function(self, d) self.lost = self.lost - d end }
end

local function record(name, bug, fn)
    NewWorld()
    local ok, err = pcall(fn)
    RESULTS[#RESULTS + 1] = { name = name, bug = bug, ok = ok, err = tostring(err) }
end
function test(name, fn) record(name, nil, fn) end
function known_bug(id, name, fn) record(name, id, fn) end

function eq(got, want)
    if got ~= want then error("got " .. tostring(got) .. ", want " .. tostring(want), 2) end
end

-- The game forbids setting undeclared globals; the easiest one to set by accident is _
assert(getmetatable(_G) == nil)
setmetatable(_G, { __newindex = function(t, k, v)
    if k == "_" then error("assign to undeclared variable '_'", 2) end
    rawset(t, k, v)
end })
