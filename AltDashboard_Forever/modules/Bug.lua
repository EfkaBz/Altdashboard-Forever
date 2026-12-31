-- Alt Dashboard (Forever): "Bug" button. The game can't open links, so the Discord invite is shown
-- selected, ready for Ctrl+C.
local _, ns = ...
local S = ns.Skin

local DISCORD = "https://discord.gg/SdFjskmcKp"

local TEXTS = {
  enUS = { bug = "Bug", report = "Report a bug", copy = "Copy the link of the Discord server",
    hint = "Report a bug on Discord: press Ctrl+C to copy the link." },
  frFR = { bug = "Bug", report = "Signaler un bug", copy = "Copier le lien du serveur Discord",
    hint = "Signalez un bug sur Discord : Ctrl+C pour copier le lien." },
}
local ALIASES = { enGB = "enUS", esMX = "esES", ptPT = "ptBR" }

-- the addon's language; for a text drawn in the game's own fonts (popup, tooltip), the client's
-- when the chosen one needs an alphabet those fonts may not have
local OWN_ALPHABET = { ruRU = true, koKR = true, zhCN = true, zhTW = true }
local function text(key, gameFont)
  local lang = ns.IS_FRENCH and "frFR" or "enUS"
  lang = ALIASES[lang] or lang
  local client = ALIASES[GetLocale()] or GetLocale()
  if gameFont and OWN_ALPHABET[lang] and lang ~= client then lang = client end
  return (TEXTS[lang] or TEXTS.enUS)[key]
end

-- typing can't change the link
local function keepLink(box)
  if box:GetText() ~= DISCORD then
    box:SetText(DISCORD)
    box:HighlightText()
  end
end

StaticPopupDialogs.ALTDASHBOARDFOREVER_BUG = {
  text = "", button1 = CLOSE,
  hasEditBox = true, editBoxWidth = 260,
  OnShow = function(self)
    local box = self.editBox or self.EditBox or (self.GetEditBox and self:GetEditBox())
    box:SetText(DISCORD)
    box:HighlightText()
    box:SetFocus()
  end,
  EditBoxOnTextChanged = keepLink,
  EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

-- default theme: a small card of the addon
local card
local function createCard()
  local f = CreateFrame("Frame", "AltDashboardForeverBug", UIParent)
  card = f
  f:SetSize(430, 132)
  f:SetPoint("CENTER", 0, 120)
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:SetFrameLevel(50)
  f:EnableMouse(true)
  local C = S.C
  S.Shadow(f, 16, 0.6)
  S.Rounded(f, 12)
  local hint = S.Text(f, 12, "text")
  local well = CreateFrame("Frame", nil, f)
  well:SetHeight(28)
  S.Rounded(well, 6, C.well, C.well, C.trim)
  local function close() S.FadeTo(f, 0, 0.12, function() f:Hide(); f:SetAlpha(1) end) end
  local button = S.Button(f, CLOSE, 110, 24, close, true)
  tinsert(UISpecialFrames, "AltDashboardForeverBug")

  hint:SetPoint("TOPLEFT", 16, -14)
  hint:SetPoint("TOPRIGHT", -16, -14)
  hint:SetHeight(30)
  hint:SetJustifyH("CENTER")
  hint:SetWordWrap(true)
  hint:SetText(text("hint"))
  well:SetPoint("TOPLEFT", 16, -50)
  well:SetPoint("TOPRIGHT", -16, -50)

  local box = CreateFrame("EditBox", nil, well)
  f.box = box
  box:SetPoint("TOPLEFT", 10, 0)
  box:SetPoint("BOTTOMRIGHT", -10, 0)
  box:SetAutoFocus(false)
  box:SetFontObject(hint:GetFontObject())
  box:SetTextColor(C.gold[1], C.gold[2], C.gold[3])
  box:SetJustifyH("CENTER")
  box:SetScript("OnTextChanged", keepLink)
  box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
  box:SetScript("OnMouseUp", function(self) self:SetFocus(); self:HighlightText() end)
  box:SetScript("OnEscapePressed", close)
  box:SetScript("OnEnterPressed", close)
  button:SetPoint("BOTTOM", 0, 14)
  f:HookScript("OnHide", function() box:ClearFocus() end)
  f:Hide()
end

function ns.ReportBug()
  if not S.BLIZZARD then
    if not card then createCard() end
    card:Hide()
    card:SetAlpha(0)
    card:Show()
    S.FadeTo(card, 1, 0.16)
    card.box:SetText(DISCORD)
    card.box:SetFocus()
    card.box:HighlightText()
    return
  end
  StaticPopupDialogs.ALTDASHBOARDFOREVER_BUG.text = text("hint", true)
  StaticPopup_Show("ALTDASHBOARDFOREVER_BUG")
end

-- small button of the title row
function ns.BugButton(parent)
  local b = S.Button(parent, text("bug", S.BLIZZARD), 48, S.BLIZZARD and 22 or 24, function() ns.ReportBug() end)
  b:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine(text("report", true), 1, 1, 1)
    GameTooltip:AddLine(text("copy", true), 1, 0.82, 0)
    GameTooltip:Show()
  end)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  return b
end
