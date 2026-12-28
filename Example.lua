-- Example.lua : full usage example for ZenWare UI

-- Load from GitHub (executor):
local ZenWare = loadstring(game:HttpGet("https://raw.githubusercontent.com/Gustavolp08/ZenWareUI/main/ZenWareUI.lua"))()
-- Roblox Studio (ModuleScript): use this line INSTEAD of the one above
-- local ZenWare = require(script.Parent.ZenWareUI)

local RunService = game:GetService("RunService")

---------------------------------------------------------------- your settings
local LOGO_ID = 0 -- FILL: decal or image id for menu, watermark and open button (0 = shows a "Z")
local LOADING_SOUND_ID = 0 -- FILL: audio id played by the loading screen (0 = silent)
-- optional seasonal effect during the loading screen. nil = off (default)
local EFEITO = nil -- "fireworks" | "winter" | "valentine"

ZenWare.Logo = LOGO_ID

-- loading screen with real steps: put your own work inside each function.
-- The task.wait() line only exists so you can see it in this example.
local loader = ZenWare:CreateLoader({
	Title = "ZenWare",
	VersionTag = "V2",
	Message = "thanks for the support, boss",
	Sound = LOADING_SOUND_ID,
	Effect = EFEITO,
})
local Window
local loaded = loader:Run({
	{ "loading modules...", function()
		task.wait(0.5)
	end },
	{ "building interface...", function()
		Window = ZenWare:CreateWindow({
			Hidden = true, -- the loader reveals it
			Title = "ZenWare V2",
			SubTitle = "example",
			Theme = "Zen", -- "Zen" | "Midnight" | "Lime" | "Violet" | "Dark+" | "White" | "Demon" | "Gatinho" | "DeepSeek" | "Claude"
			ToggleKey = Enum.KeyCode.RightShift,
			-- Accent = Color3.fromRGB(0, 200, 120), -- optional: custom main color
			-- Background = 123456789,              -- optional: decal or image id behind the menu
			-- Effect = "winter",                   -- optional: effect when the menu opens
			-- Rainbow = true,                       -- optional: animated rainbow top bar
		})
	end },
})
if not loaded then
	return
end

---------------------------------------------------------------- Main
Window:AddCategory("General")
local Main = Window:AddTab("Main", "house")

local Controls = Main:AddSection("Controls", "Left")
Controls:AddLabel("Basic elements of the library.")
Controls:AddLabel("Colored text: " .. ZenWare:Color("ready", "#5ADC82"))
Controls:AddButton({
	Name = "Notify me",
	Tooltip = "Shows a test notification.",
	Callback = function()
		ZenWare:Notify({ Title = "Hello", Content = "Button clicked successfully.", Type = "Info", Duration = 4 })
	end,
})
local Aim = Controls:AddToggle({ Name = "Aim assist" })
local AimOptions = Aim:AddOptions() -- opens from the gear
AimOptions:AddSlider({ Name = "FOV", Min = 10, Max = 300, Default = 90 })
AimOptions:AddSlider({ Name = "Smoothing", Min = 1, Max = 20, Default = 6 })
local AimExtra = Controls:When(Aim) -- appears only while "Aim assist" is on
AimExtra:AddSlider({ Name = "Max distance", Min = 20, Max = 500, Default = 150 })

local Pages = Window:AddTab("Pages", "package")
Pages:AddSubTab("Players"):AddSection("ESP"):AddToggle({ Name = "Box" })
Pages:AddSubTab("World"):AddSection("World"):AddToggle({ Name = "Fullbright" })

Controls:AddToggle({
	Name = "Enable feature",
	Icon = "rocket", -- shown on the HUD and on its floating button
	HudValue = function() -- optional text shown next to the name in the HUD
		return ZenWare.Flags.speed and (ZenWare.Flags.speed .. " %")
	end,
	-- Style = "Checkbox", -- square box instead of the switch
	Default = false,
	Flag = "feature",
	Callback = function(state)
		print("toggle:", state)
	end,
})
Controls:AddSlider({
	Name = "Speed",
	Tooltip = "Example slider. The value is saved in configs.",
	Min = 0,
	Max = 100,
	Default = 25,
	Increment = 1,
	Suffix = " %",
	Flag = "speed",
	Callback = function(v)
		print("slider:", v)
	end,
})
local Inputs = Main:AddSection("Inputs", "Right")
Inputs:AddDropdown({
	Name = "Mode",
	Options = { "Easy", "Normal", "Hard" },
	Default = "Normal",
	Callback = function(v)
		print("mode:", v)
	end,
})
Inputs:AddDropdown({
	Name = "Targets (multi)",
	Options = { "A", "B", "C", "D" },
	Multi = true,
	Default = { "A" },
	Callback = function(list)
		print("selected:", table.concat(list, ","))
	end,
})
Inputs:AddTextbox({
	Name = "Name",
	Placeholder = "type...",
	Callback = function(text, enter)
		print("text:", text, enter)
	end,
})
Inputs:AddKeybind({
	Name = "Action key",
	Default = Enum.KeyCode.F,
	Mode = "Press", -- "Press" | "Hold" | "Toggle"
	Callback = function()
		print("key pressed")
	end,
})
Inputs:AddColorPicker({
	Name = "Color",
	Default = Color3.fromRGB(46, 125, 255),
	Callback = function(c)
		print("color:", c)
	end,
})

