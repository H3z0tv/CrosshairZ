-- Crosshair Z
-- Player Menu: with the crosshair on another player, open the game's own menu
-- for them (Whisper, Inspect, Invite, Trade, Duel...). A press of the Interact
-- key does it when the crosshair is on a player (or nothing is under the
-- crosshair and your target is a player); on NPCs and objects Interact works as
-- usual. There is also a key of its own. The menu is opened by a secure button,
-- the same way unit frames open it, so every entry in it works. The cursor is
-- freed while the menu is open. Out of combat only.

local _, Z = ...
local M = Z.Module("PlayerMenu")

local OPEN = "CrosshairZPlayerMenuOpen"

-- opens the menu of the current target
local open = CreateFrame("Button", OPEN, UIParent, "SecureActionButtonTemplate")
open:SetSize(1, 1)
open:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", -20, -20)
open:RegisterForClicks("AnyUp", "AnyDown")
open:SetAttribute("useOnKeyDown", true)
open:SetAttribute("type", "togglemenu")
open:SetAttribute("unit", "target")

-- the Player Menu key: targets the player under the crosshair, then opens the menu
local key = CreateFrame("Button", "CrosshairZPlayerMenu", UIParent, "SecureActionButtonTemplate")
key:SetSize(1, 1)
key:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", -20, -20)
key:RegisterForClicks("AnyUp", "AnyDown")
key:SetAttribute("useOnKeyDown", true)
key:SetAttribute("type", "macro")
key:SetAttribute("macrotext", "")

-- owns the Interact key override; a combat state driver drops it securely the
-- moment a fight starts, with no addon code needed
local owner
if SecureHandlerWrapScript then
  local ok, f = pcall(CreateFrame, "Frame", "CrosshairZPlayerMenuKeys", UIParent, "SecureHandlerStateTemplate")
  if ok and f then
    owner = f
    owner:SetAttribute("_onstate-fight", [[
      if newstate == "on" then
        self:ClearBindings()
      end
    ]])
    pcall(RegisterStateDriver, owner, "fight", "[combat] on; off")
  end
end
owner = owner or CreateFrame("Frame", nil, UIParent)

local menuMacro = "" -- what the menu needs right now ("" = nothing to open)
local bound -- the Interact key currently held by our override
-- the "1" makes the click count as a key press, so it works whatever the
-- "cast on key down" game setting is
local CLICK = "/click " .. OPEN .. " LeftButton 1"

-- another player under the crosshair, as the unit word to use, or nil.
-- Whatever exists first decides, so an NPC under the crosshair keeps Interact.
local function PlayerUnderCrosshair()
  for _, unit in ipairs({"mouseover", "softinteract"}) do
    if Z.Truthy(UnitExists, unit) then
      if Z.Truthy(UnitIsPlayer, unit) and not Z.Truthy(UnitIsUnit, unit, "player") then
        return unit
      end
      return false
    end
  end
  return nil
end

