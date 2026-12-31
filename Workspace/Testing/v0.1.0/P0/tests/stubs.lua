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
net_tinybyte, net_bool, net_string = netvar, netvar, netvar

AllPlayers = {}
TheNet = { Announce = noop }

function NewWorld()
    AllPlayers = {}
    TheWorld = {
        ismastersim = true, state = { isnight = false }, components = {},
        bastion_gold = 100, bastion_pads = {},
        AddBastionGold = function(self, d) self.bastion_gold = self.bastion_gold + d end,
    }
end

-- Remembers the last value of each setter, so tests can check what an entity looks like
function NewAnimState()
    return setmetatable({ now = {} }, { __index = function(_, method)
        return function(self, value) self.now[method] = value end
    end })
end
function CreateEntity() return NewEntity(0, 0) end
EQUIPSLOTS = { HANDS = "hands" }

-- items: { log = 3 }
function NewInventory(items)
    return {
        items = items, given = {},
        Has = function(self, item, n) local have = self.items[item] or 0; return have >= n, have end,
        ConsumeByName = function(self, item, n) self.items[item] = self.items[item] - n end,
        GiveItem = function(self, item) self.given[#self.given + 1] = item end,
        GetEquippedItem = function(self) return self.hands end,
    }
end

ANIM_ORIENTATION = { Default = 0, OnGround = 1 }
LAYER_BACKGROUND, LAYER_WORLD = 4, 6

function NewEntity(x, z)
    return {
        GUID = 1, components = {}, pushed = {},
        IsValid = function() return true end,
        StartUpdatingComponent = noop, ListenForEvent = noop, FacePoint = noop,
        PushEvent = function(self, e) self.pushed[e] = true end,
        ForceFacePoint = noop, AddTag = noop, Remove = noop,
        entity = setmetatable({}, { __index = function() return noop end }),
        Transform = setmetatable({ GetWorldPosition = function() return x, 0, z end }, { __index = function() return noop end }),
        AnimState = NewAnimState(),
    }
end

function NewHealth()
    return { IsDead = function() return false end, lost = 0,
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
