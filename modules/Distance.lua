-- Crosshair Z
-- Distance: how far your target is, shown by the crosshair. The game gives no
-- exact distance, so it is measured with the ranges of the spells on your bars:
-- the shortest range your target is inside of gives "< 30 yd", and when it is
-- outside all of them, the longest one gives "> 40 yd".

local _, Z = ...
local D = Z.Module("Distance")

local f = CreateFrame("Frame", "CrosshairZDistance", UIParent)
f:SetSize(80, 16)
f:SetFrameStrata("HIGH")
f:Hide()
f.text = f:CreateFontString(nil, "OVERLAY")
f.text:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
f.text:SetPoint("CENTER")

---------------------------------------------------------------------------
-- Spells to measure with: one per range, from your action bars
---------------------------------------------------------------------------
local ladder -- sorted list of {range, spellID}
local function Build()
  ladder = {}
  if not GetActionInfo or not C_Spell or not C_Spell.GetSpellInfo then
    return
  end
  local byRange = {}
  for slot = 1, 180 do
    local kind, id = Z.CallAll(GetActionInfo, slot)
    if kind == "spell" and type(id) == "number" and not Z.Secret(id) then
      local info = Z.Call(C_Spell.GetSpellInfo, id)
      local r = type(info) == "table" and info.maxRange
      if type(r) == "number" and not Z.Secret(r) and r > 0 and r <= 100 and not byRange[r] then
        byRange[r] = id
      end
    end
  end
  for r, id in pairs(byRange) do
    ladder[#ladder + 1] = {r, id}
  end
  table.sort(ladder, function(a, b)
    return a[1] < b[1]
  end)
end

local function InRange(id)
  local v = Z.Call(C_Spell.IsSpellInRange, id, "target")
  if v == nil then
    return nil
  end
  return v == true or v == 1
end

-- text for the target's distance, or nil
local function Measure()
  if not ladder then
    Build()
  end
  local inside, outside
  for _, step in ipairs(ladder) do
    local v = InRange(step[2])
    if v == true then
      inside = inside or step[1]
    elseif v == false then
      outside = step[1]
    end
  end
  -- melee: the game's own 5 yard check (auto attack)
  local melee = InRange(6603)
  if melee == true then
    inside = 5
  end
  if inside then
    return string.format("< %d yd", math.floor(inside + 0.5))
  elseif outside then
    return string.format("> %d yd", math.floor(outside + 0.5))
  end
end

---------------------------------------------------------------------------
local COLORS = {
  melee = {0.35, 1, 0.4},
  ranged = {1, 0.85, 0.2},
  out = {1, 0.35, 0.35}
}

local function Place()
  local p = Z.P.distance
  local reticle = _G.CrosshairZReticle
  f:ClearAllPoints()
  f.text:SetFont(STANDARD_TEXT_FONT, p.size or 11, "OUTLINE")
  if not reticle then
    f:SetPoint("CENTER", UIParent, "CENTER", 0, -40)
    return
  end
  if p.place == "above" then
    f:SetPoint("BOTTOM", reticle, "TOP", 0, 2)
  elseif p.place == "left" then
    f:SetPoint("RIGHT", reticle, "LEFT", -4, 0)
    f.text:SetJustifyH("RIGHT")
  elseif p.place == "right" then
    f:SetPoint("LEFT", reticle, "RIGHT", 4, 0)
  else
    f:SetPoint("TOP", reticle, "BOTTOM", 0, -2)
  end
end

local function Update()
  local p = Z.P and Z.P.distance
  local show = p and p.enabled and Z.Truthy(UnitExists, "target") and not Z.Truthy(UnitIsUnit, "target", "player")
  if show and p.combat and not InCombatLockdown() then
    show = false
  end
  local reticle = _G.CrosshairZReticle
  if show and reticle and not reticle:IsVisible() and not Z.Previewing() then
    show = false
  end
  if Z.Photo and Z.Photo.IsOn and Z.Photo.IsOn() then
    show = false
  end
  local text = show and Measure()
  if not text then
    f:Hide()
    return
  end
  f.text:SetText(text)
  local c = {1, 1, 1}
  if p.color then
    local band = Z.Reticle and Z.Reticle.Range and Z.Reticle.Range("target")
    if band and COLORS[band] then
      c = COLORS[band]
    elseif text:find("^>") then
      c = COLORS.out
    end
  end
  f.text:SetTextColor(c[1], c[2], c[3])
  f:Show()
end

local function Rebuild()
  ladder = nil
end
for _, event in ipairs({"ACTIONBAR_SLOT_CHANGED", "SPELLS_CHANGED", "PLAYER_SPECIALIZATION_CHANGED"}) do
  pcall(Z.On, event, Rebuild)
end
Z.On("PLAYER_TARGET_CHANGED", function()
  if Z.P then
    Update()
  end
end)

function D:Apply()
  Place()
  Update()
end

function D:Setup()
  Z.Every(0.2, function()
    if Z.P then
      Update()
    end
  end)
end

function D:Stop()
  f:Hide()
end

D.Measure = Measure