local function InteractKeys()
  local list = {}
  for _, binding in ipairs({"INTERACTTARGET", "INTERACTMOUSEOVER"}) do
    for _, k in ipairs({Z.CallAll(GetBindingKey, binding)}) do
      if type(k) == "string" then
        list[#list + 1] = k
      end
    end
  end
  return list
end

local function Unbind()
  if bound and not InCombatLockdown() then
    ClearOverrideBindings(owner)
  end
  bound = nil
end

---------------------------------------------------------------------------
-- Our own menu: the player's name and class, and a list of actions.
-- It works on your target (the key targets the player first).
---------------------------------------------------------------------------
-- the window helpers load after this file; look them up when used
local W = setmetatable({}, {__index = function(_, k)
  return Z.W and Z.W[k]
end})
local MENU_W = 220
local menu = CreateFrame("Frame", "CrosshairZPlayerActions", UIParent)
menu:SetSize(MENU_W, 100)
menu:SetFrameStrata("DIALOG")
menu:EnableMouse(true)
menu:SetClampedToScreen(true)
menu:Hide()
menu.fade = {}
menu.who = nil -- the name of the player the menu was opened for

local function Fill(f, c)
  local t = f:CreateTexture(nil, "BACKGROUND")
  t:SetAllPoints()
  t:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
  return t
end
local function Line(f, c, a, b)
  local t = f:CreateTexture(nil, "BORDER")
  t:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
  t:SetHeight(1)
  t:SetPoint("TOPLEFT", f, a, 0, b)
  t:SetPoint("TOPRIGHT", f, a == "TOPLEFT" and "TOPRIGHT" or "BOTTOMRIGHT", 0, b)
  return t
end
local function Text(parent, size, r, g, b)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFont((W and W.FONT) or STANDARD_TEXT_FONT, size, "")
  fs:SetTextColor(r or 0.92, g or 0.93, b or 0.94)
  fs:SetJustifyH("LEFT")
  return fs
end

Fill(menu, {0.045, 0.055, 0.062, 0.96})
menu.edge = {}
for _, spec in ipairs({{"TOPLEFT", 0}, {"BOTTOMLEFT", 1}}) do
  local t = menu:CreateTexture(nil, "BORDER")
  t:SetHeight(1)
  t:SetPoint(spec[1], 0, 0)
  t:SetPoint(spec[1] == "TOPLEFT" and "TOPRIGHT" or "BOTTOMRIGHT", 0, 0)
  menu.edge[#menu.edge + 1] = t
end
for _, side in ipairs({"LEFT", "RIGHT"}) do
  local t = menu:CreateTexture(nil, "BORDER")
  t:SetWidth(1)
  t:SetPoint("TOP" .. side, 0, 0)
  t:SetPoint("BOTTOM" .. side, 0, 0)
  menu.edge[#menu.edge + 1] = t
end
menu.bar = menu:CreateTexture(nil, "ARTWORK")
menu.bar:SetWidth(3)
menu.bar:SetPoint("TOPLEFT", 0, 0)
menu.bar:SetPoint("BOTTOMLEFT", 0, 0)

-- header: portrait, name in class color, level and class, guild
menu.portrait = menu:CreateTexture(nil, "ARTWORK")
menu.portrait:SetSize(40, 40)
menu.portrait:SetPoint("TOPLEFT", 12, -12)
menu.name = Text(menu, 14)
menu.name:SetPoint("TOPLEFT", menu.portrait, "TOPRIGHT", 10, -1)
menu.name:SetPoint("RIGHT", -10, 0)
menu.name:SetWordWrap(false)
menu.info = Text(menu, 11, 0.6, 0.64, 0.68)
menu.info:SetPoint("TOPLEFT", menu.name, "BOTTOMLEFT", 0, -3)
menu.info:SetPoint("RIGHT", -10, 0)
menu.info:SetWordWrap(false)
menu.guild = Text(menu, 11, 0.4, 0.85, 0.5)
menu.guild:SetPoint("TOPLEFT", menu.info, "BOTTOMLEFT", 0, -2)
menu.guild:SetPoint("RIGHT", -10, 0)
menu.guild:SetWordWrap(false)
menu.rule = Line(menu, {1, 1, 1, 0.08}, "TOPLEFT", -62)

local function TargetName()
  local ok, n = pcall(GetUnitName, "target", true)
  if ok and type(n) == "string" and not Z.Secret(n) and n ~= "" then
    return n
  end
end

-- While the menu is up (and a moment after), a click on empty ground must not
-- drop your target: the game's "click to clear target" is paused, then put back.
local keptCVar
local function KeepTarget(on)
  if not GetCVar or InCombatLockdown() then
    return
  end
  if on then
    if keptCVar == nil then
      keptCVar = GetCVar("deselectOnClick")
    end
    pcall(SetCVar, "deselectOnClick", "0")
  elseif keptCVar ~= nil then
    local was = keptCVar
    keptCVar = nil
    pcall(SetCVar, "deselectOnClick", was)
  end
end
menu:HookScript("OnHide", function()
  -- put it back a little after the menu is gone, once Aim Mode has the
  -- camera again
  Z.After(1.5, function()
    if not menu:IsShown() then
      KeepTarget(false)
    end
  end)
end)

local function Hide()
  if not menu:IsShown() then
    return
  end
  W.Glide(menu.fade, 0, function(v)
    menu:SetAlpha(v)
    menu.slide = (1 - v) * 10
    menu:SetPoint("LEFT", UIParent, "CENTER", (menu.x or 0) + menu.slide, menu.y or 0)
    if v <= 0.01 then
      menu:Hide()
    end
  end, 9)
end
M.HideMenu = Hide

-- the actions; each checks itself when the menu opens
-- The actions; each checks itself when the menu opens. Actions the game
-- protects (Inspect, Trade, Follow, Duel) run through secure buttons with the
-- same chat command you could type (/inspect, /trade...), so the game treats
-- them as your own action and never blocks them.
local ACTIONS = {
  {"Whisper", function(n)
    if ChatFrame_SendTell then
      ChatFrame_SendTell(n)
    elseif ChatFrameUtil and ChatFrameUtil.SendTell then
      ChatFrameUtil.SendTell(n)
    end
  end},
  {"Inspect", "/inspect", function()
    return CanInspect and Z.Truthy(CanInspect, "target")
  end},
  {"Invite To Group", function(n)
    if C_PartyInfo and C_PartyInfo.InviteUnit then
      C_PartyInfo.InviteUnit(n)
    elseif InviteUnit then
      InviteUnit(n)
    end
  end, function()
    return not Z.Truthy(UnitInParty, "target") and not Z.Truthy(UnitInRaid, "target")
  end},
  {"Trade", "/trade"},
  {"Follow", "/follow"},
  {"Duel", "/duel", function()
    return not Z.Truthy(UnitIsEnemy, "player", "target")
  end},
  {"Add Friend", function(n)
    if C_FriendList and C_FriendList.AddFriend then
      C_FriendList.AddFriend(n)
    elseif AddFriend then
      AddFriend(n)
    end
  end, function()
    return Z.Truthy(UnitIsFriend, "player", "target")
  end}
}

local rows = {}
local ROW_H = 26
local function Row(i, label, run, check, secure)
  local b = secure or CreateFrame("Button", nil, menu)
  b:SetParent(menu)
  b:SetHeight(ROW_H)
  b:SetPoint("TOPLEFT", 6, -66 - (i - 1) * (ROW_H + 2))
  b:SetPoint("TOPRIGHT", -6, -66 - (i - 1) * (ROW_H + 2))
  b.hover = b:CreateTexture(nil, "BACKGROUND")
  b.hover:SetAllPoints()
  b.hover:SetColorTexture(1, 1, 1, 0)
  b.mark = b:CreateTexture(nil, "ARTWORK")
  b.mark:SetWidth(2)
  b.mark:SetPoint("TOPLEFT", 0, -5)
  b.mark:SetPoint("BOTTOMLEFT", 0, 5)
  b.text = Text(b, 12)
  b.text:SetPoint("LEFT", 12, 0)
  b.label = label
  b.k = {}
  -- hover: the row lights up, a theme mark grows on its left and the word
  -- slides a little to the right, all gliding
  b.Hover = function(v)
    local r, g, bl = W.Accent()
    b.hover:SetColorTexture(1, 1, 1, 0.08 * v)
    b.mark:SetColorTexture(r, g, bl, v)
    b.text:ClearAllPoints()
    b.text:SetPoint("LEFT", 12 + 5 * v, 0)
  end
  b:SetScript("OnEnter", function(self)
    if self:IsEnabled() then
      W.Glide(self.k, 1, self.Hover, 16)
    end
  end)
  b:SetScript("OnLeave", function(self)
    W.Glide(self.k, 0, self.Hover, 12)
  end)
  if run then
    b:SetScript("OnClick", function(self)
      local n = menu.who
      -- keep the cursor free while the window this opens appears
      if Z.Look and Z.Look.PauseFor then
        Z.Look.PauseFor(1.5, "player menu")
      end
      -- the menu fades away first, then the action runs, so the window it
      -- opens (Inspect, chat) isn't fighting our menu for the screen
      Hide()
      if n then
        Z.After(0.12, function()
          if not InCombatLockdown() then
            pcall(run, n)
          end
        end)
      end
    end)
  end
  b.check = check
  rows[i] = b
  return b
end
-- Inspect is opened the way typing /inspect opens it: by a secure button, so
-- the game treats it as your own action. Opened from addon code, the Inspect
-- window can open, close at once and need a second try.
local secureCount = 0
local function SecureRow(i, label, slash, check)
  secureCount = secureCount + 1
  local b = CreateFrame("Button", "CrosshairZPlayerActions" .. secureCount, menu, "SecureActionButtonTemplate")
  b:RegisterForClicks("AnyUp", "AnyDown")
  b:SetAttribute("type", "macro")
  b:SetAttribute("macrotext", slash)
  Row(i, label, nil, check, b)
  b:HookScript("OnClick", function()
    if Z.Look and Z.Look.PauseFor then
      Z.Look.PauseFor(1.5, "player menu")
    end
    Hide()
  end)
end
for i, a in ipairs(ACTIONS) do
  if type(a[2]) == "string" then
    SecureRow(i, a[1], a[2], a[3])
  else
    Row(i, a[1], a[2], a[3])
  end
end
-- the game's own menu, for everything else (raid markers, report and so on)
local more = CreateFrame("Button", "CrosshairZPlayerActionsMore", menu, "SecureActionButtonTemplate")
more:RegisterForClicks("AnyUp", "AnyDown")
more:SetAttribute("type", "togglemenu")
more:SetAttribute("unit", "target")
Row(#rows + 1, "More Options...", nil, nil, more)
-- our menu fades out but stays until the game's menu closes: closing it at
-- once would take the game's menu with it
more:HookScript("OnClick", function()
  menu.handoff = true
  if Z.Look and Z.Look.PauseFor then
    Z.Look.PauseFor(1, "player menu")
  end
  menu:EnableMouse(false)
  W.Glide(menu.fade, 0, function(v)
    menu:SetAlpha(v)
  end, 9)
end)
local watcher = CreateFrame("Frame", nil, UIParent)
watcher:SetScript("OnUpdate", function()
  if not menu.handoff or not menu:IsShown() then
    return
  end
  local open = false
  if Menu and Menu.GetManager then
    pcall(function()
      local m = Menu.GetManager()
      open = m and m.IsAnyMenuOpen and m:IsAnyMenuOpen() or false
    end)
  end
  if not open and (menu:GetAlpha() or 0) < 0.05 then
    menu.handoff = false
    menu:EnableMouse(true)
    menu:Hide()
  end
end)
local close = Row(#rows + 1, "Close", function() end)
close:SetScript("OnClick", Hide)
menu:SetHeight(66 + #rows * (ROW_H + 2) + 6)

local function ShowMenu()
  if InCombatLockdown() then
    return
  end
  local n = TargetName()
  if not n or not Z.Truthy(UnitIsPlayer, "target") then
    return
  end
  menu.who = n
  local r, g, b = W.Accent()
  menu.bar:SetColorTexture(r, g, b, 1)
  for _, t in ipairs(menu.edge) do
    t:SetColorTexture(r, g, b, 0.35)
  end
  pcall(SetPortraitTexture, menu.portrait, "target")
  local cr, cg, cb = 0.92, 0.93, 0.94
  local _, class = Z.CallAll(UnitClass, "target")
  local c = type(class) == "string" and not Z.Secret(class) and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  if c then
    cr, cg, cb = c.r, c.g, c.b
  end
  menu.name:SetText((Z.Call(UnitName, "target")) or n)
  menu.name:SetTextColor(cr, cg, cb)
  local level = Z.Call(UnitLevel, "target")
  local race = Z.Call(UnitRace, "target")
  local className = Z.Call(UnitClass, "target")
  menu.info:SetText(string.format("%s %s %s %s", Z.L("Level"), tostring(level or "?"), race or "", className or ""))
  local guild = GetGuildInfo and Z.Call(GetGuildInfo, "target")
  menu.guild:SetText(guild and ("<" .. guild .. ">") or "")
  -- fonts and words follow the chosen language
  local font = W.FONT or STANDARD_TEXT_FONT
  menu.name:SetFont(font, 14, "")
  menu.info:SetFont(font, 11, "")
  menu.guild:SetFont(font, 11, "")
  -- get Inspect ready while the menu is open, so its window opens at once
  if CanInspect and Z.Truthy(CanInspect, "target") then
    local load = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
    if load and not _G.InspectFrame then
      pcall(load, "Blizzard_InspectUI")
    end
  end
  for _, row in ipairs(rows) do
    row.text:SetFont(font, 12, "")
    row.text:SetText(Z.L(row.label))
    local ok = not row.check or row.check()
    row:SetEnabled(ok and true or false)
    row.text:SetAlpha(ok and 1 or 0.35)
  end
  -- beside the crosshair, sliding in from it
  menu.x = 70
  menu.y = Z.CrosshairY and Z.CrosshairY() or 0
  menu:ClearAllPoints()
  menu:SetPoint("LEFT", UIParent, "CENTER", menu.x + 10, menu.y)
  menu:SetAlpha(0)
  menu:Show()
  menu.handoff = false
  menu:EnableMouse(true)
  KeepTarget(true)
  W.Glide(menu.fade, 0, function(v)
    menu:SetAlpha(v)
  end, 9, true)
  W.Glide(menu.fade, 1, function(v)
    menu:SetAlpha(v)
    menu:SetPoint("LEFT", UIParent, "CENTER", menu.x + (1 - v) * 14, menu.y)
  end, 9)
  -- the rows come in one after another
  for i, row in ipairs(rows) do
    row.Hover(0)
    row:SetAlpha(0)
    row.ik = row.ik or {}
    Z.After(0.035 * i, function()
      W.Glide(row.ik, 0, function(v)
        row:SetAlpha(0)
      end, 99, true)
      W.Glide(row.ik, 1, function(v)
        row:SetAlpha(v)
        row.text:ClearAllPoints()
        row.text:SetPoint("LEFT", 12 + (1 - v) * 10, 0)
      end, 12)
    end)
  end
  if Z.Look and Z.Look.Update then
    Z.Look.Update()
  end
end
M.ShowMenu = ShowMenu

-- close it when the player is no longer your target, or a fight starts
Z.On("PLAYER_TARGET_CHANGED", function()
  if menu:IsShown() and TargetName() ~= menu.who then
    Hide()
  end
end)
Z.On("PLAYER_REGEN_DISABLED", function()
  if menu:IsShown() then
    menu:Hide()
  end
end)
table.insert(UISpecialFrames, "CrosshairZPlayerActions")

-- after the key's secure part has targeted the player, open our menu
key:HookScript("PostClick", function(_, _, down)
  if down == false and key:GetAttribute("useOnKeyDown") then
    return
  end
  if menu.armed and Z.P and Z.P.pmenu.style ~= "game" then
    if menu:IsShown() then
      Hide()
    else
      ShowMenu()
    end
  end
end)

local function Update()
  if InCombatLockdown() or not Z.P then
    return
  end
  local p = Z.P.pmenu
  local game = p.style == "game"
  local under = p.enabled and PlayerUnderCrosshair()
  menu.unit = nil
  if under then
    -- a player under the crosshair: target them first, so every action keeps
    -- working after the cursor leaves them
    menuMacro = "/target [@" .. under .. ",exists]" .. (game and ("\n" .. CLICK) or "")
    menu.unit = under
  else
    menuMacro = ""
  end
  menu.armed = menu.unit ~= nil
  if key:GetAttribute("macrotext") ~= menuMacro then
    key:SetAttribute("macrotext", menuMacro)
  end
  -- the Interact key opens the menu only while there is a player's menu to open
  local want = menu.armed and p.interactKey and InteractKeys()[1] or nil
  if want ~= bound then
    Unbind()
    if want then
      for _, k in ipairs(InteractKeys()) do
        pcall(SetOverrideBindingClick, owner, true, k, "CrosshairZPlayerMenu", "LeftButton")
      end
      bound = want
    end
  end
end
M.Update = Update

-- for the prompt: does the Interact key open a player's menu right now, and for whom
function M.Ready()
  return bound ~= nil
end
function M.Unit()
  return menu.unit
end

Z.On("PLAYER_REGEN_DISABLED", function()
  -- the state driver has already dropped the key
  bound = nil
end)

function M:Setup()
  Z.Every(0.15, Update)
end

function M:Apply()
  Update()
end

function M:Stop()
  Unbind()
  if not InCombatLockdown() then
    key:SetAttribute("macrotext", "")
  end
end

---------------------------------------------------------------------------
-- /cz inspectlog: writes to chat what happens around the Inspect window
-- (who shows it, who hides it, target changes, Aim Mode), to find what closes it
---------------------------------------------------------------------------
local logging = false
local hooked = false
local function Callers()
  local stack = debugstack and debugstack(3, 12, 0) or ""
  local seen, list = {}, {}
  for addon, file in stack:gmatch("AddOns[/\\]([^/\\]+)[/\\]([^:%]]+)") do
    local k = addon .. "/" .. file
    if not seen[k] then
      seen[k] = true
      list[#list + 1] = k
    end
  end
  return #list > 0 and table.concat(list, " < ") or "game code"
end
local function Log(text)
  if logging then
    print(string.format("|cff7CFF4FCZ inspect|r %.2f  %s", GetTime() % 100, text))
  end
end
local function HookInspect()
  local f = _G.InspectFrame
  if hooked or not f then
    return
  end
  hooked = true
  f:HookScript("OnShow", function()
    Log("Inspect window SHOWN by: " .. Callers())
  end)
  f:HookScript("OnHide", function()
    Log("|cffff6060Inspect window HIDDEN|r by: " .. Callers())
  end)
end
if HideUIPanel then
  hooksecurefunc("HideUIPanel", function(frame)
    if frame and frame == _G.InspectFrame then
      Log("HideUIPanel(Inspect) called by: " .. Callers())
    end
  end)
end
if InspectUnit then
  hooksecurefunc("InspectUnit", function(unit)
    HookInspect()
    Log("InspectUnit(" .. tostring(unit) .. ") called by: " .. Callers())
  end)
end
Z.On("ADDON_LOADED", function(_, name)
  if name == "Blizzard_InspectUI" then
    HookInspect()
  end
end)
Z.On("PLAYER_TARGET_CHANGED", function()
  if logging then
    local n = Z.Call(UnitName, "target")
    Log("target changed to: " .. tostring(n or "nothing"))
  end
end)
Z.On("INSPECT_READY", function()
  Log("gear arrived (INSPECT_READY)")
end)
Z.Listen("LOOK", function(on)
  Log("Aim Mode " .. (on and "ON" or "off"))
end)
function M.ToggleInspectLog()
  logging = not logging
  HookInspect()
  print("|cff7CFF4FCrosshair Z|r: inspect log " .. (logging and "ON. Open Inspect once, then type /cz inspectlog again and send a screenshot of chat." or "off."))
end
