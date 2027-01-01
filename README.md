# ZenWare UI V2

UI library for Roblox (Luau), for PC and mobile.

![version](https://img.shields.io/badge/version-3.20.0-ecc96e)
![language](https://img.shields.io/badge/language-Luau-blue)
![license](https://img.shields.io/badge/license-free%20with%20credits-green)

**Language / Язык:** [English](#english) | [Русский](#russian)

<a name="english"></a>
## Features

- Animated loading screen: logo pop-in, breathing, blink and pulse on finish
- Unfold and fold menu animation, tab switch and control animations
- Logo slot (menu, watermark, open button): `ZenWare.Logo = id`
- Loading sound (`Sound = id`) and optional seasonal effects (`Effect = "fireworks" | "winter" | "valentine"`, off by default)
- Two-column sections, sidebar categories, element search
- Touch support: bottom tabs on narrow screens, swipes scroll without moving sliders, on-screen keybind buttons, floating open button
- Themes: `Zen` (default), `Midnight`, `Lime`, `Violet`, `Dark+`, `White`, `Demon`, `Gatinho`, `DeepSeek`, `Claude`, plus custom themes and accent color
- Theme-colored notifications that follow rainbow mode, tab icons, animated search, watermark (FPS / ping), live graphs, 3D avatar viewer, ready-made settings tab

## Install

```lua
local ZenWare = loadstring(game:HttpGet("https://raw.githubusercontent.com/Gustavolp08/ZenWareUI/main/ZenWareUI.lua"))()
```

In Roblox Studio, paste `ZenWareUI.lua` into a `ModuleScript` named `ZenWareUI` and `require` it from a `LocalScript`.

## Quick start

```lua
local loader = ZenWare:CreateLoader({ Title = "ZenWare" })
loader:Set(0.5, "loading...")
loader:Finish()

local Window = ZenWare:CreateWindow({ Title = "ZENWARE" })
Window:AddCategory("General")
local Tab = Window:AddTab("Main")
local Section = Tab:AddSection("Hello", "Left")

Section:AddButton({
    Name = "Click me",
    Callback = function()
        ZenWare:Notify({ Title = "Hi", Content = "It works!", Type = "Success" })
    end,
})
Section:AddToggle({ Name = "Enabled", Flag = "enabled" })
Section:AddSlider({ Name = "Speed", Min = 0, Max = 100, Default = 25 })

Window:AddSettingsTab()
```

A full example with every element is in [`Example.lua`](Example.lua). The menu key is `RightShift`.

## Tab icons

`Window:AddTab(name, icon)`. `icon` is a name below or your own asset id. Icons are from [Lucide](https://lucide.dev).

`house`, `layout-dashboard`, `user`, `users`, `eye`, `crosshair`, `swords`, `shield`, `zap`, `rocket`, `activity`, `chart-column`, `chart-line`, `settings`, `sliders-horizontal`, `wrench`, `palette`, `sparkles`, `star`, `heart`, `crown`, `flame`, `gem`, `gift`, `map`, `map-pin`, `compass`, `globe`, `gamepad-2`, `bug`, `code`, `terminal`, `package`, `shopping-cart`, `bell`, `info`, `folder`, `save`, `key`, `lock`, `search`, `target`, `car`, `sword`, `skull`, `ghost`, `bot`, `music`, `image`, `list`, `circle-check`, `circle-alert`, `circle-x`, `user-round`, `scan-eye`, `move`, `gauge`, `wand-sparkles`, `bolt`, `folder-open`, `backpack`, `trophy`, `paintbrush`, `monitor`, `smartphone`, `mouse-pointer-2`, `footprints`, `plane`, `locate-fixed`, `power`

## Loading screen

`CreateLoader({ Title, VersionTag, Subtitle, Text, Message, Sound, Volume, Effect, EffectTime, Background, Accent, Fullscreen })` returns `:Set(0..1, text)`, `:Fail(text)`, `:Finish(text)` and `:Destroy()`.

The loading screen draws a "Z". To use an image instead, follow the commented block `TROCAR O "Z" PELA LOGO` inside `CreateLoader`.

## Window

`CreateWindow({ Title, SubTitle, Size, Theme, Accent, Rainbow, ToggleKey, Watermark, WatermarkTitle })`

Methods: `AddCategory`, `AddTab`, `AddSettingsTab`, `SelectTab`, `Filter`, `Toggle`, `SetScale`, `Notify`, `Destroy`.

Library: `CreateLoader`, `PlayEffect`, `StopEffect`, `CreateWindow`, `Notify`, `SetTheme`, `RegisterTheme`, `SetAccent`, `ResetAccent`, `GetAccent`, `SetRainbow`, `CreateWatermark`, `SetWatermarkVisible`, `Unload`.

## Elements

`Tab:AddSection(name, "Left" | "Right")`. Elements go in a tab or a section. A `Flag` writes the value to `ZenWare.Flags`. `Style = "Checkbox"` turns a switch into a box.

| Call | Returned object |
| --- | --- |
| `AddLabel(text)` | `:Set(text)` |
| `AddDivider()` | - |
| `AddButton({ Name, Callback })` | `:SetText(text)` |
| `AddToggle({ Name, Default, Flag, Style, Callback })` | `:Set(bool, silent?)` `:Get()` |
| `AddSlider({ Name, Min, Max, Default, Increment, Suffix, Flag, Callback })` | `:Set(n, silent?)` `:Get()` |
| `AddDropdown({ Name, Options, Default, Multi, Flag, Callback })` | `:Set(v, silent?)` `:Get()` `:Refresh(options)` |
| `AddTextbox({ Name, Placeholder, Flag, Callback })` | `:Set(text)` `:Get()` |
| `AddKeybind({ Name, Default, Mode, Callback })` | `:Set(key)` `:Get()` |
| `AddColorPicker({ Name, Default, Flag, Callback })` | `:Set(color, silent?)` `:Get()` |
| `AddGraph({ Name, Type, Height, Points, Min, Max, Suffix })` | `:Push(n)` `:SetData(t)` `:Clear()` |
| `AddAvatar({ Username, Height, AutoRotate, Speed, Accessories })` | `:SetUser(name)` `:SetAutoRotate(b)` `:SetSpeed(n)` `:ResetView()` |

## License: free to use, credits required

**ZenWare UI Attribution License** - Copyright (c) gustaaav0 / Gustavolp08

You are free to use, copy and modify this library in your own projects, **including commercial ones** (free or paid scripts, hubs, products and services), under these conditions:

1. **Credits are mandatory.** You must give visible credit to the author, **gustaaav0** (`github.com/Gustavolp08`), and name the library used (ZenWare UI). Put it somewhere users can see it: in the UI itself (a label, the subtitle, the settings/about tab or the watermark) **and/or** in your script's page, description or loader.
2. **Do not remove or hide the credits.** Credits must not be deleted, disguised or replaced, and the header comment of the library file must stay intact if you redistribute it.
3. **Do not claim it as your own.** You may not present the library, or a lightly modified copy, as your own work.
4. **No reselling the library itself.** You may sell products that *use* the library, but not the library file as a standalone product.
5. **No warranty.** The library is provided "as is". The author is not liable for any damage or issue caused by its use.
6. Breaking these terms ends your right to use the library.

Suggested credit line:

```
UI: ZenWare UI by gustaaav0 - github.com/Gustavolp08/ZenWareUI
```

## Author

Made by **gustaaav0** ([@Gustavolp08](https://github.com/Gustavolp08)).

---

<a name="russian"></a>
## Описание

Библиотека интерфейса для Roblox (Luau), для ПК и телефонов: экран загрузки, группы в две колонки, категории, поиск, 6 тем, уведомления, водяной знак, графики, 3D-аватар и вкладка настроек.

## Установка

```lua
local ZenWare = loadstring(game:HttpGet("https://raw.githubusercontent.com/Gustavolp08/ZenWareUI/main/ZenWareUI.lua"))()
```

В Roblox Studio вставьте `ZenWareUI.lua` в `ModuleScript` с именем `ZenWareUI` и подключите через `require`.

Примеры и список функций смотрите в разделе на английском и в [`Example.lua`](Example.lua).

## Лицензия: свободное использование, указание авторства обязательно

**ZenWare UI Attribution License** - Copyright (c) gustaaav0 / Gustavolp08

Вы можете свободно использовать, копировать и изменять эту библиотеку в своих проектах, **в том числе коммерческих** (бесплатные и платные скрипты, хабы, продукты и сервисы), при следующих условиях:

1. **Указание авторства обязательно.** Вы должны явно указать автора — **gustaaav0** (`github.com/Gustavolp08`) — и название использованной библиотеки (ZenWare UI). Разместите это там, где пользователи это увидят: в самом интерфейсе (текст, подзаголовок, вкладка настроек/«О программе» или водяной знак) **и/или** на странице, в описании или в загрузчике вашего скрипта.
2. **Не удаляйте и не скрывайте авторство.** Указание авторства нельзя удалять, маскировать или подменять; комментарий-заголовок в файлах библиотек должен остаться нетронутым при их распространении.
3. **Не выдавайте за своё.** Нельзя представлять библиотеку или слегка изменённую копию как собственную работу.
4. **Нельзя продавать саму библиотеку.** Вы можете продавать продукты, которые *используют* библиотеки, но не сами файлы библиотек как отдельный продукт.
5. **Без гарантий.** Библиотека предоставляется «как есть». Автор не несёт ответственности за любой ущерб или проблемы, вызванные её использованием.
6. Нарушение этих условий прекращает ваше право на использование библиотек.

Рекомендуемая строка с авторством:

```
UI: ZenWare UI by gustaaav0 - github.com/Gustavolp08/ZenWareUI
```

## Автор

Создано **gustaaav0** ([@Gustavolp08](https://github.com/Gustavolp08)).

---

## 2.4

```lua
local Window = ZenWare:CreateWindow({ Title = "ZenWare V2", ConfigFolder = "ZenWareUI" })
-- ... your tabs ...
Window:AddSettingsTab()
Window:AddConfigTab() -- last
```

- **Configs:** save, load, delete and auto-load, stored per game. Needs `writefile`, `readfile` and `listfiles`; without them configs last only for the session. Every control is saved; use `NoSave = true` to skip one. Give controls a `Flag` to keep old configs valid after renaming them.
- **Keybinds:** `Mode = "Press" | "Hold" | "Toggle" | "Always"`. Right click the key to switch between Toggle, Hold and Always (keyboard only).
- **Keybind list:** off by default. Enable it in Settings or with `ZenWare:SetKeybindList(true)`.
- **Tooltips:** add `Tooltip = "text"` to a control. Hover with the mouse, or press and hold on touch.

## Active Deck (HUD)

Lists every toggle that is on and every active Toggle/Hold/Always keybind, with the time it has been running.

- Drag the header to move it. It sticks to the screen edges.
- Tap the ring to fold it into an orb.
- Tap a row to turn the feature off.
- Drag a row out of the deck to create a floating on/off button. Drag that button to "drop to remove" to delete it.
- Position and floating buttons are saved in configs.

Per control: `HUD = false`, `HudName = "Short"`, `Icon = "crosshair"`, `HudValue = function() return "120" end`.
`ZenWare:SetHUD(false)`, `ZenWare:ClearPins()`, `ZenWare:RefreshHUD()`.

## Customize

Settings > Customize: menu title, background image, image visibility, panel opacity, image fit and font. All saved in configs.

The background accepts a **decal id or an image id**: the library checks the asset type and builds the right address.

```lua
Window:SetBackground(123456789)
Window:SetBackgroundVisibility(0.45)
Window:SetPanelOpacity(0.75)
Window:SetTitle("My Hub")
ZenWare:SetFont("Gotham")
```

**Unload UI** turns every toggle off and removes every screen of the library. Closing the last window with the X does the same.

## Seasonal effects (off by default)

```lua
ZenWare:PlayEffect("fireworks", 7)  -- or "confetti"
ZenWare:PlayEffect("winter", 12)    -- or "snow"
ZenWare:PlayEffect("valentine", 10)
ZenWare:StopEffect()

ZenWare:CreateLoader({ Title = "ZenWare", Effect = "winter" })
ZenWare:CreateWindow({ Title = "ZenWare V2", Effect = "valentine", EffectTime = 8 })
```

The loading screen is now a compact card. `Fullscreen = true` dims the game behind it.

## Search

The search bar looks through **every tab** and lists the matches with their tab and section. Click one (or press Enter for the first) to jump to it; the control flashes. From code: `Window:ShowResults("speed")`, `Window:FindFeatures("speed")`.

## Confirm dialog

Used by close, Unload UI, delete/overwrite config and removing floating buttons. You can use it too:

```lua
Section:AddButton({ Name = "Reset stats", Confirm = "This cannot be undone.", Danger = true, Callback = reset })

Window:Confirm({ Title = "Continue?", Text = "...", ConfirmText = "Yes", Callback = function() end })
```

## Custom cursor (PC)

A dot with a trailing ring replaces the pointer while it is over the menu. It grows over buttons, shrinks on click and turns into a bar over text boxes. On by default; turn it off in Settings, with `CreateWindow({ Cursor = false })` or `Window:SetCursor(false)`. Ignored on touch devices.

## Loading a config

Only values that differ are applied (their callbacks run once), a few per frame. A step that freezes the game for more than 0.5s is named in the console (F9), and above 1s also in a notification. Callbacks with long loops should use `task.spawn`.

## Colored text

Names, labels, sections, tabs and notifications accept colors:

```lua
Section:AddLabel("Status: " .. ZenWare:Color("ONLINE", "#5ADC82"))
Section:AddToggle({ Name = ZenWare:Color("Rage", Color3.fromRGB(255, 80, 80)) .. " mode" })
ZenWare:Notify({ Title = "Hello", Content = '<b>bold</b> and <font color="#E5C07B">gold</font>' })
```

Raw Roblox rich text works too (`<b>`, `<i>`, `<u>`, `<s>`, `<font>`). Tags are ignored by search and config keys. To show a literal `<b>`, write `&lt;b&gt;`.

## Kitten theme

`Theme = "Gatinho"`, `ZenWare:SetTheme("Gatinho")` or the Theme dropdown. Adds three whiskers on each side of the window and cats falling behind the content. Both stop when another theme is selected. A custom theme gets them with `Kitten = true`.

## Brand themes

`DeepSeek` and `Claude` put their logo in the header, watermark, floating button and faintly behind the content. Any custom theme gets the same with `Logo = "assetId"`:

```lua
ZenWare:RegisterTheme("MyTheme", { Accent = Color3.fromRGB(0, 200, 160), Logo = "123456" })
```

## Options panel, sub-tabs and window extras

```lua
local aim = Section:AddToggle({ Name = "Aimbot" })
local opt = aim:AddOptions()          -- gear beside the switch
opt:AddSlider({ Name = "FOV", Min = 10, Max = 300, Default = 90 })

local players = Visuals:AddSubTab("Players")
local world = Visuals:AddSubTab("World")
players:AddSection("ESP"):AddToggle({ Name = "Box" })

Window:SetBlur(true)                  -- frosted glass (off by default)
Window:SetSize(820, 620)              -- or drag the lower right corner (PC)
ZenWare:SetGradient(Color3.fromRGB(255, 120, 90), Color3.fromRGB(150, 100, 255))
ZenWare:Island("Config loaded")       -- CreateWindow({ Island = false }) removes the pill
ZenWare:SetSounds({ Click = 0, Open = 0, Close = 0 })  -- FILL: your sound ids
```

Do not mix sections and sub-tabs in the same tab. Sounds are silent until ids are set.

## Gradient modes

Settings > Customize > Gradient: `Off`, `Static`, `Moving`, `Rainbow`, with its own two colors and speed.

```lua
ZenWare:SetGradient(Color3.fromRGB(255, 120, 90), Color3.fromRGB(150, 100, 255), "Moving")
ZenWare:SetGradientMode("Rainbow")
```

Options panels close with their `×` (or the gear), can be dragged by the title, and several can stay open. Graphs show min / avg / max, and the value under the pointer.

## Theme editor, compact mode, tab cascade

- Settings > Theme editor: live colors, then Save theme. Saved themes go to `<ConfigFolder>/themes.json` and load on the next run. Unsaved edits are lost when the theme changes.
- `Window:SetCompact(true)` or `CreateWindow({ Compact = true })`: tighter spacing.
- Sections enter one after another on tab change; turn off in Settings > Tab animations.

## Window styles, effects, crosshair, target card

```lua
ZenWare:CreateWindow({ Style = "Glass", BorderLight = true })  -- Default | Skeet | Rail | Glass
Window:SetStyle("Rail")
Window:SetSpotlight(true)
Window:SetConstellation(true)
ZenWare:SetCrosshair({ Enabled = true, Size = 8, Gap = 4, Thickness = 2, Dot = true })

local card = ZenWare:TargetHUD()      -- your script feeds it
card:Set({ Name = plr.DisplayName, UserId = plr.UserId, Health = hum.Health, MaxHealth = hum.MaxHealth, Distance = d })
card:Hide()
```

## Selected player preview

```lua
local preview = Section:AddPlayerPreview({ Callback = function(player) end })
ZenWare:SelectPlayer(target)   -- from your targeting code: the preview follows
```

The list starts on `Auto (nearest)`. Picking a name locks on that player. The model is a copy of the character as it looks in game, or the Roblox avatar when it cannot be copied.

## Loading screen 2.0

```lua
local loader = ZenWare:CreateLoader({ Title = "ZenWare" })
local Window
if not loader:Run({
	{ "finding the game", function() assert(workspace:FindFirstChild("Map"), "map not found") end },
	{ "building the menu", function() Window = ZenWare:CreateWindow({ Hidden = true }) end },
}) then return end
loader:Finish("ready", Window)
```

The line around the card advances only when a step ends. A failed step shows Retry / Close. The full animation plays on the first run; later runs are short, and a click skips it. Colors and logo come from the theme of the auto loaded config.

## Dependent options, arrange screen, lite mode

```lua
local aim = Section:AddToggle({ Name = "Aimbot" })
local extra = Section:When(aim)          -- shown only while the toggle is on
extra:AddSlider({ Name = "FOV", Min = 10, Max = 300, Default = 90 })

Window:ArrangeScreen()                   -- also a button in Settings
Window:SetAutoLite(false)                -- on by default; threshold: ZenWare.LiteBelow (30)
```

Positions set while arranging are saved with the config. The crosshair stays centered.

## Quick wheel

Hold `Q` (round button on touch), point at a slot, release to switch it. Aim at the center to cancel.

```lua
local fly = Section:AddToggle({ Name = "Fly" })
fly:PinToWheel("zap")                       -- icon is optional
Window:SetQuickWheel(true, Enum.KeyCode.V)  -- or CreateWindow({ WheelKey = ..., QuickWheel = false })
```

Right click a toggle (PC) to add or remove it. With nothing pinned the first 8 toggles are used. Pins are saved with the config.

## Natal and Inverno themes

```lua
ZenWare:SetTheme("Natal")    -- blinking lights, snow on top, falling presents
ZenWare:SetTheme("Inverno")  -- icicles, snow on top, falling flakes
```

Both are also in Settings. Lite mode hides the falling pieces and keeps the decoration.

## Streamer mode

Settings > Streamer mode, or:

```lua
ZenWare:SetStreamer(true)
ZenWare:Alias(player) -- "Player 2" while on, DisplayName while off (for your own texts)
```

Hides names and avatars drawn by the library. Text your script writes is not changed.

## First run tour

Three steps (search, quick wheel, configs) shown once per `ConfigFolder`. Turn off with
`CreateWindow({ Tour = false })`; replay with `Window:StartTour()` or the button in Settings.

## Theme gradients and Sakura

Every theme has its own gradient pair. Changing theme swaps the gradient colors with it
(custom colors from the previous theme are replaced); the mode you chose (Off, Static,
Moving, Rainbow) stays. Call `SetGradient` after `SetTheme` to override.

```lua
ZenWare:SetTheme("Sakura") -- pink and white, blossoms and falling petals
```

## Player list with search

```lua
local who = Section:AddPlayerDropdown({ Name = "Target", Callback = function(player) end })
local many = Section:AddPlayerDropdown({ Name = "Whitelist", Multi = true, Callback = function(players) end })
who:Get()  -- Player or nil (a table when Multi)
```

Type to filter; each row shows avatar, name and live distance. Any dropdown accepts `Search = true`.

## Repeated key warning

When two shortcuts use the same key (keybinds, menu key, quick wheel key) the rows get a
dot and one notification lists them. Turn the notification off with
`CreateWindow({ KeyWarnings = false })`, or read them with `Window:GetKeyConflicts()`.

## Effects in 3.20

| Effect | Default | Control |
| --- | --- | --- |
| Theme wave from your click (Settings theme list) | on | `Window:ThemeWave("Sakura")` |
| Enabled option flies to the active list | on | needs the HUD visible |
| Shatter on close, rebuild on open | on | `CreateWindow({ Shatter = false })` |
| Notifications grow out of the island | on while the island is on | `ZenWare.IslandNotifications = false` |
| Sprout mascot on top of the menu | off | `Window:SetMascot(true)` |
| Red pulsing UI on low health | off | `Window:SetDangerTheme(true, 0.35)` |

Lite mode turns off the wave, the flight and the shatter.
