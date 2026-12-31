local Pad = require("components/bastion_pad")
local HordeUnit = require("components/horde_unit")
local ProcEngine = require("components/proc_engine")

local function with_random(value, fn)
    local real = math.random
    math.random = function() return value end
    local ok, err = pcall(fn)
    math.random = real
    if not ok then error(err, 0) end
end

local function pad(kind, tier, branch)
    local e = NewEntity(0, 0)
    e.components.bastion_pad = Pad(e)
    e.components.bastion_pad:Setup(1, kind, branch, tier)
    return e.components.bastion_pad, e
end

test("overcrit: 135% crit is tier 1 or tier 2", function()
    local pe = ProcEngine(NewEntity(0, 0))
    with_random(0.9, function() eq((pe:RollOvercrit(1.35)), 1) end)
    with_random(0.1, function() eq((pe:RollOvercrit(1.35)), 2) end)
end)

test("procs: chains stop at depth 2", function()
    local pe, deepest = ProcEngine(NewEntity(0, 0)), 0
    pe.powerups.angry_bee_jar = 1
    local real = pe.DealDamage
    function pe:DealDamage(t, o) deepest = math.max(deepest, o.proc_depth or 0); return real(self, t, o) end
    local mob = NewEntity(1, 0)
    mob.components.health = NewHealth()
    with_random(0, function() pe:DealDamage(mob, { proc_coeff = 1 }) end)
    eq(deepest, 2)
end)

test("build: takes the materials, and is refused at night or when too poor", function()
    local bp = pad("GATE", 0)
    local player = NewEntity(0, 0)
    player.components.inventory = NewInventory({ log = 4 })
    eq(bp:TryBuildOrUpgrade(player), true)
    eq(bp.tier, 1)
    eq(player.components.inventory.items.log, 1)
    local ok, msg = bp:TryBuildOrUpgrade(player)
    eq(ok, false)
    eq(msg, "I still need 6 rocks.")
    player.components.inventory.items.rocks = 50
    TheWorld.state.isnight = true
    eq((bp:TryBuildOrUpgrade(player)), false)
    eq(bp.tier, 1)
    eq(player.components.inventory.items.rocks, 50)
end)

test("dawn: surviving economy pays, destroyed economy rebuilds without paying", function()
    local bp = pad("ECONOMY", 1)
    bp:OnDawn()
    eq(TheWorld.bastion_gold, 102)
    bp:TakeDamage(99999)
    bp:OnDawn()
    eq(TheWorld.bastion_gold, 102)
    eq(bp.hp, bp.max_hp)
end)

known_bug("TODO-06", "a fallen Citadel stays fallen at dawn", function()
    local bp = pad("CITADEL", 1)
    bp:TakeDamage(99999)
    bp:OnDawn()
    eq(bp.is_destroyed, true)
end)

known_bug("TODO-08", "night HUNTER attacks a gate 3 units away, not a player 50 away", function()
    TheWorld.state.isnight = true
    local _, gate = pad("GATE", 1)
    TheWorld.bastion_pads = { gate }
    local player = NewEntity(0, 50)
    player.components.health = NewHealth()
    AllPlayers = { player }
    local mob = HordeUnit(NewEntity(0, 3))
    eq((mob:PickTarget()) == gate, true)
end)

known_bug("TODO-08", "a mob hit tells the player they were attacked (Mandrake)", function()
    TheWorld.state.isnight = true
    local player = NewEntity(1, 0)
    player.components.health = NewHealth()
    AllPlayers = { player }
    local mob = HordeUnit(NewEntity(0, 0))
    mob.bucket, mob.tick_counter = 1, 0
    mob:OnUpdate(0.033)
    eq(player.components.health.lost > 0, true)
    eq(player.pushed.attacked, true)
end)
