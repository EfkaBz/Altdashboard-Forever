-- Alt Dashboard (Forever): "Blizzard Forever" theme, the look of the first versions
-- (spellbook window with portrait and parchment, game buttons, check boxes, scroll bars and drop-downs).
-- Chosen in the window footer; applied at ADDON_LOADED (a reload switches theme), it replaces the
-- skin constructors so every page keeps working with the same calls.
local _, ns = ...
local S = ns.Skin
local C = S.C
local WHITE = S.WHITE

-- dark brown ink for text written on the parchment
S.INK = { 0.1, 0.05, 0.01, 1 }

local PALETTE = {
  text   = { 1, 1, 1, 1 },
  muted  = { 0.78, 0.76, 0.70, 1 },
  dim    = { 0.5, 0.5, 0.5, 1 },
  gold   = { 1, 0.82, 0, 1 },
  goldHi = { 1, 0.93, 0.55, 1 },
  trim   = { 0.6, 0.5, 0.2, 0.8 },
  ring   = { 0.9, 0.75, 0.3, 1 },
  accent = { 1, 0.82, 0, 1 },
  head   = { 1, 0.82, 0, 0.12 },
  good   = { 0.25, 1, 0.25, 1 },
  warn   = { 1, 0.6, 0.1, 1 },
  bad    = { 1, 0.3, 0.3, 1 },
}

local count = 0
local function uniqueName(kind)
  count = count + 1
  return "AltDashboardForever" .. kind .. count
end

local function ink(fs)
  fs:SetTextColor(S.Color(S.INK))
  fs:SetShadowOffset(0, 0)
  return fs
end
S.Ink = ink

local function addBackdrop(f, def)
  if not f.SetBackdrop and BackdropTemplateMixin then
    Mixin(f, BackdropTemplateMixin)
    f:HookScript("OnSizeChanged", f.OnBackdropSizeChanged)
  end
  if f.SetBackdrop then f:SetBackdrop(def) end
end

local TOOLTIP_BACKDROP = {
  bgFile = WHITE,
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  edgeSize = 12,
  insets = { left = 3, right = 3, top = 3, bottom = 3 },
}

local DIALOG_BACKDROP = {
  bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
  edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
  tile = true, tileSize = 32, edgeSize = 24,
  insets = { left = 6, right = 6, top = 6, bottom = 6 },
}

-- Window pieces ------------------------------------------------------------
local function atlasExists(name)
  return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) ~= nil
end

-- parchment: the spellbook atlas when the client has it, else the classic spellbook pages
local function parchment(f)
  local left = f:CreateTexture(nil, "BACKGROUND", nil, 2)
  local right = f:CreateTexture(nil, "BACKGROUND", nil, 2)
  left:SetPoint("TOPLEFT", 6, -62)
  left:SetPoint("BOTTOMRIGHT", f, "BOTTOM", 0, 6)
  right:SetPoint("TOPLEFT", f, "TOP", 0, -62)
  right:SetPoint("BOTTOMRIGHT", -6, 6)
  if atlasExists("spellbook-background-evergreen-left") then
    left:SetAtlas("spellbook-background-evergreen-left")
    right:SetAtlas("spellbook-background-evergreen-right")
  else
    left:SetTexture("Interface\\Spellbook\\Spellbook-Page-1")
    left:SetTexCoord(0, 0.86, 0, 0.9)
    right:SetTexture("Interface\\Spellbook\\Spellbook-Page-2")
    right:SetTexCoord(0, 0.86, 0, 0.9)
  end
end

local function setPortrait(f)
  local tex = (f.PortraitContainer and f.PortraitContainer.portrait) or f.portrait
  if not tex then
    tex = f:CreateTexture(nil, "OVERLAY")
    tex:SetSize(58, 58)
    tex:SetPoint("TOPLEFT", -5, 7)
  end
  tex:SetTexture(ns.ADDON_ICON)
  if tex.SetMask then pcall(tex.SetMask, tex, "Interface\\CharacterFrame\\TempPortraitAlphaMask") end
