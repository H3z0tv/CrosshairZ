-- Crosshair Z
-- Photo Mode: hides the whole interface and the crosshair and slowly turns the
-- camera around your character. The key again, Esc, or a fight ends it.
-- The interface is faded to invisible rather than hidden, so ending it always
-- works, in combat too.

local _, Z = ...
local P = Z.Module("Photo")
Z.Photo = P

local on = false
local saved = {} -- alpha and nameplate settings to put back
local PLATE_CVARS = {"nameplateShowEnemies", "nameplateShowFriends"}

function P.IsOn()
  return on
end

local function Spin(start)
  if start then
    if Z.P.photo.spin and MoveViewRightStart then
      pcall(MoveViewRightStart, Z.P.photo.speed or 0.06)
    end
  elseif MoveViewRightStop then
    pcall(MoveViewRightStop)
  end
end

local function RestorePlates()
  if not saved.plates then
    return
  end
  if InCombatLockdown() then
    Z.OutOfCombat("photoplates", RestorePlates)
    return
  end
  for k, v in pairs(saved.plates) do
    pcall(SetCVar, k, v)
  end
  saved.plates = nil
end

local function Leave()
  if not on then
    return
  end
  on = false
  Spin(false)
  UIParent:SetAlpha(saved.alpha or 1)
  RestorePlates()
  Z.Send("PHOTO", false)
  if Z.Look and Z.Look.Update then
    Z.Look.Update()
  end
end

function P.Start()
  if on then
    return
  end
  if InCombatLockdown() then
    Z.Print("Photo Mode can't start in combat.")
    return
  end
  if Z.Panel and Z.Panel.Hide then
    Z.Panel.Hide()
  end
  on = true
  Z.Send("PHOTO", true)
  -- Aim Mode steps aside first, so the camera isn't turned by the mouse
  if Z.Look and Z.Look.Update then
    Z.Look.Update()
  end
  saved.alpha = UIParent:GetAlpha()
  UIParent:SetAlpha(0)
  if Z.P.photo.plates and GetCVar then
    saved.plates = {}
    for _, k in ipairs(PLATE_CVARS) do
      saved.plates[k] = GetCVar(k)
      pcall(SetCVar, k, "0")
    end
  end
  Spin(true)
end

P.Leave = Leave

function P.Toggle()
  if on then
    Leave()
  else
    P.Start()
  end
end

-- leave on a fight, a loading screen, or when the game menu opens (Esc)
for _, event in ipairs({"PLAYER_REGEN_DISABLED", "LOADING_SCREEN_ENABLED", "PLAYER_LEAVING_WORLD"}) do
  pcall(Z.On, event, Leave)
end
if GameMenuFrame then
  GameMenuFrame:HookScript("OnShow", Leave)
end

function P:Stop()
  Leave()
end
