-- scripts/widgets/st_lobby.lua
-- The character selection: only the characters this mod has made ready can be picked. They come first and in colour,
-- the others are dark. There is no random character. The texts are ours and come from manifests/characters.json.

local READY = require("defs/characters")
local WEAPONS = require("defs/weapons")
local DARK = { 0.16, 0.16, 0.18, 1 }

local M = { READY = READY }

function M.Order(characters)
    local ready, rest = {}, {}
    for _, name in ipairs(characters) do
        if READY[name] then ready[#ready + 1] = name
        elseif name ~= "random" then rest[#rest + 1] = name end
    end
    for _, name in ipairs(rest) do ready[#ready + 1] = name end
    return ready
end

-- widgets/redux/characterbutton
function M.PatchButton(button)
    local SetCharacter, focus, click = button.SetCharacter, button.ongainfocus, button.onclick
    local function Shade()
        button.st_closed = READY[button.herocharacter] == nil
        if button.st_closed then
            button.image:SetTint(unpack(DARK))
            button.head_animstate:SetMultColour(unpack(DARK))
            button.lock_img:Hide()
        end
    end
    function button:SetCharacter(...)
        SetCharacter(self, ...)
        Shade()
    end
    button.ongainfocus = function(...) if focus and not button.st_closed then focus(...) end end
    button:SetOnClick(function(...) if click and not button.st_closed then click(...) end end)
    Shade()
end

-- "* line" for each line, the way DST writes its own character texts
function M.Text(name)
    return "*" .. table.concat(READY[name].lobby_text, "\n*")
end

-- widgets/redux/characterdetailswidget, the left half of the screen. DST's starting items and sanity mean nothing here,
-- and the place of its "odds of survival" shows the weapon they start with.
function M.PatchDetails(root)
    if root == nil or root.inv == nil or root.perks == nil then return end -- not the lobby's panel
    local SetPortrait = root.SetPortrait
    root.inv:Hide()
    root.sanity_status:Hide()
    local spot = root.survivability_title:GetPosition()
    root.health_status:SetPosition(spot.x - 40, 110)
    root.hunger_status:SetPosition(spot.x + 40, 110)
    root.survivability_title:SetString("Starts with")
    function root:SetPortrait(character)
        SetPortrait(self, character)
        local def = READY[character]
        if def == nil then return end
        self.survivability:SetString(WEAPONS.WEAPONS[WEAPONS.CHARACTER_STARTERS[character]].name)
        self.perks_title:SetString(def.lobby_title)
        local w, h = self.perks_title:GetRegionSize()
        self.perks_title:SetPosition(self._perks_left + w / 2, self._perks_top)
        self.perks:SetMultilineTruncatedString(M.Text(character), 20, 375)
        w, h = self.perks:GetRegionSize()
        self.perks:SetPosition(self._perks_left + w / 2, self._perks_top - 15 - h / 2)
    end
    if root.currentcharacter then root:SetPortrait(root.currentcharacter) end
end

-- widgets/redux/characterselect: the class itself, because its list is made in the constructor
function M.PatchList(CharacterSelect)
    local Build = CharacterSelect._BuildCharactersList
    function CharacterSelect:_BuildCharactersList(...) return M.Order(Build(self, ...)) end
end

return M