end

function S.WindowTitle(f, text)
  if f.SetTitle then f:SetTitle(text) return end
  local t = f.TitleText or (f.TitleContainer and f.TitleContainer.TitleText)
  if not t then
    t = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    t:SetPoint("TOP", 0, -5)
  end
  t:SetText(text)
end

-- Constructors -------------------------------------------------------------
local B = {}

-- big windows: spellbook frame (portrait, metal border, parchment); small ones: dark tooltip box
function B.Window(name, parent, width, height)
  local f
  if width >= 500 then
    local ok, frame = pcall(CreateFrame, "Frame", name, parent or UIParent, "PortraitFrameTemplate")
    if ok then
      f = frame
    else
      f = CreateFrame("Frame", name, parent or UIParent, "BackdropTemplate")
      f:SetBackdrop(DIALOG_BACKDROP)
    end
    if not f.CloseButton then
      f.CloseButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
      f.CloseButton:SetPoint("TOPRIGHT", -4, -4)
    end
    setPortrait(f)
    parchment(f)
    f.spellbook = true
  else
    f = CreateFrame("Frame", name, parent or UIParent, "BackdropTemplate")
    f:SetBackdrop(TOOLTIP_BACKDROP)
    f:SetBackdropColor(0.04, 0.03, 0.02, 0.92)
    f:SetBackdropBorderColor(0.8, 0.65, 0.2, 0.9)
  end
  f:SetSize(width, height)
  f:EnableMouse(true)
  f:SetClampedToScreen(true)
  f:HookScript("OnShow", function(self) S.AnimateOpen(self, self.openDX, self.openDY) end)
  return f
end

-- dark box with the tooltip border (lists, cards, menus, dialogs)
function B.Rounded(f, _, _, _, border)
  addBackdrop(f, TOOLTIP_BACKDROP)
  f:SetBackdropColor(0.04, 0.03, 0.02, 0.92)
  f.borders = {}
  f.SetBorderColor = function(self, r, g, b, a) self:SetBackdropBorderColor(r, g, b, a or 1) end
  f.borderBase = border or C.trim
  f:SetBorderColor(S.Color(f.borderBase))
  return f
end

function B.Shadow(f) return f end
function B.EdgeGlow() end

function B.Rule(parent)
  local holder = CreateFrame("Frame", nil, parent)
  holder:SetHeight(1)
  local t = holder:CreateTexture(nil, "ARTWORK")
  t:SetAllPoints()
  t:SetColorTexture(1, 0.82, 0, 0.4)
  return holder
end

function B.RowHighlight(row)
  local hl = CreateFrame("Frame", nil, row)
  hl:SetAllPoints()
  hl:SetFrameLevel(row:GetFrameLevel())
  local t = hl:CreateTexture(nil, "BACKGROUND", nil, 1)
  t:SetAllPoints()
  t:SetColorTexture(1, 1, 1, 0.08)
  S.HoverFade(row, hl)
  return hl
end

