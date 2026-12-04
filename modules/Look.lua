-- Crosshair Z
-- Aim Mode: the camera follows the mouse without holding a button. Frees the
-- cursor on its own while game windows are open, then takes it back.

local _, Z = ...
local L = Z.Module("Look")

-- The game's own mouse look is the truth. We only remember whether the player
-- switched Aim Mode off, whether the hold key is down, and whether mouse look
-- is running because we started it (that drives the crosshair).
local off = false -- the player switched Aim Mode off with the key
local holding = false -- the hold key is down
local active = false -- mouse look is running because Aim Mode started it
local lastWhy = nil

---------------------------------------------------------------------------
-- What frees the cursor
---------------------------------------------------------------------------
local PANELS = {
  "GameMenuFrame", "SettingsPanel", "InterfaceOptionsFrame", "VideoOptionsFrame", "KeyBindingFrame",
  "CharacterFrame", "SpellBookFrame", "PlayerSpellsFrame", "ClassTalentFrame", "PlayerTalentFrame",
  "WorldMapFrame", "QuestLogFrame", "QuestFrame", "GossipFrame", "MerchantFrame", "TaxiFrame",
  "FlightMapFrame", "MailFrame", "OpenMailFrame", "BankFrame", "GuildBankFrame", "AuctionHouseFrame",
  "AuctionFrame", "ProfessionsFrame", "TradeSkillFrame", "TradeFrame", "LootFrame", "PVEFrame",
  "CollectionsJournal", "EncounterJournal", "AchievementFrame", "CommunitiesFrame", "FriendsFrame",
  "MacroFrame", "ItemTextFrame", "ChatConfigFrame", "ContainerFrameCombinedBags", "BagnonInventory1",
  "ItemInteractionFrame", "ClassTrainerFrame", "PetStableFrame", "BarberShopFrame", "TransmogFrame",
  "WardrobeFrame", "GarrisonLandingPage", "ExpansionLandingPage", "StaticPopup1", "StaticPopup2",
  "StaticPopup3", "LFGDungeonReadyPopup", "ReadyCheckFrame", "PlayerChoiceFrame", "GenericTraitFrame",
  "HousingDashboardFrame", "WeeklyRewardsFrame", "DelvesCompanionConfigurationFrame"
}
-- our own windows always free the cursor
local OWN = {"CrosshairZShare", "CrosshairZPanel", "CrosshairZWizard", "CrosshairZWhatsNew", "CrosshairZConfirm", "CrosshairZMoveDone", "CrosshairZPlayerActions"}
for _, name in ipairs({
  -- more game windows
  "H3z0UI_CharacterFrame", "H3z0UICharacterFrame", "H3z0CharacterFrame", "H3z0UI_InspectFrame", "H3z0UIInspectFrame", "H3z0InspectFrame", "H3z0UI_InspectWindow", "H3z0UIInspectWindow", "H3z0InspectWindow", "InspectFrame", "DressUpFrame", "VoidStorageFrame", "AccountBankPanel", "ScrappingMachineFrame",
  "ItemSocketingFrame", "ItemUpgradeFrame", "BlackMarketFrame", "TabardFrame", "GuildRegistrarFrame", "PetitionFrame",
  "ChallengesKeystoneFrame", "ProfessionsBookFrame", "ProfessionsCustomerOrdersFrame", "CovenantSanctumFrame",
  "MajorFactionRenownFrame", "PerksProgramFrame", "AddonList", "HelpFrame", "StoreFrame", "CalendarFrame",
  "TimeManagerFrame", "ClubFinderGuildFinderFrame", "ChannelFrame", "RaidParentFrame", "GuildFrame", "LFGListFrame",
  "AzeriteRespecFrame", "ReforgingFrame", "TransmogrifyFrame", "CraftFrame", "InspectRecipeFrame",
  "ItemRefTooltip", "QuestLogPopupDetailFrame", "MailFrameInset", "SendMailFrame", "GossipFrameGreetingPanel",
  -- bag and bank addons
  "ElvUI_ContainerFrame", "ElvUI_BankContainerFrame", "ElvUI_ReagentBankFrame", "BagnonInventory1", "BagnonBank1",
  "BagnonInventoryFrame1", "BagnonBankFrame1", "AdiBagsContainer1", "AdiBagsContainer2", "ARKINV_Frame1",
  "ARKINV_Frame3", "BetterBagsBagBackpack", "BetterBagsBagBank", "Baganator_SingleViewBackpackViewFrame",
  "Baganator_SingleViewBankViewFrame", "Baganator_CategoryViewBackpackViewFrame",
  "Baganator_CategoryViewBankViewFrame", "OneBagFrame", "CombuctorFrame1", "CombuctorFrame2", "InventorianBagFrame",
  "InventorianBankFrame", "LiteBagInventory", "LiteBagBank", "SortedPrimaryFrame", "TSMBankingFrame"
}) do
  PANELS[#PANELS + 1] = name
end
for i = 1, 13 do
  PANELS[#PANELS + 1] = "ContainerFrame" .. i
end

-- a short pause asked for by another part (for example, after a menu action
-- the window it opens needs a moment to appear)
local pausedUntil, pausedWhy
function L.PauseFor(seconds, why)
  pausedUntil = GetTime() + (seconds or 0.5)
  pausedWhy = why
end

local function Visible(name)
  local f = _G[name]
  if type(f) == "table" and f.IsVisible then
    local ok, shown = pcall(f.IsVisible, f)
    if not ok or Z.Secret(shown) or not shown then
      return false
    end
    local okA, alpha = pcall(f.GetAlpha, f)
    local okW, width = pcall(f.GetWidth, f)
    if okA and type(alpha) == "number" and not Z.Secret(alpha) and alpha < 0.05 then
      return false
    end
    if okW and type(width) == "number" and not Z.Secret(width) and width < 2 then
      return false
    end
    return true
  end
end

-- Windows that close with Escape (almost every game and addon window adds
-- itself to this list) and the game's own panel list are checked too, so
-- windows from other addons free the cursor without being named here.
local OUR_OWN = "^CrosshairZ"
local function OpenWindow()
  if type(UISpecialFrames) == "table" then
    for _, name in ipairs(UISpecialFrames) do
      if type(name) == "string" and not name:find(OUR_OWN) and Visible(name) then
        return name
      end
    end
  end
  if type(UIPanelWindows) == "table" then
    for name in pairs(UIPanelWindows) do
      if type(name) == "string" and Visible(name) then
        return name
      end
    end
  end
end

-- UI addons often draw their own character, bag or bank window instead of
-- the game's. Every few seconds the named windows on screen are looked over
-- and big windows with a fitting name are remembered. A window that is already
-- showing when it is first found (an always-on panel) is left alone until it
-- has been closed once, so nothing can hold the cursor free for good.
local WORDS = {"character", "paperdoll", "inventory", "bag", "bank", "inspect", "equipment", "gear",
  "armory", "reputation", "currency", "profession", "spellbook", "talent", "journal", "collection",
  "mount", "transmog", "wardrobe", "mail", "vendor", "merchant", "options", "config", "settings"}
local SKIP = {"bar", "button", "micro", "slot", "tooltip", "nameplate", "unitframe", "aura", "buff",
  "minimap", "chat", "anchor", "mover", "holder", "drag", "texture", "^crosshairz"}
local found, seen, scanned = {}, {}, 0
local firstScanDone = false
local loadedAt = GetTime and GetTime() or 0

local function Fits(name)
  local low = name:lower()
  for _, word in ipairs(SKIP) do
    if low:find(word) then
      return false
    end
  end
  for _, word in ipairs(WORDS) do
    if low:find(word, 1, true) then
      return true
    end
  end
  return false
end

local function BigEnough(f)
  local okW, w = pcall(f.GetWidth, f)
  local okH, h = pcall(f.GetHeight, f)
  if not (okW and okH) or Z.Secret(w) or Z.Secret(h) or type(w) ~= "number" or type(h) ~= "number" then
    return false
  end
  return w >= 220 and h >= 220
end

local function Scan()
  if not EnumerateFrames then
    return
  end
  local f = EnumerateFrames()
  local guard = 0
  while f and guard < 40000 do
    guard = guard + 1
    local okN, name = pcall(f.GetName, f)
    if okN and type(name) == "string" and not seen[name] and _G[name] == f then
      seen[name] = true
      if Fits(name) then
        -- showing when found: wait until it has been closed once
        -- only panels already up at login wait; a window an addon creates
        -- later (the first time you open it) frees the cursor right away
        found[name] = (not firstScanDone and Visible(name)) and "waiting" or "ok"
      end
    end
    f = EnumerateFrames(f)
  end
  scanned = GetTime and GetTime() or 0
  -- panels that addons put up while the game starts count as always-on
  firstScanDone = scanned > loadedAt + 20
end

-- look again soon after things that usually open an addon's window
for _, event in ipairs({"INSPECT_READY", "ADDON_LOADED", "BANKFRAME_OPENED", "MERCHANT_SHOW", "MAIL_SHOW", "GOSSIP_SHOW"}) do
  pcall(Z.On, event, function()
    Z.After(0.05, function()
      scanned = -100
    end)
  end)
end

local function AddonWindow()
  if GetTime and GetTime() - scanned > 4 then
    Scan()
  end
  for name, state in pairs(found) do
    local shown = Visible(name)
    if state == "waiting" then
      -- hiding the whole interface (Alt+Z, cinematics) doesn't count as closed
      local okU, uiShown = pcall(UIParent.IsShown, UIParent)
      local f = _G[name]
      local okS, ownShown = pcall(f.IsShown, f)
      if okU and uiShown and okS and not Z.Secret(ownShown) and not ownShown then
        found[name] = "ok"
      end
    elseif shown and BigEnough(_G[name]) then
      return name
    end
  end
end

local watch = {}


local VENDOR_MOUNT_SPELLS = {61425, 61447, 122708, 264058, 465235, 457485}

local function OnVendorMount()
  if not IsMounted() then
    return false
  end
  local get = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
  if not get then
    return false
  end
  for _, id in ipairs(VENDOR_MOUNT_SPELLS) do
    if Z.Call(get, id) then
      return true
    end
  end
  return false
end

local conditionText, conditionFn
local function Condition()
  local text = Z.P.look.condition
  if not text or text:match("^%s*$") then
    return false
  end
  if text ~= conditionText then
    conditionText = text
    local loader = _G.loadstring or load
    local fn = loader(text)
    if not fn then
      fn = loader("return " .. text)
    end
    conditionFn = fn
  end
  if not conditionFn then
    return false
  end
  local ok, result = pcall(conditionFn)
  return ok and result and true or false
end

local function Blocked()
  local p = Z.P.look
  if SpellIsTargeting and SpellIsTargeting() then
    return "targeting"
  end
  if (InCinematic and InCinematic()) or (IsInCinematicScene and IsInCinematicScene()) then
    return "cinematic"
  end
  if C_PetBattles and C_PetBattles.IsInBattle and C_PetBattles.IsInBattle() then
    return "pet battle"
  end
  if Z.Radial and Z.Radial.IsOpen and Z.Radial.IsOpen() then
    return "menu"
  end
  if Z.Photo and Z.Photo.IsOn() then
    return "photo mode"
  end
  if pausedUntil and GetTime() < pausedUntil then
    return pausedWhy or "a moment"
  end
  if C_HouseEditor and C_HouseEditor.IsHouseEditorActive and Z.Call(C_HouseEditor.IsHouseEditorActive) then
    return "house editor"
  end
  for _, name in ipairs(OWN) do
    if Visible(name) then
      return name
    end
  end
  if p.unlockPanels then
    for _, name in ipairs(PANELS) do
      if Visible(name) then
        return name
      end
    end
    for _, name in ipairs(watch) do
      if Visible(name) then
        return name
      end
    end
    -- right-click menus (on players, unit frames and so on) have no names
    if Menu and Menu.GetManager then
      local ok, open = pcall(function()
        local m = Menu.GetManager()
        return m and m.IsAnyMenuOpen and m:IsAnyMenuOpen()
      end)
      if ok and open and not Z.Secret(open) then
        return "right-click menu"
      end
    end
    local open = OpenWindow() or AddonWindow()
    if open then
      return open
    end
  end
  if p.vendorMount and OnVendorMount() then
    return "vendor mount"
  end
  if Condition() then
    return "condition"
  end
  return nil
end

local function MouseHeld()
  return IsMouseButtonDown and (IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton"))
end

---------------------------------------------------------------------------
-- Turning it on and off
---------------------------------------------------------------------------
local pulse
local function Pulse()
  if not pulse then
    pulse = CreateFrame("Frame", nil, UIParent)
    pulse:SetFrameStrata("TOOLTIP")
    pulse:SetSize(64, 64)
    pulse.t = pulse:CreateTexture(nil, "OVERLAY")
    pulse.t:SetAllPoints()
    pulse.t:SetTexture(Z.MEDIA .. "cross_ripple")
    pulse.t:SetVertexColor(0.49, 1, 0.31)
    pulse:Hide()
    pulse:SetScript("OnUpdate", function(self, e)
      self.age = self.age + e
      local k = self.age / 0.45
      if k >= 1 then
        self:Hide()
        return
      end
      self:SetSize(80 - 56 * k, 80 - 56 * k)
      self:SetAlpha(1 - k)
    end)
  end
  local x, y = GetCursorPosition()
  local s = UIParent:GetEffectiveScale()
  pulse:ClearAllPoints()
  pulse:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / s, y / s)
  pulse.age = 0
  pulse:Show()
end

-- The cursor settings may only change while mouse look is off: changing them
-- while it runs makes the game show the cursor again (still "in mouse look").
local cursorY -- where the hidden cursor should sit, as a share of the screen height

local function PlaceCursor()
  Z.SetCVar("CursorFreelookCentering", 1)
  if cursorY then
    Z.SetCVar("CursorCenteredYPos", cursorY)
  end
end

-- Since patch 10.2 the game misbehaves when "center the cursor" is already on
-- at the moment mouse look starts (the cursor can stay visible). So it must be
-- off before every start and is only switched on once mouse look runs. The
-- game saves this setting between sessions, so it is also turned off when the
-- addon loads and when you log out.
local function UncenterCursor()
  Z.SetCVar("CursorFreelookCentering", 0)
end

local function Start()
  if not IsMouselooking() then
    UncenterCursor()
    MouselookStart()
    PlaceCursor() -- now the hidden cursor goes to the crosshair
  end
  if not active then
    active = true
    Z.Send("LOOK", true)
  end
end

-- freed for the player menu and what it opens: no ring at the cursor, it
-- would ping on every step (menu, Inspect, chat)
local QUIET = {CrosshairZPlayerActions = true, ["player menu"] = true, ["right-click menu"] = true, InspectFrame = true}

local function Stop()
  if active then
    -- un-center first, so the cursor comes back where you left it
    Z.SetCVar("CursorFreelookCentering", 0)
    if IsMouselooking() then
      MouselookStop()
    end
    active = false
    if Z.P.look.pulse and not QUIET[lastWhy or ""] then
      Pulse()
    end
    Z.Send("LOOK", false)
  end
end

local function HoldKeyStillDown()
  if not IsKeyDown then
    return true
  end
  local k1, k2 = GetBindingKey("CROSSHAIRZ_HOLD")
  for _, key in ipairs({k1, k2}) do
    if key then
      local base = key:match("[^%-]+$")
      local map = {BUTTON1 = "LeftButton", BUTTON2 = "RightButton", BUTTON3 = "MiddleButton", BUTTON4 = "Button4",
                   BUTTON5 = "Button5"}
      local ok, down = pcall(IsKeyDown, map[base] or base)
      if ok and down then
        return true
      end
      if map[base] and IsMouseButtonDown and IsMouseButtonDown(map[base]) then
        return true
      end
    end
  end
  return false
end

-- Runs every 0.15 seconds (on a frame inside the interface, so it pauses while
-- the login or loading screen is up), like a heartbeat: if something should pause Aim Mode,
-- stop mouse look; otherwise, if the game is not in mouse look, start it.
local function Update()
  if not Z.P then
    return
  end
  if holding and not HoldKeyStillDown() then
    holding = false
  end
  if MouseHeld() then
    return -- never fight a held mouse button
  end
  local wantOn = (not off) ~= holding -- the hold key flips whatever the toggle says
  local why = wantOn and Blocked() or nil
  if why ~= lastWhy then
    Z.Debug("Aim Mode %s", why and ("paused: " .. why) or "free to run")
  end
  lastWhy = why
  if wantOn and not why then
    if not IsMouselooking() or not active then
      Start()
    end
  else
    Stop()
  end
end
L.Update = Update

function L.IsOn()
  return active
end

function L.IsWanted()
  return not off
end

function L.Why()
  return lastWhy
end

-- /cz status
function L.Status()
  Z.Print("Version %s%s", Z.version, L.oldCopy and " |cffff5050(an older copy is also loaded)|r" or " (no older copy loaded)")
  Z.Print("Aim Mode switched on: %s, hold key: %s, running: %s, game mouse look: %s",
    tostring(not off), tostring(holding), tostring(active), tostring(IsMouselooking()))
  Z.Print("Paused by: %s", lastWhy or "nothing")
  Z.Print("Mouse button held: %s, spell targeting: %s, hold key down: %s",
    tostring(MouseHeld() and true or false), tostring(SpellIsTargeting and SpellIsTargeting() or false),
    tostring(HoldKeyStillDown()))
  Z.Print("Aim Mode key: %s", GetBindingKey("CROSSHAIRZ_LOOK") or "not bound")
  local r = Z.Reticle and Z.Reticle.frame
  if r then
    local x, y = r:GetCenter()
    Z.Print("Crosshair: shown %s, visible %s, opacity %.2f, size %d, at %s, %s, style %s",
      tostring(r:IsShown()), tostring(r:IsVisible()), r:GetAlpha(), math.floor(r:GetWidth() + 0.5),
      x and math.floor(x) or "?", y and math.floor(y) or "?", tostring(Z.P.cross.style))
  end
  local h = Z.HUD and Z.HUD.world
  if h then
    Z.Print("HUD: opacity %.2f (shows: %s)", h:GetAlpha(), Z.P.hud.show)
  end
end

function L.Set(on)
  off = not on
  Update()
  Z.Send("LOOKMODE")
end

-- The key looks at what the game is doing right now: in mouse look, it turns
-- Aim Mode off; not in mouse look (cursor showing), it turns Aim Mode on.
function L.KeyToggle()
  holding = false
  if IsMouselooking() and active then
    off = true
    Stop()
  else
    off = false
    if not Blocked() then
      Start()
    end
  end
  Z.Send("LOOKMODE")
end

function L.KeyHold(state)
  holding = (state == "down")
  Update()
end

---------------------------------------------------------------------------
-- Weapons follow Aim Mode
---------------------------------------------------------------------------
local sheatheToken = 0
Z.Listen("LOOK", function(on)
  if not Z.P.look.sheathe or not GetSheathState or not ToggleSheath then
    return
  end
  sheatheToken = sheatheToken + 1
  local token = sheatheToken
  if on then
    if GetSheathState() == 1 then
      ToggleSheath()
    end
  else
    Z.After(1.2, function()
      if token == sheatheToken and not active and not Z.InCombat() and GetSheathState() ~= 1 then
        ToggleSheath()
      end
    end)
  end
end)

---------------------------------------------------------------------------
-- Vignette
---------------------------------------------------------------------------
local vignette = CreateFrame("Frame", "CrosshairZVignette", UIParent)
vignette:SetAllPoints(UIParent)
vignette:SetFrameStrata("BACKGROUND")
vignette.t = vignette:CreateTexture(nil, "BACKGROUND")
vignette.t:SetAllPoints()
vignette.t:SetTexture(Z.MEDIA .. "vignette")
vignette:SetAlpha(0)
vignette.cur = 0
vignette:SetScript("OnUpdate", function(self, e)
  local target = 0
  if Z.P and Z.P.look.vignette and active then
    target = Z.P.look.vignetteStrength
  end
  if Z.Panel and Z.Panel.IsOpen() and Z.P and Z.P.look.vignette then
    target = Z.P.look.vignetteStrength
  end
  self.cur = self.cur + (target - self.cur) * math.min(1, e * 6)
  self:SetAlpha(self.cur)
end)

---------------------------------------------------------------------------
-- Module hooks
---------------------------------------------------------------------------
function L:Setup()
  off = not Z.P.look.startOn
  if not IsMouselooking() then
    UncenterCursor()
  end
  Z.On("PLAYER_LOGOUT", function()
    UncenterCursor()
  end)
  local beat, since = CreateFrame("Frame", "CrosshairZHeartbeat", UIParent), 0
  beat:SetScript("OnUpdate", function(_, elapsed)
    since = since + elapsed
    if since >= 0.15 then
      since = 0
      Update()
    end
  end)
  -- a loading screen ends mouse look; the heartbeat starts it again afterwards
  Z.On("LOADING_SCREEN_ENABLED", Stop)
  Z.On("CINEMATIC_START", Stop)
  Z.On("PLAY_MOVIE", Stop)
  Z.On("BARBER_SHOP_OPEN", Stop)
  Z.Send("LOOKMODE")
  -- an older copy of the addon running next to this one fights over the mouse
  if _G.CrosshairZ_ToggleKey or _G.CrosshairZRadial1 or _G.CrosshairZFrame then
    L.oldCopy = true
    Z.After(6, function()
      Z.Print("|cffff5050An older Crosshair Z is also loaded and will break this one.|r Close the game, delete the CrosshairZ folder in Interface\\AddOns, and install 1.0.0 again.")
    end)
  end
  Z.On("PLAYER_REGEN_DISABLED", Update)
  Z.On("CINEMATIC_STOP", Update)
  Z.On("STOP_MOVIE", Update)
  if Z.firstRun then
    -- keys from earlier versions move to the new key names
    local moved = false
    local RENAMED = {
      CROSSHAIRZ_TOGGLE = "CROSSHAIRZ_LOOK",
      ["CLICK CrosshairZCycleNext:LeftButton"] = "CLICK CrosshairZNextEnemy:LeftButton",
      ["CLICK CrosshairZCyclePrevious:LeftButton"] = "CLICK CrosshairZPrevEnemy:LeftButton"
    }
    for old, new in pairs(RENAMED) do
      local keys = {Z.CallAll(GetBindingKey, old)}
      for _, key in ipairs(keys) do
        if type(key) == "string" and not GetBindingKey(new) then
          pcall(SetBinding, key, new)
          moved = true
        end
      end
    end
    -- new players get middle mouse as the toggle, if it's free
    if not GetBindingKey("CROSSHAIRZ_LOOK") and GetBindingAction and GetBindingAction("BUTTON3") == "" then
      pcall(SetBinding, "BUTTON3", "CROSSHAIRZ_LOOK")
      moved = true
    end
    if moved then
      pcall(SaveBindings, GetCurrentBindingSet())
    end
  end
end

function L:Apply()
  wipe(watch)
  for name in (Z.P.look.watchlist or ""):gmatch("[%w_]+") do
    watch[#watch + 1] = name
  end
  if not (Z.Camera and Z.Camera.Yield()) then
    local speed = Z.P.look.turnSpeed
    Z.SetCVar("cameraYawMoveSpeed", speed)
    Z.SetCVar("cameraPitchMoveSpeed", math.floor(speed / 2))
  end
  -- park the hidden cursor on the crosshair so @mouseover and @cursor work
  local h = UIParent:GetHeight()
  if h and h > 0 then
    local y = 0.5 + (Z.CrosshairY and Z.CrosshairY() or 0) / h
    cursorY = string.format("%.3f", Z.Clamp(y, 0.05, 0.95))
    if not IsMouselooking() then
      Z.SetCVar("CursorCenteredYPos", cursorY)
    end
  end
end

function L:Stop()
  off = true
  Stop()
end