Controls:AddKeybind({
	Name = "Auto feature",
	Default = Enum.KeyCode.G,
	Mode = "Toggle", -- right click the key to switch Toggle / Hold / Always
	Callback = function(active)
		print("auto feature:", active)
	end,
})

---------------------------------------------------------------- Appearance (theme / accent / rainbow)
local Look = Main:AddSection("Appearance", "Left")
local accentPicker
Look:AddDropdown({
	NoSave = true,
	Name = "Theme",
	Options = ZenWare.ThemeOrder, -- Zen | Midnight | Lime | Violet | Dark+ | White | Demon | Gatinho | DeepSeek | Claude
	Default = ZenWare.CurrentTheme,
	Callback = function(name)
		ZenWare:SetTheme(name)
		accentPicker:Set(ZenWare:GetAccent(), true) -- keep the picker in sync
	end,
})
accentPicker = Look:AddColorPicker({
	NoSave = true,
	Name = "Main color (accent)",
	Default = ZenWare:GetAccent(),
	Callback = function(color)
		ZenWare:SetAccent(color)
	end,
})
Look:AddButton({
	Name = "Reset main color",
	Callback = function()
		ZenWare:ResetAccent()
		accentPicker:Set(ZenWare:GetAccent(), true)
	end,
})
Look:AddToggle({
	NoSave = true,
	HUD = false, -- not a feature, keep it out of the HUD
	Name = "Rainbow",
	Default = false,
	Callback = function(on)
		ZenWare:SetRainbow(on)
	end,
})
Look:AddSlider({
	NoSave = true,
	Name = "Rainbow speed",
	Min = 0.05,
	Max = 1,
	Default = 0.25,
	Increment = 0.05,
	Callback = function(v)
		ZenWare.RainbowSpeed = v
	end,
})

---------------------------------------------------------------- Player (3D avatar)
Window:AddCategory("Visuals")
local Player = Window:AddTab("Player", "user")
local Selected = Player:AddSection("Selected player")
Selected:AddPlayerPreview({ Height = 240 })

local Avatar = Player:AddSection("Avatar 3D")
local view = Avatar:AddAvatar({ Height = 260, AutoRotate = true }) -- local user by default
Avatar:AddTextbox({
	Name = "Another user",
	Placeholder = "Roblox username",
	Callback = function(text, enter)
		if enter and text ~= "" then
			view:SetUser(text)
		end
	end,
})
Avatar:AddButton({
	Name = "Back to me",
	Callback = function()
		view:SetUser(game:GetService("Players").LocalPlayer.UserId)
	end,
})
Avatar:AddToggle({
	Name = "Auto rotate",
	HUD = false,
	Default = true,
	Callback = function(v)
		view:SetAutoRotate(v)
	end,
})
Avatar:AddToggle({
	Name = "Show accessories",
	HUD = false,
	Default = true,
	Callback = function(v)
		view:SetAccessories(v)
	end,
})

---------------------------------------------------------------- Stats (graphs)
local Stats = Window:AddTab("Stats", "chart-column")
local Graphs = Stats:AddSection("Live graphs")
-- no Max on purpose: the scale adjusts itself, so 320+ FPS fits too
local fpsGraph = Graphs:AddGraph({ Name = "FPS", Type = "Line", Min = 0, Suffix = " fps" })
local pingGraph = Graphs:AddGraph({ Name = "Ping", Type = "Bar", Min = 0, Suffix = " ms", Height = 90 })

local acc = 0
local feed
feed = RunService.Heartbeat:Connect(function(dt)
	if not (Window.Gui and Window.Gui.Parent) then
		feed:Disconnect() -- menu was closed
		return
	end
	acc = acc + dt
	if acc >= 0.25 then
		acc = 0
		fpsGraph:Push(ZenWare.FPS)
		pingGraph:Push(ZenWare.Ping)
	end
end)

---------------------------------------------------------------- Settings (ready-made)
Window:AddCategory("Misc")
Window:AddSettingsTab()
Window:AddConfigTab() -- keep it last: the auto-load restores the controls above

ZenWare:Notify({
	Title = "ZenWare UI " .. ZenWare.Version,
	Content = ZenWare.IsTouch and "Loaded. Use the chip button to open the menu."
		or "Loaded. Press RightShift to show/hide the menu.",
	Type = "Success",
})

loader:Finish("ready", Window) -- the card turns into the menu