function B.CloseButton(parent, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelCloseButton")
  b:SetSize(26, 26)
  b:SetScript("OnClick", onClick or function() S.Close(parent) end)
  return b
end

function B.Button(parent, text, width, height, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(width or 120, height or 24)
  b:SetText((text and text ~= "") and text or " ")
  b.text = b.Text or b:GetFontString()
  b:SetText(text or "")
  b:SetScript("OnClick", onClick)
  return b
end

-- spellbook page buttons (pagers)
function B.ArrowButton(parent, dir, onClick)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(22, 22)
  local tex = dir == "left" and "Interface\\Buttons\\UI-SpellbookIcon-PrevPage" or "Interface\\Buttons\\UI-SpellbookIcon-NextPage"
  b:SetNormalTexture(tex .. "-Up")
  b:SetPushedTexture(tex .. "-Down")
  b:SetDisabledTexture(tex .. "-Disabled")
  b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
  b:SetScript("OnClick", onClick)
  return b
end

-- the game's sort arrow
function B.Chevron(parent, size)
  local f = CreateFrame("Frame", nil, parent)
  size = (size or 8) + 2
  f:SetSize(size * 0.75, size)
  local t = f:CreateTexture(nil, "OVERLAY")
  t:SetAllPoints()
  t:SetTexture("Interface\\Buttons\\UI-SortArrow")
  function f:Point(dir)
    if dir == "up" then t:SetTexCoord(0, 0.5625, 1, 0) else t:SetTexCoord(0, 0.5625, 0, 1) end
  end
  function f:SetColor(c) t:SetVertexColor(S.Color(c)) end
  f:Point("down")
  return f
end

-- game check box; the label is written in ink (it sits on the parchment)
function B.Check(parent, label)
  local c = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  c:SetSize(24, 24)
  if label then
    c.text = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    c.text:SetPoint("LEFT", c, "RIGHT", 2, 0)
    c.text:SetText(label)
    ink(c.text)
    c:SetHitRectInsets(0, -(c.text:GetStringWidth() + 6), 0, 0)
  end
  return c
end

function B.EditBox(parent, width, _, placeholder)
  local e = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
  e:SetSize(width - 6, 20)
  e:SetAutoFocus(false)
  e.placeholder = e:CreateFontString(nil, "ARTWORK", "GameFontDisable")
  e.placeholder:SetPoint("LEFT", 2, 0)
  e.placeholder:SetText(placeholder or "")
  local function update() e.placeholder:SetShown((e:GetText() or "") == "" and not e:HasFocus()) end
  e:HookScript("OnTextChanged", update)
  e:HookScript("OnEditFocusGained", update)
  e:HookScript("OnEditFocusLost", update)
  e:SetScript("OnEscapePressed", e.ClearFocus)
  e:SetScript("OnEnterPressed", e.ClearFocus)
  return e
end

-- the game's drop-down menu; options = { {value, text} }
function B.Dropdown(parent, options, width, getValue, onSelect)
  local name = uniqueName("DropDown")
  local dd = CreateFrame("Frame", name, parent, "UIDropDownMenuTemplate")
  UIDropDownMenu_SetWidth(dd, width - 24)
  local function refresh()
    local v = getValue()
    for _, o in ipairs(options) do if o[1] == v then UIDropDownMenu_SetText(dd, o[2]) end end
  end
  UIDropDownMenu_Initialize(dd, function(_, level)
    local v = getValue()
    for _, o in ipairs(options) do
      local info = UIDropDownMenu_CreateInfo()
      info.text, info.value, info.checked = o[2], o[1], o[1] == v
      info.func = function()
        CloseDropDownMenus()
        onSelect(o[1])
        refresh()
      end
      UIDropDownMenu_AddButton(info, level)
    end
  end)
  dd.hoverTarget = dd.Button or _G[name .. "Button"]
  dd.Refresh = refresh
  refresh()
  return dd
end

-- game scroll frame; its bar is pulled into the panel margin
function B.Scroll(parent)
  local name = uniqueName("Scroll")
  local sf = CreateFrame("ScrollFrame", name, parent, "UIPanelScrollFrameTemplate")
  sf.scrollBarHideable = true
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(1, 1)
  sf:SetScrollChild(content)
  local bar = sf.ScrollBar or _G[name .. "ScrollBar"]
  if bar then
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", sf, "TOPRIGHT", -3, -16)
    bar:SetPoint("BOTTOMLEFT", sf, "BOTTOMRIGHT", -3, 16)
  end
  sf.bar = bar
  return sf, content
end

function ns.ApplyBlizzardTheme()
  S.BLIZZARD = true
  for k, v in pairs(PALETTE) do C[k] = v end
  for k, fn in pairs(B) do S[k] = fn end
end
