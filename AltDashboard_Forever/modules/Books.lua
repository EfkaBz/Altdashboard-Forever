-- Alt Dashboard (Forever): Books tab (the WoW Forever library books of each character, read from
-- Books on map Forever: one line per book, one column per character), and a card at the bottom
-- that opens Books on map, or tells where to find it
local _, ns = ...
local L = ns.L
local UI = ns.UI
local S = ns.Skin
local C = S.C

local page = { key = "books", label = "Books" }
local BOOKS_ADDON = "Books_on_map_Forever"
local BOOKS_ICON = "Interface\\AddOns\\" .. BOOKS_ADDON .. "\\adds\\icon"
local CARD_H = 52

local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
local function state()
  if isLoaded(BOOKS_ADDON) and BooksOnMapForever then return "loaded" end
  if isLoaded(BOOKS_ADDON) then return "old" end -- a version without the API
  local exists = C_AddOns and C_AddOns.DoesAddOnExist and C_AddOns.DoesAddOnExist(BOOKS_ADDON)
  if exists == nil and GetAddOnInfo then exists = GetAddOnInfo(BOOKS_ADDON) ~= nil end
  return exists and "installed" or "missing"
end

-- Matching our characters (keyed by GUID) with Books on map's (keyed by "Name-Realm") ------------
local function norm(s) return s and s ~= "" and s:gsub("[%s%-']", ""):lower() or nil end

-- [our key] = Books on map entry, rebuilt at each refresh
local matched = {}
local function matchChars()
  wipe(matched)
  local api = BooksOnMapForever
  if not api then return end
  local list = api.GetCharacters()
  for _, c in pairs(ns.db.chars) do
    local key, found = c.key, nil
    for _, bc in pairs(list) do
      if bc.guid and bc.guid == key then found = bc break end
      -- entries saved before the GUID was known: same name, and same realm when both tell it
      if not bc.guid and not found and bc.name == c.name then
        local r1, r2 = norm(bc.realm), norm(c.realm)
        if not r1 or not r2 or r1 == r2 then found = bc end
      end
    end
    if key then matched[key] = found end
  end
end

local function countBooks(bc, books)
  local n = 0
  for _, b in ipairs(books) do if bc.books and bc.books[b.key] then n = n + 1 end end
  return n
end

-- Grid lines ---------------------------------------------------------------
local CHECK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:15|t"
local UNKNOWN = "|cff505050?|r"
local MISSING = "|cff6a3a3a-|r"

local function notTracked()
  GameTooltip:AddLine(L["Not tracked yet: log in once with this character."], 0.6, 0.6, 0.6, true)
end

