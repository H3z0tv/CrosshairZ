-- Crosshair Z
-- Mouse Actions: while Aim Mode is on, mouse clicks (with Shift, Ctrl or
-- Alt) run your chosen actions instead of turning the camera.
-- Also here: built-in crosshair actions that need no macro, spells that go
-- where you aim (mouse and, if wanted, keyboard), and Healer Mode.

local _, Z = ...
local C = Z.Module("Clicks")

---------------------------------------------------------------------------
-- Bars
---------------------------------------------------------------------------
-- binding prefix, name, Blizzard button prefix, Blizzard bar frame, first action slot
local BARS = {
  {"ACTIONBUTTON", "Bar 1", "ActionButton", nil, 1},
  {"MULTIACTIONBAR1BUTTON", "Bar 2", "MultiBarBottomLeftButton", "MultiBarBottomLeft", 61},
  {"MULTIACTIONBAR2BUTTON", "Bar 3", "MultiBarBottomRightButton", "MultiBarBottomRight", 49},
  {"MULTIACTIONBAR3BUTTON", "Bar 4", "MultiBarRightButton", "MultiBarRight", 25},
  {"MULTIACTIONBAR4BUTTON", "Bar 5", "MultiBarLeftButton", "MultiBarLeft", 37},
  {"MULTIACTIONBAR5BUTTON", "Bar 6", "MultiBar5Button", "MultiBar5", 145},
  {"MULTIACTIONBAR6BUTTON", "Bar 7", "MultiBar6Button", "MultiBar6", 157},
  {"MULTIACTIONBAR7BUTTON", "Bar 8", "MultiBar7Button", "MultiBar7", 169}
}

-- command -> {bar, index}
local BAR_OF = {}
for _, bar in ipairs(BARS) do
  for i = 1, 12 do
    BAR_OF[bar[1] .. i] = {bar = bar, i = i}
  end
end

---------------------------------------------------------------------------
-- Built-in actions (run from our own hidden buttons, no macro needed)
---------------------------------------------------------------------------
-- The hidden cursor sits on the crosshair while Aim Mode runs, so "mouseover"
-- is whatever the crosshair is on; the soft enemy target is the fallback.
local AIM = "[@mouseover,harm,nodead][@softenemy,exists]"
C.BUILTIN = {
  AIMTARGET = {"Target What I Aim At", "/target [@mouseover,exists][@softenemy,exists][@softinteract,exists]"},
  AIMATTACK = {"Attack What I Aim At", "/target " .. AIM .. "\n/startattack"},
  AIMPET = {"Send Pet At What I Aim At", "/petattack " .. AIM .. "[]"},
  AIMPING = {"Ping What I Aim At", "/ping [@mouseover,exists][@softenemy,exists]"},
  AIMSKULL = {"Skull On What I Aim At", "/tm [@mouseover,exists][@softenemy,exists] 8"},
  AIMCROSS = {"Cross On What I Aim At", "/tm [@mouseover,exists][@softenemy,exists] 7"},
  AIMNOMARK = {"Remove Marker From What I Aim At", "/tm [@mouseover,exists][@softenemy,exists] 0"}
}
local BUILTIN_ORDER = {"AIMTARGET", "AIMATTACK", "AIMPET", "AIMPING", "AIMSKULL", "AIMCROSS", "AIMNOMARK"}

