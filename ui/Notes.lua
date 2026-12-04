-- Crosshair Z
-- Patch notes shown in the settings window and the What's New popup.

local _, Z = ...

Z.NOTES = {
  {
    version = "1.1.3",
    date = "2026-12-01",
    lines = {
      "Fixed: Follow in the player menu was blocked by the game. Follow, Trade, Duel and Inspect now run the same way as typing /follow, /trade, /duel and /inspect."
    }
  },
  {
    version = "1.1.2",
    date = "2026-12-01",
    lines = {
      "Player Menu now only comes up when the crosshair is on a player: the speech bubble shows while you look at them, and F opens the menu.",
      "Your target stays on the player while the menu is open and after it closes: a click on empty ground no longer drops them, so you can look at them and press F again."
    }
  },
  {
    version = "1.1.1",
    date = "2026-12-01",
    lines = {
      "Prompts: new Key Size and Name Text Size settings, so the key and the name under the prompt can be sized on their own."
    }
  },
  {
    version = "1.1.0",
    date = "2026-12-01",
    lines = {
      "Prompt Style: the interaction prompt now comes in four looks. Enso (the brush circle you had), Hex Cell (a hexagon with the key on its bottom point), Gold Gem (a gem in a gold setting that glows softly) and Rune Circle (a slowly turning ring of runes). Pick it on the Prompts page.",
      "Player Menu: press your Interact key with the crosshair on another player (or with a player targeted and nothing under the crosshair). Crosshair Z's own menu fades in beside the crosshair: the player's portrait, name in class color, level, class and guild, then Whisper, Inspect, Invite To Group, Trade, Follow, Duel, Add Friend and More Options for the game's full menu. Rows slide in one after another, light up and glide on hover. It fades out when you pick something, press Esc, change target or start a fight; with More Options it waits until the game's menu closes. You can switch to the game's menu instead. On NPCs and objects Interact works as usual. Out of combat. Settings on the Aim Mode page.",
      "When the crosshair is on a player you can open the menu for, the prompt shows the speech bubble with the player's name.",
      "The key cap on the prompt stays still now while the icon moves."
    }
  },
  {
    version = "1.0.9",
    date = "2026-11-30",
    lines = {
      "Search box at the top of every settings page: type any word (for example distance or photo) and click a result to jump straight to that setting, which flashes so you can spot it. Enter opens the first result, Esc clears the search. Works in English and Bulgarian."
    }
  },
  {
    version = "1.0.8",
    date = "2026-11-29",
    lines = {
      "Distance: how far your target is, shown by the crosshair (under 5 yd, under 30 yd, over 40 yd and so on), measured with your own spells' ranges. Green in melee range, yellow in ranged range, red when out of range. Position, size and only-in-combat options on the Crosshair page.",
      "Photo Mode: hides the whole interface, the crosshair and nameplates, and slowly turns the camera around your character for screenshots. Use its key, the button on the Camera page or /cz photo. The key again, Esc or a fight ends it.",
      "Bulgarian language for the settings window, the setup wizard and the profile windows. Pick it with Language at the top of the window; it switches after a reload."
    }
  },
  {
    version = "1.0.7",
    date = "2026-11-24",
    lines = {
      "Built-in click actions that need no macro: Target What I Aim At, Attack What I Aim At, Send Pet At What I Aim At, Ping What I Aim At, and Skull, Cross or Remove Marker on what you aim at.",
      "Left click now uses Target What I Aim At by default. Before, it asked for a macro called TARGET, and anyone without that macro silently got Bar 1 Button 1 instead.",
      "Mouse Actions can use Bars 1 to 8 (before: 1 to 3).",
      "Click bindings are set again after keybinds change and after loading screens, so they can't go dead until a reload. They are never changed while the camera is turning.",
      "Mouse Actions warns when a bar your clicks use looks turned off in Edit Mode.",
      "Spells Go Where You Aim: bar spells on your clicks go to what the crosshair is on without targeting it first. Ground spells from an editable list drop on the crosshair at once. Optional for keyboard keys too. Druids and Rogues keep Bar 1 normal because it changes with forms and stealth.",
      "Healer Mode key: healing spells go to the friend under the crosshair, else your friendly target, else you. Works in combat, with a tag above the crosshair while on.",
      "Party Cycle keys: step through your party or raid as your target, in combat too, with the member's name and health under the crosshair.",
      "Turn Camera Around key: tap to turn the view around, hold to look behind you only while held.",
      "Auto Cursor also frees the cursor for right-click menus and while the Housing editor is open."
    }
  },
  {
    version = "1.0.6",
    date = "2026-11-19",
    lines = {
      "New default profile. Settings you changed yourself stay as they are; settings you never touched follow the new defaults.",
      "Crosshair: head tracking on (follows your character's head height as you zoom), opacity out of combat 75%, slightly higher position.",
      "Crosshair HUD: bigger (90%), arcs closer to the crosshair, thinner arcs (3), smaller and wider spread orbs closer to the arcs, health, power, target and cast arcs all on.",
      "Crosshair Aim no longer prioritizes enemies, the next suggested cast is off, and the interact key shows on the prompt.",
      "Mouse Actions: right click runs Bar 3 button 12.",
      "Tooltips during Aim Mode show in their normal place."
    }
  },
  {
    version = "1.0.5",
    date = "2026-11-16",
    lines = {
      "New look for the settings window: a sidebar with the pages under headings, on/off switches right in the list, a framed page with its heading, a top strip with theme, window scale and profile, and tools at the bottom of the sidebar. New Mint theme as the default."
    }
  },
  {
    version = "1.0.4",
    date = "2026-11-16",
    lines = {
      "Auto Cursor catches far more windows: inspect, bank and warband bank, dressing room, socketing and upgrade windows, calendar and more, plus bag addons (ElvUI, Baganator, BetterBags, Bagnon, AdiBags, ArkInventory and others) and any window that closes with Escape. Character, bag and bank windows drawn by UI addons (like H3z0 UI) are found on their own too. Opening one frees the cursor, closing it brings Aim Mode back.",
      "The interaction prompt only shows while Aim Mode runs. With the cursor free (Aim Mode off, or a window like the map open) it stays hidden, even when you stand next to someone you can talk to."
    }
  },
  {
    version = "1.0.3",
    date = "2026-11-15",
    lines = {
      "Fixed the cursor showing on top of the crosshair after logging in until you clicked: the game's cursor centering setting was still on from your last session when Aim Mode started, which the game has handled badly since patch 10.2. It is now turned off when the addon loads and when you log out, and before every start it is off and only switched on once mouse look runs. Sticky cursor centering is on together with the aiming settings. Aim Mode also waits while the login or loading screen is up.",
      "Mouse Actions no longer re-apply all eight mouse-click bindings every time settings are applied (also right after login, while Aim Mode was already running). Only clicks that really changed are touched.",
      "Aim Mode rebuilt around the game's own mouse look: a loading screen ends it, and a check every 0.15 seconds starts it again as soon as nothing should pause it. The Aim Mode key looks at what the game is doing right now: cursor showing turns Aim Mode on, mouse look running turns it off. One press always does what you see, also right after logging in.",
      "Quieter chat: no more messages for Aim Mode being paused, the profile switching with your specialization, or moving and wizard tips. The DynamicCam notice at login and Settings closed for combat stay. /cz status still shows everything."
    }
  },
  {
    version = "1.0.2",
    date = "2026-11-15",
    lines = {
      "Mouse Actions can now use every button of Action Bar 1, Bar 2 (bottom left) and Bar 3 (bottom right).",
      "Run A Macro shows a list of your own macros (account and character) with their icons to pick from, instead of typing a name. A macro this character does not have is marked in red.",
      "The macro row only shows for clicks set to Run A Macro, and settings pages close up around rows that are hidden."
    }
  },
  {
    version = "1.0.1",
    date = "2026-11-15",
    lines = {
      "New Ring Size slider on the Crosshair HUD page: brings the arcs closer to the crosshair (or further out) without changing the HUD size.",
      "Class resource orbs now keep the same gap outside the arcs at any Ring Size. Their Distance slider is now Distance From Ring.",
      "Prompts page: Show Spell Keybind sits with the suggested spell, and the interaction prompt has its own Show Interact Key switch.",
      "Every slider has - and + buttons (hold to keep going) and a number box: click the number, type a value and press Enter. Percent sliders take plain numbers like 75.",
      "Key names are shorter and readable, also for controllers: Ctrl+Shift+D-pad Up shows as CS-DUp instead of CSPADDUP."
    }
  },
  {
    version = "1.0.0",
    date = "2026-11-13",
    lines = {
      "Crosshair Z is rebuilt from the ground up: all new code, a new settings window and new images.",
      "Uses the Ace3 libraries (AceAddon, AceEvent, AceDB, AceConsole) for start-up, events, saved settings and slash commands. Settings are saved in a new file, so they start fresh once more.",
      "Fresh start: settings from earlier versions are not carried over, and the Setup Wizard runs on your first login. Your keys carry over.",
      "New names: Aim Mode (camera follows the mouse), Crosshair Aim (target what you aim at), Mouse Actions (clicks cast while Aim Mode is on), Auto Cursor (cursor comes back for game windows), Target Hold (keep a target while you aim elsewhere).",
      "Aim Mode is on when you log in. Turn that off with Aim Mode On At Login on the Aim Mode page.",
      "Turning Aim Mode off now also turns off aiming: the crosshair hides and aiming stops picking targets until you turn it back on.",
      "Camera works like before: over the shoulder with a strong pitch so your character sits below the crosshair, and the camera turns toward your target. All of it is on the Camera page, and Motion Sickness Protection turns it off.",
      "Class resource orbs fill from left to right, sit outside the arcs, and shrink together with the HUD so a small HUD stays tidy.",
      "DynamicCam: when it is installed, Crosshair Z leaves the whole camera to it (shoulder, pitch, zoom, scenes and turn speed) and says so once in chat.",
      "Tooltips during Aim Mode are rebuilt: no flicker, the chosen key shows and hides them right away, and they sit next to the crosshair.",
      "Move Prompts works again: the prompts stay under your mouse while you drag, sample prompts show while moving, and the saved place is right at any prompt size.",
      "Interaction prompt redone: a hopping bag when you can loot, a speech bubble with typing dots when you can talk, a turning gear for objects, and just your interact key on a key cap under it. The name is optional (Show Name).",
      "Arc Thickness is now a slider with six steps.",
      "Interaction prompt: a brush-stroke circle sweeps in around the icon and slowly turns while the prompt is up. Prompts fade in and out instead of popping.",
      "When Aim Mode turns off, the cursor comes back where you left it instead of the middle of the screen.",
      "Crosshair HUD redesigned: two crescents on each side close almost into a circle around the crosshair, thickest in the middle and tapering at the ends, with a dark rim so they read on any ground and a soft neon glow. Your health and power on the left, your target's health and cast on the right, health percent beside each side. Options: Arc Style (smooth or with quarter marks), Neon Glow, Show Percent, Arc Thickness.",
      "Crosshair colors: red while you look at or hover an enemy that is not your target, green once that enemy is your target (also when you look away), light blue on friendly NPCs and players, yellow on objects and corpses, white on nothing. It reacts right away, fades between colors, and grows a little while it is on something (Grow On Units And Objects). Range Colors only tint the green.",
      "Each HUD arc can be switched off on its own: Your Health, Your Power, Target Health and Target Cast (Crosshair HUD page). Class resource orbs keep their own switch.",
      "Crosshair Z is now free software under the GNU General Public License v3 (or later). See LICENSE.txt and NOTICE.txt.",
      "24 new crosshair styles with a dark rim so they stay visible on any background. The crosshair now sits above your character by default.",
      "New settings window: groups along the top, pages under them, one column of settings, smooth scrolling, animated switches and sliders, five color themes and a window scale.",
      "New Target Hold page: hold key, switch target, cycle keys, auto hold, marker and optional sounds.",
      "New Camera Scenes page: pick a scene and edit its zoom, shoulder, head tracking and field of view in one place.",
      "New installs start with a ready-made setup: Aim Mode on, Bead crosshair a bit above your character, compact smooth HUD at 60% size with thick arcs, red orbs, tooltips beside the crosshair, vignette on, hit and kill markers off. Left Click runs a macro named TARGET when you have one, otherwise Action Button 1.",
      "Profiles can be shared: Export Profile shows a text string to copy, Import Profile reads one back as a new profile (Profiles page, or /cz export and /cz import).",
      "Every setting lives in a profile, including mouse actions, and profiles can follow your specialization.",
      "Undo All Changes puts back the game settings Crosshair Z changed, as they were before it first changed them.",
      "Type /cz status to see the version, whether Aim Mode is on, what paused it, and where the crosshair is."
    }
  }
}
