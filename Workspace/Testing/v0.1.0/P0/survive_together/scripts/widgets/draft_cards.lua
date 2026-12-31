-- scripts/widgets/draft_cards.lua
-- Level-up draft: three cards above the inventory bar. Pick with 1/2/3 or a click.
-- Opens and closes on the owner's "bastion_draft_updated" event; the server decides when time is up.

local Widget = require("widgets/widget")
local Image = require("widgets/image")
local ImageButton = require("widgets/imagebutton")
local Text = require("widgets/text")
local CardText = require("draft_card_text")

local ATLAS, SQUARE = "images/global.xml", "square.tex"
local CARD_W, CARD_H, GAP = 250, 178, 14
local BAR_W, BAR_H = 3 * CARD_W + 2 * GAP, 6
local CENTRE_Y = 190

local GOLD = { 0.98, 0.76, 0.36, 1 }
local CREAM = { 0.96, 0.95, 0.87, 1 }

local function Box(parent, w, h, colour, x, y)
    local box = parent:AddChild(Image(ATLAS, SQUARE))
    box:SetSize(w, h)
    box:SetTint(unpack(colour))
    box:SetPosition(x or 0, y or 0)
    box:SetClickable(false)
    return box
end

local function Label(parent, font, size, str, colour, x, y, w, h, halign, valign)
    local text = parent:AddChild(Text(font, size, str, colour))
    text:SetRegionSize(w, h)
    text:EnableWordWrap(true)
    text:SetHAlign(halign or ANCHOR_MIDDLE)
    text:SetVAlign(valign or ANCHOR_MIDDLE)
    text:SetPosition(x, y)
    text:SetClickable(false)
    return text
end

local DraftCards = Class(Widget, function(self, owner, on_pick)
    Widget._ctor(self, "DraftCards")
    self.owner = owner
    self.on_pick = on_pick
    self.time_left, self.time_total = 0, 1
    self:SetPosition(0, CENTRE_Y)
    self:Hide()
    self.inst:ListenForEvent("bastion_draft_updated", function(_, data)
        if data.is_open then
            self:Open(data.choices, data.timeout)
        else
            self:Close()
        end
    end, owner)
end)

function DraftCards:MakeCard(index, choice)
    local info = CardText.Describe(choice.kind, choice.id, choice.owned, choice.slots_full)
    if info == nil then return end

    local card = self.root:AddChild(Widget("draft_card"))
    local edge = Box(card, CARD_W + 6, CARD_H + 6, info.colour)

    local button = card:AddChild(ImageButton(ATLAS, SQUARE))
    button.scale_on_focus = false -- it would undo the forced size
    button:ForceImageSize(CARD_W, CARD_H)
    button:SetImageNormalColour(0.13, 0.10, 0.08, 0.96)
    button:SetImageFocusColour(0.27, 0.20, 0.13, 0.98)
    button:SetOnClick(function() self.on_pick(index) end)
    button:SetOnGainFocus(function() edge:SetTint(unpack(GOLD)) end)
    button:SetOnLoseFocus(function() edge:SetTint(unpack(info.colour)) end)

    local tex = info.icon .. ".tex"
    local icon = button:AddChild(Image(GetInventoryItemAtlas(tex), tex))
    icon:SetSize(60, 60)
    icon:SetPosition(-82, 44)
    icon:SetClickable(false)

    Label(button, HEADERFONT, 21, info.title, CREAM, 36, 58, 162, 46, ANCHOR_LEFT)
    Label(button, CHATFONT, 18, info.tag, info.colour, 36, 25, 162, 20, ANCHOR_LEFT)
    Label(button, CHATFONT, 20, info.body, CREAM, 0, -29, CARD_W - 22, 84, ANCHOR_LEFT, ANCHOR_TOP)
    Label(button, CHATFONT, 18, info.status, GOLD, 0, -77, CARD_W - 22, 20, ANCHOR_LEFT)

    Box(button, 26, 26, GOLD, -CARD_W / 2 + 13, CARD_H / 2 - 13)
    Label(button, HEADERFONT, 22, tostring(index), { 0.1, 0.07, 0.05, 1 }, -CARD_W / 2 + 13, CARD_H / 2 - 13, 26, 26)
    return card
end

function DraftCards:Open(choices, timeout)
    self:Close()
    self.root = self:AddChild(Widget("draft_root"))
    for i, choice in ipairs(choices) do
        local card = self:MakeCard(i, choice)
        if card then
            card:SetPosition((i - (#choices + 1) / 2) * (CARD_W + GAP), 0)
        end
    end
    self.header = Label(self.root, HEADERFONT, 28, "", CREAM, 0, CARD_H / 2 + 36, BAR_W, 34)
    self.bar = Box(self.root, BAR_W, BAR_H, GOLD, 0, CARD_H / 2 + 13)

    self.time_total = math.max(0.1, timeout or 5)
    self.time_left = self.time_total
    self:ShowTime()
    self:Show()
    self:StartUpdating()
    TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/research_available")
end

function DraftCards:Close()
    if self.root == nil then return end
    self:StopUpdating()
    self:Hide()
    self.root:Kill()
    self.root, self.header, self.bar = nil, nil, nil
end

function DraftCards:ShowTime()
    self.header:SetString(string.format("LEVEL UP! Press 1, 2, 3 or click a card (%d)", math.ceil(self.time_left)))
    self.bar:SetSize(math.max(1, BAR_W * self.time_left / self.time_total), BAR_H)
end

function DraftCards:OnUpdate(dt)
    if self.root == nil or TheNet:IsServerPaused() then return end
    self.time_left = math.max(0, self.time_left - dt)
    self:ShowTime()
end

return DraftCards