-- Choices offered for each click
C.ACTIONS = {}
for _, bar in ipairs(BARS) do
  for i = 1, 12 do
    C.ACTIONS[#C.ACTIONS + 1] = {bar[1] .. i, bar[2] .. " Button " .. i}
  end
end
for _, key in ipairs(BUILTIN_ORDER) do
  C.ACTIONS[#C.ACTIONS + 1] = {key, C.BUILTIN[key][1]}
end
for _, extra in ipairs({
  {"MACRO", "Run A Macro (pick below)"}, {"INTERACTTARGET", "Interact"}, {"TARGETNEARESTENEMY", "Target Nearest Enemy"},
  {"FOCUSTARGET", "Focus Target"}, {"CLEARTARGET", "Clear Target"}, {"JUMP", "Jump"},
  {"CAMERA", "Turn Camera (game default)"}
}) do
  C.ACTIONS[#C.ACTIONS + 1] = extra
end

-- Your macros (account and character), for the macro picker
function C.Macros()
  local list = {}
  if not GetNumMacros or not GetMacroInfo then
    return list
  end
  local account, character = GetNumMacros()
  local total = (MAX_ACCOUNT_MACROS or 120) + (character or 0)
  local function Add(i)
    local name, icon = GetMacroInfo(i)
    if name and name ~= "" then
      list[#list + 1] = {name = name, icon = icon}
    end
  end
  for i = 1, account or 0 do
    Add(i)
  end
  for i = (MAX_ACCOUNT_MACROS or 120) + 1, total do
    Add(i)
  end
  return list
end

---------------------------------------------------------------------------
-- Is a bar turned off in Edit Mode? (its buttons do nothing then)
---------------------------------------------------------------------------
function C.BarOff(command)
  local b = command and BAR_OF[command]
  if not b or not b.bar[4] then
    return nil
  end
  local f = _G[b.bar[4]]
  if type(f) ~= "table" or not f.IsShown then
    return nil
  end
  local ok, shown = pcall(f.IsShown, f)
  if ok and not Z.Secret(shown) and not shown then
    return b.bar[2]
  end
end

-- the bars used by your clicks that are turned off, as text (or nil)
function C.OffBarsText()
  local p = Z.P and Z.P.clicks
  if not p or not p.enabled then
    return nil
  end
  local off, seen = {}, {}
  for _, k in ipairs(Z.CLICK_KEYS) do
    local name = C.BarOff(p.binds[k.key])
    if name and not seen[name] then
      seen[name] = true
      off[#off + 1] = name
    end
  end
  if #off == 0 then
    return nil
  end
  return table.concat(off, ", ")
end

---------------------------------------------------------------------------
-- Spells that go where you aim
---------------------------------------------------------------------------
local groundText, groundSet
local function IsGround(name)
  local text = Z.P.clicks.ground or ""
  if text ~= groundText then
    groundText, groundSet = text, {}
    for part in text:gmatch("[^,\n]+") do
      local n = part:match("^%s*(.-)%s*$"):lower()
      if n ~= "" then
        groundSet[n] = true
      end
    end
  end
  return name and groundSet[name:lower()] or false
end

local function SlotOf(command)
  local b = BAR_OF[command]
  if not b then
    return nil
  end
  local button = _G[b.bar[3] .. b.i]
  if type(button) == "table" then
    local slot = button.action
    if type(slot) ~= "number" and button.GetAttribute then
      local ok, a = pcall(button.GetAttribute, button, "action")
      slot = ok and tonumber(a) or nil
    end
    if type(slot) == "number" and not Z.Secret(slot) and slot > 0 then
      return slot
    end
  end
  return b.bar[5] + b.i - 1
end

-- Bar 1 swaps pages for forms and stealth, and a page swap in combat can't
-- be followed, so for those classes Bar 1 keeps the game's own binding.
local function Bar1Swaps()
  local _, class = UnitClass("player")
  if class == "DRUID" or class == "ROGUE" then
    return true
  end
  local function Has(fn)
    return fn and Z.Call(fn) and true or false
  end
  return Has(HasBonusActionBar) or Has(HasOverrideActionBar) or Has(HasVehicleActionBar) or Has(HasTempShapeshiftActionBar)
end

local function SpellName(id)
  if C_Spell and C_Spell.GetSpellName then
    return Z.Call(C_Spell.GetSpellName, id)
  end
  if GetSpellInfo then
    return (Z.Call(GetSpellInfo, id))
  end
end

local function Kind(id)
  local harm = C_Spell and C_Spell.IsSpellHarmful and Z.Call(C_Spell.IsSpellHarmful, id)
  local help = C_Spell and C_Spell.IsSpellHelpful and Z.Call(C_Spell.IsSpellHelpful, id)
  if Z.Secret(harm) or Z.Secret(help) then
    return nil
  end
  if harm then
    return "harm"
  elseif help then
    return "help"
  end
end

-- Macro text for a bar button's spell: normal and Healer Mode, or nil to keep
-- the plain binding (macros, items, self buffs).
local function SpellTexts(command)
  if not BAR_OF[command] then
    return nil
  end
  if command:find("^ACTIONBUTTON") and Bar1Swaps() then
    return nil
  end
  local slot = SlotOf(command)
  if not slot or not GetActionInfo then
    return nil
  end
  local kind, id = Z.CallAll(GetActionInfo, slot)
  if kind ~= "spell" or type(id) ~= "number" or Z.Secret(id) then
    return nil
  end
  local name = SpellName(id)
  if type(name) ~= "string" or Z.Secret(name) or name == "" then
    return nil
  end
  if IsGround(name) then
    local t = "/cast [@cursor] " .. name
    return t, t
  end
  local k = Kind(id)
  if k == "harm" then
    local t = "/cast " .. AIM .. "[] " .. name
    return t, t
  elseif k == "help" then
    return "/cast [@mouseover,help,nodead][] " .. name,
      "/cast [@mouseover,help,nodead][@target,help,nodead][@player] " .. name
  end
end

---------------------------------------------------------------------------
-- Hidden buttons and Healer Mode
---------------------------------------------------------------------------
local proxies = {} -- name -> button
local healKey -- the Healer Mode switch
local healOn = false

local HEAL_SWITCH = [[
  local on = not self:GetAttribute("on")
  self:SetAttribute("on", on)
  local key = on and "zheal" or "znorm"
  for i = 1, self:GetAttribute("count") or 0 do
    local p = self:GetFrameRef("p" .. i)
    if p then
      local text = p:GetAttribute(key)
      if text then
        p:SetAttribute("macrotext", text)
      end
    end
  end
]]

local function HealSwitch()
  if healKey or not SecureHandlerWrapScript then
    return healKey
  end
  local ok, b = pcall(CreateFrame, "Button", "CrosshairZHealMode", UIParent, "SecureHandlerClickTemplate")
  if not ok or not b then
    return nil
  end
  b:SetSize(1, 1)
  b:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", -20, -20)
  b:RegisterForClicks("AnyDown")
  b:SetAttribute("count", 0)
  b:SetAttribute("_onclick", HEAL_SWITCH)
  b:HookScript("OnClick", function(self)
    healOn = self:GetAttribute("on") and true or false
    Z.Send("HEALMODE", healOn)
  end)
  healKey = b
  return b
end
HealSwitch()

function C.HealOn()
  return healOn
end

local function Proxy(name)
  local b = proxies[name]
  if b then
    return b
  end
  local ok
  ok, b = pcall(CreateFrame, "Button", name, UIParent, "SecureActionButtonTemplate")
  if not ok or not b then
    return nil
  end
  b:SetSize(1, 1)
  b:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", -20, -20)
  b:RegisterForClicks("AnyUp", "AnyDown")
  b:SetAttribute("type", "macro")
  proxies[name] = b
  local sw = HealSwitch()
  if sw then
    local n = (sw:GetAttribute("count") or 0) + 1
    sw:SetFrameRef("p" .. n, b)
    sw:SetAttribute("count", n)
  end
  return b
end

-- out of combat only
local function SetTexts(b, normal, heal)
  b:SetAttribute("znorm", normal)
  b:SetAttribute("zheal", heal or normal)
  local on = healKey and healKey:GetAttribute("on")
  b:SetAttribute("macrotext", on and (heal or normal) or normal)
end

-- What a command becomes: a CLICK on one of our buttons, or itself
local function Route(command, proxyName)
  local builtin = C.BUILTIN[command]
  if builtin then
    local b = Proxy(proxyName)
    if b then
      SetTexts(b, builtin[2])
      return "CLICK " .. proxyName .. ":LeftButton"
    end
  end
  if Z.P.clicks.aimSpells or (proxyName:find("Key") and Z.P.clicks.aimKeys) then
    local normal, heal = SpellTexts(command)
    if normal then
      local b = Proxy(proxyName)
      if b then
        SetTexts(b, normal, heal)
        return "CLICK " .. proxyName .. ":LeftButton"
      end
    end
  end
  return command
end

---------------------------------------------------------------------------
-- Mouse clicks
---------------------------------------------------------------------------
-- What each click is bound to right now (key -> command). Bindings are only
-- touched when they really change, so mouse look is never disturbed by
-- settings being applied again.
local applied = {}
local stale = false

local function Bind(key, command)
  if applied[key] == command then
    return
  end
  if pcall(SetMouselookOverrideBinding, key, command) then
    applied[key] = command
  end
end

local function Clear()
  for key in pairs(applied) do
    pcall(SetMouselookOverrideBinding, key, nil)
    applied[key] = nil
  end
end

---------------------------------------------------------------------------
-- Keyboard keys of the bars (Spells Go Where You Aim, optional)
---------------------------------------------------------------------------
local keyOwner = CreateFrame("Frame", nil, UIParent)
local keysOn = false

local function HouseEditor()
  return C_HouseEditor and C_HouseEditor.IsHouseEditorActive and Z.Call(C_HouseEditor.IsHouseEditorActive) and true or false
end
C.HouseEditor = HouseEditor

local function UpdateKeys()
  if keysOn then
    ClearOverrideBindings(keyOwner)
    keysOn = false
  end
  local p = Z.P.clicks
  if not (p.enabled and p.aimKeys) or HouseEditor() or not SetOverrideBindingClick then
    return
  end
  local n = 0
  for _, bar in ipairs(BARS) do
    for i = 1, 12 do
      n = n + 1
      local command = bar[1] .. i
      local keys = {Z.CallAll(GetBindingKey, command)}
      local routed
      for _, key in ipairs(keys) do
        -- mouse buttons and the wheel are left alone
        if type(key) == "string" and not key:find("BUTTON%d") and not key:find("MOUSEWHEEL") then
          routed = routed or Route(command, "CrosshairZKey" .. n)
          if routed ~= command then
            local target = routed:match("^CLICK ([^:]+)")
            pcall(SetOverrideBindingClick, keyOwner, false, key, target, "LeftButton")
            keysOn = true
          end
        end
      end
    end
  end
end

---------------------------------------------------------------------------
-- Applying
---------------------------------------------------------------------------
function C.Update()
  if InCombatLockdown() then
    Z.OutOfCombat("clicks", C.Update)
    return
  end
  local p = Z.P.clicks
  UpdateKeys()
  if not p.enabled or not SetMouselookOverrideBinding then
    Clear()
    return
  end
  -- the game can drop our click bindings; set them again, but never while the
  -- camera is being turned
  if stale and not IsMouselooking() then
    stale = false
    wipe(applied)
  end
  for n, k in ipairs(Z.CLICK_KEYS) do
    local action = p.binds[k.key]
    local command
    if action == "MACRO" then
      local name = p.macros[k.key]
      local exists = name and name ~= "" and GetMacroIndexByName and (GetMacroIndexByName(name) or 0) > 0
      if exists then
        command = "MACRO " .. name
      else
        -- no such macro here: use the plain action instead of a dead click
        command = Route(Z.CLICK_FALLBACK[k.key], "CrosshairZClick" .. n)
      end
    elseif action and action ~= "CAMERA" then
      command = Route(action, "CrosshairZClick" .. n)
    end
    Bind(k.key, command)
  end
end

-- Which click runs a binding (for keybind labels on the Prompts)
function C.ClickFor(binding)
  local p = Z.P.clicks
  if not p.enabled then
    return nil
  end
  for _, k in ipairs(Z.CLICK_KEYS) do
    if p.binds[k.key] == binding then
      return k.key
    end
  end
end

-- bar contents change often; follow them a moment later, out of combat
local soon = false
local function Soon()
  if soon then
    return
  end
  soon = true
  Z.After(0.3, function()
    soon = false
    if Z.P then
      C.Update()
    end
  end)
end

local function Refresh()
  stale = true
  Soon()
end

for _, event in ipairs({"UPDATE_MACROS", "ACTIONBAR_SLOT_CHANGED", "SPELLS_CHANGED", "UPDATE_BONUS_ACTIONBAR",
  "UPDATE_OVERRIDE_ACTIONBAR", "UPDATE_VEHICLE_ACTIONBAR", "PLAYER_SPECIALIZATION_CHANGED"}) do
  pcall(Z.On, event, Soon)
end
for _, event in ipairs({"UPDATE_BINDINGS", "PLAYER_ENTERING_WORLD", "HOUSE_EDITOR_MODE_CHANGED"}) do
  pcall(Z.On, event, Refresh)
end
Z.Listen("LOOK", function(on)
  if not on and stale and Z.P then
    Soon()
  end
end)

function C:Apply()
  C.Update()
end

function C:Stop()
  if not InCombatLockdown() then
    Clear()
    if keysOn then
      ClearOverrideBindings(keyOwner)
      keysOn = false
    end
  end
end
