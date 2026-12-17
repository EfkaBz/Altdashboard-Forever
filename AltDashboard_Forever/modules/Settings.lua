-- Alt Dashboard (Forever): page in the game's options (Esc > Options > AddOns), opens the dashboard
local ADDON, ns = ...
local L = ns.L
local S = ns.Skin
local C = S.C

-- gamepad interface: HideUIPanel from addon code taints the gamepad manager
local function gamepadUI()
  return InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()
end

local function closeGameSettings()
  if gamepadUI() then return end
  if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
  if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then HideUIPanel(InterfaceOptionsFrame) end
  if GameMenuFrame and GameMenuFrame:IsShown() then HideUIPanel(GameMenuFrame) end
end

local function openDashboard()
  closeGameSettings()
  ns.ToggleDashboard(ns.db.tab or "overview") -- with a tab: always opens, never closes
end

local function build(panel)
  local icon = S.Icon(panel, 40, ns.ADDON_ICON)
  icon.tex:SetTexCoord(0, 1, 0, 1)
  icon:SetBorderColor(S.Color(C.gold, 0.7))
  icon:SetPoint("TOPLEFT", 16, -16)
  local title = S.Text(panel, 18, "gold")
  title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 12, -2)
  title:SetText("Alt Dashboard (Forever)")
  local version = S.Text(panel, 12, "muted")
  version:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
  local getMeta = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
  version:SetText("v" .. (getMeta(ADDON, "Version") or "?"))

  local hint = S.Text(panel, 13, "text")
  hint:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -18)
  hint:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
  hint:SetText(L["All settings are in the addon window. You can also open it with /alts."])

  local open = S.Button(panel, L["Open the dashboard"], 220, 28, openDashboard, true)
  open:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -14)
end

local panel = CreateFrame("Frame")
panel.name = "Alt Dashboard (Forever)"
panel:Hide() -- the options window shows it
panel:SetScript("OnShow", function(self)
  if not self.built then self.built = true; build(self) end -- built late: theme and language are loaded
end)
if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
  Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(panel, panel.name))
elseif InterfaceOptions_AddCategory then
  InterfaceOptions_AddCategory(panel)
end
