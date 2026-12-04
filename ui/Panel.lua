-- Crosshair Z
-- The settings window: a slim top strip, a sidebar with the pages grouped
-- under headings, a framed page with its heading and one smooth-scrolling
-- column of settings, and a footer.

local _, Z = ...
local W = Z.W
local C = W.C
local P = {}
Z.Panel = P

local WIDTH, HEIGHT = 900, 690
local EDGE = 10 -- gap around the sidebar and the page
local TOP = 34 -- top strip
local SIDE = 176 -- sidebar width
local FOOT = 40 -- footer under the page
local HEAD = 70 -- page heading inside the page frame
local INSET, PAD = 12, 18 -- content frame inside the page, column inside the content
local MAIN = WIDTH - SIDE - EDGE * 3
local COLUMN = MAIN - INSET * 2 - PAD * 2 - 12

local frame
local pages = {}
local current
local navItems = {}

function P.IsOpen()
  return frame ~= nil and frame:IsShown()
end

---------------------------------------------------------------------------
-- Confirm dialog
---------------------------------------------------------------------------
local confirm
function P.Confirm(text, onYes)
  if not confirm then
    confirm = CreateFrame("Frame", "CrosshairZConfirm", UIParent)
    confirm:SetSize(400, 150)
    confirm:SetPoint("CENTER", 0, 100)
    confirm:SetFrameStrata("FULLSCREEN_DIALOG")
    confirm:EnableMouse(true)
    W.Fill(confirm, C.side)
    W.Outline(confirm, C.line)
    confirm.text = W.Text(confirm, 13, C.text, "CENTER")
    confirm.text:SetWordWrap(true)
    confirm.text:SetPoint("TOPLEFT", 22, -24)
    confirm.text:SetPoint("TOPRIGHT", -22, -24)
    confirm.yes = W.AccentButton(confirm, "Yes", 130, 30)
    confirm.yes:SetPoint("BOTTOMRIGHT", confirm, "BOTTOM", -6, 18)
    confirm.no = W.Button(confirm, "Cancel", 130, 30, function()
      confirm:Hide()
    end)
    confirm.no:SetPoint("BOTTOMLEFT", confirm, "BOTTOM", 6, 18)
    table.insert(UISpecialFrames, "CrosshairZConfirm")
  end
  confirm.text:SetText(text)
  confirm.yes:SetScript("OnClick", function()
    confirm:Hide()
    onYes()
  end)
  confirm:Show()
end

---------------------------------------------------------------------------
-- Pages
---------------------------------------------------------------------------
local function PageByKey(key)
  for _, page in ipairs(Z.Pages) do
    if page.key == key then
      return page
    end
  end
end

