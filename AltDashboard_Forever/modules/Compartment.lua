-- Alt Dashboard (Forever): entry in the game's addon menu (button at the top right of the minimap),
-- there even when the minimap button is hidden
local _, ns = ...
local L = ns.L

function ns.InitCompartment()
  if not (AddonCompartmentFrame and AddonCompartmentFrame.RegisterAddon) then return end
  AddonCompartmentFrame:RegisterAddon({
    text = "Alt Dashboard (Forever)",
    icon = ns.ADDON_ICON,
    notCheckable = true,
    registerForAnyClick = true,
    -- the mouse button is in the menu's input data (5th argument on the older drop-down menu)
    func = function(_, input, _, _, mouseButton)
      local button = type(input) == "table" and input.buttonName or mouseButton
      if button == "RightButton" then ns.SetMiniShown(not ns.db.miniShown) else ns.ToggleDashboard() end
    end,
    funcOnEnter = function(entry)
      GameTooltip:SetOwner(entry, "ANCHOR_LEFT")
      GameTooltip:AddLine("Alt Dashboard (Forever)")
      GameTooltip:AddLine(L["Left-click: open the dashboard"], 0.5, 1, 0.5)
      GameTooltip:AddLine(L["Right-click: compact window"], 0.5, 1, 0.5)
      GameTooltip:Show()
    end,
    funcOnLeave = function() GameTooltip:Hide() end,
  })
end
