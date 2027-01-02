-- scripts/widgets/st_plan.lua
-- The skill plan in the character selection, in place of DST's wardrobe and skill tree.
-- Shows the character's passive, what they start with, and every weapon and powerup. Point at one to read its card, click to star it.

local Widget = require("widgets/widget")
local Image = require("widgets/image")
local Card = require("widgets/st_card")
local CardText = require("draft_card_text")
local Materials = require("materials")
local SkillPlan = require("skill_plan")
local CHARACTERS = require("defs/characters")
local FORMS = require("defs/forms")
local WEAPON_DATA = require("defs/weapons")
local ARMOUR = require("defs/equipment").ARMOUR
local POWERUPS = require("defs/powerups")

local COLUMNS, TILE, STEP = 19, 25, 27 -- as wide as the two cards; all fortress upgrades have to fit in one line
local BELOW_TITLE, AFTER_ROW = 30, 22 -- from a title to the middle of its first tiles, and from the last tiles to the next title
local START_Y, TOP = 50, 18 -- below the two cards: what the character starts with, then the first title
local WIDTH = 2 * Card.W + Card.GAP
local CARD_Y = 160
local Rarity = require("rarity")

-- Leaves out what belongs to another character or another row
local function Sorted(defs, character, rank, group)
    local ids = {}
    for id, def in pairs(defs) do
        if (def.only == nil or def.only == character) and def.group == group then ids[#ids + 1] = id end
    end
    table.sort(ids, function(a, b)
        local ra, rb = rank(defs[a]), rank(defs[b])
        if ra ~= rb then return ra < rb end
        return defs[a].name < defs[b].name
    end)
    return ids
end

local Plan = Class(Widget, function(self, character)
    Widget._ctor(self, "SurviveTogetherPlan")
    self.character = character
    self.tiles = {}

    self:ShowTrait(1)
    self:ShowStart()

    local function ByRarity(d) return Rarity.Rank("powerup", d.id) end
    local y = TOP
    y = self:AddRow("weapon", "Weapons: the first card", Sorted(WEAPON_DATA.WEAPONS, character, function(d) return Rarity.Rank("weapon", d.id) end), y)
    y = self:AddRow("powerup", "Skills: the second card", Sorted(POWERUPS, character, ByRarity), y)
    self.bottom = self:AddRow("powerup", "Fortress: the third card", Sorted(POWERUPS, character, ByRarity, "fortress"), y) + AFTER_ROW
    self.summary = Card.Label(self, CHATFONT, 20, "", Card.GOLD, 0, self.bottom - 24, WIDTH, 24)
    self:LinkTiles()
    self:ShowSummary()
    local first = self.tiles[1]
    for _, tile in ipairs(self.tiles) do if tile.id == WEAPON_DATA.CHARACTER_STARTERS[character] then first = tile end end
    self:ShowDetail(first)
    self.focus_forward = first.root.button -- whatever has the focus shows its card
end)

-- The default traits of the character. Wolfgang has two: click the card to read the other one.
function Plan:ShowTrait(n)
    if self.trait then self.trait:Kill() end
    local traits = { self.character }
    for id, def in pairs(FORMS) do if def.who == self.character then traits[#traits + 1] = id end end
    local info = CardText.Describe("passive", traits[n], 0)
    if info then
        local other = n % #traits + 1
        if other ~= n then info.status = "Click: your other trait, " .. CardText.Describe("passive", traits[other], 0).title end
        self.trait = Card.Card(self, info, nil, function() if other ~= n then self:ShowTrait(other) end end)
        self.trait:SetPosition(-(Card.W + Card.GAP) / 2, CARD_Y)
    else
        self.trait = Card.Label(self, CHATFONT, 20, "No new passive yet. This character keeps the abilities from Don't Starve Together.",
            Card.CREAM, -(Card.W + Card.GAP) / 2, CARD_Y, Card.W - 20, Card.H)
    end
end

-- One line with the starting weapon, and the armour if there is any
function Plan:ShowStart()
    local weapon = WEAPON_DATA.WEAPONS[WEAPON_DATA.CHARACTER_STARTERS[self.character]]
    local icons, names = {}, {}
    if weapon then icons[1], names[1] = weapon.icon, weapon.name end
    for _, id in ipairs(CHARACTERS[self.character] and CHARACTERS[self.character].outfit or {}) do
        icons[#icons + 1], names[#names + 1] = id, ARMOUR[id].name
    end
    local left, size = -WIDTH / 2, 32
    Card.Box(self, WIDTH, size + 4, { 0.13, 0.10, 0.08, 0.96 }, 0, START_Y)
    Card.Label(self, HEADERFONT, 20, "You start with", Card.GOLD, left + 62, START_Y, 112, 26)
    left = left + 122
    for i, icon in ipairs(icons) do Card.Icon(self, icon, size, left + size / 2 + (i - 1) * (size + 4), START_Y) end
    left = left + #icons * (size + 4) + 6
    self.start = Card.Label(self, CHATFONT, 20, table.concat(names, ", "), Card.CREAM, (left + WIDTH / 2) / 2, START_Y, WIDTH / 2 - left, 26, ANCHOR_LEFT)
end

-- A title and as many lines of tiles as it takes. Returns where the next title goes.
function Plan:AddRow(kind, title, ids, y)
    Card.Label(self, HEADERFONT, 22, title, Card.CREAM, 0, y, WIDTH, 26)
    for i, id in ipairs(ids) do
        local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
        local tile = { kind = kind, id = id }
        local info = CardText.Describe(kind, id, 0, false)
        tile.root = Card.Button(self, TILE, TILE, info.colour, function() self:Toggle(tile) end)
        tile.root:SetPosition((column - (COLUMNS - 1) / 2) * STEP, y - BELOW_TITLE - row * STEP)
        Card.Icon(tile.root.button, info.icon, TILE - 4)
        tile.star = tile.root.button:AddChild(Image("images/global_redux.xml", "star_checked.tex"))
        tile.star:SetSize(19, 19)
        tile.star:SetPosition(TILE / 2 - 5, TILE / 2 - 5)
        tile.star:SetClickable(false)
        local OnFocus = tile.root.button.ongainfocusfn
        tile.root.button:SetOnGainFocus(function()
            OnFocus()
            self:ShowDetail(tile)
        end)
        tile.x, tile.y = column, #self.tiles > 0 and y - row or y
        self.tiles[#self.tiles + 1] = tile
        self:ShowStar(tile)
    end
    return y - BELOW_TITLE - math.floor((#ids - 1) / COLUMNS) * STEP - TILE / 2 - AFTER_ROW
end

-- Lets a controller move between the tiles
function Plan:LinkTiles()
    for i, tile in ipairs(self.tiles) do
        local above, below
        for j, other in ipairs(self.tiles) do
            if other.y == tile.y and other.x == tile.x + 1 then
                tile.root.button:SetFocusChangeDir(MOVE_RIGHT, other.root.button)
                other.root.button:SetFocusChangeDir(MOVE_LEFT, tile.root.button)
            end
            if other.x <= tile.x and j < i and other.y > tile.y then above = other end
            if other.x <= tile.x and j > i and other.y < tile.y and (below == nil or other.y == below.y) then below = other end
        end
        if above then tile.root.button:SetFocusChangeDir(MOVE_UP, above.root.button) end
        if below then tile.root.button:SetFocusChangeDir(MOVE_DOWN, below.root.button) end
    end
end

function Plan:Toggle(tile)
    SkillPlan.Toggle(self.character, tile.id)
    self:ShowStar(tile)
    self:ShowSummary()
    self:ShowDetail(tile)
    TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
end

function Plan:ShowStar(tile)
    if SkillPlan.Get(self.character)[tile.id] then tile.star:Show() else tile.star:Hide() end
end

function Plan:ShowSummary()
    local n = 0
    for _, tile in ipairs(self.tiles) do
        if SkillPlan.Get(self.character)[tile.id] then n = n + 1 end
    end
    self.summary:SetString(n == 0 and "Click the skills you want. They get a star when they come up as cards."
        or string.format("%d on your plan. They get a star when they come up as cards.", n))
end

-- The big card at the top right
function Plan:ShowDetail(tile)
    if self.detail then self.detail:Kill() end
    local info = CardText.Describe(tile.kind, tile.id, 0, false)
    local def = POWERUPS[tile.id]
    if tile.kind == "weapon" then
        info.status = WEAPON_DATA.CHARACTER_STARTERS[self.character] == tile.id and "You start with this" or "From level-up cards"
    else
        info.status = def.unlock and "Gather first: " .. Materials.Text(def.unlock) or def.after and "First you need: " .. POWERUPS[def.after].name or "From level-up cards"
    end
    self.detail = Card.Card(self, info)
    self.detail:SetPosition((Card.W + Card.GAP) / 2, CARD_Y)
end

-- The look each character plays in: the one from defs/characters.lua if the player owns it, otherwise the plain one
local function DefaultSkins(character)
    local skin = CHARACTERS[character] and CHARACTERS[character].skin
    if skin and (TheInventory:HasSupportForOfflineSkins() or TheNet:IsOnlineMode()) then
        for _, look in ipairs({ skin, skin .. "p" }) do -- DST sells some looks twice, the second with a "p"
            if TheInventory:CheckOwnership(look) then return { base = look } end
        end
    end
    return { base = character .. "_none" }
end

-- Replaces the whole right side of DST's loadout panel (widgets/redux/loadoutselect.lua): no wardrobe, only the plan.
-- The skins the player saved for normal worlds are neither used nor changed.
function Plan.Attach(loadout)
    loadout.can_show_skilltree = false
    loadout.switch_context_button:Hide()
    local character = loadout.currentcharacter
    if ThePlayer or character == nil or character == "random" then return end -- the wardrobe inside a world

    for _, part in ipairs({ loadout.loadout_root.wardrobe_root, loadout.bg_group or false, loadout.portraitbutton or false }) do
        if part then part:Hide() end
    end
    loadout.selected_skins = DefaultSkins(character)
    loadout.preview_skins = shallowcopy(loadout.selected_skins)
    loadout:_ApplySkins(loadout.preview_skins, true)

    loadout.SetDefaultMenuOption = function() end
    loadout._SaveLoadout = function() end
    loadout.SwitchContext = function() end
    loadout.OnControl = Widget.OnControl -- without the shortcuts to presets and views
    loadout.GetHelpText = function() return "" end

    loadout.st_plan = loadout.loadout_root:AddChild(Plan(character))
    loadout.st_plan:SetScale(0.93)
    loadout.st_plan:SetPosition(378, 0)
    loadout.currentContext = "skills"
    loadout.focus_forward = loadout.st_plan
    loadout.inst:DoTaskInTime(0, function() -- the panel gets its parent after this
        if loadout.parent and loadout.parent.ChangeTitle then loadout.parent:ChangeTitle("Skill plan") end
    end)
end

return Plan
