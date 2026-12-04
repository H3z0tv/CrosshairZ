-- Crosshair Z
-- Party cycle keys: step through your party or raid as your target, with the
-- picked member's name and health under the crosshair. Also the small tag
-- that shows while Healer Mode is on.

local _, Z = ...
local G = Z.Module("Party")

---------------------------------------------------------------------------
-- Cycle keys (secure, so they work in combat)
---------------------------------------------------------------------------
-- Builds the member list on every press, moves one step and targets that unit.
local STEP = [[
  local state = self:GetFrameRef("state") or self
  local raid = SecureCmdOptionParse("[group:raid] 1") == "1"
  local list = newtable()
  local n = 0
  if not raid and not state:GetAttribute("skipself") then
    n = n + 1
    list[n] = "player"
  end
  local prefix = raid and "raid" or "party"
  for i = 1, raid and 40 or 4 do
    local unit = prefix .. i
    if UnitExists(unit) then
      n = n + 1
      list[n] = unit
    end
  end
  if n == 0 then
    self:SetAttribute("type", nil)
    return
  end
  local at = (state:GetAttribute("at") or 0) + self:GetAttribute("dir")
  if at > n then
    at = 1
  elseif at < 1 then
    at = n
  end
  state:SetAttribute("at", at)
  self:SetAttribute("type", "target")
  self:SetAttribute("unit", list[at])
]]

local buttons = {}
local function CycleKey(name, dir, state)
  if not SecureHandlerWrapScript then
    return nil
  end
  local ok, b = pcall(CreateFrame, "Button", name, UIParent, "SecureActionButtonTemplate, SecureHandlerBaseTemplate")
  if not ok or not b then
    return nil
  end
  b:SetSize(1, 1)
  b:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", -20, -20)
  -- one step per press, on the press itself
  b:RegisterForClicks("AnyDown")
  b:SetAttribute("dir", dir)
  if state then
    b:SetFrameRef("state", state)
  end
  SecureHandlerWrapScript(b, "PreClick", b, STEP)
  buttons[#buttons + 1] = b
  return b
end
local nextKey = CycleKey("CrosshairZPartyNext", 1)
CycleKey("CrosshairZPartyPrev", -1, nextKey)

---------------------------------------------------------------------------
-- Name and health under the crosshair
---------------------------------------------------------------------------
local hud = CreateFrame("Frame", "CrosshairZPartyHud", UIParent)
hud:SetSize(140, 30)
hud:SetFrameStrata("HIGH")
hud:Hide()
hud.name = hud:CreateFontString(nil, "OVERLAY")
hud.name:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
hud.name:SetPoint("TOP")
hud.bg = hud:CreateTexture(nil, "BACKGROUND")
hud.bg:SetSize(120, 6)
hud.bg:SetPoint("TOP", hud.name, "BOTTOM", 0, -4)
hud.bg:SetColorTexture(0, 0, 0, 0.6)
hud.bar = CreateFrame("StatusBar", nil, hud)
hud.bar:SetPoint("TOPLEFT", hud.bg, "TOPLEFT", 1, -1)
hud.bar:SetPoint("BOTTOMRIGHT", hud.bg, "BOTTOMRIGHT", -1, 1)
hud.bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
hud.bar:SetMinMaxValues(0, 1)

local function InGroup(unit)
  local party = Z.Call(UnitInParty, unit)
  local raid = Z.Call(UnitInRaid, unit)
  if Z.Secret(party) or Z.Secret(raid) then
    return false
  end
  return (party or raid) and true or false
end

local function Health()
  local bar = hud.bar
  if UnitHealthPercent then
    bar:SetMinMaxValues(0, 1)
    local ok = pcall(function()
      bar:SetValue(UnitHealthPercent("target", true, CurveConstants and CurveConstants.ZeroToOne))
    end)
    if ok then
      return
    end
  end
  pcall(function()
    bar:SetMinMaxValues(0, UnitHealthMax("target"))
    bar:SetValue(UnitHealth("target"))
  end)
end

local function Update()
  local show = Z.P and Z.P.party.hud and Z.Truthy(UnitExists, "target") and not Z.Truthy(UnitIsUnit, "target", "player") and
                 InGroup("target")
  if not show then
    hud:Hide()
    return
  end
  local reticle = _G.CrosshairZReticle
  hud:ClearAllPoints()
  if reticle then
    hud:SetPoint("TOP", reticle, "BOTTOM", 0, -22)
  else
    hud:SetPoint("CENTER", UIParent, "CENTER", 0, -60)
  end
  local r, g, b = 0.4, 1, 0.5
  local _, class = Z.CallAll(UnitClass, "target")
  local c = type(class) == "string" and not Z.Secret(class) and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  if c then
    r, g, b = c.r, c.g, c.b
  end
  local name = Z.Call(UnitName, "target")
  pcall(hud.name.SetText, hud.name, name or "")
  hud.name:SetTextColor(r, g, b)
  hud.bar:SetStatusBarColor(r, g, b)
  local dead = Z.Call(UnitIsDeadOrGhost, "target")
  hud:SetAlpha((dead and not Z.Secret(dead)) and 0.45 or 1)
  Health()
  hud:Show()
end
G.Update = Update

Z.On("PLAYER_TARGET_CHANGED", Update)
Z.On("GROUP_ROSTER_UPDATE", Update)
Z.OnUnit("UNIT_HEALTH", {"target"}, Health)
Z.OnUnit("UNIT_MAXHEALTH", {"target"}, Health)

---------------------------------------------------------------------------
-- Healer Mode tag
---------------------------------------------------------------------------
local heal = CreateFrame("Frame", "CrosshairZHealTag", UIParent)
heal:SetSize(120, 16)
heal:SetFrameStrata("HIGH")
heal.text = heal:CreateFontString(nil, "OVERLAY")
heal.text:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
heal.text:SetPoint("CENTER")
heal.text:SetText("+ HEALER MODE")
heal.text:SetTextColor(0.35, 1, 0.55)
heal:Hide()
Z.Listen("HEALMODE", function(on)
  local reticle = _G.CrosshairZReticle
  heal:ClearAllPoints()
  if reticle then
    heal:SetPoint("BOTTOM", reticle, "TOP", 0, 14)
  else
    heal:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
  end
  heal:SetShown(on and true or false)
end)

---------------------------------------------------------------------------
function G:Apply()
  if InCombatLockdown() then
    Z.OutOfCombat("party", function()
      G:Apply()
    end)
    return
  end
  if nextKey then
    nextKey:SetAttribute("skipself", Z.P.party.skipSelf and true or false)
  end
  Update()
end

function G:Stop()
  hud:Hide()
end