local function progressEntry(books)
  return {
    label = "|cffffd100" .. L["Books collected"] .. "|r",
    icon = BOOKS_ICON,
    highlight = true,
    cell = function(c)
      local bc = matched[c.key]
      if not bc then return UNKNOWN end
      local n = countBooks(bc, books)
      local col = n >= #books and "|cff6ccb8a" or n > 0 and "|cffd8b46a" or "|cff8392a8"
      return col .. n .. "|r |cff8392a8/ " .. #books .. "|r"
    end,
    tip = function(c)
      GameTooltip:AddLine(ns.ColoredName(c))
      local bc = matched[c.key]
      if not bc then return notTracked() end
      GameTooltip:AddLine(L["%d / %d library books"]:format(countBooks(bc, books), #books), 1, 1, 1)
      GameTooltip:AddLine(L["Click: open Books on map"], 0.5, 1, 0.5)
    end,
    click = function() BooksOnMapForever.Open("alts") end,
    labelTip = function()
      local any = 0
      for _, b in ipairs(books) do
        for _, bc in pairs(BooksOnMapForever.GetCharacters()) do
          if bc.books and bc.books[b.key] then any = any + 1 break end
        end
      end
      GameTooltip:AddLine(L["Books collected"])
      GameTooltip:AddLine(L["Account: %d / %d books (found by at least one character)"]:format(any, #books), 1, 1, 1, true)
      GameTooltip:AddLine(L["Click: open Books on map"], 0.5, 1, 0.5)
    end,
    labelClick = function(button)
      if button == "LeftButton" then BooksOnMapForever.Open("alts") end
    end,
  }
end

local function bookEntry(b)
  local loc = b.locs and b.locs[1]
  return {
    label = b.name .. ((b.set or 1) > 1 and ("  |cff808080" .. L["lvl %d+"]:format(b.set) .. "|r") or ""),
    icon = "Interface\\Icons\\" .. (b.icon or "INV_Misc_Book_09"),
    cell = function(c)
      local bc = matched[c.key]
      if not bc then return UNKNOWN end
      return bc.books and bc.books[b.key] and CHECK or MISSING
    end,
    tip = function(c)
      GameTooltip:AddLine(b.name, 1, 0.82, 0)
      GameTooltip:AddLine(ns.ColoredName(c))
      local bc = matched[c.key]
      if not bc then return notTracked() end
      if bc.books and bc.books[b.key] then GameTooltip:AddLine(L["Collected"], 0.42, 0.8, 0.54)
      else GameTooltip:AddLine(L["Missing"], 0.88, 0.42, 0.42) end
      if loc then GameTooltip:AddLine(("%s (%.1f, %.1f)"):format(loc[4], loc[2], loc[3]), 0.7, 0.7, 0.7, true) end
    end,
    click = function() BooksOnMapForever.ShowOnMap(b) end,
    labelTip = function()
      GameTooltip:AddLine(b.name, 1, 0.82, 0)
      for _, l in ipairs(b.locs or {}) do
        GameTooltip:AddLine(("%s (%.1f, %.1f)"):format(l[4], l[2], l[3]), 1, 1, 1, true)
      end
      local has, total = 0, 0
      for _, bc in pairs(matched) do
        total = total + 1
        if bc.books and bc.books[b.key] then has = has + 1 end
      end
      GameTooltip:AddLine(L["%d / %d of your characters have it"]:format(has, total), 0.6, 0.8, 1)
      if loc then GameTooltip:AddLine(L["Click: show it on the map"], 0.5, 1, 0.5) end
    end,
    labelClick = function(button)
      if button == "LeftButton" then BooksOnMapForever.ShowOnMap(b) end
    end,
  }
end

local function rows()
  if state() ~= "loaded" then return {} end
  matchChars()
  local books = BooksOnMapForever.GetBooks()
  local entries = { progressEntry(books) }
  for _, b in ipairs(books) do entries[#entries + 1] = bookEntry(b) end
  return entries
end

-- Books on map card ----------------------------------------------------------
local function createCard(p)
  local card = S.Panel(p, 8)
  card:SetPoint("BOTTOMLEFT", 0, 0)
  card:SetPoint("BOTTOMRIGHT", 0, 0)
  card:SetHeight(CARD_H)
  card.icon = S.Icon(card, 32)
  card.icon.tex:SetTexCoord(0, 1, 0, 1)
  card.icon:SetPoint("LEFT", 10, 0)
  card.title = S.Text(card, 13, "gold")
  card.title:SetPoint("TOPLEFT", card.icon, "TOPRIGHT", 12, 0)
  card.title:SetText("Books on map " .. S.Hex(C.accent) .. "Forever|r")
  card.text = S.Text(card, 11, "muted")
  card.text:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -3)
  card.text:SetPoint("RIGHT", -150, 0)
  card.text:SetJustifyH("LEFT")
  card.text:SetWordWrap(false)
  card.button = UI.Button(card, L["Open"], 120, function() BooksOnMapForever.Open() end, true)
  card.button:SetPoint("RIGHT", -12, 0)
  return card
end

local function refreshCard(card, st)
  card.icon.tex:SetTexture(st == "missing" and "Interface\\Icons\\INV_Misc_Book_09" or BOOKS_ICON)
  card.button:SetShown(st == "loaded")
  if st == "loaded" then
    card.text:SetText(L["Every library book on the world map, your route, your guild's progress."])
  elseif st == "old" then
    card.text:SetText(L["Update Books on map Forever to see your characters' books here."])
  elseif st == "installed" then
    card.text:SetText(L["Books on map Forever is installed but disabled: enable it in the AddOns list."])
  else
    card.text:SetText(L["Track the library books of all your characters: get Books on map Forever on CurseForge."])
  end
end

-- Page -------------------------------------------------------------------------
function page.build(parent)
  local p = CreateFrame("Frame", nil, parent)
  p:SetAllPoints()
  p.grid = UI.Grid(p, { rows = rows, title = L["Library book"], bottom = CARD_H + 10,
    emptyText = L["Books on map Forever is needed for this tab."] })
  p.card = createCard(p)
  return p
end

function page.refresh(p)
  p.grid:Refresh()
  refreshCard(p.card, state())
end

function page.animate(p) p.grid:Cascade() end

table.insert(ns.PAGES, page)

-- refreshes the window when Books on map saves a character's books
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
  if BooksOnMapForever and BooksOnMapForever.RegisterCallback then
    BooksOnMapForever.RegisterCallback(function() ns.RefreshAll() end)
  end
end)
