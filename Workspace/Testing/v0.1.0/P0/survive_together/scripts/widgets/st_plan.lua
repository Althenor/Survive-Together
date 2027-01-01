-- scripts/widgets/st_plan.lua
-- The skill plan in the character selection, in place of DST's wardrobe and skill tree.
-- Shows the character's passive and every weapon and powerup. Point at one to read its card, click to star it.

local Widget = require("widgets/widget")
local Image = require("widgets/image")
local Card = require("widgets/st_card")
local CardText = require("draft_card_text")
local Materials = require("materials")
local SkillPlan = require("skill_plan")
local CHARACTERS = require("defs/characters")
local WEAPON_DATA = require("defs/weapons")
local POWERUPS = require("defs/powerups")

local COLUMNS, TILE, STEP = 12, 40, 43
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

    local passive = CardText.Describe("passive", character, 0)
    if passive then
        Card.Card(self, passive):SetPosition(-(Card.W + Card.GAP) / 2, CARD_Y)
    else
        Card.Label(self, CHATFONT, 20, "No new passive yet. This character keeps the abilities from Don't Starve Together.",
            Card.CREAM, -(Card.W + Card.GAP) / 2, CARD_Y, Card.W - 20, Card.H)
    end

    self:AddRow("weapon", "Weapons: the first card", Sorted(WEAPON_DATA.WEAPONS, character, function(d) return Rarity.Rank("weapon", d.id) end), 54)
    local function ByRarity(d) return Rarity.Rank("powerup", d.id) end
    self:AddRow("powerup", "Skills: the second card", Sorted(POWERUPS, character, ByRarity), -32)
    self:AddRow("powerup", "Fortress: the third card", Sorted(POWERUPS, character, ByRarity, "fortress"), -118)
    self.summary = Card.Label(self, CHATFONT, 20, "", Card.GOLD, 0, -206, WIDTH, 48)
    self:LinkTiles()
    self:ShowSummary()
    self:ShowDetail(self.tiles[1])
    self.focus_forward = self.tiles[1].root.button
end)

function Plan:AddRow(kind, title, ids, y)
    Card.Label(self, HEADERFONT, 22, title, Card.CREAM, 0, y, WIDTH, 26)
    for i, id in ipairs(ids) do
        local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
        local tile = { kind = kind, id = id }
        local info = CardText.Describe(kind, id, 0, false)
        tile.root = Card.Button(self, TILE, TILE, info.colour, function() self:Toggle(tile) end)
        tile.root:SetPosition((column - (COLUMNS - 1) / 2) * STEP, y - 37 - row * STEP)
        Card.Icon(tile.root.button, info.icon, TILE - 4)
        tile.star = tile.root.button:AddChild(Image("images/global_redux.xml", "star_checked.tex"))
        tile.star:SetSize(22, 22)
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
        info.status = def.unlock and "Gather first: " .. Materials.Text(def.unlock) or "From level-up cards"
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
