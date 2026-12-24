-- Example.lua : full usage example for ZemWare UI

-- Load from GitHub (executor):
local ZemWare = loadstring(game:HttpGet("https://raw.githubusercontent.com/Gustavolp08/ZemWareUI/main/ZemWareUI.lua"))()
-- Roblox Studio (ModuleScript): use this line INSTEAD of the one above
-- local ZemWare = require(script.Parent.ZemWareUI)

local RunService = game:GetService("RunService")

-- loading screen: call Set() between your real loading steps.
-- The task.wait() lines only exist so you can see it in this example.
-- FILL: id of the ZemWare logo. Upload the PNG at create.roblox.com
-- (Creations > Development Items > Decals) and paste the number here.
-- While it is nil, the loader draws a "Z" instead.
local ZEMWARE_LOGO = nil

local loader = ZemWare:CreateLoader({ Title = "ZemWare", Logo = ZEMWARE_LOGO })
loader:Set(0.3, "loading modules...")
task.wait(0.5)
loader:Set(0.7, "building interface...")
task.wait(0.5)
loader:Finish("ready")

local Window = ZemWare:CreateWindow({
	Title = "ZEMWARE",
	SubTitle = "example",
	Theme = "Midnight", -- "Midnight" | "Lime" | "Violet" | "Dark+" | "White" | "Demon"
	ToggleKey = Enum.KeyCode.RightShift,
	-- Accent = Color3.fromRGB(0, 200, 120), -- optional: custom main color
	-- Rainbow = true,                       -- optional: animated rainbow top bar
})

---------------------------------------------------------------- Main
Window:AddCategory("General")
local Main = Window:AddTab("Main")

local Controls = Main:AddSection("Controls", "Left")
Controls:AddLabel("Basic elements of the library.")
Controls:AddButton({
	Name = "Notify me",
	Callback = function()
		ZemWare:Notify({ Title = "Hello", Content = "Button clicked successfully.", Type = "Info", Duration = 4 })
	end,
})
Controls:AddToggle({
	Name = "Enable feature",
	-- Style = "Checkbox", -- square box instead of the switch
	Default = false,
	Flag = "feature",
	Callback = function(state)
		print("toggle:", state)
	end,
})
Controls:AddSlider({
	Name = "Speed",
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

---------------------------------------------------------------- Appearance (theme / accent / rainbow)
local Look = Main:AddSection("Appearance", "Left")
local accentPicker
Look:AddDropdown({
	Name = "Theme",
	Options = ZemWare.ThemeOrder, -- Midnight | Lime | Violet | Dark+ | White | Demon
	Default = ZemWare.CurrentTheme,
	Callback = function(name)
		ZemWare:SetTheme(name)
		accentPicker:Set(ZemWare:GetAccent(), true) -- keep the picker in sync
	end,
})
accentPicker = Look:AddColorPicker({
	Name = "Main color (accent)",
	Default = ZemWare:GetAccent(),
	Callback = function(color)
		ZemWare:SetAccent(color)
	end,
})
Look:AddButton({
	Name = "Reset main color",
	Callback = function()
		ZemWare:ResetAccent()
		accentPicker:Set(ZemWare:GetAccent(), true)
	end,
})
Look:AddToggle({
	Name = "Rainbow top bar",
	Default = false,
	Callback = function(on)
		ZemWare:SetRainbow(on)
	end,
})
Look:AddSlider({
	Name = "Rainbow speed",
	Min = 0.05,
	Max = 1,
	Default = 0.25,
	Increment = 0.05,
	Callback = function(v)
		ZemWare.RainbowSpeed = v
	end,
})

---------------------------------------------------------------- Player (3D avatar)
Window:AddCategory("Visuals")
local Player = Window:AddTab("Player")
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
	Default = true,
	Callback = function(v)
		view:SetAutoRotate(v)
	end,
})
Avatar:AddToggle({
	Name = "Show accessories",
	Default = true,
	Callback = function(v)
		view:SetAccessories(v)
	end,
})

---------------------------------------------------------------- Stats (graphs)
local Stats = Window:AddTab("Stats")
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
		fpsGraph:Push(ZemWare.FPS)
		pingGraph:Push(ZemWare.Ping)
	end
end)

---------------------------------------------------------------- Settings (ready-made)
Window:AddCategory("Misc")
Window:AddSettingsTab()

ZemWare:Notify({
	Title = "ZemWare UI " .. ZemWare.Version,
	Content = ZemWare.IsTouch and "Loaded. Use the chip button to open the menu."
		or "Loaded. Press RightShift to show/hide the menu.",
	Type = "Success",
})
