-- scripts/widgets/st_card.lua
-- The one card used everywhere: level-up choices, the Forge, and the details of what you own.

local Widget = require("widgets/widget")
local Image = require("widgets/image")
local ImageButton = require("widgets/imagebutton")
local Text = require("widgets/text")

local ATLAS, SQUARE = "images/global.xml", "square.tex"

local M = {
    W = 250, H = 178, GAP = 14,
    GOLD = { 0.98, 0.76, 0.36, 1 },
    CREAM = { 0.96, 0.95, 0.87, 1 },
    RED = { 0.90, 0.42, 0.35, 1 },
    GREY = { 0.45, 0.42, 0.38, 1 },
}

function M.Box(parent, w, h, colour, x, y)
    local box = parent:AddChild(Image(ATLAS, SQUARE))
    box:SetSize(w, h)
    box:SetTint(unpack(colour))
    box:SetPosition(x or 0, y or 0)
    box:SetClickable(false)
    return box
end

-- The largest text that still fits the box for the body of a card; about 220 letters is the most
function M.BodySize(letters) return letters > 165 and 14 or letters > 130 and 16 or letters > 105 and 18 or 20 end

function M.Label(parent, font, size, str, colour, x, y, w, h, halign, valign)
    local text = parent:AddChild(Text(font, size, str, colour))
    text:SetRegionSize(w, h)
    text:EnableWordWrap(true)
    text:SetHAlign(halign or ANCHOR_MIDDLE)
    text:SetVAlign(valign or ANCHOR_MIDDLE)
    text:SetPosition(x, y)
    text:SetClickable(false)
    return text
end

function M.Icon(parent, name, size, x, y)
    local tex = name .. ".tex"
    local icon = parent:AddChild(Image(GetInventoryItemAtlas(tex), tex))
    icon:SetSize(size, size)
    icon:SetPosition(x or 0, y or 0)
    icon:SetClickable(false)
    return icon
end

-- A flat button that lights up under the mouse. root.edge is its border; it follows changes made to edge_colour.
function M.Button(parent, w, h, edge_colour, on_click)
    local root = parent:AddChild(Widget("st_button"))
    local edge = M.Box(root, w + 6, h + 6, edge_colour)
    local button = root:AddChild(ImageButton(ATLAS, SQUARE))
    button.scale_on_focus = false -- it would undo the forced size
    button:ForceImageSize(w, h)
    button:SetImageNormalColour(0.13, 0.10, 0.08, 0.96)
    button:SetImageFocusColour(0.27, 0.20, 0.13, 0.98)
    button:SetOnClick(on_click or function() end)
    button:SetOnGainFocus(function() edge:SetTint(unpack(M.GOLD)) end)
    button:SetOnLoseFocus(function() edge:SetTint(unpack(edge_colour)) end)
    root.button, root.edge = button, edge
    return root
end

-- info comes from draft_card_text.lua. key is the optional number in the corner.
function M.Card(parent, info, key, on_click)
    local card = M.Button(parent, M.W, M.H, info.colour, on_click)
    local face = card.button
    M.Icon(face, info.icon, 60, -82, 44)
    M.Label(face, HEADERFONT, 21, info.title, M.CREAM, 36, 58, 162, 46, ANCHOR_LEFT)
    M.Label(face, CHATFONT, 18, info.tag, info.colour, 36, 25, 162, 20, ANCHOR_LEFT)
    M.Label(face, CHATFONT, M.BodySize(#info.body), info.body, M.CREAM, 0, -29, M.W - 22, 84, ANCHOR_LEFT, ANCHOR_TOP)
    card.status = M.Label(face, CHATFONT, 18, info.status, M.GOLD, 0, -77, M.W - 22, 20, ANCHOR_LEFT)
    if key then
        local x, y = -M.W / 2 + 13, M.H / 2 - 13
        M.Box(face, 26, 26, M.GOLD, x, y)
        M.Label(face, HEADERFONT, 22, key, { 0.1, 0.07, 0.05, 1 }, x, y, 26, 26)
    end
    return card
end

-- What a right-click on a card does
function M.OnRightClick(card, fn)
    local button, OnControl = card.button, card.button.OnControl
    button.OnControl = function(b, control, down)
        if control ~= CONTROL_SECONDARY then return OnControl(b, control, down) end
        -- A moment later, or the same click would also act on the world behind a card that closes
        if down then b.inst:DoTaskInTime(0, fn) end
        return true
    end
end

return M
