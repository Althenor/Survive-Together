-- scripts/widgets/st_market.lua
-- What the sales stall sells, as cards. Opened with E at the stall; closes when the player walks away.

local Widget = require("widgets/widget")
local Card = require("widgets/st_card")
local Market = require("market")
local GOODS = require("defs/market").GOODS
local RULES = require("defs/market").RULES
local WEIGHTS = require("defs/materials").WEIGHTS

local COLUMNS, SCALE = 6, 0.64
local ROWS = math.ceil(#Market.ORDER / COLUMNS)
local PANEL_W = COLUMNS * (Card.W + Card.GAP) + 26
local PANEL_H = ROWS * (Card.H + Card.GAP) + 74
local BROWN = { 0.72, 0.54, 0.30, 1 }

local Panel = Class(Widget, function(self, owner, on_buy)
    Widget._ctor(self, "SalesStall")
    self.owner, self.on_buy = owner, on_buy
    self:SetHAnchor(ANCHOR_MIDDLE)
    self:SetVAnchor(ANCHOR_MIDDLE)
    self:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self:SetMaxPropUpscale(MAX_HUD_SCALE)
    self:Hide()
    self.inst:ListenForEvent("bastion_draft_updated", function(_, data) if data.is_open then self:Close() end end, owner)
end)

function Panel:Toggle()
    if self.root then self:Close() else self:Open() end
end

local function State() return TheWorld.net.components.bastion_state end
local function Shown(stall) return stall.st_bought:value() .. "/" .. State():GetWave() .. "/" .. stall.st_level:value() end

function Panel:Open()
    self:Close()
    local stall = Market.Find(self.owner)
    if stall == nil then return end
    self.shown = Shown(stall)
    self.root = self:AddChild(Widget("stall_root"))
    self.root:SetPosition(0, 40)
    self.root:SetScale(SCALE)
    Card.Box(self.root, PANEL_W, PANEL_H, { 0.05, 0.04, 0.03, 0.88 })
    Card.Label(self.root, HEADERFONT, 32, "SALES STALL", Card.CREAM, 0, PANEL_H / 2 - 24, PANEL_W, 36)
    Card.Label(self.root, CHATFONT, 20, "Every purchase raises the price until dawn. E closes.", Card.CREAM, 0, PANEL_H / 2 - 48, PANEL_W, 22)
    local bought = Market.Bought(stall)
    self.cards = {}
    for i, id in ipairs(Market.ORDER) do
        local n, wave = bought[id] or 0, State():GetWave()
        local price = Market.Price(id, wave, n)
        local locked = GOODS[id].stall_level > stall.st_level:value()
        local most = (1 + RULES.price_up) ^ n >= RULES.price_most
        local card = Card.Card(self.root, {
            icon = id, title = string.format("%d %s", GOODS[id].pieces, string.lower(GOODS[id].name)), tag = WEIGHTS[id] and "Into storage" or "For your inventory", colour = BROWN,
            body = locked and string.format("Sold from stall level %d. Another Sales Stall card raises the level.", GOODS[id].stall_level) or (n == 0 and "Today's first one." or string.format("Bought %d times today; it cost %d gold this morning.", n, Market.Price(id, wave, 0)))
                .. (most and " It will not get any dearer today." or string.format(" The next one costs %d gold.", Market.Price(id, wave, n + 1))),
            status = locked and "Not sold yet" or price .. " gold",
        }, nil, function() if not locked then self.on_buy(id) end end)
        local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
        card:SetPosition((column - (COLUMNS - 1) / 2) * (Card.W + Card.GAP), ((ROWS - 1) / 2 - row) * (Card.H + Card.GAP) - 28)
        card.price, card.locked = price, locked
        self.cards[i] = card
    end
    self:ShowPrices()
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

-- Gold when the team can pay, red when it cannot
function Panel:ShowPrices()
    local gold = State():GetGold()
    for _, card in ipairs(self.cards) do card.status:SetColour(unpack(gold >= card.price and not card.locked and Card.GOLD or Card.RED)) end
end

function Panel:OnUpdate(dt)
    self.wait = (self.wait or 0) - dt
    if self.root == nil or self.wait > 0 then return end
    self.wait = 0.2
    local stall = Market.Find(self.owner)
    if stall == nil then return self:Close() end
    if Shown(stall) ~= self.shown then return self:Open() end -- somebody bought something
    self:ShowPrices()
end

return Panel
