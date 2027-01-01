-- scripts/widgets/st_forge.lua
-- The Forge: DST's crafting menu, replaced by one page of cards. Toggled with C or its button on the HUD.

local Widget = require("widgets/widget")
local Card = require("widgets/st_card")
local CardText = require("draft_card_text")
local Materials = require("materials")
local GEAR_DATA = require("defs/gear")

local COLUMNS = #GEAR_DATA.ORDER > 15 and 6 or #GEAR_DATA.ORDER > 12 and 5 or 4
-- What this player can make: a few things are for one character only
local function Offered(owner)
    local out = {}
    for _, id in ipairs(GEAR_DATA.ORDER) do
        if GEAR_DATA.GEAR[id].only == nil or GEAR_DATA.GEAR[id].only == owner.prefab then out[#out + 1] = id end
    end
    return out
end
local ROWS = math.ceil(#GEAR_DATA.ORDER / COLUMNS)
local SCALE = COLUMNS > 5 and 0.69 or COLUMNS > 4 and 0.8 or ROWS > 2 and 0.85 or 1 -- three rows still leave the top bar, the sides and the inventory free
local PANEL_W = COLUMNS * (Card.W + Card.GAP) + 26
local PANEL_H = ROWS * (Card.H + Card.GAP) + 74

local Forge = Class(Widget, function(self, owner, on_craft)
    Widget._ctor(self, "Forge")
    self.owner = owner
    self.on_craft = on_craft
    self:SetHAnchor(ANCHOR_MIDDLE)
    self:SetVAnchor(ANCHOR_MIDDLE)
    self:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self:SetMaxPropUpscale(MAX_HUD_SCALE)
    self:Hide()
    self.inst:ListenForEvent("bastion_build_updated", function() if self.root then self:Open() end end, owner)
    -- A level-up needs the player's attention at once
    self.inst:ListenForEvent("bastion_draft_updated", function(_, data) if data.is_open then self:Close() end end, owner)
end)

function Forge:Toggle()
    if self.root then self:Close() else self:Open() end
end

function Forge:Open()
    self:Close()
    self.root = self:AddChild(Widget("forge_root"))
    self.root:SetPosition(0, ROWS > 2 and 10 or 40)
    self.root:SetScale(SCALE)
    Card.Box(self.root, PANEL_W, PANEL_H, { 0.05, 0.04, 0.03, 0.88 })
    Card.Label(self.root, HEADERFONT, 32, "FORGE", Card.CREAM, 0, PANEL_H / 2 - 24, PANEL_W, 36)
    Card.Label(self.root, CHATFONT, 20, "Gather materials, then click a card to make it. C closes.", Card.CREAM, 0, PANEL_H / 2 - 48, PANEL_W, 22)

    self.cards = {}
    for i, id in ipairs(Offered(self.owner)) do
        local level = self:GetLevel(id)
        local card = Card.Card(self.root, CardText.Describe("gear", id, level), nil, function() self.on_craft(id) end)
        local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
        card:SetPosition((column - (COLUMNS - 1) / 2) * (Card.W + Card.GAP), ((ROWS - 1) / 2 - row) * (Card.H + Card.GAP) - 28)
        card.cost = CardText.GearCost(id, level)
        self.cards[i] = card
    end
    self:ShowCosts()
    self:Show()
    self:StartUpdating()
end

function Forge:Close()
    if self.root == nil then return end
    self:StopUpdating()
    self:Hide()
    self.root:Kill()
    self.root, self.cards = nil, nil
end

function Forge:GetLevel(id)
    for _, entry in ipairs(self.owner._bastion_build or {}) do
        if entry.kind == "gear" and entry.id == id then return entry.owned end
    end
    return 0
end

-- Gold when you can pay, red when you cannot
function Forge:ShowCosts()
    for _, card in ipairs(self.cards) do
        if card.cost then
            local missing = Materials.Missing(card.cost, self.owner, 0)
            card.status:SetColour(unpack(missing and Card.RED or Card.GOLD))
        end
    end
end

function Forge:OnUpdate(dt)
    self.wait = (self.wait or 0) - dt
    if self.root and self.wait <= 0 then
        self.wait = 0.25
        self:ShowCosts()
    end
end

return Forge
