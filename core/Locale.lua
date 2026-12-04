-- Crosshair Z
-- Languages for the settings window. English is written in the code; other
-- languages map each English line to its translation. A line with no
-- translation stays in English.

local _, Z = ...

Z.LANGUAGES = {
  {"en", "English"},
  {"bg", "Български"}
}

-- Fonts with Cyrillic letters (the game's usual font has none)
Z.LANGUAGE_FONT = {
  bg = "Fonts\\FRIZQT___CYR.TTF"
}

local BG = {}
Z.LOCALE = {bg = BG}

function Z.Language()
  local lang = Z.G and Z.G.language
  if lang and Z.LOCALE[lang] then
    return lang
  end
  return "en"
end

-- Lines built from parts: English pattern -> translated replacement
local PATTERNS = {
  bg = {
    {"^Profile: (.*)$", "Профил: %1"},
    {"^Export Profile: (.*)$", "Изнасяне на профил: %1"},
    {"^Bar (%d+) Button (%d+)$", "Лента %1, бутон %2"},
    {"^Setup Wizard  (.*)$", "Съветник за настройка  %1"},
    {"^What's New in Crosshair (.*)$", "Какво ново в Crosshair %1"},
    {"^Version (.-)  ·  by H3z0$", "Версия %1  ·  от H3z0"},
    {"^Replace the settings of (.-) with (.-)%?$", "Да се заменят ли настройките на %1 с тези на %2?"},
    {"^Delete the profile (.-)%?$", "Да се изтрие ли профилът %1?"},
    {"^(.-) |cffff6060%(not on this character%)|r$", "%1 |cffff6060(не е на този герой)|r"},
    {"^|cffff7050(.-) looks turned off in Edit Mode%. If a click on it does nothing, turn the bar on%.|r$",
     "|cffff7050%1 изглежда изключена в режима за редакция. Ако щракване с нея не прави нищо, включете лентата.|r"}
  }
}

local cache = {}
function Z.L(text)
  if type(text) ~= "string" or text == "" then
    return text
  end
  local lang = Z.Language()
  if lang == "en" then
    return text
  end
  local dict = Z.LOCALE[lang]
  local hit = dict[text]
  if hit then
    return hit
  end
  local key = lang .. "\0" .. text
  if cache[key] ~= nil then
    return cache[key] or text
  end
  for _, p in ipairs(PATTERNS[lang] or {}) do
    if text:find(p[1]) then
      local out = text:gsub(p[1], p[2])
      cache[key] = out
      return out
    end
  end
  cache[key] = false
  return text
end

---------------------------------------------------------------------------
-- Български
---------------------------------------------------------------------------
local function Add(t)
  for k, v in pairs(t) do
    BG[k] = v
  end
end

-- window, sidebar, home
Add({
  ["Home"] = "Начало",
  ["Overview and quick actions"] = "Преглед и бързи действия",
  ["Start"] = "Старт",
  ["Patch Notes"] = "Бележки по версиите",
  ["What's new in Crosshair Z"] = "Какво ново в Crosshair Z",
  ["Theme"] = "Тема",
  ["Language"] = "Език",
  ["Window Scale"] = "Мащаб на прозореца",
  ["Scale"] = "Мащаб",
  ["Left click: bigger. Right click: smaller."] = "Ляв клик: по-голям. Десен клик: по-малък.",
  ["On / Off"] = "Вкл. / Изкл.",
  ["Turns this part of Crosshair Z on or off."] = "Включва или изключва тази част от Crosshair Z.",
  ["Click to turn this part of Crosshair Z on or off."] = "Щракнете, за да включите или изключите тази част от Crosshair Z.",
  ["Enabled"] = "Включено",
  ["Disabled"] = "Изключено",
  ["Close"] = "Затвори",
  ["Reload UI"] = "Презареди UI",
  ["TOOLS"] = "ИНСТРУМЕНТИ",
  ["Layout: Move Prompts"] = "Подредба: местене на подсказките",
  ["Setup Wizard"] = "Съветник за настройка",
  ["Undo All Changes"] = "Отмени всички промени",
  ["Put back your game settings and turn Crosshair Z off? The UI will reload."] = "Да се върнат ли настройките на играта и да се изключи Crosshair Z? Интерфейсът ще се презареди.",
  ["Settings can't open in combat."] = "Настройките не се отварят в бой.",
  ["Settings closed for combat."] = "Настройките са затворени заради боя.",
  ["Yes"] = "Да",
  ["Cancel"] = "Отказ",
  ["Mint"] = "Мента",
  ["Crosshair Green"] = "Зелено",
  ["Ice Blue"] = "Ледено синьо",
  ["Satin Gold"] = "Сатенено злато",
  ["Crimson"] = "Пурпурно",
  ["Violet"] = "Виолетово",
  ["Aim Mode Key"] = "Клавиш за режим Прицел",
  ["Profile"] = "Профил",
  ["Click to open its page."] = "Щракнете, за да отворите страницата.",
  ["Quick Actions"] = "Бързи действия",
  ["Move Prompts"] = "Мести подсказките",
  ["Profiles"] = "Профили",
  ["Recent Pages"] = "Последни страници",
  ["Pages you open show up here."] = "Страниците, които отваряте, се показват тук.",
  ["Commands: /cz opens this window (/cz look, /cz crosshair, /cz hud... open a page), /cz wizard, /cz move, /cz status, /cz export, /cz import, /czundo."] = "Команди: /cz отваря този прозорец (/cz look, /cz crosshair, /cz hud... отварят страница), /cz wizard, /cz move, /cz status, /cz export, /cz import, /czundo.",
  ["On"] = "Вкл.",
  ["Off"] = "Изкл.",
  ["Language changes after the UI reloads. Reload now?"] = "Езикът се сменя след презареждане на интерфейса. Презареждане сега?",
  ["Keys can't be changed in combat."] = "Клавишите не могат да се сменят в бой.",
  ["Press a key..."] = "Натиснете клавиш...",
  ["Click, then press a key or a mouse button. Right-click clears it. Esc cancels."] = "Щракнете и натиснете клавиш или бутон на мишката. Десен клик го изчиства. Esc отказва.",
  ["Not set"] = "Няма",
  ["Click to use this style."] = "Щракнете, за да ползвате този стил."
})

-- wizard and what's new
Add({
  ["Pick the key that turns Aim Mode on and off. Middle mouse works well."] = "Изберете клавиша, който включва и изключва режим Прицел. Средният бутон на мишката е удобен.",
  ["Pick a style. It turns red on enemies and green on friendly units."] = "Изберете стил. Става червен при врагове и зелен при приятелски единици.",
  ["Crosshair Style"] = "Стил на мерника",
  ["Arcs around the crosshair for health, power, your target and its cast, plus your class resources."] = "Дъги около мерника за живот, ресурс, целта и нейното заклинание, плюс ресурсите на класа ви.",
  ["An over-the-shoulder camera, or keep it centered if camera movement makes you uncomfortable."] = "Камера през рамо или в центъра, ако движението на камерата ви създава дискомфорт.",
  ["Finish"] = "Готово",
  ["Next"] = "Напред",
  ["Back"] = "Назад",
  ["Skip"] = "Пропусни",
  ["The wizard can't open in combat."] = "Съветникът не се отваря в бой.",
  ["Got It"] = "Ясно",
  ["Open Settings"] = "Отвори настройките",
  ["Open Crosshair Z"] = "Отвори Crosshair Z"
})

-- Aim Mode
Add({
  ["Aim Mode"] = "Режим Прицел",
  ["Aim Mode keys, auto cursor, tooltips"] = "Клавиши, автоматичен курсор, подсказки",
  ["Aim"] = "Прицел",
  ["Keys"] = "Клавиши",
  ["Aim Mode turns the camera with your mouse without holding a button."] = "Режим Прицел върти камерата с мишката, без да държите бутон.",
  ["Aim Mode - Toggle"] = "Режим Прицел - вкл./изкл.",
  ["Press to turn Aim Mode on or off."] = "Натиснете, за да включите или изключите режим Прицел.",
  ["Aim Mode - Hold"] = "Режим Прицел - задържане",
  ["Hold to free the cursor for a moment (or to look around while Aim Mode is off)."] = "Задръжте, за да освободите курсора за момент (или да се огледате, докато режимът е изключен).",
  ["Interact With Target"] = "Взаимодействие с целта",
  ["Talk, loot or use whatever is under the crosshair."] = "Говорете, вземете плячка или използвайте това под мерника.",
  ["Flip Camera Shoulder"] = "Смени рамото на камерата",
  ["Moves the camera to your other shoulder."] = "Мести камерата на другото ви рамо.",
  ["Auto Cursor"] = "Автоматичен курсор",
  ["Aim Mode On At Login"] = "Режим Прицел при влизане",
  ["Aim Mode starts on when you log in, like the default for this kind of addon. Off: press the key to start it."] = "Режим Прицел е включен, когато влезете в играта. Изключено: натиснете клавиша, за да го пуснете.",
  ["Free The Cursor For Game Windows"] = "Освобождавай курсора за прозорци",
  ["Character, inspect, bags, bank, map, vendors, dialogs and other windows (also from addons, like bag addons) free the cursor, and Aim Mode comes back when they close."] = "Героят, огледът, чантите, банката, картата, търговците, диалозите и други прозорци (и от добавки, например за чанти) освобождават курсора, а режим Прицел се връща, когато се затворят.",
  ["Free The Cursor On A Vendor Mount"] = "Освобождавай курсора на маунт с търговци",
  ["Frees the cursor while you sit on a mount with vendors."] = "Освобождава курсора, докато сте на маунт с търговци.",
  ["Pulse Cursor When Freed"] = "Пулс на курсора при освобождаване",
  ["A ring shows where your cursor is when Aim Mode turns off."] = "Кръг показва къде е курсорът, когато режим Прицел се изключи.",
  ["Camera Turn Speed"] = "Скорост на въртене на камерата",
  ["How fast the camera turns with the mouse."] = "Колко бързо камерата се върти с мишката.",
  ["Feel"] = "Усещане",
  ["Weapons Follow Aim Mode"] = "Оръжията следват режим Прицел",
  ["Draws your weapons when Aim Mode turns on and puts them away when it turns off (out of combat)."] = "Изважда оръжията, когато режим Прицел се включи, и ги прибира, когато се изключи (извън бой).",
  ["Aim Mode Vignette"] = "Винетка в режим Прицел",
  ["Darker screen edges while Aim Mode is on."] = "По-тъмни краища на екрана, докато режим Прицел е включен.",
  ["Vignette Strength"] = "Сила на винетката",
  ["How dark the edges get."] = "Колко тъмни стават краищата.",
  ["Tooltips During Aim Mode"] = "Подсказки в режим Прицел",
  ["Tooltips"] = "Подсказки",
  ["Hide"] = "Скрий",
  ["Show"] = "Покажи",
  ["Only while holding Shift"] = "Само докато държите Shift",
  ["Only while holding Ctrl"] = "Само докато държите Ctrl",
  ["Only while holding Alt"] = "Само докато държите Alt",
  ["When shown, you get the tooltip of whatever is under the crosshair."] = "Когато се показват, виждате подсказката на това под мерника.",
  ["Tooltip Position"] = "Място на подсказката",
  ["Next to the crosshair"] = "До мерника",
  ["Game default"] = "Както в играта",
  ["Where the tooltip shows."] = "Къде се показва подсказката."
})

-- Crosshair Aim, Target Hold
Add({
  ["Crosshair Aim"] = "Прицелване с мерника",
  ["Target what you aim at"] = "Цел е това, към което се целите",
  ["Aim the crosshair at a unit to make it your target. @mouseover and @cursor macros use the crosshair too."] = "Насочете мерника към единица, за да стане ваша цел. Макросите с @mouseover и @cursor също ползват мерника.",
  ["Enable Crosshair Aim"] = "Включи прицелването с мерника",
  ["Turns aiming to target on or off."] = "Включва или изключва избора на цел с мерника.",
  ["Target What You Aim At"] = "Избирай за цел това, към което се целиш",
  ["The enemy under the crosshair becomes your target. Off: the game only highlights it."] = "Врагът под мерника става ваша цел. Изключено: играта само го осветява.",
  ["Sticky Crosshair"] = "Лепкав мерник",
  ["A slightly wider aim, so the crosshair holds on to moving targets."] = "Малко по-широк прицел, за да задържа движещи се цели.",
  ["Aim At Friendly Units"] = "Цели се и в приятелски единици",
  ["Friendly players and NPCs can be aimed at too."] = "Към приятелски играчи и NPC също може да се цели.",
  ["No Friendly Aim In Combat"] = "Без приятелски прицел в бой",
  ["Stops friendly aiming while you fight."] = "Спира прицелването в приятели, докато се биете.",
  ["World"] = "Свят",
  ["Show Target Circle"] = "Покажи кръга на целта",
  ["The circle under your target."] = "Кръгът под целта ви.",
  ["Unit Outlines"] = "Контури на единиците",
  ["The outline around your target, mouseover and group."] = "Контурът около целта, единицата под курсора и групата.",
  ["Target Hold"] = "Задържане на цел",
  ["Keep a target, cycle enemies, sounds"] = "Пазене на цел, смяна на врагове, звуци",
  ["Locks your current target so aiming elsewhere doesn't change it."] = "Заключва текущата цел, за да не се сменя, когато се целите другаде.",
  ["Target Hold Key Does"] = "Клавишът за задържане",
  ["Toggle lock"] = "Заключва / отключва",
  ["Switch to the enemy I aim at"] = "Сменя към врага, в когото се целя",
  ["Hold Cycle - Next Enemy"] = "Смяна - следващ враг",
  ["Moves to the next nearby enemy, like Tab. Works in combat."] = "Минава към следващия близък враг, като Tab. Работи в бой.",
  ["Hold Cycle - Previous Enemy"] = "Смяна - предишен враг",
  ["Moves to the previous nearby enemy."] = "Минава към предишния близък враг.",
  ["Cycle Keys Lock The New Target"] = "Клавишите за смяна заключват новата цел",
  ["The enemy you cycle to is locked."] = "Врагът, към когото минавате, се заключва.",
  ["Auto Hold"] = "Автоматично задържане",
  ["Locks an enemy when you land your first harmful spell on it."] = "Заключва враг, когато го уцелите с първото вредно заклинание.",
  ["Hold Marker"] = "Знак за задържане",
  ["Flash When The Target Casts"] = "Мигане, когато целта прави заклинание",
  ["Soft Pulse"] = "Мек пулс",
  ["The tag pulses every few seconds."] = "Знакът пулсира на няколко секунди.",
  ["Sounds"] = "Звуци",
  ["Sounds are off by default."] = "Звуците са изключени по подразбиране.",
  ["Play Hold Sounds"] = "Звуци при задържане",
  ["Sounds for lock, cycle, unlock and when your locked target casts."] = "Звуци при заключване, смяна, отключване и когато заключената цел прави заклинание.",
  ["Lock"] = "Заключване",
  ["Cycle"] = "Смяна",
  ["Unlock"] = "Отключване",
  ["Target Casts"] = "Целта прави заклинание",
  ["Sound Channel"] = "Звуков канал",
  ["Effects"] = "Ефекти",
  ["Master"] = "Главен",
  ["Dialog"] = "Диалог",
  ["Ambience"] = "Околна среда",
  ["Test Sounds"] = "Пробвай звуците",
  ["Plays all four sounds."] = "Пуска и четирите звука.",
  ["None"] = "Без",
  ["Click"] = "Щракване",
  ["Soft"] = "Мек",
  ["Page"] = "Страница",
  ["Chime"] = "Звънче",
  ["Ping"] = "Пинг",
  ["Alert"] = "Сигнал"
})

-- Mouse Actions
Add({
  ["Mouse Actions"] = "Действия с мишката",
  ["Mouse buttons while Aim Mode is on"] = "Бутоните на мишката в режим Прицел",
  ["While Aim Mode is on, your clicks run these actions. With Aim Mode off, your mouse works as usual."] = "Докато режим Прицел е включен, щракванията изпълняват тези действия. Когато е изключен, мишката работи както обикновено.",
  ["Enable Mouse Actions"] = "Включи действията с мишката",
  ["What this click does while Aim Mode is on."] = "Какво прави това щракване в режим Прицел.",
  ["     Macro"] = "     Макрос",
  ["The macro this click runs. Lists your account and character macros."] = "Макросът, който пуска това щракване. Показва макросите на акаунта и на героя.",
  ["Left Click"] = "Ляв клик",
  ["Right Click"] = "Десен клик",
  ["Shift + Left Click"] = "Shift + ляв клик",
  ["Shift + Right Click"] = "Shift + десен клик",
  ["Ctrl + Left Click"] = "Ctrl + ляв клик",
  ["Ctrl + Right Click"] = "Ctrl + десен клик",
  ["Alt + Left Click"] = "Alt + ляв клик",
  ["Alt + Right Click"] = "Alt + десен клик",
  ["Target What I Aim At"] = "Цел е това, в което се целя",
  ["Attack What I Aim At"] = "Атакувай това, в което се целя",
  ["Send Pet At What I Aim At"] = "Прати любимеца към това, в което се целя",
  ["Ping What I Aim At"] = "Пингни това, в което се целя",
  ["Skull On What I Aim At"] = "Череп върху това, в което се целя",
  ["Cross On What I Aim At"] = "Кръст върху това, в което се целя",
  ["Remove Marker From What I Aim At"] = "Махни знака от това, в което се целя",
  ["Run A Macro (pick below)"] = "Пусни макрос (изберете отдолу)",
  ["Interact"] = "Взаимодействие",
  ["Target Nearest Enemy"] = "Най-близкият враг за цел",
  ["Focus Target"] = "Фокусирай целта",
  ["Clear Target"] = "Изчисти целта",
  ["Jump"] = "Скок",
  ["Turn Camera (game default)"] = "Върти камерата (както в играта)",
  ["Spells Go Where You Aim"] = "Заклинанията отиват там, където се целите",
  ["Spells on your action bars go to what the crosshair is on, without targeting it first: harmful spells to the enemy, helpful spells to the friend (or the usual target when you aim at nothing). Ground spells from the list below drop on the crosshair at once, with no circle to place. Macros and items work as usual."] = "Заклинанията от лентите отиват към това под мерника, без първо да го избирате: вредните към врага, полезните към приятеля (или обичайната цел, когато не се целите в нищо). Заклинанията по земята от списъка падат веднага върху мерника, без кръг за поставяне. Макросите и предметите работят както обикновено.",
  ["Mouse Clicks"] = "Щраквания с мишката",
  ["Bar spells you run with Mouse Actions go where you aim."] = "Заклинанията от лентите, пуснати с действията с мишката, отиват там, където се целите.",
  ["Keyboard Keys Too"] = "И клавишите на клавиатурата",
  ["The keyboard keys of Bars 1 to 8 work the same way. If your action bar addon sets its own keys, leave this off."] = "Клавишите на ленти 1 до 8 работят по същия начин. Ако добавката ви за ленти задава свои клавиши, оставете това изключено.",
  ["Ground Spells"] = "Заклинания по земята",
  ["Spell names, separated by commas. These drop on the crosshair."] = "Имена на заклинания, разделени със запетаи. Те падат върху мерника.",
  ["Druids and Rogues: Bar 1 changes with forms and stealth, so it keeps working the normal way. Use Bars 2 to 8 for aimed spells."] = "Друиди и разбойници: лента 1 се сменя с формите и невидимостта, затова работи както обикновено. Ползвайте ленти 2 до 8 за насочени заклинания.",
  ["Healer Mode"] = "Режим Лечител",
  ["A key that switches healing spells on your clicks (and keys, if on) to friends: the friend under the crosshair, else your friendly target, else you. Works in combat. A small tag above the crosshair shows while it's on. Needs Spells Go Where You Aim."] = "Клавиш, който насочва лечебните заклинания от щракванията (и клавишите, ако са включени) към приятели: приятеля под мерника, иначе приятелската цел, иначе вас. Работи в бой. Малък знак над мерника се вижда, докато е включен. Изисква насочените заклинания.",
  ["Healer Mode Key"] = "Клавиш за режим Лечител",
  ["Party Cycle"] = "Смяна в групата",
  ["Keys that step through your party or raid as your target, in combat too. The picked member's name and health show under the crosshair."] = "Клавиши, които минават през групата или рейда като цел, и в бой. Името и животът на избрания се виждат под мерника.",
  ["Next Member"] = "Следващ член",
  ["Previous Member"] = "Предишен член",
  ["Leave Me Out"] = "Без мен",
  ["In a party, the cycle skips you."] = "В група смяната ви прескача.",
  ["Name And Health Under Crosshair"] = "Име и живот под мерника",
  ["Turn Camera Around"] = "Обърни камерата",
  ["Tap the key to turn the view around and leave it there, tap again to turn back. Hold it to look behind you only while held."] = "Натиснете клавиша, за да обърнете изгледа, и пак, за да го върнете. Задръжте го, за да гледате назад само докато го държите."
})

-- Crosshair, Crosshair Rules
Add({
  ["Crosshair"] = "Мерник",
  ["Style, size, states and colors"] = "Стил, размер, състояния и цветове",
  ["Style"] = "Стил",
  ["Size And Position"] = "Размер и място",
  ["Show Crosshair"] = "Покажи мерника",
  ["Turns the crosshair on or off."] = "Включва или изключва мерника.",
  ["Size"] = "Размер",
  ["Crosshair size."] = "Размер на мерника.",
  ["Vertical Position"] = "Вертикално място",
  ["Moves the crosshair up or down. The hidden cursor follows it."] = "Мести мерника нагоре или надолу. Скритият курсор го следва.",
  ["Opacity In Combat"] = "Плътност в бой",
  ["Opacity Out Of Combat"] = "Плътност извън бой",
  ["Head Tracking"] = "Следене на главата",
  ["The crosshair follows your character's head height as you zoom in and out."] = "Мерникът следва височината на главата на героя, докато приближавате и отдалечавате.",
  ["States"] = "Състояния",
  ["While Mounted"] = "На маунт",
  ["Dim"] = "Приглушен",
  ["While Aim Mode Is Off"] = "Когато режим Прицел е изключен",
  ["Faint"] = "Бледен",
  ["Grow While Casting"] = "Расте при заклинание",
  ["Grows while you cast or channel."] = "Расте, докато правите заклинание.",
  ["Pulse When A Cast Lands"] = "Пулс, когато заклинанието уцели",
  ["Shake When Interrupted"] = "Тръсване при прекъсване",
  ["Test Pulse"] = "Пробвай пулса",
  ["Test Shake"] = "Пробвай тръсването",
  ["Colors"] = "Цветове",
  ["Looking At An Enemy"] = "Гледате враг",
  ["The enemy under the crosshair is not your target yet."] = "Врагът под мерника още не е ваша цел.",
  ["Enemy Targeted"] = "Враг за цел",
  ["You have that enemy targeted."] = "Този враг е ваша цел.",
  ["Friendly NPC Or Player"] = "Приятелски NPC или играч",
  ["A friendly unit is under the crosshair."] = "Под мерника има приятелска единица.",
  ["Object Or Corpse"] = "Предмет или труп",
  ["Something to use or loot is under the crosshair."] = "Под мерника има нещо за използване или плячка.",
  ["Nothing"] = "Нищо",
  ["Nothing under the crosshair and no enemy target."] = "Нищо под мерника и няма вражеска цел.",
  ["Grow On Units And Objects"] = "Расте върху единици и предмети",
  ["The crosshair grows a little and gets brighter while it is on something."] = "Мерникът леко расте и изсветлява, докато е върху нещо.",
  ["Crosshair Rules"] = "Правила за мерника",
  ["Range colors and when to show the crosshair"] = "Цветове по разстояние и кога да се вижда мерникът",
  ["When To Show The Crosshair"] = "Кога да се вижда мерникът",
  ["Enable Crosshair Rules"] = "Включи правилата",
  ["Always"] = "Винаги",
  ["Only in combat"] = "Само в бой",
  ["Only when aiming at an enemy"] = "Само при прицел във враг",
  ["Hide In Flight"] = "Скрий при полет",
  ["Flight paths and flying."] = "Полетни маршрути и летене.",
  ["Hide When Idle"] = "Скрий при бездействие",
  ["After 5 seconds standing still out of combat."] = "След 5 секунди неподвижност извън бой.",
  ["Hide Without A Target"] = "Скрий без цел",
  ["Hide On Friendly Targets"] = "Скрий при приятелска цел",
  ["Hide On Dead Targets"] = "Скрий при мъртва цел",
  ["Hide When Out Of Range"] = "Скрий извън обхват",
  ["Range Colors"] = "Цветове по разстояние",
  ["Melee Check Spell"] = "Заклинание за близък бой",
  ["Optional. Spell name or ID. Empty uses auto attack."] = "По желание. Име или номер на заклинание. Празно ползва автоматичната атака.",
  ["Ranged Check Spell"] = "Заклинание за далечен бой",
  ["Optional. Spell name or ID. Empty picks one from your bars."] = "По желание. Име или номер на заклинание. Празно избира от лентите ви.",
  ["Melee"] = "Близък бой",
  ["Ranged"] = "Далечен бой",
  ["Out Of Range"] = "Извън обхват"
})

-- Distance
Add({
  ["Distance"] = "Разстояние",
  ["How far your target is, shown by the crosshair. The game gives no exact distance, so it is measured with your own spells' ranges: under 5 yd, under 30 yd and so on."] = "Колко далеч е целта, показано до мерника. Играта не дава точно разстояние, затова се мери с обхвата на вашите заклинания: под 5 ярда, под 30 ярда и т.н.",
  ["Show Distance"] = "Покажи разстоянието",
  ["Color By Range"] = "Цвят по обхват",
  ["Green in melee range, yellow in ranged range, red when out of range."] = "Зелено в близък обхват, жълто в далечен, червено извън обхват.",
  ["Text Size"] = "Размер на текста",
  ["Above"] = "Отгоре",
  ["Below"] = "Отдолу",
  ["Left"] = "Отляво",
  ["Right"] = "Отдясно",
  ["Position"] = "Място",
  ["Only In Combat"] = "Само в бой"
})

-- HUD
Add({
  ["Crosshair HUD"] = "HUD на мерника",
  ["Arcs, class resource orbs, hit and kill feedback"] = "Дъги, сфери за ресурси, знаци за удар и убийство",
  ["Arcs"] = "Дъги",
  ["Your health and power on the left, your target's health and cast on the right."] = "Вашият живот и ресурс отляво, животът и заклинанието на целта отдясно.",
  ["Show Crosshair HUD"] = "Покажи HUD",
  ["Show HUD"] = "Показвай HUD",
  ["In combat or with a target"] = "В бой или с цел",
  ["Your Health"] = "Вашият живот",
  ["Outer arc on the left."] = "Външната дъга отляво.",
  ["Your Power"] = "Вашият ресурс",
  ["Inner arc on the left: mana, energy, rage and so on."] = "Вътрешната дъга отляво: мана, енергия, ярост и т.н.",
  ["Target Health"] = "Живот на целта",
  ["Outer arc on the right."] = "Външната дъга отдясно.",
  ["Target Cast"] = "Заклинание на целта",
  ["Inner arc on the right."] = "Вътрешната дъга отдясно.",
  ["Arc Style"] = "Стил на дъгите",
  ["Quarter Marks"] = "Деления по четвърт",
  ["Smooth"] = "Гладки",
  ["Neon Glow"] = "Неоново сияние",
  ["A soft glow around the filled part of each arc."] = "Меко сияние около запълнената част на всяка дъга.",
  ["Show Percent"] = "Покажи процент",
  ["Your health and your target's health as a number under the arcs."] = "Вашият живот и този на целта като число под дъгите.",
  ["Arc Thickness"] = "Дебелина на дъгите",
  ["How thick the arcs are, from 1 (hairline) to 6 (heavy)."] = "Колко дебели са дъгите, от 1 (тънка линия) до 6 (дебела).",
  ["Ring Size"] = "Размер на кръга",
  ["How far the arcs sit from the crosshair. Lower brings them closer."] = "Колко далеч са дъгите от мерника. По-малко ги приближава.",
  ["HUD Size"] = "Размер на HUD",
  ["HUD Opacity"] = "Плътност на HUD",
  ["Arc Background"] = "Фон на дъгите",
  ["How visible the dark rim and the empty part of each arc are."] = "Колко се виждат тъмният ръб и празната част на всяка дъга.",
  ["Horizontal Offset"] = "Хоризонтално отместване",
  ["Vertical Offset"] = "Вертикално отместване",
  ["Execute Glow"] = "Сияние за довършване",
  ["The target arc glows when an enemy is low."] = "Дъгата на целта сияе, когато врагът е с малко живот.",
  ["Execute Below"] = "Довършване под",
  ["Health percent."] = "Процент живот.",
  ["Class Resources"] = "Ресурси на класа",
  ["Combo points, holy power, soul shards, chi, arcane charges, essence and runes."] = "Комбо точки, свещена сила, души, чи, тайнствени заряди, есенция и руни.",
  ["Show Class Resources"] = "Покажи ресурсите на класа",
  ["Orb Style"] = "Стил на сферите",
  ["Gold-ringed animated orbs. Off: small dots."] = "Анимирани сфери със златен ръб. Изключено: малки точки.",
  ["Placement"] = "Разположение",
  ["Distance From Ring"] = "Разстояние от кръга",
  ["How far outside the arcs the orbs sit."] = "Колко навън от дъгите са сферите.",
  ["Spacing"] = "Разстояние между тях",
  ["Orb Color"] = "Цвят на сферите",
  ["Red"] = "Червен",
  ["Color per resource"] = "Цвят според ресурса",
  ["Animate Orbs"] = "Анимирай сферите",
  ["Pop in with a flash, shrink away when spent."] = "Появяват се с проблясък, смаляват се при изразходване.",
  ["Glow When Full"] = "Сияние при пълни",
  ["Hit And Kill Feedback"] = "Знаци за удар и убийство",
  ["Hit Markers"] = "Знаци за удар",
  ["A marker on the crosshair when you deal damage, gold on crits."] = "Знак на мерника, когато нанасяте щети, златен при критичен удар.",
  ["Kill Marker"] = "Знак за убийство",
  ["A red marker when your enemy dies."] = "Червен знак, когато врагът ви умре.",
  ["Test Hit"] = "Пробвай удар",
  ["Test Kill"] = "Пробвай убийство",
  ["Screen Effects"] = "Ефекти на екрана",
  ["Stealth Edges"] = "Краища при невидимост",
  ["Purple screen edges while stealthed."] = "Лилави краища на екрана при невидимост.",
  ["Low Health Pulse"] = "Пулс при малко живот",
  ["Red pulsing screen edges at low health."] = "Червени пулсиращи краища при малко живот.",
  ["Low Health Below"] = "Малко живот под",
  ["Test Low Health"] = "Пробвай малко живот"
})

-- Prompts
Add({
  ["Prompts"] = "Подсказки",
  ["Suggested cast and interaction prompt"] = "Предложено заклинание и подсказка за взаимодействие",
  ["General"] = "Общи",
  ["Enable Prompts"] = "Включи подсказките",
  ["Opacity"] = "Плътност",
  ["Drag the prompts anywhere, then press Done Moving. Also: /cz move"] = "Влачете подсказките където искате, после натиснете Готово. Също: /cz move",
  ["Next Suggested Cast"] = "Следващо предложено заклинание",
  ["The spell the game suggests next for your rotation."] = "Заклинанието, което играта предлага следващо за ротацията ви.",
  ["Show Suggested Cast"] = "Покажи предложеното заклинание",
  ["Show Spell Keybind"] = "Покажи клавиша на заклинанието",
  ["The key (or your mouse click in Aim Mode) under the suggested spell."] = "Клавишът (или щракването в режим Прицел) под предложеното заклинание.",
  ["Icon Size"] = "Размер на иконата",
  ["Interaction Prompt"] = "Подсказка за взаимодействие",
  ["Show Interaction Prompt"] = "Покажи подсказката за взаимодействие",
  ["Glow"] = "Сияние",
  ["Show Interact Key"] = "Покажи клавиша за взаимодействие",
  ["The key cap under the prompt icon."] = "Клавишът под иконата на подсказката.",
  ["Show Name"] = "Покажи името",
  ["Shows the name of what you aim at under the key."] = "Показва името на това, в което се целите, под клавиша.",
  ["Prompt Size"] = "Размер на подсказката",
  ["Done Moving"] = "Готово",
  ["Sample NPC"] = "Примерен NPC"
})

-- Camera, Camera Scenes, Photo Mode
Add({
  ["Camera"] = "Камера",
  ["Over the shoulder, field of view, comfort"] = "През рамо, зрително поле, комфорт",
  ["Action Camera"] = "Екшън камера",
  ["Over The Shoulder"] = "През рамо",
  ["Moves the camera beside your character."] = "Мести камерата до героя ви.",
  ["Shoulder Offset"] = "Отместване на рамото",
  ["Dynamic Pitch"] = "Динамичен наклон",
  ["Tilts the camera so you see more ahead of you."] = "Накланя камерата, за да виждате повече напред.",
  ["Camera Turns Toward Your Target"] = "Камерата се обръща към целта",
  ["The camera gently swings toward the enemy you target."] = "Камерата леко се извърта към врага, когото сте избрали.",
  ["Turn Strength"] = "Сила на обръщането",
  ["Flipped To Other Shoulder"] = "На другото рамо",
  ["Also on the Flip Camera Shoulder key."] = "Също с клавиша за смяна на рамото.",
  ["Base Camera"] = "Основна камера",
  ["Field Of View"] = "Зрително поле",
  ["Max Zoom Distance"] = "Най-голямо отдалечаване",
  ["Zoom Scroll Speed"] = "Скорост на приближаване",
  ["Head Tracking Strength"] = "Сила на следене на главата",
  ["How much the camera follows your character's head."] = "Колко камерата следва главата на героя.",
  ["Comfort"] = "Комфорт",
  ["Motion Sickness Protection"] = "Защита от прилошаване",
  ["Crosshair Z never moves the camera off-center or makes it follow head movement."] = "Crosshair Z никога не мести камерата встрани и не я кара да следва главата.",
  ["Camera Scenes"] = "Сцени на камерата",
  ["Zoom and view change by situation"] = "Приближаване и изглед според ситуацията",
  ["Use Camera Scenes"] = "Ползвай сцени на камерата",
  ["Skyriding Zoom Follows Speed"] = "При небесно яздене приближаването следва скоростта",
  ["Orbit While Sitting"] = "Обикаляне, докато седите",
  ["The camera slowly circles you while you /sit, /kneel or /sleep."] = "Камерата бавно обикаля около вас, докато сте с /sit, /kneel или /sleep.",
  ["Edit A Situation"] = "Промени ситуация",
  ["Situation"] = "Ситуация",
  ["Use This Situation"] = "Ползвай тази ситуация",
  ["Zoom"] = "Приближаване",
  ["0 keeps your normal shoulder setting."] = "0 запазва обичайната настройка за рамото.",
  ["Dead"] = "Мъртъв",
  ["Flight Path"] = "Полетен маршрут",
  ["Skyriding"] = "Небесно яздене",
  ["NPC Dialogue"] = "Разговор с NPC",
  ["Boss Fight"] = "Бой с бос",
  ["Combat"] = "Бой",
  ["Dungeon or Raid"] = "Подземие или рейд",
  ["Stealth"] = "Невидимост",
  ["Swimming"] = "Плуване",
  ["Vehicle"] = "Превозно средство",
  ["Mounted"] = "На маунт",
  ["Sitting"] = "Седнал",
  ["Fishing"] = "Риболов",
  ["Indoors"] = "На закрито",
  ["Photo Mode"] = "Фото режим",
  ["Hides the whole interface and the crosshair, and slowly turns the camera around your character for screenshots. Press the key again, Esc, or start a fight to leave it."] = "Скрива целия интерфейс и мерника и бавно върти камерата около героя за снимки. Натиснете клавиша пак, Esc или влезте в бой, за да излезете.",
  ["Photo Mode Key"] = "Клавиш за фото режим",
  ["Start Photo Mode"] = "Пусни фото режим",
  ["Turn Around You"] = "Обикаляй около вас",
  ["Turn Speed"] = "Скорост на въртене",
  ["Hide Nameplates"] = "Скрий табелките с имена",
  ["Photo Mode can't start in combat."] = "Фото режимът не тръгва в бой."
})

-- Macro Builder, Profiles, Advanced
Add({
  ["Macro Builder"] = "Създател на макроси",
  ["Cast macros aimed at your crosshair, mouseover or cursor"] = "Макроси, насочени към мерника, единицата под курсора или курсора",
  ["More"] = "Още",
  ["Spell"] = "Заклинание",
  ["The spell to cast."] = "Заклинанието за правене.",
  ["Cast At"] = "Насочи към",
  ["Crosshair target"] = "Целта на мерника",
  ["Mouseover"] = "Единицата под курсора",
  ["Focus"] = "Фокус",
  ["Yourself"] = "Себе си",
  ["Macro Name"] = "Име на макроса",
  ["Up to 16 letters."] = "До 16 букви.",
  ["Save Macro"] = "Запази макроса",
  ["Saves it to your account macros (Esc > Macros)."] = "Запазва го в макросите на акаунта (Esc > Макроси).",
  ["Per character and per specialization"] = "За всеки герой и всяка специализация",
  ["Every Crosshair Z setting lives in a profile."] = "Всяка настройка на Crosshair Z е в профил.",
  ["Active Profile"] = "Активен профил",
  ["New Profile (copy of active)"] = "Нов профил (копие на активния)",
  ["That name is empty or already used."] = "Името е празно или вече е заето.",
  ["Copy Settings From"] = "Копирай настройките от",
  ["Use A Profile Per Specialization"] = "Отделен профил за всяка специализация",
  ["Each specialization remembers its own profile."] = "Всяка специализация помни своя профил.",
  ["Export Profile"] = "Изнеси профила",
  ["Shows this profile as a text string you can copy and share. Also: /cz export"] = "Показва профила като текст, който можете да копирате и споделите. Също: /cz export",
  ["Import Profile"] = "Внеси профил",
  ["Paste a profile string to add it as a new profile. Also: /cz import"] = "Поставете текст на профил, за да го добавите като нов профил. Също: /cz import",
  ["Reset Profile"] = "Нулирай профила",
  ["Puts every setting in this profile back to default."] = "Връща всяка настройка в този профил по подразбиране.",
  ["Reset every setting in this profile?"] = "Да се нулира ли всяка настройка в този профил?",
  ["Delete Profile"] = "Изтрий профила",
  ["Deletes this profile. Default can't be deleted."] = "Изтрива този профил. Default не може да се изтрие.",
  ["Advanced"] = "Разширени",
  ["Window, custom cursor rule, undo"] = "Прозорец, свое правило за курсора, отмяна",
  ["Settings Window"] = "Прозорец с настройки",
  ["Auto Cursor Watchlist"] = "Списък за автоматичния курсор",
  ["Names of other addons' windows that should free the cursor, one per line or separated by spaces."] = "Имена на прозорци на други добавки, които да освобождават курсора, по едно на ред или разделени с интервал.",
  ["Frame Names"] = "Имена на прозорци",
  ["Custom Condition"] = "Свое условие",
  ["Lua code that returns true when the cursor should be freed. Example: return IsMounted() and GetUnitSpeed('player') == 0"] = "Lua код, който връща true, когато курсорът трябва да се освободи. Пример: return IsMounted() and GetUnitSpeed('player') == 0",
  ["Condition"] = "Условие",
  ["Undo"] = "Отмяна",
  ["Puts back the game settings you had before Crosshair Z, turns the addon off and reloads."] = "Връща настройките на играта отпреди Crosshair Z, изключва добавката и презарежда.",
  ["Debug Messages"] = "Съобщения за отстраняване на грешки",
  ["Language changes after reloading the UI."] = "Езикът се сменя след презареждане на интерфейса."
})

-- longer notes
Add({
  ["HUD"] = "HUD",
  ["PvP"] = "PvP",
  ["Toggle: press to lock, press again to unlock. Switch: while locked, press to move the lock to the enemy under the crosshair."] = "Заключва / отключва: натиснете, за да заключите, и пак, за да отключите. Сменя: докато е заключено, натиснете, за да преместите заключването върху врага под мерника.",
  ["The TARGET HELD tag reads TARGET CASTING and flashes."] = "Знакът ЦЕЛТА Е ЗАДЪРЖАНА става ЦЕЛТА ПРАВИ ЗАКЛИНАНИЕ и мига.",
  ["Changes the Enemy Targeted color by distance: it stays green in melee range, turns yellow when only your ranged spells reach, and takes the Out Of Range color when nothing reaches. Spells are picked from your action bars, or set your own."] = "Сменя цвета Враг за цел според разстоянието: остава зелен в близък обхват, става жълт, когато стигат само заклинанията за далечен бой, и взема цвета Извън обхват, когато нищо не стига. Заклинанията се избират от лентите ви или задайте свои.",
  ["A moving icon and your interact key when the crosshair is on something: a hopping bag for loot, a typing speech bubble for talking, a turning gear for objects."] = "Движеща се икона и клавишът за взаимодействие, когато мерникът е върху нещо: подскачаща торба за плячка, балонче с писане за разговор, въртящо се зъбно колело за предмети.",
  ["|cffE37527DynamicCam is running. It controls the camera, zoom, shoulder view and turn speed, so the camera settings of Crosshair Z are switched off. Aim Mode, the crosshair and the HUD work on top of it.|r"] = "|cffE37527DynamicCam работи. Той управлява камерата, приближаването, изгледа през рамо и скоростта на въртене, затова настройките за камера на Crosshair Z са изключени. Режим Прицел, мерникът и HUD работят върху него.|r",
  ["The camera changes when your situation changes. The first matching situation in the list wins: dead, flight path, skyriding, dialogue, PvP, boss, combat, dungeon, stealth, swimming, vehicle, mounted, sitting, fishing, indoors, world."] = "Камерата се сменя, когато ситуацията ви се смени. Печели първата подходяща ситуация в списъка: мъртъв, полетен маршрут, небесно яздене, разговор, PvP, бос, бой, подземие, невидимост, плуване, превозно средство, маунт, седнал, риболов, на закрито, свят.",
  ["Lua code that returns true when the cursor should be freed. Example: return IsMounted() and GetUnitSpeed('player') == 0. Your own code runs here, so test it carefully."] = "Lua код, който връща true, когато курсорът трябва да се освободи. Пример: return IsMounted() and GetUnitSpeed('player') == 0. Тук върви ваш собствен код, затова го пробвайте внимателно."
})

-- profile sharing window
Add({
  ["not bound"] = "няма клавиш",
  ["Press Ctrl+C to copy. Key bindings are not part of a profile."] = "Натиснете Ctrl+C, за да копирате. Клавишите не са част от профила.",
  ["Paste a Crosshair Z profile string (Ctrl+V), then press Import. It becomes a new profile."] = "Поставете текст на профил на Crosshair Z (Ctrl+V) и натиснете Внеси. Става нов профил.",
  ["Import"] = "Внеси"
})

-- search
Add({
  ["Search"] = "Търсене",
  ["Search settings..."] = "Търси настройка...",
  ["%d results"] = "Намерени: %d",
  ["1 result"] = "Намерена: 1",
  ["Nothing found. Try another word."] = "Нищо не е намерено. Опитайте друга дума."
})

-- prompt styles
Add({
  ["Prompt Style"] = "Стил на подсказката",
  ["Enso"] = "Енсо",
  ["Hex Cell"] = "Шестоъгълник",
  ["Gold Gem"] = "Златен скъпоценен камък",
  ["Rune Circle"] = "Кръг от руни",
  ["How the prompt looks: a brush circle, a hexagon, a gem in a gold setting, or a turning ring of runes."] = "Как изглежда подсказката: кръг като от четка, шестоъгълник, камък в златен обков или въртящ се кръг от руни."
})

-- player menu
Add({
  ["Player Menu"] = "Меню на играча",
  ["With the crosshair on another player, open their menu: Whisper, Inspect, Invite, Trade, Duel and the rest. The cursor is freed while the menu is open. Out of combat."] = "Когато мерникът е върху друг играч, отворете менюто му: шепот, оглед, покана, търговия, дуел и останалото. Курсорът се освобождава, докато менюто е отворено. Извън бой.",
  ["Enable Player Menu"] = "Включи менюто на играча",
  ["Player Menu Key"] = "Клавиш за менюто на играча",
  ["Menu"] = "Меню",
  ["Crosshair Z menu"] = "Менюто на Crosshair Z",
  ["Game menu"] = "Менюто на играта",
  ["Crosshair Z's menu fades in beside the crosshair with the most used actions and More Options for the rest. The game's menu opens at the cursor."] = "Менюто на Crosshair Z се появява плавно до мерника с най-използваните действия и Още възможности за останалото. Менюто на играта се отваря при курсора.",
  ["Whisper"] = "Шепот",
  ["Inspect"] = "Огледай",
  ["Invite To Group"] = "Покани в група",
  ["Trade"] = "Търговия",
  ["Follow"] = "Следвай",
  ["Duel"] = "Дуел",
  ["Add Friend"] = "Добави приятел",
  ["More Options..."] = "Още възможности...",
  ["Level"] = "Ниво",
  ["Interact Key Opens It"] = "Клавишът за взаимодействие го отваря",
  ["Press your Interact key with the crosshair on a player, or with a player targeted and nothing under the crosshair. On NPCs and objects Interact works as usual."] = "Натиснете клавиша за взаимодействие, когато мерникът е върху играч или когато целта ви е играч и под мерника няма нищо. При NPC и предмети взаимодействието работи както обикновено."
})

-- prompt key and name sizes
Add({
  ["Key Size"] = "Размер на клавиша",
  ["Size of the key cap and its letter, on its own."] = "Размер на клавиша и буквата му, отделно от останалото.",
  ["Name Text Size"] = "Размер на името",
  ["Size of the name under the prompt, on its own."] = "Размер на името под подсказката, отделно от останалото."
})

Add({
  ["With the crosshair on another player, open their menu: Whisper, Inspect, Invite, Trade, Duel and the rest. Your target stays on them. The cursor is freed while the menu is open. Out of combat."] = "Когато мерникът е върху друг играч, отворете менюто му: шепот, оглед, покана, търговия, дуел и останалото. Целта ви остава върху него. Курсорът се освобождава, докато менюто е отворено. Извън бой.",
  ["Press your Interact key with the crosshair on a player. On NPCs and objects Interact works as usual."] = "Натиснете клавиша за взаимодействие, когато мерникът е върху играч. При NPC и предмети взаимодействието работи както обикновено."
})
