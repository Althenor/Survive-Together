-- scripts/widgets/st_tower.lua
-- What can be done with the tower the player stands at, as cards: its next level, or for a stone one the other types (tower_plans.lua).
-- Opened with U; closes when the player walks away.

local Widget = require("widgets/widget")
local Card = require("widgets/st_card")
local PadReach = require("pad_reach")
local TowerPlans = require("tower_plans")
local Materials = require("materials")
local POWERUPS = require("defs/powerups")

local BLUE = { 0.42, 0.56, 0.70, 1 }
local LEAST_WIDE = 560 -- room for the lines above the cards
local HIGH = Card.H + Card.GAP + 96

local Panel = Class(Widget, function(self, owner, on_pick)
    Widget._ctor(self, "TowerPlans")
    self.owner, self.on_pick = owner, on_pick
    self:SetHAnchor(ANCHOR_MIDDLE)
    self:SetVAnchor(ANCHOR_MIDDLE)
    self:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self:SetMaxPropUpscale(MAX_HUD_SCALE)
    self:Hide()
    self.inst:ListenForEvent("bastion_draft_updated", function(_, data) if data.is_open then self:Close() end end, owner)
end)

local function Gold() return TheWorld.net.components.bastion_state:GetGold() end

-- Everything a card shows
function Panel:Describe(option)
    local missing = option.cost and Materials.Missing(option.cost, self.owner, Gold())
    local body = TowerPlans.Describe(option.branch, option.level)
    if option.needs then body = body .. " Needs the level-up card " .. POWERUPS[option.needs].name .. "." end
    return {
        icon = TowerPlans.Icon(option.branch, option.level), colour = BLUE, body = body, missing = missing,
        title = TowerPlans.Name(option.branch, option.level),
        tag = option.id ~= "level" and "Another type" or "Next level",
        status = option.needs and "Locked" or Materials.Text(option.cost),
        ready = option.needs == nil and missing == nil,
    }
end

-- Changes whenever a card would look different
local function Look(cards, tower)
    local out = { tostring(tower) }
    for _, c in ipairs(cards) do out[#out + 1] = c.title .. c.tag .. c.status .. c.body .. tostring(c.ready) end
    return table.concat(out, "|")
end

function Panel:Read(tower)
    local options, cards = TowerPlans.Options(tower, self.owner), {}
    for i, option in ipairs(options) do cards[i] = self:Describe(option) end
    return options, cards, Look(cards, tower)
end

function Panel:Toggle()
    if self.root then self:Close() else self:Open() end
end

function Panel:Open()
    self:Close()
    local tower = PadReach.Tower(self.owner)
    if tower == nil then return end
    local options, cards, look = self:Read(tower)
    self.look, self.cards = look, {}
    self.root = self:AddChild(Widget("tower_root"))
    self.root:SetPosition(0, 40)
    local wide = math.max(LEAST_WIDE, #cards * (Card.W + Card.GAP) + 26)
    Card.Box(self.root, wide, HIGH, { 0.05, 0.04, 0.03, 0.88 })
    Card.Label(self.root, HEADERFONT, 32, string.upper(tower:GetName()), Card.CREAM, 0, HIGH / 2 - 24, wide, 36)
    Card.Label(self.root, CHATFONT, 20, "Paid from the storage box and your backpack. U closes.", Card.CREAM, 0, HIGH / 2 - 48, wide, 22)
    Card.Label(self.root, CHATFONT, 20, options[1].id == "level" and "Once it is stone it can become another type of tower." or "The plans come from level-up cards and gift boxes.",
        Card.CREAM, 0, HIGH / 2 - 70, wide, 22)
    for i, spec in ipairs(cards) do
        local card = Card.Card(self.root, spec, nil, function() if spec.ready then self.on_pick(options[i].id) end end)
        card:SetPosition((i - (#cards + 1) / 2) * (Card.W + Card.GAP), -39)
        card.status:SetColour(unpack(spec.ready and Card.GOLD or Card.RED))
        self.cards[i] = card
    end
    self:Show()
    self:StartUpdating()
end

function Panel:Close()
    if self.root == nil then return end
    self:StopUpdating()
    self:Hide()
    self.root:Kill()
    self.root, self.cards = nil, nil
end

function Panel:OnUpdate(dt)
    self.wait = (self.wait or 0) - dt
    if self.root == nil or self.wait > 0 then return end
    self.wait = 0.2
    local tower = not TheWorld.state.isnight and PadReach.Tower(self.owner)
    if not tower then return self:Close() end
    local _, _, look = self:Read(tower)
    if look ~= self.look then self:Open() end
end

return Panel