local function BuildPage(page)
  local host = CreateFrame("Frame", nil, frame.view)
  host:SetWidth(COLUMN)
  local list = {}
  local y = 0
  if page.build then
    y = -(page.build(host, COLUMN, list) or 0)
  else
    local cards = {}
    for _, card in ipairs(W.Resolve(page.cards) or {}) do
      local f = W.Card(host, card, COLUMN, list)
      cards[#cards + 1] = {f = f, card = card}
    end
    -- restacks the sections after rows or whole sections show or hide
    function host.Relayout()
      local yy = 0
      for _, c in ipairs(cards) do
        local show = not c.card.visible or c.card.visible()
        c.f:SetShown(show and true or false)
        if show then
          local h = c.f.Relayout()
          c.f:ClearAllPoints()
          c.f:SetPoint("TOPLEFT", 0, yy)
          yy = yy - h - 14
        end
      end
      host:SetHeight(math.max(10, -yy + 10))
      host.tall = math.max(10, -yy + 10)
    end
    host.Relayout()
    y = -(host.tall - 10)
  end
  host:SetHeight(math.max(10, -y + 10))
  host.tall = math.max(10, -y + 10)
  host.refreshers = list
  host.key = {}
  return host
end

-- smooth scrolling
local scrollKey = {}
local function ScrollTo(target, snap)
  local view = frame.view
  local host = current and pages[current]
  local space = view:GetHeight() or 400
  local range = math.max(0, (host and host.tall or 0) - space)
  view.goal = Z.Clamp(target, 0, range)
  W.Glide(scrollKey, view.goal, function(v)
    view:SetVerticalScroll(v)
    if range > 0 then
      local size = math.max(30, space * space / (space + range))
      frame.thumb:SetHeight(size)
      frame.thumb:ClearAllPoints()
      frame.thumb:SetPoint("TOPRIGHT", frame.content, "TOPRIGHT", -5, -6 - (space - 12 - size) * (v / range))
      frame.thumb:Show()
    else
      frame.thumb:Hide()
    end
  end, 12, snap)
end

---------------------------------------------------------------------------
-- Sidebar
---------------------------------------------------------------------------
-- a small on/off switch, used for pages that can be turned on from the list
local function MiniSwitch(parent, path)
  local sw = CreateFrame("Button", nil, parent)
  sw:SetSize(28, 14)
  local track = sw:CreateTexture(nil, "ARTWORK")
  track:SetAllPoints()
  local knob = sw:CreateTexture(nil, "OVERLAY")
  knob:SetSize(10, 10)
  knob:SetColorTexture(1, 1, 1, 1)
  local key = {}
  local function Paint(v)
    local r, g, b = W.Accent()
    local o = C.off
    track:SetColorTexture(o[1] + (r * 0.85 - o[1]) * v, o[2] + (g * 0.85 - o[2]) * v, o[3] + (b * 0.85 - o[3]) * v, 1)
    knob:ClearAllPoints()
    knob:SetPoint("LEFT", sw, "LEFT", 2 + 14 * v, 0)
  end
  sw:SetScript("OnClick", function()
    Z.Set(path, not Z.Get(path))
    Z.ApplyAll()
    P.Refresh()
  end)
  function sw.Update(snap)
    W.Glide(key, Z.Get(path) and 1 or 0, Paint, 16, snap)
  end
  W.Tip(sw, "On / Off", "Turns this part of Crosshair Z on or off.")
  return sw
end

local function NavItem(parent, page, y, featured)
  local b = CreateFrame("Button", nil, parent)
  b:SetHeight(featured and 22 or 23)
  b:SetPoint("TOPLEFT", 0, y)
  b:SetPoint("TOPRIGHT", 0, y)
  W.Wash(b, 0, 0.05)
  b.on = b:CreateTexture(nil, "BACKGROUND", nil, 1)
  b.on:SetAllPoints()
  b.bar = b:CreateTexture(nil, "ARTWORK")
  b.bar:SetWidth(2)
  b.bar:SetPoint("TOPLEFT")
  b.bar:SetPoint("BOTTOMLEFT")
  if featured then
    b.dot = b:CreateTexture(nil, "ARTWORK")
    b.dot:SetSize(5, 5)
    b.dot:SetPoint("LEFT", 12, 0)
  end
  b.text = W.Text(b, featured and 11 or 12, C.text)
  b.text:SetPoint("LEFT", featured and 24 or 14, 0)
  b.text:SetPoint("RIGHT", page.toggle and -42 or -22, 0)
  b.text:SetText(page.title)
  if featured then
    b.text:SetFont(W.FONT, 11, "")
  end
  local arrow = W.Text(b, 11, C.muted, "RIGHT")
  arrow:SetPoint("RIGHT", -8, 0)
  arrow:SetText(">")
  if page.toggle then
    b.switch = MiniSwitch(b, page.toggle)
    b.switch:SetPoint("RIGHT", arrow, "LEFT", -6, 0)
  end
  b:SetScript("OnClick", function()
    P.Show(page.key)
  end)
  W.Tip(b, page.title, page.subtitle)
  function b.Update(snap)
    local r, g, bl = W.Accent()
    local here = current == page.key
    b.on:SetColorTexture(r, g, bl, here and 0.1 or 0)
    b.bar:SetColorTexture(r, g, bl, here and 1 or 0)
    if b.dot then
      b.dot:SetColorTexture(r, g, bl, 1)
    end
    b.text:SetTextColor(here and 1 or C.text[1], here and 1 or C.text[2], here and 1 or C.text[3])
    if b.switch then
      b.switch.Update(snap)
    end
  end
  navItems[#navItems + 1] = b
  return b
end

local FEATURED = {profiles = true, notes = true}

local function BuildSidebar()
  local side = CreateFrame("Frame", nil, frame)
  side:SetPoint("TOPLEFT", EDGE, -TOP)
  side:SetPoint("BOTTOMLEFT", EDGE, EDGE)
  side:SetWidth(SIDE)
  W.Fill(side, C.side)
  W.Outline(side, C.line)

  -- logo and name
  local logo = side:CreateTexture(nil, "ARTWORK")
  logo:SetSize(36, 36)
  logo:SetPoint("TOPLEFT", 10, -10)
  logo:SetTexture(Z.MEDIA .. "logo")
  local name = W.Text(side, 16)
  name:SetPoint("TOPLEFT", logo, "TOPRIGHT", 8, -3)
  name:SetText("Crosshair Z")
  frame.client = W.Text(side, 9, C.text)
  frame.client:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 1, -3)
  local mainline = not WOW_PROJECT_ID or not WOW_PROJECT_MAINLINE or WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
  frame.client:SetText(mainline and "MIDNIGHT" or "FOREVER")
  local rule = side:CreateTexture(nil, "ARTWORK")
  rule:SetHeight(1)
  rule:SetPoint("TOPLEFT", 8, -54)
  rule:SetPoint("TOPRIGHT", -8, -54)
  rule:SetColorTexture(C.line[1], C.line[2], C.line[3], C.line[4])

  -- featured pages
  local y = -58
  for _, page in ipairs(Z.Pages) do
    if FEATURED[page.key] then
      NavItem(side, page, y, true)
      y = y - 22
    end
  end
  local rule2 = side:CreateTexture(nil, "ARTWORK")
  rule2:SetHeight(1)
  rule2:SetPoint("TOPLEFT", 8, y - 4)
  rule2:SetPoint("TOPRIGHT", -8, y - 4)
  rule2:SetColorTexture(C.line[1], C.line[2], C.line[3], C.line[4])
  local listTop = y - 8

  -- tools at the bottom
  local ver = W.Text(side, 10, C.muted)
  ver:SetPoint("BOTTOMLEFT", 10, 8)
  ver:SetText("v" .. Z.version)
  local tools = {
    {"Layout: Move Prompts", function()
      P.Hide()
      Z.Assist.SetMoving(true)
    end},
    {"Setup Wizard", function()
      P.Hide()
      Z.Wizard.Open()
    end},
    {"Undo All Changes", function()
      P.Confirm("Put back your game settings and turn Crosshair Z off? The UI will reload.", Z.Undo)
    end}
  }
  local by = 24
  for i = #tools, 1, -1 do
    local t = W.Button(side, tools[i][1], SIDE - 16, 20, tools[i][2])
    t.label:SetFont(W.FONT, 10, "")
    t:SetPoint("BOTTOMLEFT", 8, by)
    by = by + 23
  end
  local toolsHead = W.Text(side, 9, C.muted)
  toolsHead:SetPoint("BOTTOMLEFT", 10, by + 3)
  toolsHead:SetText("TOOLS")
  local listBottom = by + 18

  -- the page list, scrolls with the wheel if it ever runs long
  local nav = CreateFrame("ScrollFrame", nil, side)
  nav:SetPoint("TOPLEFT", 0, listTop)
  nav:SetPoint("BOTTOMRIGHT", -4, listBottom)
  local list = CreateFrame("Frame", nil, nav)
  list:SetWidth(SIDE - 4)
  nav:SetScrollChild(list)
  local ly, section = -2, nil
  for _, page in ipairs(Z.Pages) do
    if not FEATURED[page.key] then
      if page.section ~= section then
        section = page.section
        local h = W.Text(list, 10, C.text)
        h:SetPoint("TOPLEFT", 10, ly - 5)
        h:SetText(section)
        list.heads = list.heads or {}
        list.heads[#list.heads + 1] = h
        ly = ly - 20
      end
      NavItem(list, page, ly)
      ly = ly - 23
    end
  end
  list:SetHeight(-ly + 4)
  frame.navHeads = list.heads
  nav:EnableMouseWheel(true)
  nav:SetScript("OnMouseWheel", function(self, delta)
    local range = math.max(0, list:GetHeight() - (self:GetHeight() or 0))
    self:SetVerticalScroll(Z.Clamp((self:GetVerticalScroll() or 0) - delta * 40, 0, range))
  end)
end

-- colors that follow the theme
local searchHost, searchText -- search results, when showing

local function Paint(snap)
  if not frame then
    return
  end
  local r, g, b = W.Accent()
  for _, h in ipairs(frame.navHeads or {}) do
    h:SetTextColor(r, g, b)
  end
  frame.client:SetTextColor(r, g, b)
  frame.version:SetTextColor(r, g, b)
  frame.profilePill:SetOutline(r, g, b, 0.8)
  frame.badge:SetOutline(r, g, b, 0.8)
  frame.badge.text:SetTextColor(r, g, b)
  for _, item in ipairs(navItems) do
    item.Update(snap)
  end
end

function P.Refresh()
  if not P.IsOpen() then
    return
  end
  if current and pages[current] then
    for _, fn in ipairs(pages[current].refreshers) do
      pcall(fn)
    end
    if pages[current].Relayout then
      pages[current].Relayout()
    end
  end
  frame.profilePill.label:SetText("Profile: " .. (Z.profileName or "Default"))
  local page = current and PageByKey(current)
  if page and page.toggle then
    frame.badge.text:SetText(Z.Get(page.toggle) and "Enabled" or "Disabled")
    frame.badge:Show()
  else
    frame.badge:Hide()
  end
  Paint()
end

local function Remember(key)
  local recent = Z.G.recent
  for i = #recent, 1, -1 do
    if recent[i] == key then
      table.remove(recent, i)
    end
  end
  table.insert(recent, 1, key)
  while #recent > 4 do
    table.remove(recent)
  end
end

function P.Show(key)
  if searchHost then
    searchHost:Hide()
    searchHost:SetParent(nil)
    searchHost = nil
  end
  if frame.search and searchText and searchText ~= "" then
    searchText = ""
    frame.search.quiet = true
    frame.search:SetText("")
    frame.search.quiet = false
  end
  local page = PageByKey(key) or Z.Pages[1]
  key = page.key
  for _, f in pairs(pages) do
    f:Hide()
  end
  if not pages[key] then
    pages[key] = BuildPage(page)
  end
  local host = pages[key]
  host:ClearAllPoints()
  host:SetPoint("TOPLEFT")
  host:Show()
  frame.view:SetScrollChild(host)
  current = key
  frame.title:SetText(page.title)
  frame.subtitle:SetText(page.subtitle or "")
  ScrollTo(0, true)
  W.Glide(host.key, 0, function(v)
    host:SetAlpha(v)
  end, 10, true)
  W.Glide(host.key, 1, function(v)
    host:SetAlpha(v)
  end, 10)
  if key ~= "home" and key ~= "notes" then
    Remember(key)
  end
  P.Refresh()
end

---------------------------------------------------------------------------
-- Search
---------------------------------------------------------------------------
local function Plain(v)
  v = W.Resolve(v)
  if type(v) ~= "string" then
    return nil
  end
  return (v:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

-- every setting with its page and section, in both the English and the
-- chosen language so either can be searched
local function Index()
  local list = {}
  for _, page in ipairs(Z.Pages) do
    if not page.build then
      local ok, cards = pcall(W.Resolve, page.cards)
      for _, card in ipairs(ok and cards or {}) do
        local cardTitle = Plain(card.title)
        if cardTitle then
          list[#list + 1] = {page = page, card = card, label = cardTitle, desc = Plain(card.note), isCard = true}
        end
        for _, item in ipairs(type(card.items) == "table" and card.items or {}) do
          local label = type(item) == "table" and Plain(item.label)
          if label and label ~= "" and item.type ~= "text" then
            list[#list + 1] = {page = page, card = card, item = item, label = label, desc = Plain(item.desc), cardTitle = cardTitle}
          end
        end
      end
    end
  end
  return list
end

local function Matches(entry, words)
  local hay = table.concat({entry.label, Z.L(entry.label), entry.desc or "", Z.L(entry.desc or ""), entry.cardTitle or "",
    Z.L(entry.cardTitle or ""), entry.page.title, Z.L(entry.page.title)}, " "):lower()
  for _, w in ipairs(words) do
    if not hay:find(w, 1, true) then
      return false
    end
  end
  return true
end

-- open a page and bring a setting into view with a short flash
function P.Reveal(entry)
  P.Show(entry.page.key)
  local host = pages[entry.page.key]
  local target = (entry.item and entry.item.__row) or (entry.card and entry.card.__frame)
  if not host or not target or not target:IsShown() then
    return
  end
  local top, hostTop = target:GetTop(), host:GetTop()
  if top and hostTop then
    ScrollTo(math.max(0, hostTop - top - 24))
  end
  if not target.__flash then
    target.__flash = target:CreateTexture(nil, "BACKGROUND", nil, 2)
    target.__flash:SetAllPoints()
    target.__flash.key = {}
  end
  local r, g, b = W.Accent()
  local fl = target.__flash
  W.Glide(fl.key, 0.3, function(v)
    fl:SetColorTexture(r, g, b, v)
  end, 10, true)
  W.Glide(fl.key, 0, function(v)
    fl:SetColorTexture(r, g, b, v)
  end, 1.6)
end

local function ShowResults(text)
  if searchHost then
    searchHost:Hide()
    searchHost:SetParent(nil)
    searchHost = nil
  end
  local words = {}
  for w in text:lower():gmatch("%S+") do
    words[#words + 1] = w
  end
  local found = {}
  for _, entry in ipairs(Index()) do
    if Matches(entry, words) then
      found[#found + 1] = entry
    end
  end
  for _, f in pairs(pages) do
    f:Hide()
  end
  local host = CreateFrame("Frame", nil, frame.view)
  host:SetWidth(COLUMN)
  local y = 0
  for i, entry in ipairs(found) do
    if i > 60 then
      break
    end
    local row = W.Button(host, "", COLUMN, 34, function()
      frame.search:ClearFocus()
      P.Reveal(entry)
    end)
    row.label:Hide()
    row:SetPoint("TOPLEFT", 0, y)
    local name = W.Text(row, 12)
    name:SetPoint("TOPLEFT", 10, -5)
    name:SetPoint("RIGHT", -10, 0)
    name:SetJustifyH("LEFT")
    name:SetText(entry.label)
    local where = W.Text(row, 10, C.muted)
    where:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -3)
    where:SetPoint("RIGHT", -10, 0)
    where:SetJustifyH("LEFT")
    local path = Z.L(entry.page.section) .. "  >  " .. Z.L(entry.page.title)
    if entry.cardTitle then
      path = path .. "  >  " .. Z.L(entry.cardTitle)
    end
    where:SetText(path)
    y = y - 38
    frame.firstResult = frame.firstResult or entry
  end
  if #found == 0 then
    local none = W.Text(host, 12, C.muted)
    none:SetPoint("TOPLEFT", 2, -4)
    none:SetText("Nothing found. Try another word.")
    y = -24
  end
  host:SetHeight(math.max(10, -y + 10))
  host.tall = math.max(10, -y + 10)
  host.refreshers = {}
  host:Show()
  frame.view:SetScrollChild(host)
  searchHost = host
  pages.__search = nil
  frame.title:SetText("Search")
  frame.subtitle:SetText(#found == 1 and Z.L("1 result") or string.format(Z.L("%d results"), #found))
  frame.badge:Hide()
  local saved = current
  current = nil
  Paint()
  current = saved
  frame.view.goal = 0
  frame.view:SetVerticalScroll(0)
  frame.thumb:Hide()
  if host.tall > (frame.view:GetHeight() or 400) then
    ScrollTo(0, true)
  end
end

function P.Search(text)
  text = (text or ""):match("^%s*(.-)%s*$")
  searchText = text
  frame.firstResult = nil
  if text == "" then
    if searchHost then
      searchHost:Hide()
      searchHost:SetParent(nil)
      searchHost = nil
      P.Show(current)
    end
    return
  end
  ShowResults(text)
end

-- Profile and theme changes rebuild pages so every value and color is fresh
function P.Rebuild()
  for k, f in pairs(pages) do
    f:Hide()
    f:SetParent(nil)
    pages[k] = nil
  end
  if frame then
    frame.thumb:SetColorTexture(1, 1, 1, 0.25)
    Paint(true)
  end
  if P.IsOpen() then
    P.Show(current)
  end
end
Z.Listen("PROFILE", function()
  P.Rebuild()
end)

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------
local function Build()
  frame = CreateFrame("Frame", "CrosshairZPanel", UIParent)
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetPoint("RIGHT", UIParent, "RIGHT", -40, 0)
  frame:SetFrameStrata("DIALOG")
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  W.Fill(frame, C.bg)
  W.Outline(frame, C.line)
  table.insert(UISpecialFrames, "CrosshairZPanel")
  frame.key = {}

  -- top strip: theme, window scale, profile, version, close
  local top = CreateFrame("Frame", nil, frame)
  top:SetPoint("TOPLEFT")
  top:SetPoint("TOPRIGHT")
  top:SetHeight(TOP - 6)
  W.Fill(top, C.bar)

  local themeLabel = W.Text(top, 11, C.text)
  themeLabel:SetPoint("LEFT", SIDE + EDGE * 2, 0)
  themeLabel:SetText("Theme")
  local theme = W.Button(top, "", 104, 18)
  theme.label:SetFont(W.FONT, 11, "")
  theme:SetPoint("LEFT", themeLabel, "RIGHT", 8, 0)
  local function ThemeName()
    local t = W.THEMES[Z.G.theme] or W.THEMES.mint
    return Z.L(t[1]) .. "  v"
  end
  theme:SetScript("OnClick", function(self)
    local choices = {}
    for _, k in ipairs(W.THEME_ORDER) do
      choices[#choices + 1] = {k, W.THEMES[k][1]}
    end
    W.OpenList(self, choices, Z.G.theme, function(k)
      Z.G.theme = k
      theme:SetLabel(ThemeName())
      P.Rebuild()
    end)
  end)
  theme:SetLabel(ThemeName())

  local scaleLabel = W.Text(top, 11, C.text)
  scaleLabel:SetPoint("LEFT", theme, "RIGHT", 22, 0)
  scaleLabel:SetText("Scale")
  local scale = W.Button(top, "", 52, 18)
  scale.label:SetFont(W.FONT, 11, "")
  scale:SetPoint("LEFT", scaleLabel, "RIGHT", 8, 0)
  local function ScaleText()
    scale:SetLabel(string.format("%d%%", math.floor((Z.G.panelScale or 1) * 100 + 0.5)))
  end
  scale:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  scale:SetScript("OnClick", function(_, button)
    local v = (Z.G.panelScale or 1) + (button == "RightButton" and -0.05 or 0.05)
    Z.G.panelScale = Z.Clamp(math.floor(v * 20 + 0.5) / 20, 0.7, 1.3)
    ScaleText()
    P.Rescale()
  end)
  W.Tip(scale, "Window Scale", "Left click: bigger. Right click: smaller.")
  ScaleText()

  local langLabel = W.Text(top, 11, C.text)
  langLabel:SetPoint("LEFT", scale, "RIGHT", 18, 0)
  langLabel:SetText("Language")
  local lang = W.Button(top, "", 92, 18)
  lang.label:SetFont(W.FONT, 11, "")
  lang:SetPoint("LEFT", langLabel, "RIGHT", 8, 0)
  local function LangName()
    for _, l in ipairs(Z.LANGUAGES) do
      if l[1] == Z.Language() then
        return l[2] .. "  v"
      end
    end
    return "English  v"
  end
  lang:SetScript("OnClick", function(self)
    W.OpenList(self, Z.LANGUAGES, Z.Language(), function(k)
      if k == Z.Language() then
        return
      end
      Z.G.language = k
      lang:SetLabel(LangName())
      P.Confirm("Language changes after the UI reloads. Reload now?", ReloadUI)
    end)
  end)
  lang:SetLabel(LangName())

  local close = W.Button(top, "X", 22, 18, function()
    P.Hide()
  end)
  close:SetPoint("RIGHT", -8, 0)
  frame.version = W.Text(top, 12)
  frame.version:SetPoint("RIGHT", close, "LEFT", -12, 0)
  frame.version:SetText("v" .. Z.version)
  frame.profilePill = W.Button(top, "", 128, 18, function()
    P.Show("profiles")
  end)
  frame.profilePill.label:SetFont(W.FONT, 11, "")
  frame.profilePill:SetPoint("RIGHT", frame.version, "LEFT", -12, 0)

  BuildSidebar()

  -- the page frame
  local main = CreateFrame("Frame", nil, frame)
  main:SetPoint("TOPLEFT", SIDE + EDGE * 2, -TOP)
  main:SetPoint("BOTTOMRIGHT", -EDGE, FOOT + 4)
  W.Fill(main, C.page)
  W.Outline(main, C.line)
  frame.main = main

  frame.title = W.Text(main, 22)
  frame.title:SetPoint("TOPLEFT", 16, -16)
  frame.subtitle = W.Text(main, 12, C.muted)
  frame.subtitle:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -6)
  frame.badge = W.Button(main, "", 84, 22)
  frame.badge.label:Hide()
  frame.badge.text = W.Text(frame.badge, 11, C.text, "CENTER")
  frame.badge.text:SetPoint("CENTER")
  frame.badge:SetPoint("TOPRIGHT", -14, -14)
  frame.badge:SetScript("OnClick", function()
    local page = current and PageByKey(current)
    if page and page.toggle then
      Z.Set(page.toggle, not Z.Get(page.toggle))
      Z.ApplyAll()
      P.Refresh()
    end
  end)
  W.Tip(frame.badge, "On / Off", "Click to turn this part of Crosshair Z on or off.")

  -- search box, left of the On / Off badge; the title is kept short of it
  local search = W.EditBox(main)
  search:SetSize(200, 22)
  search:SetPoint("TOPRIGHT", -14 - 84 - 12, -14)
  local hint = W.Text(search, 11, C.muted)
  hint:SetPoint("LEFT", 9, 0)
  hint:SetText("Search settings...")
  local function Hint()
    hint:SetShown(search:GetText() == "" and not search:HasFocus())
  end
  search:SetScript("OnEditFocusGained", Hint)
  search:SetScript("OnEditFocusLost", Hint)
  search:SetScript("OnTextChanged", function(self)
    Hint()
    if not self.quiet then
      P.Search(self:GetText())
    end
  end)
  search:SetScript("OnEscapePressed", function(self)
    self:SetText("")
    self:ClearFocus()
  end)
  search:SetScript("OnEnterPressed", function(self)
    self:ClearFocus()
    if frame.firstResult then
      P.Reveal(frame.firstResult)
    end
  end)
  frame.search = search
  frame.title:SetWidth(MAIN - 16 - 14 - 84 - 12 - 200 - 12)
  frame.title:SetJustifyH("LEFT")
  frame.title:SetWordWrap(false)
  frame.subtitle:SetWidth(MAIN - 32)
  frame.subtitle:SetJustifyH("LEFT")

  frame.content = CreateFrame("Frame", nil, main)
  frame.content:SetPoint("TOPLEFT", INSET, -HEAD)
  frame.content:SetPoint("BOTTOMRIGHT", -INSET, INSET)
  W.Fill(frame.content, C.inner)
  W.Outline(frame.content, C.line)

  frame.view = CreateFrame("ScrollFrame", "CrosshairZPanelScroll", frame.content)
  frame.view:SetPoint("TOPLEFT", PAD, -PAD)
  frame.view:SetPoint("BOTTOMRIGHT", -PAD - 12, PAD)
  frame.view:EnableMouseWheel(true)
  frame.view.goal = 0
  frame.view:SetScript("OnMouseWheel", function(self, delta)
    ScrollTo((self.goal or 0) - delta * 90)
  end)
  frame.thumb = frame.content:CreateTexture(nil, "OVERLAY")
  frame.thumb:SetWidth(8)
  frame.thumb:SetColorTexture(1, 1, 1, 0.25)
  frame.thumb:Hide()

  -- footer under the page
  local reload = W.Button(frame, "Reload UI", 96, 22, function()
    ReloadUI()
  end)
  reload:SetPoint("BOTTOMLEFT", SIDE + EDGE * 2 + 2, EDGE + 2)
  local done = W.Button(frame, "Close", 96, 22, function()
    P.Hide()
  end)
  done:SetPoint("BOTTOMRIGHT", -EDGE - 2, EDGE + 2)

  frame:SetScript("OnHide", function()
    if _G.CrosshairZDropdown then
      _G.CrosshairZDropdown:Hide()
    end
    Z.ApplyAll()
  end)
  Paint(true)
end

function P.Open(key)
  if InCombatLockdown() then
    Z.Print("Settings can't open in combat.")
    return
  end
  if not frame then
    Build()
  end
  frame:SetScale(Z.G.panelScale or 1)
  local wasOpen = frame:IsShown()
  frame:Show()
  if not wasOpen then
    W.Glide(frame.key, 0, function(v)
      frame:SetAlpha(v)
    end, 12, true)
    W.Glide(frame.key, 1, function(v)
      frame:SetAlpha(v)
    end, 12)
  end
  P.Show(key or current or "home")
  Z.ApplyAll()
end

function P.Hide()
  if frame then
    frame:Hide()
  end
end

function P.Toggle(key)
  if P.IsOpen() and (not key or key == current) then
    P.Hide()
  else
    P.Open(key)
  end
end

function P.Rescale()
  if frame then
    frame:SetScale(Z.G.panelScale or 1)
  end
end

-- close when combat starts (nothing in here may change in combat anyway)
Z.On("PLAYER_REGEN_DISABLED", function()
  if P.IsOpen() then
    P.Hide()
    Z.Print("Settings closed for combat.")
  end
end)
