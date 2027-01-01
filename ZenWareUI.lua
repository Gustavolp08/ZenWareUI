--[[
    ZenWare UI  v2.3.0
    UI library for Roblox (Luau), PC and mobile
    by gustaaav0 - github.com/Gustavolp08/ZenWareUI

    Components: loading screen, window, tabs, categories, sections, button,
    toggle, slider, dropdown, textbox, keybind, color picker, graphs,
    3D avatar, search, notifications, watermark and 6 themes.

    Quick usage:
        local ZenWare = require(script.ZenWareUI)   -- ModuleScript
        local Window = ZenWare:CreateWindow({ Title = "ZENWARE" })
        local Tab = Window:AddTab("Main")
        Tab:AddSection("Hello"):AddButton({ Name = "Click", Callback = print })

    License: see the LICENSE file. Keep this header.
    Icons: Lucide (lucide.dev), sprite sheets from lucide-roblox-direct.
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

local FONT = Enum.Font.BuilderSansMedium
local FONT_BOLD = Enum.Font.BuilderSansBold

-- extras: effects, tooltips, keybind list, configs
local X = { binds = {}, features = {}, hudRows = {}, hudCount = 0, hudStamp = 0, bubbles = {}, pins = {}, memory = {}, tipToken = 0 }
local Lib = {
	Version = "3.20.0",
	Flags = {},
	Windows = {},
	FPS = 60,
	Ping = 0,
	CurrentTheme = "Zen",
	Logo = nil, -- decal or image id, used by menu, watermark, loader and open button
}

---------------------------------------------------------------------------
-- THEMES
---------------------------------------------------------------------------
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

Lib.Themes = {
	-- calm warm yellow on the logo's background (default)
	Zen = {
		Gradient = { rgb(246, 221, 138), rgb(214, 150, 74) },
		Background = rgb(20, 20, 25),
		Surface = rgb(25, 25, 31),
		SurfaceAlt = rgb(33, 33, 40),
		Hover = rgb(43, 43, 52),
		Stroke = rgb(50, 50, 60),
		Accent = rgb(236, 201, 110),
		AccentDark = rgb(116, 95, 46),
		Text = rgb(236, 234, 228),
		SubText = rgb(140, 138, 148),
		OnAccent = rgb(32, 26, 10),
		Success = rgb(134, 204, 140),
		Warning = rgb(240, 170, 80),
		Error = rgb(232, 98, 98),
	},
	-- deep navy with an electric blue accent
	Midnight = {
		Gradient = { rgb(64, 200, 255), rgb(72, 96, 255) },
		Background = rgb(8, 11, 18),
		Surface = rgb(13, 17, 27),
		SurfaceAlt = rgb(20, 26, 40),
		Hover = rgb(28, 37, 57),
		Stroke = rgb(32, 41, 62),
		Accent = rgb(34, 163, 255),
		AccentDark = rgb(14, 74, 128),
		Text = rgb(224, 232, 245),
		SubText = rgb(112, 126, 152),
		OnAccent = rgb(255, 255, 255),
		Success = rgb(70, 210, 140),
		Warning = rgb(240, 190, 70),
		Error = rgb(240, 80, 95),
	},
	-- flat charcoal with a lime accent
	Lime = {
		Gradient = { rgb(154, 196, 60), rgb(64, 200, 150) },
		Background = rgb(14, 14, 14),
		Surface = rgb(20, 20, 20),
		SurfaceAlt = rgb(27, 27, 27),
		Hover = rgb(37, 37, 37),
		Stroke = rgb(48, 48, 48),
		Accent = rgb(154, 196, 60),
		AccentDark = rgb(86, 112, 30),
		Text = rgb(214, 214, 214),
		SubText = rgb(128, 128, 128),
		OnAccent = rgb(16, 20, 8),
		Success = rgb(110, 200, 90),
		Warning = rgb(230, 190, 60),
		Error = rgb(225, 75, 75),
	},
	-- flat charcoal with a violet accent
	Violet = {
		Gradient = { rgb(125, 85, 255), rgb(236, 110, 214) },
		Background = rgb(14, 14, 14),
		Surface = rgb(20, 20, 20),
		SurfaceAlt = rgb(27, 27, 27),
		Hover = rgb(37, 37, 37),
		Stroke = rgb(48, 48, 48),
		Accent = rgb(125, 85, 255),
		AccentDark = rgb(70, 46, 150),
		Text = rgb(214, 214, 214),
		SubText = rgb(128, 128, 128),
		OnAccent = rgb(255, 255, 255),
		Success = rgb(110, 200, 90),
		Warning = rgb(230, 190, 60),
		Error = rgb(225, 75, 75),
	},
	-- matte black with a blue accent
	["Dark+"] = {
		Gradient = { rgb(46, 125, 255), rgb(120, 92, 240) },
		Background = rgb(9, 10, 13),
		Surface = rgb(14, 15, 20),
		SurfaceAlt = rgb(20, 22, 29),
		Hover = rgb(28, 31, 42),
		Stroke = rgb(33, 37, 50),
		Accent = rgb(46, 125, 255),
		AccentDark = rgb(22, 62, 140),
		Text = rgb(230, 235, 246),
		SubText = rgb(122, 130, 150),
		OnAccent = rgb(255, 255, 255),
		Success = rgb(46, 204, 113),
		Warning = rgb(241, 196, 15),
		Error = rgb(235, 64, 82),
	},
	-- light
	White = {
		Gradient = { rgb(36, 104, 235), rgb(120, 76, 230) },
		IsLight = true,
		Background = rgb(236, 239, 246),
		Surface = rgb(255, 255, 255),
		SurfaceAlt = rgb(246, 248, 252),
		Hover = rgb(228, 234, 245),
		Stroke = rgb(205, 212, 227),
		Accent = rgb(36, 104, 235),
		AccentDark = rgb(140, 176, 242),
		Text = rgb(22, 26, 38),
		SubText = rgb(92, 101, 124),
		OnAccent = rgb(255, 255, 255),
		Success = rgb(24, 160, 84),
		Warning = rgb(205, 150, 0),
		Error = rgb(212, 46, 64),
	},
	-- deep black with a red accent
	Demon = {
		Gradient = { rgb(228, 24, 48), rgb(255, 120, 36) },
		Background = rgb(5, 4, 5),
		Surface = rgb(12, 9, 10),
		SurfaceAlt = rgb(19, 13, 14),
		Hover = rgb(34, 18, 20),
		Stroke = rgb(48, 22, 25),
		Accent = rgb(228, 24, 48),
		AccentDark = rgb(110, 10, 24),
		Text = rgb(240, 226, 228),
		SubText = rgb(150, 112, 116),
		OnAccent = rgb(255, 255, 255),
		Success = rgb(46, 204, 113),
		Warning = rgb(241, 196, 15),
		Error = rgb(255, 70, 70),
	},
	-- kitten: plum and pink, with whiskers and falling cats on the window
	Gatinho = {
		Gradient = { rgb(255, 168, 204), rgb(186, 130, 255) },
		Kitten = true,
		Background = rgb(28, 20, 28),
		Surface = rgb(37, 27, 37),
		SurfaceAlt = rgb(48, 35, 48),
		Hover = rgb(62, 45, 62),
		Stroke = rgb(86, 60, 82),
		Accent = rgb(255, 150, 190),
		AccentDark = rgb(150, 70, 105),
		Text = rgb(255, 240, 246),
		SubText = rgb(192, 160, 178),
		OnAccent = rgb(54, 14, 32),
		Success = rgb(150, 220, 170),
		Warning = rgb(255, 190, 110),
		Error = rgb(255, 105, 120),
	},
	-- navy with the DeepSeek blue
	DeepSeek = {
		Gradient = { rgb(126, 160, 255), rgb(62, 82, 236) },
		Logo = "115909071639236",
		Background = rgb(11, 14, 24),
		Surface = rgb(16, 20, 34),
		SurfaceAlt = rgb(23, 29, 48),
		Hover = rgb(32, 40, 66),
		Stroke = rgb(42, 52, 86),
		Accent = rgb(77, 107, 254),
		AccentDark = rgb(36, 52, 130),
		Text = rgb(232, 237, 255),
		SubText = rgb(138, 150, 188),
		OnAccent = rgb(255, 255, 255),
		Success = rgb(80, 210, 150),
		Warning = rgb(240, 190, 80),
		Error = rgb(240, 90, 100),
	},
	-- warm charcoal with terracotta
	Claude = {
		Gradient = { rgb(236, 148, 108), rgb(196, 92, 66) },
		Logo = "110636619237001",
		Background = rgb(31, 30, 29),
		Surface = rgb(38, 38, 36),
		SurfaceAlt = rgb(48, 48, 45),
		Hover = rgb(60, 59, 55),
		Stroke = rgb(76, 73, 68),
		Accent = rgb(217, 119, 87),
		AccentDark = rgb(122, 66, 48),
		Text = rgb(245, 244, 238),
		SubText = rgb(170, 166, 156),
		OnAccent = rgb(36, 18, 10),
		Success = rgb(138, 190, 140),
		Warning = rgb(232, 176, 96),
		Error = rgb(224, 100, 96),
	},
	-- christmas: pine and red, blinking lights, snow cap and falling presents
	Natal = {
		Gradient = { rgb(236, 72, 72), rgb(62, 176, 104) },
		Season = "christmas",
		Background = rgb(14, 26, 22),
		Surface = rgb(19, 35, 29),
		SurfaceAlt = rgb(27, 48, 39),
		Hover = rgb(36, 63, 51),
		Stroke = rgb(58, 90, 72),
		Accent = rgb(224, 68, 72),
		AccentDark = rgb(126, 36, 40),
		Text = rgb(250, 244, 232),
		SubText = rgb(160, 184, 168),
		OnAccent = rgb(255, 255, 255),
		Success = rgb(110, 210, 130),
		Warning = rgb(244, 196, 90),
		Error = rgb(255, 120, 110),
	},
	-- winter: deep ice blue, icicles and falling snow
	Inverno = {
		Gradient = { rgb(214, 244, 255), rgb(96, 170, 255) },
		Season = "winter",
		Background = rgb(14, 22, 34),
		Surface = rgb(20, 30, 46),
		SurfaceAlt = rgb(28, 42, 62),
		Hover = rgb(38, 56, 82),
		Stroke = rgb(62, 88, 122),
		Accent = rgb(148, 214, 255),
		AccentDark = rgb(66, 112, 150),
		Text = rgb(238, 247, 255),
		SubText = rgb(150, 172, 198),
		OnAccent = rgb(10, 32, 52),
		Success = rgb(130, 222, 190),
		Warning = rgb(244, 206, 120),
		Error = rgb(245, 120, 130),
	},
	-- sakura: soft pink and white, blossoms and falling petals
	Sakura = {
		Gradient = { rgb(236, 92, 150), rgb(176, 92, 214) },
		IsLight = true,
		Season = "sakura",
		Background = rgb(255, 236, 243),
		Surface = rgb(255, 248, 251),
		SurfaceAlt = rgb(255, 240, 246),
		Hover = rgb(252, 222, 235),
		Stroke = rgb(243, 192, 215),
		Accent = rgb(214, 72, 132),
		AccentDark = rgb(240, 160, 194),
		Text = rgb(74, 32, 52),
		SubText = rgb(146, 94, 118),
		OnAccent = rgb(255, 255, 255),
		Success = rgb(46, 150, 96),
		Warning = rgb(192, 126, 20),
		Error = rgb(206, 48, 70),
	},
}
Lib.ThemeOrder = { "Zen", "Midnight", "Lime", "Violet", "Dark+", "White", "Demon", "Gatinho", "DeepSeek", "Claude", "Natal", "Inverno", "Sakura" }

local function TH()
	return Lib.Active
end

-- builds the active theme table (base theme + optional accent override)
local function buildActive()
	local base = Lib.Themes[Lib.CurrentTheme]
	local t = {}
	for k, v in pairs(base) do
		t[k] = v
	end
	if Lib.AccentOverride then
		t.Accent = Lib.AccentOverride
		if base.IsLight then
			t.AccentDark = Lib.AccentOverride:Lerp(Color3.new(1, 1, 1), 0.55)
		else
			t.AccentDark = Lib.AccentOverride:Lerp(Color3.new(0, 0, 0), 0.5)
		end
	end
	-- colors being edited and not yet saved as a theme
	for k, v in pairs(Lib.Draft or {}) do
		t[k] = v
	end
	-- low health: everything themed drifts to red (Window:SetDangerTheme)
	local danger = Lib.Danger or 0
	if danger > 0 then
		local red = Color3.fromRGB(255, 58, 58)
		local deep = Color3.fromRGB(96, 6, 10)
		for key, amount in pairs({ Accent = 0.95, AccentDark = 0.85, Stroke = 0.8 }) do
			t[key] = t[key]:Lerp(red, amount * danger)
		end
		for _, key in ipairs({ "Background", "Surface", "SurfaceAlt", "Hover" }) do
			t[key] = t[key]:Lerp(deep, (t.IsLight and 0.12 or 0.45) * danger)
		end
	end
	Lib.Active = t
end
buildActive()

-- Instances bound to theme tokens. This table is intentionally STRONG:
-- weak keys can silently drop live instances in some environments, which
-- left parts of the UI un-themed. Dead instances are purged periodically.
local bound = {}
-- redraw callbacks for elements whose look depends on state
local hooks = {}

local function purge()
	for inst in pairs(bound) do
		if not inst:IsDescendantOf(game) then
			bound[inst] = nil
		end
	end
	for inst in pairs(hooks) do
		if not inst:IsDescendantOf(game) then
			hooks[inst] = nil
		end
	end
end

local function bind(inst, prop, token)
	inst[prop] = TH()[token]
	local b = bound[inst]
	if not b then
		b = {}
		bound[inst] = b
	end
	b[prop] = token
end

local function hook(inst, fn)
	hooks[inst] = fn
	fn(false)
end

local function refresh(instant)
	purge()
	local theme = TH()
	local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for inst, props in pairs(bound) do
		local goal = {}
		for prop, token in pairs(props) do
			goal[prop] = theme[token]
		end
		if instant then
			for p, v in pairs(goal) do
				inst[p] = v
			end
		else
			TweenService:Create(inst, info, goal):Play()
		end
	end
	for _, fn in pairs(hooks) do
		pcall(fn, not instant)
	end
end

function Lib:SetTheme(name, instant)
	if not Lib.Themes[name] then
		return false
	end
	if name ~= Lib.CurrentTheme then
		Lib.Gradient = nil -- the new theme's own colors take over
	end
	Lib.CurrentTheme = name
	Lib.AccentOverride = nil
	Lib.Draft = nil
	buildActive()
	refresh(instant)
	if X.animateGradient then
		X.animateGradient()
	end
	return true
end

function Lib:RegisterTheme(name, overrides, base)
	local t = {}
	for k, v in pairs(Lib.Themes[base or "Zen"]) do
		t[k] = v
	end
	for k, v in pairs(overrides or {}) do
		t[k] = v
	end
	Lib.Themes[name] = t
	for _, n in ipairs(Lib.ThemeOrder) do
		if n == name then
			return
		end
	end
	table.insert(Lib.ThemeOrder, name)
end

-- changes the main (accent) color of the current theme, e.g. the blue of Dark+
function Lib:SetAccent(color, animated)
	Lib.AccentOverride = color
	if Lib.Draft then
		Lib.Draft.Accent, Lib.Draft.AccentDark, Lib.Draft.OnAccent = nil, nil, nil
	end
	buildActive()
	refresh(animated ~= true)
end

function Lib:ResetAccent()
	Lib.AccentOverride = nil
	buildActive()
	refresh(false)
end

function Lib:GetAccent()
	return TH().Accent
end

---------------------------------------------------------------------------
-- UTILITIES
---------------------------------------------------------------------------
local function safe(fn, ...)
	if type(fn) == "function" then
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[ZenWareUI] " .. tostring(err))
		end
	end
end

-- rich text: every label and button accepts <font color="#RRGGBB">, <b>, <i>...
local TAGS = { font = true, b = true, i = true, u = true, s = true, br = true, uc = true, uppercase = true,
	sc = true, smallcaps = true, stroke = true, mark = true }

-- the visible characters only: used for search, config keys and text measuring
local function plain(text)
	return (string.gsub(tostring(text or ""), "</?(%a+)[^<>]*>", function(tag)
		if TAGS[string.lower(tag)] then
			return ""
		end
		return nil -- not a tag (e.g. "<player>"): keep it
	end))
end

local function new(class, props, theme)
	local o = Instance.new(class)
	if class == "TextLabel" or class == "TextButton" then
		o.RichText = true
	end
	local parent = nil
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			o[k] = v
		end
	end
	if theme then
		for p, token in pairs(theme) do
			bind(o, p, token)
		end
	end
	o.Parent = parent
	return o
end

local function corner(p, r)
	return new("UICorner", { CornerRadius = UDim.new(0, math.min(r or 4, 6)), Parent = p })
end

local function stroke(p, token, thick)
	return new("UIStroke", {
		Thickness = thick or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = p,
	}, { Color = token or "Stroke" })
end

local function label(parent, text, props, token)
	props = props or {}
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	props.Text = text
	props.Font = props.Font or FONT
	if props.TextSize and props.TextSize <= 14 then
		props.TextSize = props.TextSize + 1 -- Builder Sans runs small
	end
	props.TextSize = props.TextSize or 13
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	props.Parent = parent
	local themed = nil
	if token ~= false then
		themed = { TextColor3 = token or "Text" }
	end
	return new("TextLabel", props, themed)
end

local function tween(o, t, goal, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), goal)
	tw:Play()
	return tw
end

local function apply(inst, animate, goal)
	if animate then
		tween(inst, 0.28, goal)
	else
		for k, v in pairs(goal) do
			inst[k] = v
		end
	end
end

local function isDown(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

-- true when "changed" belongs to the pointer that started the gesture.
-- A second finger (movement thumbstick, camera) must never move a control.
local function samePointer(start, changed)
	if start.UserInputType == Enum.UserInputType.Touch then
		return changed == start
	end
	return changed.UserInputType == Enum.UserInputType.MouseMovement
end

local TOUCH = UserInputService.TouchEnabled
Lib.IsTouch = TOUCH

-- control metrics: fingers need bigger targets than a mouse
local M = {
	Row = TOUCH and 34 or 18, -- checkbox / label line
	Box = TOUCH and 36 or 22, -- button, input, dropdown
	Gap = TOUCH and 6 or 7,
	Text = 14,
	Head = TOUCH and 18 or 16, -- caption above a control
}

local DRAG_SLOP = 8

local function watchPointer(input, onMove, onEnd)
	local move, state, ended
	local function finish()
		if state then
			move:Disconnect()
			state:Disconnect()
			ended:Disconnect()
			state = nil
			if onEnd then
				onEnd()
			end
		end
	end
	move = UserInputService.InputChanged:Connect(function(i)
		if samePointer(input, i) then
			onMove(i)
		end
	end)
	state = input.Changed:Connect(function()
		local st = input.UserInputState
		if st == Enum.UserInputState.End or st == Enum.UserInputState.Cancel then
			finish()
		end
	end)
	-- safety net: released outside the object, or the object never reports End
	ended = UserInputService.InputEnded:Connect(function(i)
		if i == input or (input.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseButton1) then
			finish()
		end
	end)
	return finish
end

-- keeps a top-left/anchored GuiObject inside its ScreenGui
local function clampToScreen(frame)
	local parent = frame.Parent
	if not parent then
		return
	end
	local area = parent.AbsoluteSize
	local p, sz, anchor = frame.Position, frame.AbsoluteSize, frame.AnchorPoint
	if area.X <= 0 or sz.X <= 0 then
		return
	end
	local x = p.X.Scale * area.X + p.X.Offset - anchor.X * sz.X
	local y = p.Y.Scale * area.Y + p.Y.Offset - anchor.Y * sz.Y
	local cx = math.clamp(x, 0, math.max(area.X - sz.X, 0))
	local cy = math.clamp(y, 0, math.max(area.Y - sz.Y, 0))
	frame.Position = UDim2.new(p.X.Scale, p.X.Offset + cx - x, p.Y.Scale, p.Y.Offset + cy - y)
end

-- drag a whole frame. Returns a function that tells if the last press moved
-- the frame (so a drag is not also treated as a tap).
local function draggable(frame, handle)
	local moved = false
	handle.InputBegan:Connect(function(input)
		if not isDown(input) then
			return
		end
		moved = false
		local startPos = input.Position
		local startFrame = frame.Position
		watchPointer(input, function(i)
			local d = i.Position - startPos
			if not moved and math.abs(d.X) + math.abs(d.Y) < DRAG_SLOP then
				return
			end
			moved = true
			frame.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + d.X, startFrame.Y.Scale, startFrame.Y.Offset + d.Y)
			clampToScreen(frame)
		end)
	end)
	return function()
		return moved
	end
end

-- drag inside an area, returning the relative position (0..1).
-- scroller: function returning the page ScrollingFrame, locked while dragging.
-- axis = "x": on touch, a vertical swipe scrolls the page and does NOT change
-- the value; a horizontal swipe or a tap does.
local function alphaDrag(frame, fn, scroller, axis)
	local function applyInput(input)
		local p, s = frame.AbsolutePosition, frame.AbsoluteSize
		fn(
			math.clamp((input.Position.X - p.X) / math.max(s.X, 1), 0, 1),
			math.clamp((input.Position.Y - p.Y) / math.max(s.Y, 1), 0, 1)
		)
	end
	frame.InputBegan:Connect(function(input)
		if not isDown(input) then
			return
		end
		local page = scroller and scroller()
		local undecided = axis == "x" and input.UserInputType == Enum.UserInputType.Touch
		local rejected = false
		local start = input.Position
		local function lock()
			if page then
				page.ScrollingEnabled = false
			end
		end
		if not undecided then
			lock()
			applyInput(input)
		end
		watchPointer(input, function(i)
			if rejected then
				return
			end
			if undecided then
				local d = i.Position - start
				if math.abs(d.X) < DRAG_SLOP and math.abs(d.Y) < DRAG_SLOP then
					return
				end
				undecided = false
				if math.abs(d.Y) > math.abs(d.X) then
					rejected = true
					return
				end
				lock()
			end
			applyInput(i)
		end, function()
			-- a tap that never moved
			if undecided and input.UserInputState ~= Enum.UserInputState.Cancel then
				applyInput(input)
			end
			if page then
				page.ScrollingEnabled = true
			end
		end)
	end)
end

local function makeGui(name, order, ignoreInset)
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local full = "ZenWareUI_" .. name
	local old = playerGui:FindFirstChild(full)
	if old then
		old:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = full
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = order or 10
	gui.IgnoreGuiInset = ignoreInset == true
	gui.Parent = playerGui
	return gui
end

function X.sweep()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	for _, gui in ipairs(playerGui:GetChildren()) do
		if string.sub(gui.Name, 1, 10) == "ZenWareUI_" then
			gui:Destroy()
		end
	end
end

local function hoverRow(f)
	if TOUCH then
		return -- hover sticks after a tap on phones
	end
	f.MouseEnter:Connect(function()
		tween(f, 0.12, { BackgroundColor3 = TH().Hover })
	end)
	f.MouseLeave:Connect(function()
		tween(f, 0.12, { BackgroundColor3 = TH().SurfaceAlt })
	end)
end

---------------------------------------------------------------------------
-- FPS / PING (a single loop for the whole library)
---------------------------------------------------------------------------
local function getPing()
	local ok, v = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(v) == "number" then
		return math.floor(v + 0.5)
	end
	return 0
end

-- decorative accent bars (window top line, watermark line) + rainbow mode
local bars = {}
Lib.Rainbow = false
Lib.RainbowSpeed = 0.25
local hue = 0

local function rainbowSequence(h)
	local pts = {}
	for i = 0, 7 do
		table.insert(pts, ColorSequenceKeypoint.new(i / 7, Color3.fromHSV((h + (i / 7) * 0.6) % 1, 0.8, 1)))
	end
	return ColorSequence.new(pts)
end

-- single-color objects (icons, titles) that follow rainbow mode
local tints = {}

local function paintTint(tint)
	tint.Inst[tint.Prop] = Lib.Rainbow and Color3.fromHSV(hue, 0.8, 1) or TH()[tint.Token]
end

local function tinted(inst, prop, token)
	local tint = { Inst = inst, Prop = prop, Token = token }
	table.insert(tints, tint)
	hook(inst, function()
		paintTint(tint)
	end)
	return inst
end

-- two-color accent with its own colors, apart from the theme.
-- mode: "Static" | "Moving" (the two colors flow) | "Rainbow" (all hues flow)
Lib.GradientModes = { "Off", "Static", "Moving", "Rainbow" }
Lib.GradientSpeed = 0.35
X.phase = 0
X.grads = {}

function X.gradientMode()
	if Lib.GradientMode then
		return Lib.GradientMode
	end
	return Lib.Themes[Lib.CurrentTheme].Gradient and "Static" or "Off"
end

function X.gradientPair()
	local mode = X.gradientMode()
	if mode == "Off" then
		return nil
	end
	return Lib.Gradient or Lib.Themes[Lib.CurrentTheme].Gradient or { TH().Accent, Color3.fromRGB(150, 100, 255) }
end

-- color at t (0..1) across a surface, at this moment
function X.gradientAt(t)
	local mode = X.gradientMode()
	if mode == "Rainbow" then
		return Color3.fromHSV((t * 0.7 - X.phase) % 1, 0.75, 1)
	end
	local pair = X.gradientPair()
	if mode == "Moving" then
		local u = (t - X.phase) % 1
		return pair[1]:Lerp(pair[2], 1 - math.abs(u * 2 - 1))
	end
	return pair[1]:Lerp(pair[2], t)
end

function X.sequence()
	if X.gradientMode() == "Static" then
		local pair = X.gradientPair()
		return ColorSequence.new(pair[1], pair[2])
	end
	local keys = {}
	for i = 0, 8 do
		keys[i + 1] = ColorSequenceKeypoint.new(i / 8, X.gradientAt(i / 8))
	end
	return ColorSequence.new(keys)
end

-- a sheet over an accent-colored surface, visible only while a gradient is on
function X.gradient(parent, radius, wanted)
	local sheet = new("Frame", {
		Name = "Gradient",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 1,
		Parent = parent,
	})
	if radius then
		new("UICorner", { CornerRadius = radius, Parent = sheet })
	end
	local grad = new("UIGradient", { Parent = sheet })
	local function paint()
		local on = X.gradientMode() ~= "Off"
		if on then
			grad.Color = X.sequence()
		end
		sheet.Visible = on and (not wanted or wanted())
	end
	table.insert(X.grads, { Sheet = sheet, Grad = grad })
	hook(sheet, paint)
	return paint
end

local function paintBar(bar)
	local t = TH()
	if X.gradientMode() ~= "Off" and not Lib.Rainbow and not bar.Token then
		bar.Frame.BackgroundColor3 = Color3.new(1, 1, 1)
		bar.Grad.Enabled = true
		bar.Grad.Color = X.sequence()
	elseif Lib.Rainbow then
		bar.Frame.BackgroundColor3 = Color3.new(1, 1, 1)
		bar.Grad.Enabled = true
		bar.Grad.Color = rainbowSequence(hue)
	elseif bar.Token then
		bar.Frame.BackgroundColor3 = t[bar.Token]
		bar.Grad.Enabled = false
	elseif bar.Fancy then
		bar.Frame.BackgroundColor3 = Color3.new(1, 1, 1)
		bar.Grad.Enabled = true
		bar.Grad.Color = ColorSequence.new(t.Accent, t.AccentDark)
	else
		bar.Frame.BackgroundColor3 = t.Accent
		bar.Grad.Enabled = false
	end
end

local function makeBar(parent, size, fancy, token)
	local f = new("Frame", {
		Size = size,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = parent,
	})
	local g = Instance.new("UIGradient")
	g.Parent = f
	local bar = { Frame = f, Grad = g, Fancy = fancy, Token = token }
	table.insert(bars, bar)
	hook(f, function()
		paintBar(bar)
	end)
	return f
end

-- animated rainbow on the accent bars (window top line and watermark line)
function Lib:SetRainbow(on, speed)
	Lib.Rainbow = on == true
	if speed then
		Lib.RainbowSpeed = speed
	end
	for _, bar in ipairs(bars) do
		paintBar(bar)
	end
	for _, tint in ipairs(tints) do
		paintTint(tint)
	end
end

do
	local frames, acc, purgeT = 0, 0, 0
	Lib._step = RunService.RenderStepped:Connect(function(dt)
		frames = frames + 1
		acc = acc + dt
		if Lib.Rainbow then
			hue = (hue + dt * Lib.RainbowSpeed) % 1
			local seq = rainbowSequence(hue)
			for _, bar in ipairs(bars) do
				bar.Grad.Color = seq
			end
			for _, tint in ipairs(tints) do
				paintTint(tint)
			end
		end
		if acc >= 0.5 then
			Lib.FPS = math.floor(frames / acc + 0.5)
			Lib.Ping = getPing()
			purgeT = purgeT + acc
			frames, acc = 0, 0
			if Lib._wm then
				Lib._wm:_update()
			end
			if X.tickHud then
				X.tickHud()
			end
			if purgeT >= 5 then
				purgeT = 0
				purge()
				for i = #bars, 1, -1 do
					if not bars[i].Frame:IsDescendantOf(game) then
						table.remove(bars, i)
					end
				end
				for i = #tints, 1, -1 do
					if not tints[i].Inst:IsDescendantOf(game) then
						table.remove(tints, i)
					end
				end
			end
		end
	end)
end

---------------------------------------------------------------------------
-- FRAMING: black outer line + grey inner line
---------------------------------------------------------------------------
local function doubleBorder(frame)
	new("UIStroke", {
		Color = Color3.new(0, 0, 0),
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = frame,
	})
	local inner = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		Name = "Border",
		ZIndex = 30,
		Parent = frame,
	})
	stroke(inner)
end

-- accepts a decal id, an image id or a full asset string; nil when unset
local function assetImage(id)
	if type(id) == "number" and id > 0 then
		return "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
	end
	if type(id) == "string" and id ~= "" then
		return id
	end
	return nil
end

-- the logo, or the first letter of the name while there is no id
local function baseLogo(parent, id, name, props)
	local image = assetImage(id or Lib.Logo)
	props.BackgroundTransparency = 1
	props.Parent = parent
	if image then
		props.Image = image
		props.ScaleType = Enum.ScaleType.Fit
		return new("ImageLabel", props)
	end
	props.Text = string.upper(string.sub(plain(name or "Z"), 1, 1))
	props.Font = FONT_BOLD
	props.TextScaled = true
	return new("TextLabel", props, { TextColor3 = "Accent" })
end

-- rbxthumb shows decal and image ids alike, with no web call that could stall
function X.themeArt()
	local id = Lib.Themes[Lib.CurrentTheme].Logo
	return id and ("rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420") or nil
end

-- the logo spot: a theme with a Logo takes it over while selected
local function logoSlot(parent, id, name, props)
	local own = baseLogo(parent, id, name, props)
	local art = new("ImageLabel", {
		Name = "ThemeLogo",
		AnchorPoint = own.AnchorPoint,
		Position = own.Position,
		Size = own.Size,
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		Parent = parent,
	})
	corner(art, 6)
	hook(art, function()
		local image = X.themeArt()
		art.Image = image or ""
		art.Visible = image ~= nil
		own.Visible = image == nil
	end)
	return own
end

-- built-in icons: name -> { sheet, x, y }, each cell is 24x24
local SHEETS = {
	"rbxassetid://136111683851629",
	"rbxassetid://135883070486325",
}
local ICONS = {
	["house"] = { 1, 625, 400 },
	["layout-dashboard"] = { 1, 975, 100 },
	["user"] = { 2, 375, 75 },
	["users"] = { 2, 325, 125 },
	["eye"] = { 1, 175, 675 },
	["crosshair"] = { 1, 725, 75 },
	["swords"] = { 2, 125, 25 },
	["shield"] = { 1, 750, 775 },
	["zap"] = { 2, 400, 150 },
	["rocket"] = { 1, 575, 825 },
	["activity"] = { 1, 25, 25 },
	["chart-column"] = { 1, 525, 100 },
	["chart-line"] = { 1, 475, 150 },
	["settings"] = { 1, 825, 675 },
	["sliders-horizontal"] = { 1, 800, 775 },
	["wrench"] = { 2, 50, 475 },
	["palette"] = { 1, 425, 825 },
	["sparkles"] = { 1, 850, 750 },
	["star"] = { 1, 950, 925 },
	["heart"] = { 1, 50, 950 },
	["crown"] = { 1, 700, 100 },
	["flame"] = { 1, 850, 75 },
	["gem"] = { 1, 175, 775 },
	["gift"] = { 1, 50, 900 },
	["map"] = { 1, 250, 875 },
	["map-pin"] = { 1, 325, 800 },
	["compass"] = { 1, 75, 675 },
	["globe"] = { 1, 425, 550 },
	["gamepad-2"] = { 1, 350, 600 },
	["bug"] = { 1, 500, 50 },
	["code"] = { 1, 325, 425 },
	["terminal"] = { 2, 125, 100 },
	["package"] = { 1, 550, 700 },
	["shopping-cart"] = { 1, 975, 575 },
	["bell"] = { 1, 100, 325 },
	["info"] = { 1, 150, 875 },
	["folder"] = { 1, 800, 150 },
	["save"] = { 1, 825, 625 },
	["key"] = { 1, 775, 275 },
	["lock"] = { 1, 300, 800 },
	["search"] = { 1, 650, 825 },
	["target"] = { 2, 225, 0 },
	["car"] = { 1, 525, 75 },
	["sword"] = { 2, 150, 0 },
	["skull"] = { 1, 875, 700 },
	["ghost"] = { 1, 75, 875 },
	["bot"] = { 1, 75, 425 },
	["music"] = { 1, 675, 550 },
	["image"] = { 1, 300, 725 },
	["list"] = { 1, 550, 550 },
	["circle-check"] = { 1, 625, 50 },
	["circle-alert"] = { 1, 175, 475 },
	["circle-x"] = { 1, 450, 250 },
	["user-round"] = { 2, 25, 400 },
	["scan-eye"] = { 1, 675, 775 },
	["move"] = { 1, 775, 450 },
	["gauge"] = { 1, 225, 725 },
	["wand-sparkles"] = { 2, 0, 475 },
	["bolt"] = { 1, 25, 425 },
	["folder-open"] = { 1, 125, 800 },
	["backpack"] = { 1, 275, 75 },
	["trophy"] = { 2, 300, 75 },
	["paintbrush"] = { 1, 450, 800 },
	["monitor"] = { 1, 825, 375 },
	["smartphone"] = { 1, 700, 875 },
	["mouse-pointer-2"] = { 1, 525, 675 },
	["footprints"] = { 1, 750, 200 },
	["plane"] = { 1, 750, 575 },
	["locate-fixed"] = { 1, 450, 650 },
	["power"] = { 1, 925, 425 },
}
Lib.Icons = ICONS

-- ImageLabel with a named icon (or a raw asset id)
local function iconImage(parent, icon, props)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	local data = ICONS[icon]
	if data then
		img.Image = SHEETS[data[1]]
		img.ImageRectOffset = Vector2.new(data[2], data[3])
		img.ImageRectSize = Vector2.new(24, 24)
	else
		img.Image = assetImage(tonumber(icon) or icon) or ""
	end
	for k, v in pairs(props) do
		img[k] = v
	end
	img.Parent = parent
	return img
end

-- icon used when a tab is created without one
local TAB_ICONS = { main = "house", player = "user", visuals = "eye", stats = "chart-column", settings = "settings", combat = "crosshair", misc = "package" }

---------------------------------------------------------------------------
-- WATERMARK
---------------------------------------------------------------------------
function Lib:CreateWatermark(o)
	o = o or {}
	if Lib._wm then
		Lib._wm:Destroy()
	end
	-- IgnoreGuiInset = true: Position is relative to the whole screen. The default
	-- sits in the top-left, right after the Roblox menu / chat buttons.
	local gui = makeGui("Watermark", 500, true)
	local frame = new("Frame", {
		Name = "Watermark",
		Position = o.Position or (TOUCH and UDim2.new(0.5, 0, 0, 4) or UDim2.fromOffset(120, 8)),
		AnchorPoint = (not o.Position and TOUCH) and Vector2.new(0.5, 0) or Vector2.new(0, 0),
		Size = UDim2.fromOffset(150, 30),
		BorderSizePixel = 0,
		Active = true,
		ClipsDescendants = true,
		Parent = gui,
	}, { BackgroundColor3 = "Surface" })
	doubleBorder(frame)
	makeBar(frame, UDim2.new(1, -4, 0, 1), true).Position = UDim2.fromOffset(2, 2)
	logoSlot(frame, o.Logo, o.Title, {
		Size = UDim2.fromOffset(22, 22),
		Position = UDim2.fromOffset(5, 4),
	})
	local txt = new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -28, 1, 0),
		Position = UDim2.fromOffset(27, 1),
		Font = FONT,
		TextSize = 13,
		RichText = true,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = frame,
	}, { TextColor3 = "Text" })
	-- the frame grows/shrinks with the text
	txt:GetPropertyChangedSignal("TextBounds"):Connect(function()
		frame.Size = UDim2.fromOffset(math.ceil(txt.TextBounds.X) + 40, 30)
	end)
	draggable(frame, frame)

	local wm = { Visible = true, Gui = gui, Frame = frame }
	X.placeWidget("Watermark", frame)
	local opts = {
		Title = o.Title or "ZENWARE",
		ShowUser = o.ShowUser == true or (o.ShowUser == nil and not TOUCH),
		ShowFPS = o.ShowFPS ~= false,
		ShowPing = o.ShowPing ~= false,
		UseDisplayName = o.UseDisplayName == true,
	}

	function wm:_update()
		local th = TH()
		local sep = string.format('<font color="#%s">  |  </font>', th.SubText:ToHex())
		local parts = { string.format('<font color="#%s"><b>%s</b></font>', th.Accent:ToHex(), opts.Title) }
		if opts.ShowUser and not Lib.Streamer then
			table.insert(parts, opts.UseDisplayName and LocalPlayer.DisplayName or LocalPlayer.Name)
		end
		if opts.ShowFPS then
			local c = th.Error
			if Lib.FPS >= 55 then
				c = th.Success
			elseif Lib.FPS >= 30 then
				c = th.Warning
			end
			table.insert(parts, string.format('<font color="#%s">%d</font> fps', c:ToHex(), Lib.FPS))
		end
		if opts.ShowPing then
			local c = th.Error
			if Lib.Ping <= 80 then
				c = th.Success
			elseif Lib.Ping <= 150 then
				c = th.Warning
			end
			table.insert(parts, string.format('<font color="#%s">%d</font> ms', c:ToHex(), Lib.Ping))
		end
		txt.Text = table.concat(parts, sep)
	end

	function wm:SetVisible(v)
		wm.Visible = v and true or false
		gui.Enabled = wm.Visible
	end

	function wm:SetTitle(t)
		opts.Title = t
		wm:_update()
	end

	function wm:SetPosition(pos)
		frame.Position = pos
	end

	function wm:Destroy()
		if Lib._wm == wm then
			Lib._wm = nil
		end
		gui:Destroy()
	end

	hook(frame, function()
		wm:_update()
	end)
	Lib._wm = wm
	return wm
end

function Lib:SetWatermarkVisible(v)
	if not Lib._wm then
		if v then
			Lib:CreateWatermark()
		end
		return
	end
	Lib._wm:SetVisible(v)
end

---------------------------------------------------------------------------
-- NOTIFICATIONS (bottom-right corner)
---------------------------------------------------------------------------
local notifOrder = 0
local TYPE_TOKEN = { Info = "Accent", Success = "Success", Warning = "Warning", Error = "Error" }

local function ensureHolder()
	if Lib._notifHolder and Lib._notifHolder.Parent then
		return Lib._notifHolder
	end
	local gui = makeGui("Notifications", 1000)
	local holder = new("Frame", {
		-- phones: top center, away from the thumbstick and the jump button
		AnchorPoint = TOUCH and Vector2.new(0.5, 0) or Vector2.new(1, 1),
		Position = TOUCH and UDim2.new(0.5, 0, 0, 36) or UDim2.new(1, -14, 1, -14),
		Size = UDim2.new(0, 300, 1, TOUCH and -44 or -28),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	new("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = TOUCH and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Right,
		VerticalAlignment = TOUCH and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom,
		Parent = holder,
	})
	Lib._notifGui = gui
	Lib._notifHolder = holder
	return holder
end

function Lib:Notify(o)
	o = o or {}
	if X.island and X.island.Gui.Parent and Lib.IslandNotifications ~= false then
		return X.islandNotify(o)
	end
	local holder = ensureHolder()
	-- every type uses the menu's accent color; only the icon changes
	local icon = o.Icon or ({ Success = "circle-check", Warning = "circle-alert", Error = "circle-x" })[o.Type] or "bell"
	local title = o.Title or "Notice"
	local text = o.Content or ""
	local dur = o.Duration or 4
	local area = Lib._notifGui.AbsoluteSize.X
	local width = area > 0 and math.min(286, area - 24) or 286
	local textW = width - 50 - 14
	local textH = text ~= "" and TextService:GetTextSize(plain(text), 15, FONT, Vector2.new(textW, 1000)).Y or 0
	local height = math.max(52, 30 + textH + 14)

	notifOrder = notifOrder + 1
	local wrap = new("Frame", {
		Size = UDim2.fromOffset(width, height),
		BackgroundTransparency = 1,
		LayoutOrder = notifOrder,
		Parent = holder,
	})
	local card = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.new(1, 40, 0, 0),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Parent = wrap,
	}, { BackgroundColor3 = "Surface" })
	new("UICorner", { CornerRadius = UDim.new(0, 8), Parent = card })
	stroke(card)

	tinted(iconImage(card, icon, {
		Size = UDim2.fromOffset(20, 20),
		Position = UDim2.fromOffset(16, 14),
	}), "ImageColor3", "Accent")
	label(card, title, {
		Size = UDim2.new(1, -62, 0, 18),
		Position = UDim2.fromOffset(48, textH > 0 and 9 or 16),
		Font = FONT_BOLD,
		TextSize = 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, "Text")
	label(card, text, {
		Size = UDim2.fromOffset(textW, textH),
		Position = UDim2.fromOffset(48, 29),
		TextSize = 14,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, "SubText")

	-- hairline showing the time left
	local prog = makeBar(card, UDim2.new(1, 0, 0, 2), false, "Accent")
	prog.Position = UDim2.new(0, 0, 1, -2)

	tween(card, 0.5, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
	if dur > 0 then
		tween(prog, dur, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
	end

	local dead = false
	local function close()
		if dead then
			return
		end
		dead = true
		tween(card, 0.25, { Position = UDim2.new(1, 40, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.25, function()
			if wrap.Parent then
				tween(wrap, 0.2, { Size = UDim2.fromOffset(width, 0) })
				task.delay(0.2, function()
					wrap:Destroy()
				end)
			end
		end)
	end
	card.InputBegan:Connect(function(i)
		if isDown(i) then
			close()
		end
	end)
	if dur > 0 then
		task.delay(dur, close)
	end
	return { Close = close }
end

---------------------------------------------------------------------------
-- SEASONAL EFFECTS (all optional, nothing runs unless your script asks)
--   ZenWare:PlayEffect("fireworks", 6)  -- end of year
--   ZenWare:PlayEffect("winter", 12)    -- snow
--   ZenWare:PlayEffect("valentine", 10) -- hearts
--   ZenWare:StopEffect()
-- Seconds are optional. They never block clicks or taps.
---------------------------------------------------------------------------
function Lib:Fireworks(duration)
	duration = duration or 5
	if Lib._fireworks then
		Lib._fireworks()
	end
	local gui = makeGui("Fireworks", 2100, true)
	local sky = gui.AbsoluteSize
	if sky.X <= 0 then
		local cam = workspace.CurrentCamera
		sky = cam and cam.ViewportSize or Vector2.new(1280, 720)
	end
	local colors = {
		rgb(255, 214, 102), rgb(255, 80, 90), rgb(80, 190, 255), rgb(110, 240, 140),
		rgb(215, 120, 255), rgb(255, 140, 60), rgb(255, 105, 200), rgb(80, 240, 230),
	}
	-- particle budget keeps phones smooth
	local MAX_SPARKS = TOUCH and 260 or 620
	local random = Random.new()
	local rockets, sparks = {}, {}
	local elapsed, nextShot, conn = 0, 0, nil

	local function dot(size, color)
		local f = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Parent = gui,
		})
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
		return f
	end

	local function stop()
		if conn then
			conn:Disconnect()
			conn = nil
			Lib._fireworks = nil
			gui:Destroy()
		end
	end

	local function pick()
		return colors[random:NextInteger(1, #colors)]
	end

	local function spark(x, y, angle, speed, color)
		if #sparks >= MAX_SPARKS then
			return
		end
		table.insert(sparks, {
			f = dot(random:NextInteger(3, 6), color),
			x = x, y = y,
			vx = math.cos(angle) * speed,
			vy = math.sin(angle) * speed,
			age = 0,
			life = random:NextNumber(0.9, 1.7),
		})
	end

	-- three looks: rainbow sphere, two colored rings, scattered confetti burst
	local function burst(x, y, color)
		local n = TOUCH and 28 or 46
		local style = random:NextInteger(1, 3)
		local second = pick()
		for i = 1, n do
			local angle = (i / n) * math.pi * 2
			if style == 1 then
				spark(x, y, angle, random:NextNumber(110, 280), pick())
			elseif style == 2 then
				local outer = i % 2 == 0
				spark(x, y, angle, outer and 260 or 140, outer and color or second)
			else
				spark(x, y, random:NextNumber(0, math.pi * 2), random:NextNumber(40, 300), i % 3 == 0 and second or color)
			end
		end
	end

	local function launch()
		local color = pick()
		table.insert(rockets, {
			f = dot(5, color),
			color = color,
			x = random:NextNumber(sky.X * 0.08, sky.X * 0.92),
			y = sky.Y,
			speed = sky.Y * random:NextNumber(1.3, 1.9),
			target = random:NextNumber(sky.Y * 0.08, sky.Y * 0.55),
		})
	end

	-- opening volley: explosions already on screen in the first moment
	for _ = 1, (TOUCH and 3 or 5) do
		burst(random:NextNumber(sky.X * 0.1, sky.X * 0.9), random:NextNumber(sky.Y * 0.1, sky.Y * 0.5), pick())
	end

	conn = RunService.RenderStepped:Connect(function(dt)
		dt = math.min(dt, 0.05)
		elapsed = elapsed + dt
		if elapsed < duration and elapsed >= nextShot then
			nextShot = elapsed + random:NextNumber(0.14, 0.3)
			for _ = 1, random:NextInteger(1, TOUCH and 2 or 3) do
				launch()
			end
		end
		for i = #rockets, 1, -1 do
			local r = rockets[i]
			r.y = r.y - r.speed * dt
			r.f.Position = UDim2.fromOffset(r.x, r.y)
			if r.y <= r.target then
				r.f:Destroy()
				table.remove(rockets, i)
				burst(r.x, r.target, r.color)
			end
		end
		for i = #sparks, 1, -1 do
			local k = sparks[i]
			k.age = k.age + dt
			if k.age >= k.life then
				k.f:Destroy()
				table.remove(sparks, i)
			else
				local drag = 1 - 1.6 * dt
				k.vx, k.vy = k.vx * drag, k.vy * drag + 130 * dt
				k.x, k.y = k.x + k.vx * dt, k.y + k.vy * dt
				k.f.Position = UDim2.fromOffset(k.x, k.y)
				k.f.BackgroundTransparency = (k.age / k.life) ^ 2
			end
		end
		if elapsed >= duration and #rockets == 0 and #sparks == 0 then
			stop()
		end
	end)
	Lib._fireworks = stop
	return stop
end

-- snow falls and sways, hearts rise; both fade out when the time is over
function X.drift(kind, duration)
	if Lib._fireworks then
		Lib._fireworks()
	end
	local hearts = kind == "valentine"
	local gui = makeGui("Effect", 2100, true)
	local sky = gui.AbsoluteSize
	if sky.X <= 0 then
		local cam = workspace.CurrentCamera
		sky = cam and cam.ViewportSize or Vector2.new(1280, 720)
	end
	local random = Random.new()
	local colors = hearts
			and { rgb(255, 92, 122), rgb(255, 130, 170), rgb(230, 50, 90), rgb(255, 176, 196) }
		or { rgb(255, 255, 255), rgb(214, 234, 255), rgb(190, 220, 255) }
	local count = hearts and (TOUCH and 24 or 45) or (TOUCH and 55 or 120)
	local parts = {}

	-- anywhere = true spreads the first batch over the screen
	-- spread = distance outside the screen, so the first ones do not enter in a line
	local function place(part, anywhere, spread)
		part.x = random:NextNumber(0, sky.X)
		if anywhere then
			part.y = random:NextNumber(0, sky.Y)
		else
			local off = 20 + random:NextNumber(0, spread or 30)
			part.y = hearts and (sky.Y + off) or -off
		end
		part.speed = hearts and random:NextNumber(50, 120) or random:NextNumber(35, 100)
		part.sway = random:NextNumber(10, 34)
		part.phase = random:NextNumber(0, 6.28)
		part.alpha = random:NextNumber(0.05, 0.45)
	end

	for i = 1, count do
		local color = colors[random:NextInteger(1, #colors)]
		local f, prop
		if hearts then
			local size = random:NextInteger(14, 30)
			f = new("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(size + 6, size + 6),
				BackgroundTransparency = 1,
				Text = utf8.char(0x2665),
				Font = FONT_BOLD,
				TextSize = size,
				TextColor3 = color,
				Parent = gui,
			})
			prop = "TextTransparency"
		else
			local size = random:NextInteger(3, 8)
			f = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(size, size),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Parent = gui,
			})
			new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
			prop = "BackgroundTransparency"
		end
		local part = { f = f, prop = prop }
		place(part, i <= count / 2, sky.Y * 0.7)
		parts[i] = part
	end

	local elapsed, conn = 0, nil
	local function stop()
		if conn then
			conn:Disconnect()
			conn = nil
			Lib._fireworks = nil
			gui:Destroy()
		end
	end
	conn = RunService.RenderStepped:Connect(function(dt)
		dt = math.min(dt, 0.05)
		elapsed = elapsed + dt
		if elapsed >= duration then
			stop()
			return
		end
		local fade = math.clamp(math.min(elapsed / 0.6, (duration - elapsed) / 1.2), 0, 1)
		for _, part in ipairs(parts) do
			part.y = part.y + (hearts and -part.speed or part.speed) * dt
			local gone
			if hearts then
				gone = part.y < -24
			else
				gone = part.y > sky.Y + 24
			end
			if gone then
				place(part, false)
			end
			part.f.Position = UDim2.fromOffset(part.x + math.sin(elapsed * 1.4 + part.phase) * part.sway, part.y)
			part.f[part.prop] = 1 - (1 - part.alpha) * fade
		end
	end)
	Lib._fireworks = stop
	return stop
end

-- name: "fireworks" (or "confetti"), "winter" (or "snow"), "valentine"
function Lib:PlayEffect(name, duration)
	name = string.lower(tostring(name or ""))
	if name == "fireworks" or name == "confetti" then
		return Lib:Fireworks(duration or 7)
	elseif name == "winter" or name == "snow" then
		return X.drift("winter", duration or 10)
	elseif name == "valentine" then
		return X.drift("valentine", duration or 10)
	end
	warn("[ZenWareUI] unknown effect: " .. name)
	return nil
end

function Lib:StopEffect()
	if Lib._fireworks then
		Lib._fireworks()
	end
end

-------------------------------------------------------------------------------------------------------------------------------------------------
-- LOADING SCREEN
--   local loader = ZenWare:CreateLoader({ Title = "ZenWare", Game = "..." })
--   loader:Run({                       -- real steps; yields until all pass
--       { "finding the game", function() ... end },
--       { "building the menu", function() Window = ZenWare:CreateWindow({ Hidden = true }) end },
--   })
--   loader:Finish("ready", Window)     -- the card turns into the menu
-- Also: loader:Set(0.5, "text"), loader:Fail("why"), loader:Destroy()
-- Options: Title, VersionTag, Subtitle, Text, Message, Version, Game, Logo,
--          Theme (default: the auto loaded config's theme), Background, Accent,
--          Sound (audio id), Volume, Effect ("fireworks" | "winter" | "valentine"),
--          EffectTime, Fullscreen, Quick (default: true after the first run),
--          ConfigFolder
-- Clicking the card skips the animations (steps still run).
---------------------------------------------------------------------------
X.SEASONS = {
	christmas = { glyphs = { 0x1F384, 0x1F385, 0x1F381, 0x26C4, 0x2B50, 0x1F514 }, big = 8, flakes = 34 },
	winter = { glyphs = { 0x2744 }, big = 16, flakes = 44 },
	sakura = { glyphs = { 0x1F338, 0x1F4AE, 0x1F337 }, big = 10, flakes = 30 },
}

function X.savedStreamer(folder)
	local place = X.folder({ ConfigFolder = folder })
	local auto = X.clean(X.read(place .. "/autoload.txt"))
	local raw = auto ~= "" and X.read(place .. "/" .. auto .. ".json")
	if not raw then
		return false
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
	return ok and type(data) == "table" and type(data.ui) == "table" and data.ui.streamer == true
end

function X.savedTheme(folder)
	local place = X.folder({ ConfigFolder = folder })
	local auto = X.clean(X.read(place .. "/autoload.txt"))
	local raw = auto ~= "" and X.read(place .. "/" .. auto .. ".json")
	if not raw then
		return nil
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
	local name = ok and type(data) == "table" and type(data.ui) == "table" and data.ui.theme
	return type(name) == "string" and Lib.Themes[name] and name or nil
end

function Lib:CreateLoader(o)
	o = o or {}
	if Lib._loader then
		Lib._loader:Destroy()
	end
	local folder = o.ConfigFolder or "ZenWareUI"
	X.loadThemes(folder)
	local themeName = o.Theme or X.savedTheme(folder) or Lib.CurrentTheme
	local theme = Lib.Themes[themeName] or Lib.Themes.Zen
	local bg = o.Background or theme.Background
	local accent = o.Accent or theme.Accent
	local ink, dim, line = theme.Text, theme.SubText, theme.Stroke
	local full = o.Fullscreen == true

	-- the whole show only the first time; afterwards about a second
	local seen = X.read(folder .. "/seen.txt") ~= nil
	local quick = o.Quick
	if quick == nil then
		quick = seen
	end
	X.ensure(folder)
	X.write(folder .. "/seen.txt", Lib.Version)

	local gui = makeGui("Loader", 2000, full)
	if full then
		pcall(function()
			gui.ScreenInsets = Enum.ScreenInsets.None
		end)
	end

	local fades = {}
	local function fadable(inst, prop, value)
		inst[prop] = 1
		table.insert(fades, { inst, prop, value or 0 })
		return inst
	end

	local CARD_W, CARD_H, R = 440, 204, 12
	local dimmer
	if full then
		dimmer = fadable(new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			Active = true,
			Parent = gui,
		}), "BackgroundTransparency", 0.35)
	end
	local card = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(CARD_W, CARD_H),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	X.shadow(card, R)
	for _, ring in ipairs(card:GetChildren()) do
		local edge = ring:FindFirstChildOfClass("UIStroke")
		if edge then
			fadable(edge, "Transparency", edge.Transparency)
		end
	end
	local back = fadable(new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Parent = card,
	}), "BackgroundTransparency")
	local round = new("UICorner", { CornerRadius = UDim.new(0, R), Parent = back })
	fadable(new("UIStroke", { Color = line, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = back }), "Transparency")
	local content = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2, Parent = back })
	local scale = new("UIScale", { Scale = 0.92, Parent = card })
	local fit = 1
	if gui.AbsoluteSize.Y > 0 then
		fit = math.min(1, (gui.AbsoluteSize.X - 24) / CARD_W, (gui.AbsoluteSize.Y - 24) / CARD_H)
	end

	-- progress runs along the border: top, right, bottom, left
	local edges = {}
	local lengths = { CARD_W - R * 2, CARD_H - R * 2, CARD_W - R * 2, CARD_H - R * 2 }
	local places = {
		{ Vector2.new(0, 0), UDim2.fromOffset(R, 0) },
		{ Vector2.new(1, 0), UDim2.new(1, 0, 0, R) },
		{ Vector2.new(1, 1), UDim2.new(1, -R, 1, 0) },
		{ Vector2.new(0, 1), UDim2.new(0, 0, 1, -R) },
	}
	local total = 0
	for i = 1, 4 do
		edges[i] = fadable(new("Frame", {
			AnchorPoint = places[i][1],
			Position = places[i][2],
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = accent,
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = content,
		}), "BackgroundTransparency")
		total = total + lengths[i]
	end
	local function drawBorder(p)
		local left = p * total
		for i = 1, 4 do
			local part = math.clamp(left, 0, lengths[i])
			left = left - part
			edges[i].Visible = part > 0
			edges[i].Size = (i % 2 == 1) and UDim2.fromOffset(part, 2) or UDim2.fromOffset(2, part)
		end
	end
	drawBorder(0)

	local function text(x, y, w, h, str, size, color, font, align)
		return fadable(new("TextLabel", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, h),
			BackgroundTransparency = 1,
			Text = str,
			Font = font or FONT,
			TextSize = size,
			TextColor3 = color,
			TextXAlignment = align or Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = content,
		}), "TextTransparency")
	end

	-- LOGO: shards fly in, form a Z, flash, and the real mark takes their place
	local LOGO = Vector2.new(66, 58)
	local image = theme.Logo and ("rbxthumb://type=Asset&id=" .. theme.Logo .. "&w=420&h=420")
		or assetImage(o.Logo or Lib.Logo)
	local mark = new(image and "ImageLabel" or "TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(LOGO.X, LOGO.Y),
		Size = UDim2.fromOffset(68, 68),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = content,
	})
	local markProp
	if image then
		mark.Image, mark.ScaleType, markProp = image, Enum.ScaleType.Fit, "ImageTransparency"
	else
		mark.Text, mark.Font, mark.TextSize, mark.TextColor3 = "Z", FONT_BOLD, 56, accent
		markProp = "TextTransparency"
	end
	mark[markProp] = 1
	local markScale = new("UIScale", { Parent = mark })
	table.insert(fades, { mark, markProp, 0 })

	local flash = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(LOGO.X, LOGO.Y),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = content,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = flash })

	local skipped, assembled = false, false
	local shards = {}
	local function assemble()
		if assembled or not mark.Parent then
			return
		end
		assembled = true
		for _, f in ipairs(shards) do
			f:Destroy()
		end
		mark[markProp] = 0
		if quick or skipped then
			return
		end
		markScale.Scale = 1.25
		tween(markScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		flash.BackgroundTransparency = 0.25
		tween(flash, 0.45, { Size = UDim2.fromOffset(130, 130), BackgroundTransparency = 1 })
	end
	if not quick then
		local random = Random.new()
		local rows = { "XXXXXX", "XXXXXX", "....XX", "..XX..", "XX....", "XXXXXX", "XXXXXX" }
		for row, pattern in ipairs(rows) do
			for col = 1, #pattern do
				if string.sub(pattern, col, col) == "X" then
					local angle, far = random:NextNumber(0, 6.28), random:NextNumber(90, 200)
					local f = new("Frame", {
						Name = "Shard",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromOffset(LOGO.X + math.cos(angle) * far, LOGO.Y + math.sin(angle) * far),
						Size = UDim2.fromOffset(7, 7),
						Rotation = random:NextNumber(-180, 180),
						BackgroundColor3 = accent,
						BorderSizePixel = 0,
						ZIndex = 4,
						Parent = content,
					})
					tween(f, 0.45 + random:NextNumber(0, 0.2), {
						Position = UDim2.fromOffset(LOGO.X + (col - 3.5) * 7.5, LOGO.Y + (row - 4) * 7.5),
						Rotation = 0,
					})
					table.insert(shards, f)
				end
			end
		end
		task.delay(0.7, assemble)
	end

	-- NAME: letters fall into place one by one, then a light runs across them
	local title = plain(o.Title or "ZenWare")
	local tag = plain(o.VersionTag or "V2")
	local chars = {}
	for _, code in utf8.codes(title .. " " .. tag) do
		table.insert(chars, utf8.char(code))
	end
	local titleSize = 34
	local function widthOf(c, size)
		if c == " " then
			return size * 0.3
		end
		return TextService:GetTextSize(c, size, FONT_BOLD, Vector2.new(200, 100)).X
	end
	local wide = 0
	for _, c in ipairs(chars) do
		wide = wide + widthOf(c, titleSize)
	end
	if wide > CARD_W - 150 then
		titleSize = math.floor(titleSize * (CARD_W - 150) / wide)
	end
	local letters, x = {}, 128
	local nameLength = #chars - utf8.len(tag)
	for i, c in ipairs(chars) do
		local w = widthOf(c, titleSize)
		local color = i > nameLength and accent or ink
		local l = fadable(new("TextLabel", {
			Name = "Letter",
			Position = UDim2.fromOffset(x, quick and 30 or 8),
			Size = UDim2.fromOffset(math.ceil(w), 40),
			BackgroundTransparency = 1,
			Text = c,
			Font = FONT_BOLD,
			TextSize = titleSize,
			TextColor3 = color,
			Parent = content,
		}), "TextTransparency")
		letters[i] = { l = l, color = color }
		x = x + w
	end
	if not quick then
		for i, item in ipairs(letters) do
			task.delay(0.35 + i * 0.05, function()
				if item.l.Parent then
					tween(item.l, 0.35, { Position = UDim2.fromOffset(item.l.Position.X.Offset, 30), TextTransparency = 0 }, Enum.EasingStyle.Back)
				end
			end)
			task.delay(1.2 + i * 0.04, function()
				if item.l.Parent then
					item.l.TextColor3 = Color3.new(1, 1, 1)
					tween(item.l, 0.35, { TextColor3 = item.color })
				end
			end)
		end
	end
	local subtitle = text(130, 70, CARD_W - 150, 16, o.Subtitle or "", 13, dim)

	-- USER CARD
	new("Frame", { Position = UDim2.fromOffset(24, 102), Size = UDim2.new(1, -48, 0, 1), BackgroundColor3 = line, BorderSizePixel = 0, BackgroundTransparency = 0.3, Parent = content })
	local face = fadable(new("ImageLabel", {
		Position = UDim2.fromOffset(24, 112),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = theme.SurfaceAlt,
		BorderSizePixel = 0,
		Parent = content,
	}), "ImageTransparency")
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = face })
	local private = Lib.Streamer or X.savedStreamer(folder)
	local greet = (seen and "welcome back" or "welcome") .. (private and "" or (", " .. LocalPlayer.DisplayName))
	text(74, 114, CARD_W - 98, 18, greet, 15, ink, FONT_BOLD)
	local version = "v" .. tostring(o.Version or Lib.Version)
	local place = text(74, 133, CARD_W - 98, 16, o.Game and (o.Game .. "   " .. version) or version, 12, dim)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if ok and face.Parent then
			face.Image = img
		end
	end)
	if not o.Game then
		task.spawn(function()
			local ok, info = pcall(function()
				return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
			end)
			if ok and type(info) == "table" and info.Name and place.Parent then
				place.Text = info.Name .. "   " .. version
			end
		end)
	end

	local status = text(24, 172, CARD_W - 100, 16, o.Text or "loading...", 13, dim)
	local percent = text(CARD_W - 74, 172, 50, 16, "0%", 13, accent, FONT_BOLD, Enum.TextXAlignment.Right)

	-- theme flavor: cats for the kitten theme
	local falling = {}
	local glyphs = theme.Kitten and X.CATS or (theme.Season and X.SEASONS[theme.Season].glyphs)
	if glyphs then
		for i = 1, 9 do
			local f = fadable(new("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(26, 26),
				BackgroundTransparency = 1,
				Text = utf8.char(glyphs[(i - 1) % #glyphs + 1]),
				TextSize = 18,
				Parent = back,
			}), "TextTransparency", 0.35)
			falling[i] = { f = f, x = (i * 0.618) % 1, y = (i * 0.377) % 1, speed = 0.12 + (i % 4) * 0.04 }
		end
	end

	local sound = nil
	local soundId = o.Sound
	if type(soundId) == "number" and soundId > 0 then
		soundId = "rbxassetid://" .. soundId
	end
	if type(soundId) == "string" and soundId ~= "" then
		sound = new("Sound", { SoundId = soundId, Volume = o.Volume or 0.5, Parent = game:GetService("SoundService") })
		sound:Play()
	end
	local effect = o.Effect or (o.Festive and "fireworks")
	if effect then
		Lib:PlayEffect(effect, o.EffectTime or o.FestiveTime)
	end

	local function fade(visible, time)
		for _, f in ipairs(fades) do
			-- the mark and the letters have their own entrance on the first run
			local own = not quick and visible and (f[1] == mark or f[1].Name == "Letter")
			if not own then
				tween(f[1], time, { [f[2]] = visible and f[3] or 1 })
			end
		end
	end
	fade(true, quick and 0.2 or 0.35)
	if quick then
		assemble()
	end
	tween(scale, quick and 0.25 or 0.45, { Scale = fit }, Enum.EasingStyle.Back)

	local loader = { Quick = quick }
	local progress, shown, done = 0, 0, false
	local born, clock = os.clock(), 0
	local waiting = nil -- thread parked on the error buttons
	local step = RunService.RenderStepped:Connect(function(dt)
		clock = clock + dt
		shown = shown + (progress - shown) * math.min(1, dt * 9)
		if math.abs(progress - shown) < 0.002 then
			shown = progress
		end
		drawBorder(shown)
		percent.Text = math.floor(shown * 100 + 0.5) .. "%"
		for _, cat in ipairs(falling) do
			cat.y = (cat.y + cat.speed * dt) % 1
			cat.f.Position = UDim2.fromScale(cat.x, cat.y)
		end
	end)

	-- click to skip the animations
	local skip = new("TextButton", { Name = "Skip", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = back })
	skip.Activated:Connect(function()
		skipped = true
		assemble()
		for _, item in ipairs(letters) do
			item.l.Position = UDim2.fromOffset(item.l.Position.X.Offset, 30)
			item.l.TextTransparency = 0
		end
	end)

	local function button(name, x2, color)
		local b = new("TextButton", {
			Name = name,
			Text = name,
			Font = FONT_BOLD,
			TextSize = 13,
			TextColor3 = color,
			AutoButtonColor = false,
			BackgroundColor3 = theme.SurfaceAlt,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(x2, 166),
			Size = UDim2.fromOffset(64, 28),
			Visible = false,
			ZIndex = 12,
			Parent = back,
		})
		new("UICorner", { CornerRadius = UDim.new(0, 6), Parent = b })
		return b
	end
	local retry = button("Retry", CARD_W - 158, accent)
	local close = button("Close", CARD_W - 88, ink)
	local function answer(choice)
		local thread = waiting
		waiting = nil
		if thread then
			task.spawn(thread, choice)
		end
	end
	retry.Activated:Connect(function()
		answer("retry")
	end)
	close.Activated:Connect(function()
		if waiting then
			answer("close")
		else
			loader:Destroy()
		end
	end)

	local function paint(color)
		for i = 1, 4 do
			edges[i].BackgroundColor3 = color
		end
	end

	function loader:Set(value, msg)
		if done then
			return
		end
		progress = math.clamp(value or progress, 0, 1)
		if msg then
			status.Text = msg
		end
	end

	function loader:Fail(msg)
		if done then
			return
		end
		local red = rgb(255, 90, 100)
		status.Text = msg or "failed to load"
		status.TextColor3 = red
		status.Size = UDim2.fromOffset(CARD_W - 190, 16)
		percent.Visible = false
		paint(red)
		progress = math.max(progress, 0.02)
		close.Visible = true
	end

	-- steps = { { "name", function() end }, ... }; a step fails by erroring or
	-- returning false, "reason". Returns false if the user gives up.
	function loader:Run(steps)
		local i = 1
		while i <= #steps and not done do
			local label_, fn = steps[i][1], steps[i][2]
			loader:Set((i - 1) / #steps, label_)
			local ran, result, reason = pcall(fn)
			if done then
				return false
			end
			if ran and result ~= false then
				loader:Set(i / #steps)
				i = i + 1
			else
				local why = ran and tostring(reason or "failed") or tostring(result)
				warn("[ZenWareUI] loading step '" .. label_ .. "': " .. why)
				loader:Fail(label_ .. ": " .. why)
				retry.Visible = true
				waiting = coroutine.running()
				local choice = coroutine.yield()
				if choice ~= "retry" then
					loader:Destroy()
					return false
				end
				retry.Visible, close.Visible, percent.Visible = false, false, true
				status.TextColor3 = dim
				status.Size = UDim2.fromOffset(CARD_W - 100, 16)
				paint(accent)
			end
		end
		return not done
	end

	function loader:Destroy()
		if done then
			return
		end
		done = true
		step:Disconnect()
		if sound then
			local s = sound
			sound = nil
			tween(s, 1, { Volume = 0 })
			task.delay(1, function()
				s:Destroy()
			end)
		end
		if Lib._loader == loader then
			Lib._loader = nil
		end
		gui:Destroy()
		answer("close")
	end

	-- the card grows into the window while its logo flies to the header
	local function morph(win)
		for _, f in ipairs(fades) do
			local inst = f[1]
			if inst ~= back and inst.Parent ~= back and inst ~= dimmer and not inst:IsA("UIStroke") then
				tween(inst, 0.18, { [f[2]] = 1 })
			end
		end
		content.Visible = false
		for _, cat in ipairs(falling) do
			cat.f.Visible = false
		end
		local flying = mark:Clone()
		flying[markProp] = 0
		flying.ZIndex = 8
		flying.Parent = back
		local size, zoom = win._size, win.UserScale
		tween(card, 0.5, { Size = UDim2.fromOffset(size.X, size.Y), Position = win.Main.Position }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
		tween(scale, 0.5, { Scale = zoom })
		tween(round, 0.5, { CornerRadius = UDim.new(0, win.Style == "Glass" and 14 or 0) })
		tween(flying, 0.5, { Position = UDim2.fromOffset(29, 32), Size = UDim2.fromOffset(34, 34) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
		if not image then
			tween(flying, 0.5, { TextSize = 26 })
		end
		if dimmer then
			tween(dimmer, 0.5, { BackgroundTransparency = 1 })
		end
		task.wait(0.52)
		if done then
			return
		end
		win:Reveal()
		fade(false, 0.25)
		tween(flying, 0.25, { [markProp] = 1 })
		task.wait(0.27)
	end

	-- Finish(msg, window): yields until the loading screen is gone
	function loader:Finish(msg, win)
		if done then
			if win then
				win:Reveal()
			end
			return
		end
		-- let the entrance play before leaving
		local left = (quick or skipped) and 0 or (1.7 - (os.clock() - born))
		if left > 0 then
			task.wait(left)
		end
		if done then
			return
		end
		loader:Set(1, msg or "done")
		assemble()
		skip.Visible = false
		if not skipped then
			status.Text = o.Message or "thanks for the support, boss"
			status.TextColor3 = accent
			task.wait(quick and 0.35 or 1.1)
		end
		if done then
			return
		end
		if win and win.Gui and win.Gui.Parent then
			morph(win)
		else
			fade(false, 0.3)
			tween(scale, 0.3, { Scale = fit * 1.06 })
			task.wait(0.32)
		end
		loader:Destroy()
	end

	Lib._loader = loader
	return loader
end

---------------------------------------------------------------------------
-- CONTAINER (Tab and Section share the same elements)
---------------------------------------------------------------------------
local Container = {}
Container.__index = Container

local function nextOrder(self)
	self._order = (self._order or 0) + 1
	return self._order
end

-- the page ScrollingFrame that holds this element
local function pageOf(self)
	local tab = self.Tab
	return function()
		return tab and (tab.Scroll or tab.Frame)
	end
end

-- remembers an element so the search box can find it
local function register(self, frame, name)
	if self.Window and (self.Window.Style or "Default") ~= "Default" then
		self.Window:_styleLater()
	end
	if self.Window and self.Window.Compact then
		self.Window:_compactLater()
	end
	local tab = self.Tab
	local anchor = self.Anchor
	local gate = self.Gate
	if anchor then
		-- a control inside an options panel: the result points at its feature
		table.insert(anchor.Items, {
			Frame = anchor.Row,
			Name = string.lower(plain(name)),
			Label = anchor.Name .. "  >  " .. tostring(name or ""),
			Group = anchor.Group,
			Sub = anchor.Sub,
			Open = anchor.Open,
			Nested = true,
		})
		return
	end
	if tab and tab._items then
		table.insert(tab._items, { Frame = frame, Name = string.lower(plain(name)), Label = tostring(name or ""), Group = self.Group, Sub = tab.Owner and tab or nil, Gate = gate })
	end
end

-- invisible holder of one element
local function holder(self, h, name)
	local f = new("Frame", {
		Size = UDim2.new(1, 0, 0, h),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(self),
		Parent = self.Frame,
	})
	register(self, f, name)
	return f
end

-- bordered flat box (graph, avatar)
local function rowFrame(self, h, name)
	local f = new("Frame", {
		Size = UDim2.new(1, 0, 0, h),
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(self),
		Parent = self.Frame,
	}, { BackgroundColor3 = "SurfaceAlt" })
	corner(f)
	stroke(f)
	register(self, f, name)
	return f
end

local function caption(parent, text, props)
	props = props or {}
	props.Size = props.Size or UDim2.new(1, 0, 0, M.Head)
	props.TextSize = M.Text
	props.TextTruncate = Enum.TextTruncate.AtEnd
	return label(parent, text, props)
end

-- clickable flat box used by button, dropdown and input
local function flatButton(parent, props)
	props.Text = props.Text or ""
	props.AutoButtonColor = false
	props.BorderSizePixel = 0
	props.Font = FONT
	props.TextSize = M.Text
	props.Parent = parent
	local b = new("TextButton", props, { BackgroundColor3 = "SurfaceAlt" })
	corner(b)
	local edge = stroke(b)
	hoverRow(b)
	X.fx(b, edge)
	return b
end

-- two columns of groupboxes, created on the first section of a tab
local function columnsOf(tab)
	if tab._columns then
		return tab._columns
	end
	local root = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(tab),
		Parent = tab.Frame,
	})
	local cols = { Root = root, Count = { 0, 0 } }
	cols.Layout = new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = root })
	for i = 1, 2 do
		local col = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = i,
			Parent = root,
		})
		new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = col })
		cols[i] = col
	end
	tab._columns = cols
	tab.Window:_relayout()
	return cols
end

-- groupbox with its title sitting on the top border.
-- side: "Left" | "Right" (default: the column with fewer groups)
---------------------------------------------------------------------------
-- EFFECTS (event driven: nothing here runs every frame)
---------------------------------------------------------------------------
-- hover glow on the border and a ripple where the button was pressed
function X.fx(button, edge)
	button.ClipsDescendants = true
	if not TOUCH then
		button.MouseEnter:Connect(function()
			tween(edge, 0.18, { Color = TH().AccentDark })
		end)
		button.MouseLeave:Connect(function()
			tween(edge, 0.18, { Color = TH().Stroke })
		end)
	end
	button.InputBegan:Connect(function(input)
		if not isDown(input) then
			return
		end
		local at, size = button.AbsolutePosition, button.AbsoluteSize
		local dot = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(input.Position.X - at.X, input.Position.Y - at.Y),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = TH().Accent,
			BackgroundTransparency = 0.7,
			BorderSizePixel = 0,
			Parent = button,
		})
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
		local d = math.max(size.X, 24) * 1.4
		tween(dot, 0.45, { Size = UDim2.fromOffset(d, d), BackgroundTransparency = 1 })
		task.delay(0.45, function()
			dot:Destroy()
		end)
	end)
end

-- soft shadow made of static rings outside the window (no image asset needed)
function X.shadow(frame, radius)
	for i = 1, 7 do
		local ring = new("Frame", {
			Name = "Shadow",
			Position = UDim2.fromOffset(-2 * (i - 1), -2 * (i - 1)),
			Size = UDim2.new(1, 4 * (i - 1), 1, 4 * (i - 1)),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = frame,
		})
		new("UICorner", { CornerRadius = UDim.new(0, (radius or 2) + 2 * (i - 1)), Parent = ring })
		new("UIStroke", {
			Color = Color3.new(0, 0, 0),
			Thickness = 2,
			Transparency = 0.6 + (i - 1) * 0.06,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = ring,
		})
	end
end

---------------------------------------------------------------------------
-- TOOLTIPS (hover with the mouse, press and hold with a finger)
---------------------------------------------------------------------------
function X.hideTip()
	X.tipToken = X.tipToken + 1
	if X.tipGui then
		X.tipGui.Enabled = false
	end
end

function X.showTip(target, text)
	if not target.Parent then
		return
	end
	if not (X.tipGui and X.tipGui.Parent) then
		X.tipGui = makeGui("Tooltip", 3000)
		X.tipBox = new("Frame", { BorderSizePixel = 0, Parent = X.tipGui }, { BackgroundColor3 = "SurfaceAlt" })
		corner(X.tipBox, 6)
		stroke(X.tipBox)
		X.tipText = label(X.tipBox, "", {
			Position = UDim2.fromOffset(9, 6),
			TextSize = 13,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		})
	end
	local b = TextService:GetTextSize(plain(text), 14, FONT, Vector2.new(220, 1000))
	local w, h = b.X + 20, b.Y + 12
	local at, size, area = target.AbsolutePosition, target.AbsoluteSize, X.tipGui.AbsoluteSize
	local x = math.clamp(at.X, 4, math.max(area.X - w - 4, 4))
	local y = at.Y - h - 6
	if y < 4 then
		y = at.Y + size.Y + 6
	end
	X.tipText.Text = text
	X.tipText.Size = UDim2.fromOffset(w - 18, h - 12)
	X.tipBox.Size = UDim2.fromOffset(w, h)
	X.tipBox.Position = UDim2.fromOffset(x, y + 4)
	tween(X.tipBox, 0.16, { Position = UDim2.fromOffset(x, y) })
	X.tipGui.Enabled = true
end

-- returns a function telling whether the last touch was a long press
-- (so that releasing it does not also click the control)
function X.tip(target, text, touchTarget)
	local held = false
	if type(text) ~= "string" or text == "" then
		return function()
			return false
		end
	end
	local function later(delayTime, obj, onShow)
		X.tipToken = X.tipToken + 1
		local mine = X.tipToken
		task.delay(delayTime, function()
			if X.tipToken == mine then
				if onShow then
					onShow()
				end
				X.showTip(obj, text)
			end
		end)
	end
	if TOUCH then
		local obj = touchTarget or target
		obj.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			held = false
			local start = input.Position
			later(0.45, obj, function()
				held = true
			end)
			watchPointer(input, function(i)
				local d = i.Position - start
				if math.abs(d.X) + math.abs(d.Y) > DRAG_SLOP then
					X.hideTip()
				end
			end, X.hideTip)
		end)
	else
		target.MouseEnter:Connect(function()
			later(0.4, target)
		end)
		target.MouseLeave:Connect(X.hideTip)
	end
	return function()
		return held
	end
end

---------------------------------------------------------------------------
-- KEYBIND LIST (off by default; redrawn only when a bind changes)
---------------------------------------------------------------------------
Lib.KeybindListVisible = false

function X.drawBinds()
	if not (Lib.KeybindListVisible and X.listGui and X.listGui.Parent) then
		return
	end
	for _, row in ipairs(X.listRows) do
		row:Destroy()
	end
	X.listRows = {}
	for _, bind_ in ipairs(X.binds) do
		if bind_.Active() then
			local row = new("Frame", {
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				LayoutOrder = #X.listRows + 1,
				Parent = X.listBody,
			})
			label(row, bind_.Name, {
				Size = UDim2.new(1, -76, 1, 0),
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			label(row, "[" .. bind_.KeyName() .. "]", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0, 72, 1, 0),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, "Accent")
			table.insert(X.listRows, row)
		end
	end
	local n = #X.listRows
	tween(X.listFrame, 0.2, { Size = UDim2.fromOffset(190, 28 + (n > 0 and n * 18 + 8 or 0)) })
end

function Lib:SetKeybindList(v)
	Lib.KeybindListVisible = v == true
	if not v then
		if X.listGui then
			X.listGui.Enabled = false
		end
		return
	end
	if not (X.listGui and X.listGui.Parent) then
		X.listGui = makeGui("Keybinds", 490, true)
		local f = new("Frame", {
			Position = UDim2.new(0, 12, 0.45, 0),
			Size = UDim2.fromOffset(190, 28),
			BorderSizePixel = 0,
			Active = true,
			ClipsDescendants = true,
			Parent = X.listGui,
		}, { BackgroundColor3 = "Surface" })
		corner(f, 6)
		stroke(f)
		makeBar(f, UDim2.new(1, -8, 0, 2), true).Position = UDim2.fromOffset(4, 1)
		label(f, "Keybinds", {
			Size = UDim2.new(1, -16, 0, 26),
			Position = UDim2.fromOffset(8, 2),
			Font = FONT_BOLD,
			TextSize = 14,
		})
		X.listBody = new("Frame", {
			Position = UDim2.fromOffset(8, 30),
			Size = UDim2.new(1, -16, 1, -30),
			BackgroundTransparency = 1,
			Parent = f,
		})
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = X.listBody })
		X.listFrame, X.listRows = f, {}
		draggable(f, f)
		X.placeWidget("Keybinds", f)
	end
	X.listGui.Enabled = true
	X.drawBinds()
end

---------------------------------------------------------------------------
-- ACTIVE DECK (HUD)
--  * drag the header to move it; it sticks to screen edges
--  * tap the ring to fold it into an orb
--  * tap a row to turn that feature off
--  * drag a row out of the deck: it becomes a floating on/off button
-- Redrawn when something changes; timers tick twice a second.
---------------------------------------------------------------------------
Lib.HUDVisible = true

local HUD_W = TOUCH and 208 or 232
local HUD_HEAD, HUD_FOOT = 46, 22
local HUD_ROW = TOUCH and 34 or 32
local BUBBLE = TOUCH and 52 or 46

local function clock(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

-- a ring that grows and fades once
function X.ping(parent, center, size)
	local ring = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = center,
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ring })
	local line = new("UIStroke", { Thickness = 1.5, Color = TH().Accent, Parent = ring })
	tween(ring, 0.5, { Size = UDim2.fromOffset(size * 2.4, size * 2.4) })
	tween(line, 0.5, { Transparency = 1 })
	task.delay(0.5, function()
		ring:Destroy()
	end)
end

function X.hudArea()
	local a = X.hudGui and X.hudGui.AbsoluteSize
	if a and a.X > 0 and a.Y > 0 then
		return a
	end
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

-- keeps a w x h box on screen and pulls it to an edge it was left near
function X.snap(x, y, w, h)
	local area = X.hudArea()
	local maxX, maxY = math.max(area.X - w - 8, 8), math.max(area.Y - h - 8, 8)
	x, y = math.clamp(x, 8, maxX), math.clamp(y, 8, maxY)
	if x < 34 then
		x = 8
	elseif x > maxX - 26 then
		x = maxX
	end
	if y < 34 then
		y = 8
	elseif y > maxY - 26 then
		y = maxY
	end
	return x, y, area
end

-- one press: tap, or drag with the distance from where it started
function X.press(target, onTap, onStart, onMove, onDrop)
	target.InputBegan:Connect(function(input)
		if not isDown(input) then
			return
		end
		local start = input.Position
		local last, moved = start, false
		watchPointer(input, function(i)
			local d = i.Position - start
			if not moved and math.abs(d.X) + math.abs(d.Y) < DRAG_SLOP then
				return
			end
			if not moved then
				moved = true
				if onStart then
					onStart(start)
				end
			end
			last = i.Position
			onMove(d, last)
		end, function()
			if moved then
				onDrop(last - start, last)
			elseif onTap then
				onTap()
			end
		end)
	end)
end

function X.placeDeck()
	if not (X.hudRoot and X.hudRoot.Parent) then
		return
	end
	local area = X.hudArea()
	if not X.hudPos then
		X.hudPos = { x = (area.X - HUD_W - 12) / area.X, y = TOUCH and 0.18 or 0.12 }
	end
	local w = X.hudCollapsed and HUD_HEAD or HUD_W
	local x = math.clamp(X.hudPos.x * area.X, 8, math.max(area.X - w - 8, 8))
	local y = math.clamp(X.hudPos.y * area.Y, 8, math.max(area.Y - HUD_HEAD - 8, 8))
	X.hudRoot.Position = UDim2.fromOffset(x, y)
end

function X.buildHud()
	X.hudGui = makeGui("HUD", 90)
	X.hudRows, X.bubbles = {}, {}

	local root = new("Frame", {
		Size = UDim2.fromOffset(HUD_W, HUD_HEAD),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = X.hudGui,
	})
	X.hudRoot = root
	local lift = new("UIScale", { Parent = root })
	X.shadow(root, 10)
	local body = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Parent = root,
	}, { BackgroundColor3 = "Background" })
	new("UICorner", { CornerRadius = UDim.new(0, 10), Parent = body })
	stroke(body)
	X.hudBody = body

	local head = new("TextButton", {
		Size = UDim2.new(1, 0, 0, HUD_HEAD),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = body,
	})
	local ring = new("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(HUD_HEAD / 2, HUD_HEAD / 2),
		Size = UDim2.fromOffset(30, 30),
		Text = "0",
		Font = FONT_BOLD,
		TextSize = 15,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = body,
	}, { BackgroundColor3 = "Surface", TextColor3 = "Text" })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ring })
	local edge = new("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring })
	tinted(edge, "Color", "Accent")
	X.hudRing = ring

	label(head, "Active", {
		Position = UDim2.fromOffset(HUD_HEAD, 7),
		Size = UDim2.new(1, -HUD_HEAD - 10, 0, 17),
		Font = FONT_BOLD,
		TextSize = 16,
	})
	X.hudTime = label(head, "", {
		Position = UDim2.fromOffset(HUD_HEAD, 24),
		Size = UDim2.new(1, -HUD_HEAD - 10, 0, 13),
		TextSize = 11,
	}, "SubText")
	local grip = label(head, ":::", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(20, 18),
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, "SubText")
	grip.ZIndex = 2
	makeBar(body, UDim2.new(1, -20, 0, 2), false, "Accent").Position = UDim2.fromOffset(10, HUD_HEAD - 2)
	X.hudHint = label(body, "", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -4),
		Size = UDim2.new(1, 0, 0, 14),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, "SubText")

	-- the header and the ring both move the deck; a tap on the ring folds it
	local from
	local function start()
		from = root.Position
		tween(lift, 0.15, { Scale = 1.05 })
	end
	local function move(d)
		root.Position = UDim2.fromOffset(from.X.Offset + d.X, from.Y.Offset + d.Y)
	end
	local function drop(d)
		tween(lift, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		local x, y, area = X.snap(from.X.Offset + d.X, from.Y.Offset + d.Y, root.Size.X.Offset, root.Size.Y.Offset)
		X.hudPos = { x = x / area.X, y = y / area.Y }
		tween(root, 0.28, { Position = UDim2.fromOffset(x, y) }, Enum.EasingStyle.Back)
	end
	X.press(head, nil, start, move, drop)
	X.press(ring, function()
		X.hudCollapsed = not X.hudCollapsed
		X.drawHud()
		X.placeDeck()
	end, start, move, drop)

	-- drop zone shown while a floating button is being dragged
	X.zone = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -18),
		Size = UDim2.fromOffset(180, 42),
		BorderSizePixel = 0,
		Visible = false,
		Parent = X.hudGui,
	}, { BackgroundColor3 = "Surface" })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = X.zone })
	stroke(X.zone, "Error", 2)
	label(X.zone, "drop to remove", {
		Size = UDim2.fromScale(1, 1),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, "Error")
	X.placeDeck()
end

local function inside(gui, point)
	local at, size = gui.AbsolutePosition, gui.AbsoluteSize
	return point.X >= at.X and point.X <= at.X + size.X and point.Y >= at.Y and point.Y <= at.Y + size.Y
end

-- floating on/off button for one pinned feature
function X.newBubble(f)
	local pin = X.pins[f.Id]
	local area = X.hudArea()
	local b = new("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(pin.x * area.X, pin.y * area.Y),
		Size = UDim2.fromOffset(0, 0),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = X.hudGui,
	}, { BackgroundColor3 = "Background" })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = b })
	local edge = new("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b })
	local icon = iconImage(b, f.Icon, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(20, 20),
	})
	local name = label(b, f.Name, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 4),
		Size = UDim2.fromOffset(96, 14),
		TextSize = 12,
		TextStrokeTransparency = 0.6,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	tween(b, 0.35, { Size = UDim2.fromOffset(BUBBLE, BUBBLE) }, Enum.EasingStyle.Back)

	local bubble = { Frame = b, Feature = f, On = nil }
	function bubble.paint()
		local on = bubble.Feature.Active()
		local t = TH()
		edge.Color = on and (Lib.Rainbow and Color3.fromHSV(hue, 0.8, 1) or t.Accent) or t.Stroke
		icon.ImageColor3 = on and edge.Color or t.SubText
		name.TextColor3 = on and t.Text or t.SubText
		if bubble.On ~= nil and bubble.On ~= on then
			X.ping(X.hudGui, b.Position, BUBBLE)
		end
		bubble.On = on
	end
	hook(b, bubble.paint)

	local from
	X.press(b, function()
		bubble.Feature.Toggle()
	end, function()
		from = b.Position
		X.zone.Visible = true
	end, function(d)
		b.Position = UDim2.fromOffset(from.X.Offset + d.X, from.Y.Offset + d.Y)
	end, function(d, at)
		X.zone.Visible = false
		if inside(X.zone, at) then
			X.pins[bubble.Feature.Id] = nil
			X.drawHud()
			return
		end
		local half = BUBBLE / 2
		local x, y, screen = X.snap(from.X.Offset + d.X - half, from.Y.Offset + d.Y - half, BUBBLE, BUBBLE + 18)
		X.pins[bubble.Feature.Id] = { x = (x + half) / screen.X, y = (y + half) / screen.Y }
		tween(b, 0.28, { Position = UDim2.fromOffset(x + half, y + half) }, Enum.EasingStyle.Back)
	end)
	return bubble
end

function X.newHudRow(f)
	local row = new("TextButton", {
		Size = UDim2.fromOffset(HUD_W - 12, HUD_ROW - 4),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = X.hudBody,
	}, { BackgroundColor3 = "Surface" })
	new("UICorner", { CornerRadius = UDim.new(0, 7), Parent = row })
	local mark = new("Frame", {
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.new(0, 3, 1, -12),
		BorderSizePixel = 0,
		Parent = row,
	})
	tinted(mark, "BackgroundColor3", "Accent")
	tinted(iconImage(row, f.Icon, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
	}), "ImageColor3", "Accent")
	local name = label(row, f.Name, {
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -122, 1, 0),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local extra = label(row, "", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -44, 0, 0),
		Size = UDim2.new(0, 42, 1, 0),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, "Accent")
	local time = label(row, "", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 0),
		Size = UDim2.new(0, 34, 1, 0),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, "SubText")

	local data = { Frame = row, Name = name, Extra = extra, Time = time, Feature = f }
	local ghost
	X.press(row, function()
		data.Feature.Toggle()
	end, function(start)
		ghost = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(start.X, start.Y),
			Size = UDim2.fromOffset(BUBBLE, BUBBLE),
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			Parent = X.hudGui,
		}, { BackgroundColor3 = "Background" })
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ghost })
		stroke(ghost, "Accent", 2)
		iconImage(ghost, data.Feature.Icon, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(20, 20),
		})
		X.hudHint.Text = "release outside to pin"
	end, function(_, at)
		ghost.Position = UDim2.fromOffset(at.X, at.Y)
	end, function(_, at)
		ghost:Destroy()
		if not inside(X.hudRoot, at) then
			local half = BUBBLE / 2
			local x, y, area = X.snap(at.X - half, at.Y - half, BUBBLE, BUBBLE + 18)
			local id = data.Feature.Id
			X.pins[id] = { x = (x + half) / area.X, y = (y + half) / area.Y }
		end
		X.drawHud()
	end)
	return data
end

function X.tickHud()
	if not (X.hudGui and X.hudGui.Parent and X.hudGui.Enabled) then
		return
	end
	local now = os.clock()
	for _, row in pairs(X.hudRows) do
		row.Time.Text = clock(now - (row.Feature.Started or now))
	end
	X.hudTime.Text = "session " .. clock(now - (X.hudBorn or now))
	if Lib.Rainbow then
		for _, bubble in pairs(X.bubbles) do
			bubble.paint()
		end
	end
end

function X.drawHud()
	local list = {}
	for _, f in ipairs(X.features) do
		if f.Active() then
			if not f.Since then
				X.hudStamp = X.hudStamp + 1
				f.Since, f.Started = X.hudStamp, os.clock()
			end
			table.insert(list, f)
		else
			f.Since = nil
		end
	end
	if not (X.hudGui and X.hudGui.Parent) then
		if not Lib.HUDVisible or (#list == 0 and next(X.pins) == nil) then
			return
		end
		X.hudBorn = X.hudBorn or os.clock()
		X.buildHud()
	end
	X.hudGui.Enabled = Lib.HUDVisible
	table.sort(list, function(a, b)
		return a.Since < b.Since
	end)

	-- floating buttons exist whether their feature is on or off
	local pinned = {}
	for _, f in ipairs(X.features) do
		if X.pins[f.Id] then
			pinned[f.Id] = f
		end
	end
	for id, bubble in pairs(X.bubbles) do
		if not pinned[id] then
			X.bubbles[id] = nil
			bubble.Frame:Destroy()
		end
	end
	for id, f in pairs(pinned) do
		if X.bubbles[id] then
			X.bubbles[id].Feature = f
			X.bubbles[id].paint()
		else
			X.bubbles[id] = X.newBubble(f)
		end
	end

	local area = X.hudArea()
	local top = X.hudRoot.Position.Y.Offset
	local room = math.max(1, math.floor((area.Y - top - HUD_HEAD - HUD_FOOT - 14) / HUD_ROW))
	local shown = X.hudCollapsed and 0 or math.min(#list, room)
	local wanted = {}
	for i = 1, shown do
		wanted[list[i]] = i
	end

	for f, row in pairs(X.hudRows) do
		if not wanted[f] then
			X.hudRows[f] = nil
			tween(row.Frame, 0.22, { Position = UDim2.fromOffset(HUD_W + 8, row.Frame.Position.Y.Offset) })
			task.delay(0.22, function()
				row.Frame:Destroy()
			end)
		end
	end
	for f, i in pairs(wanted) do
		local at = UDim2.fromOffset(6, HUD_HEAD + 4 + (i - 1) * HUD_ROW)
		local row = X.hudRows[f]
		if row then
			tween(row.Frame, 0.3, { Position = at })
		else
			row = X.newHudRow(f)
			X.hudRows[f] = row
			row.Frame.Position = UDim2.fromOffset(HUD_W + 8, at.Y.Offset)
			tween(row.Frame, 0.4, { Position = at }, Enum.EasingStyle.Back)
		end
		local extra = f.Value and f.Value() or (f.Key and f.Key())
		row.Extra.Text = extra ~= nil and tostring(extra) or ""
	end

	X.hudHint.Visible = not X.hudCollapsed
	X.hudHint.Text = #list > shown and ("+" .. (#list - shown) .. " more") or "drag a row out to pin it"
	local height = X.hudCollapsed and HUD_HEAD or (HUD_HEAD + 4 + shown * HUD_ROW + HUD_FOOT)
	tween(X.hudRoot, 0.3, { Size = UDim2.fromOffset(X.hudCollapsed and HUD_HEAD or HUD_W, height) })

	if #list ~= X.hudCount then
		X.hudCount = #list
		X.hudRing.Text = tostring(#list)
		if #list > 0 then
			X.hudRing.Size = UDim2.fromOffset(20, 20)
			tween(X.hudRing, 0.35, { Size = UDim2.fromOffset(30, 30) }, Enum.EasingStyle.Back)
		end
	end
	X.hudRoot.Visible = #list > 0
	X.tickHud()
end

function Lib:SetHUD(v)
	Lib.HUDVisible = v == true
	X.drawHud()
end

-- call it if a HudValue changes on its own
function Lib:RefreshHUD()
	X.drawHud()
end

-- removes every floating button
function Lib:ClearPins()
	X.pins = {}
	X.drawHud()
end

---------------------------------------------------------------------------
-- CONFIGS
---------------------------------------------------------------------------
-- remembers a control so configs can save and restore it.
-- o.NoSave = true leaves it out; o.Flag (when set) is its key in the file.
function X.option(self, o, kind, obj)
	local win = self.Window
	if o.NoSave or not win or not win._options then
		return
	end
	local base = o.Flag
		or plain(table.concat({ tostring(self.Tab and self.Tab.Name), tostring(self.Group and self.Group.Name or ""), tostring(o.Name or kind) }, "/"))
	local key, n = base, 1
	while win._keys[key] do
		n = n + 1
		key = base .. "#" .. n
	end
	win._keys[key] = true
	table.insert(win._options, { Key = key, Kind = kind, Obj = obj })
end

function X.encode(kind, obj)
	if kind == "keybind" then
		local k = obj:Get()
		return { k = k and k.Name or false, m = obj:GetMode() }
	elseif kind == "color" then
		return obj:Get():ToHex()
	end
	return obj:Get()
end

function X.decode(kind, obj, v)
	if kind == "toggle" and type(v) == "boolean" then
		obj:Set(v)
	elseif kind == "slider" and type(v) == "number" then
		obj:Set(v)
	elseif kind == "dropdown" and v ~= nil then
		obj:Set(v)
	elseif kind == "textbox" and type(v) == "string" then
		obj:Load(v)
	elseif kind == "color" and type(v) == "string" then
		obj:Set(Color3.fromHex(v))
	elseif kind == "keybind" and type(v) == "table" then
		obj:Load(type(v.k) == "string" and Enum.KeyCode[v.k] or nil, v.m)
	end
end

-- executor file functions; without them configs live only until you leave
function X.hasFiles()
	return type(writefile) == "function" and type(readfile) == "function" and type(listfiles) == "function"
end

function X.folder(win)
	local ok, place = pcall(function()
		return game.PlaceId
	end)
	return win.ConfigFolder .. "/" .. tostring(ok and place or 0)
end

function X.ensure(path)
	if type(makefolder) ~= "function" then
		return
	end
	local built = ""
	for part in string.gmatch(path, "[^/]+") do
		built = built == "" and part or (built .. "/" .. part)
		if not (type(isfolder) == "function" and isfolder(built)) then
			pcall(makefolder, built)
		end
	end
end

function X.write(path, data)
	if not X.hasFiles() then
		X.memory[path] = data
		return true
	end
	return (pcall(writefile, path, data))
end

function X.read(path)
	if not X.hasFiles() then
		return X.memory[path]
	end
	local ok, data = pcall(readfile, path)
	if ok and type(data) == "string" then
		return data
	end
	return nil
end

function X.clean(name)
	name = string.gsub(tostring(name or ""), "[^%w _%-]", "")
	name = string.match(name, "^%s*(.-)%s*$") or ""
	return string.sub(name, 1, 32)
end

---------------------------------------------------------------------------
-- LOOK: background image, panel opacity, font, title
---------------------------------------------------------------------------
X.fonts = {
	["Builder Sans"] = { "BuilderSansMedium", "BuilderSansBold" },
	["Gotham"] = { "GothamMedium", "GothamBold" },
	["Ubuntu"] = { "Ubuntu", "Ubuntu" },
	["Code"] = { "Code", "Code" },
	["Michroma"] = { "Michroma", "Michroma" },
}
X.fontOrder = { "Builder Sans", "Gotham", "Ubuntu", "Code", "Michroma" }
X.fits = { "Crop", "Fit", "Stretch", "Tile" }

function Lib:SetFont(name)
	local pair = X.fonts[name]
	if not pair then
		return false
	end
	local oldRegular, oldBold = FONT, FONT_BOLD
	FONT, FONT_BOLD = Enum.Font[pair[1]], Enum.Font[pair[2]]
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	for _, gui in ipairs(playerGui:GetChildren()) do
		if string.sub(gui.Name, 1, 10) == "ZenWareUI_" then
			for _, d in ipairs(gui:GetDescendants()) do
				if d.ClassName == "TextLabel" or d.ClassName == "TextButton" or d.ClassName == "TextBox" then
					if d.Font == oldBold and oldBold ~= oldRegular then
						d.Font = FONT_BOLD
					elseif d.Font == oldRegular then
						d.Font = FONT
					end
				end
			end
		end
	end
	Lib.FontName = name
	return true
end

-- Accepts 123, "123", "rbxassetid://123" or a library link. A decal id is not
-- an image id, so the asset type is checked and the right address is built.
-- Yields. Returns: address, kind ("image", "decal" or "thumbnail"), or nil, reason.
function X.resolveImage(value)
	local id = tonumber(string.match(tostring(value or ""), "%d+"))
	if not id or id <= 0 then
		return nil, "That is not an asset id."
	end
	local thumb = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
	local ok, info = pcall(function()
		return game:GetService("MarketplaceService"):GetProductInfo(id)
	end)
	local kind = ok and type(info) == "table" and info.AssetTypeId
	if kind == 1 then -- Image
		return "rbxassetid://" .. id, "image"
	end
	if kind == 13 then -- Decal: executors can open it and read the image inside
		local found, texture = pcall(function()
			return game:GetObjects("rbxassetid://" .. id)[1].Texture
		end)
		if found and type(texture) == "string" and texture ~= "" then
			return texture, "decal"
		end
		return thumb, "thumbnail"
	end
	if kind then
		return nil, "This id is not an image or a decal."
	end
	return thumb, "thumbnail" -- type unknown: the thumbnail works for both
end

function X.backdrop(win, main)
	local art = new("ImageLabel", {
		Name = "ThemeBackdrop",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.62, 0.56),
		Size = UDim2.fromScale(0.62, 0.62),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ImageTransparency = 0.6,
		Visible = false,
		ZIndex = 1,
		Parent = main,
	})
	hook(art, function()
		local image = X.themeArt()
		art.Image = image or ""
		art.Visible = image ~= nil
		win._brandArt = image ~= nil
		X.paintPanels(win)
	end)
end

function X.paintPanels(win)
	local seeThrough = win.Look.Image ~= "" and (1 - win.Look.Panels) or 0
	if win._kitten then
		seeThrough = math.max(seeThrough, 0.4) -- the falling cats show through
	elseif win._brandArt then
		seeThrough = math.max(seeThrough, 0.3) -- the theme logo shows through
	end
	if win.BlurEnabled then
		seeThrough = math.max(seeThrough, 0.3) -- frosted glass
	end
	if win.Constellation then
		seeThrough = math.max(seeThrough, 0.35)
	end
	for i = #win._panels, 1, -1 do
		local panel = win._panels[i]
		panel.BackgroundTransparency = seeThrough
	end
	-- square bars would poke out of rounded corners: let the window show instead
	for _, part in ipairs(win._frameParts or {}) do
		if win.Style == "Glass" then
			part.BackgroundTransparency = 1
		else
			part.BackgroundTransparency = seeThrough
		end
	end
end

function X.panel(win, inst)
	if win._panels then
		table.insert(win._panels, inst)
		X.paintPanels(win)
	end
end

-- cat faces, a cat and paw prints
X.CATS = { 0x1F431, 0x1F638, 0x1F639, 0x1F63A, 0x1F63B, 0x1F63C, 0x1F63D, 0x1F640, 0x1F408, 0x1F43E }

-- whiskers on both sides and cats falling behind the content; lives only while
-- a theme with Kitten = true is selected
function X.kitten(win, main)
	local layer = new("Frame", {
		Name = "Kitten",
		Size = UDim2.new(1, -4, 1, -4),
		Position = UDim2.fromOffset(2, 2),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 1,
		Parent = main,
	})
	local whiskers, cats, conn = {}, {}, nil
	local random = Random.new()
	local LENGTH, INSET = 46, 7

	local function buildWhiskers()
		for _, side in ipairs({ -1, 1 }) do
			for i = -1, 1 do
				local angle = i * 13 -- the three hairs fan out
				local rad = math.rad(angle)
				-- the root sits just inside the border, the tip points outward
				local cx = side * (LENGTH / 2 * math.cos(rad) - INSET)
				local cy = i * 17 + LENGTH / 2 * math.sin(rad)
				local hair = new("Frame", {
					Name = "Whisker",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(side < 0 and 0 or 1, cx, 0.5, cy),
					Size = UDim2.fromOffset(LENGTH, 2),
					Rotation = side * angle,
					BorderSizePixel = 0,
					ZIndex = 30,
					Parent = main,
				}, { BackgroundColor3 = "Text" })
				new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = hair })
				table.insert(whiskers, { f = hair, base = side * angle, side = side, i = i })
			end
		end
	end

	local function drop(cat, anywhere)
		cat.x = random:NextNumber(0.04, 0.96)
		cat.y = anywhere and random:NextNumber(0, 1) or random:NextNumber(-0.35, -0.06)
		cat.speed = random:NextNumber(24, 52) -- pixels per second
		cat.sway = random:NextNumber(4, 16)
		cat.phase = random:NextNumber(0, 6.28)
	end

	local function buildCats()
		for i = 1, (TOUCH and 11 or 18) do
			local size = random:NextInteger(16, 28)
			local f = new("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(size + 8, size + 8),
				BackgroundTransparency = 1,
				Text = utf8.char(X.CATS[(i - 1) % #X.CATS + 1]),
				TextSize = size,
				Font = FONT,
				TextTransparency = 0.1,
				Parent = layer,
			})
			local cat = { f = f }
			drop(cat, true)
			cats[i] = cat
		end
	end

	local elapsed = 0
	local function step(dt)
		if not main.Visible then
			return
		end
		dt = math.min(dt, 0.05)
		elapsed = elapsed + dt
		local height = math.max(layer.AbsoluteSize.Y, 1)
		for _, cat in ipairs(cats) do
			cat.y = cat.y + cat.speed * dt / height
			if cat.y > 1.08 then
				drop(cat, false)
			end
			cat.f.Position = UDim2.new(cat.x, math.sin(elapsed * 1.2 + cat.phase) * cat.sway, cat.y, 0)
		end
		-- a short twitch every few seconds
		local t = elapsed % 3.5
		local twitch = t < 0.6 and math.sin(t / 0.6 * math.pi * 4) * (1 - t / 0.6) * 5 or 0
		for _, w in ipairs(whiskers) do
			w.f.Rotation = w.base + w.side * twitch * (w.i == 0 and 0.6 or 1)
		end
	end

	hook(layer, function()
		local on = Lib.Themes[Lib.CurrentTheme].Kitten == true
		if on == (win._kitten == true) then
			return
		end
		win._kitten = on
		if on and #whiskers == 0 then
			buildWhiskers()
			buildCats()
		end
		layer.Visible = on
		for _, w in ipairs(whiskers) do
			w.f.Visible = on
		end
		if on then
			conn = RunService.RenderStepped:Connect(step)
			table.insert(win._conns, conn)
			step(0)
		elseif conn then
			conn:Disconnect()
			local at = table.find(win._conns, conn)
			if at then
				table.remove(win._conns, at)
			end
			conn = nil
		end
		X.paintPanels(win)
		win:_relayout() -- leaves room for the whiskers on narrow screens
	end)
end

-- decorations of the Natal and Inverno themes (Season = "christmas" | "winter");
-- built when such a theme is picked, destroyed when it is left
function X.season(win, main)
	local current, parts, conn = nil, {}, nil
	local random = Random.new()

	local function add(class, props, parent)
		local item = new(class, props)
		item.Parent = parent
		if parent == main then
			table.insert(parts, item)
		end
		return item
	end

	local function shape(parent, color, x, y, w, h, radius, z, anchorY)
		local f = add("Frame", {
			Name = "Deco",
			AnchorPoint = Vector2.new(0.5, anchorY or 0),
			Position = UDim2.new(x.Scale, x.Offset, y.Scale, y.Offset),
			Size = UDim2.fromOffset(w, h),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = z or 30,
		}, parent)
		if radius then
			new("UICorner", { CornerRadius = UDim.new(0, radius), Parent = f })
		end
		return f
	end

	local anchor = new("Frame", { Name = "SeasonAnchor", Visible = false, Parent = main })

	local function clear()
		if conn then
			conn:Disconnect()
			local at = table.find(win._conns, conn)
			if at then
				table.remove(win._conns, at)
			end
			conn = nil
		end
		for _, part in ipairs(parts) do
			part:Destroy()
		end
		table.clear(parts)
	end

	local function build(kind)
		local info = X.SEASONS[kind]
		local white = rgb(244, 250, 255)
		local bulbs = {}

		if kind == "sakura" then
			white = rgb(245, 128, 178) -- petals
			for i, x in ipairs({ 0.02, 0.07, 0.12, 0.88, 0.93, 0.98 }) do
				add("TextLabel", {
					Name = "Deco",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(x, 0, 0, i % 2 == 0 and 1 or -3),
					Size = UDim2.fromOffset(26, 26),
					BackgroundTransparency = 1,
					Text = utf8.char(0x1F338),
					TextSize = i % 2 == 0 and 15 or 21,
					TextColor3 = white,
					ZIndex = 31,
				}, main)
			end
		end

		-- snow resting on the top edge
		for i = 1, (kind == "sakura" and 0 or 11) do
			local w = random:NextInteger(34, 76)
			shape(main, white, UDim.new((i - 0.5) / 11, 0), UDim.new(0, random:NextInteger(2, 4)), w, random:NextInteger(7, 12), 8, 29, 1)
		end

		if kind == "christmas" then
			local colors = { rgb(255, 74, 74), rgb(92, 226, 118), rgb(255, 208, 84), rgb(88, 168, 255) }
			shape(main, rgb(30, 70, 44), UDim.new(0.5, 0), UDim.new(0, 2), 0, 2).Size = UDim2.new(1, 0, 0, 2)
			for i = 1, 18 do
				local x = UDim.new((i - 0.5) / 18, 0)
				local low = i % 2 == 0 and 3 or 0 -- the wire sags between bulbs
				shape(main, rgb(58, 66, 62), x, UDim.new(0, 3 + low), 5, 4, 1, 31)
				local color = colors[(i - 1) % #colors + 1]
				local glow = shape(main, color, x, UDim.new(0, 3 + low), 17, 17, 9, 30)
				glow.BackgroundTransparency = 0.75
				bulbs[i] = { bulb = shape(main, color, x, UDim.new(0, 6 + low), 7, 11, 4, 32), glow = glow }
			end
		elseif kind == "winter" then
			-- icicles under the bottom edge, three steps make the point
			local ice = rgb(190, 232, 255)
			for i = 1, 17 do
				local x = UDim.new((i - 0.5) / 17, random:NextInteger(-6, 6))
				local long, y = random:NextInteger(5, 13), 0
				for step, width in ipairs({ 7, 4, 2 }) do
					local h = math.max(3, long - (step - 1) * 3)
					local piece = shape(main, ice, x, UDim.new(1, y), width, h, 1, 30)
					piece.BackgroundTransparency = 0.1 + step * 0.1
					y = y + h
				end
			end
		end

		local layer = add("Frame", {
			Name = "Season",
			Position = UDim2.fromOffset(2, 2),
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 1,
		}, main)
		local falling = {}

		local function drop(p, anywhere)
			p.x = random:NextNumber(0.02, 0.98)
			p.y = anywhere and random:NextNumber(0, 1) or random:NextNumber(-0.3, -0.03)
			p.speed = random:NextNumber(18, p.big and 40 or 62)
			p.sway = random:NextNumber(4, 18)
			p.phase = random:NextNumber(0, 6.28)
		end

		local big = TOUCH and math.ceil(info.big * 0.6) or info.big
		local flakes = TOUCH and math.ceil(info.flakes * 0.6) or info.flakes
		for i = 1, big + flakes do
			local f, p
			if i <= big then
				local size = random:NextInteger(13, 24)
				f = new("TextLabel", {
					Size = UDim2.fromOffset(size + 8, size + 8),
					BackgroundTransparency = 1,
					Text = utf8.char(info.glyphs[(i - 1) % #info.glyphs + 1]),
					TextSize = size,
					TextColor3 = white,
					TextTransparency = kind == "winter" and 0.35 or 0.15,
					Parent = layer,
				})
				p = { f = f, big = true }
			else
				local size = random:NextInteger(2, 5)
				local long = kind == "sakura" and size + 4 or size
				f = shape(layer, white, UDim.new(0, 0), UDim.new(0, 0), long, size + (kind == "sakura" and 2 or 0), 3, 1)
				f.Rotation = kind == "sakura" and random:NextInteger(0, 180) or 0
				f.BackgroundTransparency = random:NextNumber(0.25, 0.65)
				p = { f = f }
			end
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			drop(p, true)
			falling[i] = p
		end

		local elapsed, beat = 0, -1
		local function step(dt)
			if not main.Visible then
				return
			end
			-- lite mode keeps the still decorations and stops what moves
			layer.Visible = not win._lite
			if win._lite then
				return
			end
			dt = math.min(dt, 0.05)
			elapsed = elapsed + dt
			local height = math.max(layer.AbsoluteSize.Y, 1)
			for _, p in ipairs(falling) do
				p.y = p.y + p.speed * dt / height
				if p.y > 1.06 then
					drop(p, false)
				end
				p.f.Position = UDim2.new(p.x, math.sin(elapsed * 1.1 + p.phase) * p.sway, p.y, 0)
			end
			local now = math.floor(elapsed / 0.55)
			if now ~= beat then
				beat = now
				for i, b in ipairs(bulbs) do
					local lit = (i + now) % 3 ~= 0
					b.bulb.BackgroundTransparency = lit and 0 or 0.6
					b.glow.BackgroundTransparency = lit and 0.72 or 1
				end
			end
		end
		conn = RunService.RenderStepped:Connect(step)
		table.insert(win._conns, conn)
		step(0)
	end

	hook(anchor, function()
		local kind = Lib.Themes[Lib.CurrentTheme].Season
		if kind == current then
			return
		end
		current = kind
		clear()
		if kind and X.SEASONS[kind] then
			build(kind)
		end
	end)
end

function Container:AddSection(name, side)
	local parent, order = self.Frame, nil
	if self.Tab == self then
		local cols = columnsOf(self)
		local i = (side == "Left" and 1) or (side == "Right" and 2) or (cols.Count[2] < cols.Count[1] and 2 or 1)
		cols.Count[i] = cols.Count[i] + 1
		parent, order = cols[i], cols.Count[i]
		self.Window:_relayout()
	end
	local wrap = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order or nextOrder(self),
		Parent = parent,
	})
	local box = new("Frame", {
		Position = UDim2.fromOffset(0, 7),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Parent = wrap,
	}, { BackgroundColor3 = "Surface" })
	corner(box)
	stroke(box)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 9),
		PaddingRight = UDim.new(0, 9),
		Parent = box,
	})
	new("UIListLayout", { Padding = UDim.new(0, M.Gap), SortOrder = Enum.SortOrder.LayoutOrder, Parent = box })
	local title = label(wrap, " " .. tostring(name or "Section") .. " ", {
		Size = UDim2.fromOffset(0, 14),
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromOffset(9, 0),
		TextSize = 13,
		ZIndex = 3,
	})
	title.BackgroundTransparency = 0
	bind(title, "BackgroundColor3", "Surface")
	X.panel(self.Window, box)
	X.panel(self.Window, title)
	if self.Tab then
		self.Tab._boxes = self.Tab._boxes or {}
		table.insert(self.Tab._boxes, box)
	end
	local group = { Frame = wrap, Name = string.lower(plain(name)), Title = tostring(name or "") }
	return setmetatable({ Window = self.Window, Tab = self.Tab, Frame = box, Group = group, _order = 0 }, Container)
end

function Container:AddLabel(text)
	local l = label(self.Frame, text or "", {
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextSize = 12,
		LayoutOrder = nextOrder(self),
	}, "SubText")
	register(self, l, text)
	local obj = {}
	function obj:Set(t)
		l.Text = t
	end
	return obj
end

function Container:AddDivider()
	new("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(self),
		Parent = self.Frame,
	}, { BackgroundColor3 = "Stroke" })
end

function Container:AddButton(o)
	o = o or {}
	local b = flatButton(self.Frame, {
		Size = UDim2.new(1, 0, 0, M.Box),
		LayoutOrder = nextOrder(self),
		Text = o.Name or "Button",
	})
	bind(b, "TextColor3", "Text")
	register(self, b, o.Name)
	local held = X.tip(b, o.Tooltip)
	b.Activated:Connect(function()
		if held() then
			return
		end
		b.BackgroundColor3 = TH().AccentDark
		tween(b, 0.45, { BackgroundColor3 = TH().SurfaceAlt })
		-- Confirm = "question" asks before running
		if o.Confirm and self.Window.Confirm then
			self.Window:Confirm({
				Title = o.Name,
				Text = type(o.Confirm) == "string" and o.Confirm or "Are you sure?",
				Danger = o.Danger,
				Callback = o.Callback,
			})
		else
			safe(o.Callback)
		end
	end)
	local obj = {}
	function obj:SetText(t)
		b.Text = t
	end
	return obj
end

function Container:AddToggle(o)
	o = o or {}
	local state = o.Default == true
	local box = o.Style == "Checkbox"
	local r = new("TextButton", {
		Size = UDim2.new(1, 0, 0, M.Row),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(self),
		Parent = self.Frame,
	})
	register(self, r, o.Name)

	local side = TOUCH and 20 or 13
	local trackW, trackH = TOUCH and 40 or 30, TOUCH and 22 or 16
	local knobSize = trackH - 4
	local mark = new("Frame", {
		AnchorPoint = Vector2.new(box and 0 or 1, 0.5),
		Position = box and UDim2.new(0, 1, 0.5, 0) or UDim2.new(1, -1, 0.5, 0),
		Size = box and UDim2.fromOffset(side, side) or UDim2.fromOffset(trackW, trackH),
		BorderSizePixel = 0,
		Parent = r,
	})
	local edge = new("UIStroke", { Thickness = 1, Parent = mark })
	local knob
	if box then
		corner(mark, 3)
	else
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = mark })
		knob = new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.fromOffset(knobSize, knobSize),
			BorderSizePixel = 0,
			Parent = mark,
		})
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })
		knob.ZIndex = 2
	end
	local paintGradient = X.gradient(mark, box and UDim.new(0, 3) or UDim.new(1, 0), function()
		return state
	end)
	local txt = label(r, o.Name or "Toggle", {
		Size = box and UDim2.new(1, -(side + 10), 1, 0) or UDim2.new(1, -(trackW + 10), 1, 0),
		Position = UDim2.fromOffset(box and (side + 10) or 0, 0),
		TextSize = M.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, false)

	self.Window._rows = self.Window._rows or {}
	table.insert(self.Window._rows, r)
	local function render(animate)
		paintGradient()
		local t = TH()
		local on = box and t.Accent or t.AccentDark
		apply(mark, animate, { BackgroundColor3 = state and on or t.SurfaceAlt })
		apply(edge, animate, { Color = state and t.AccentDark or t.Stroke })
		apply(txt, animate, { TextColor3 = state and t.Text or t.SubText })
		if knob then
			apply(knob, animate, { BackgroundColor3 = state and t.Accent or t.SubText })
			local at = state and UDim2.new(1, -(knobSize + 2), 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			if animate then
				tween(knob, 0.3, { Position = at }, Enum.EasingStyle.Back)
			else
				knob.Position = at
			end
		end
	end
	hook(mark, render)

	local obj = {}
	local container = self
	local watchers = {}
	obj._row = r
	function obj:Watch(fn)
		table.insert(watchers, fn)
		fn(state)
	end
	function obj:Set(v, silent)
		state = v == true
		for _, fn in ipairs(watchers) do
			safe(fn, state)
		end
		render(true)
		if o.Flag then
			Lib.Flags[o.Flag] = state
		end
		X.drawHud()
		if not silent then
			Lib:PlaySound("Click")
			if state then
				X.wave(container.Window, mark)
			end
			if container.Window._pet then
				container.Window._pet.React(state)
			end
			if state and o.HUD ~= false then
				X.flyToHud(container.Window, r, o.HudName or o.Name or "Toggle")
			end
			if o.HUD ~= false then
				Lib:Island((o.Name or "Toggle") .. (state and "  ON" or "  OFF"))
			end
			safe(o.Callback, state)
		end
	end
	function obj:Get()
		return state
	end
	if o.HUD ~= false and not o.NoSave then
		local win = container.Window
		local entry = {
			Id = plain(table.concat({ tostring(container.Tab and container.Tab.Name), tostring(container.Group and container.Group.Name or ""), tostring(o.Name or "Toggle") }, "/")),
			Name = o.Name or "Toggle",
			Icon = o.Icon,
			Obj = obj,
		}
		win._wheelAll = win._wheelAll or {}
		table.insert(win._wheelAll, entry)
		function obj:PinToWheel(icon)
			entry.Icon = icon or entry.Icon
			return win:PinToWheel(entry.Id, true)
		end
		-- right click (PC) puts the feature on the wheel or takes it off
		r.MouseButton2Click:Connect(function()
			local pin = not table.find(win.WheelPins or {}, entry.Id)
			local ok = win:PinToWheel(entry.Id, pin)
			Lib:Notify({
				Title = "Quick wheel",
				Content = not ok and "The wheel is full (8)." or (entry.Name .. (pin and " added." or " removed.")),
				Type = ok and "Success" or "Warning",
				Duration = 3,
			})
		end)
	end

	-- a gear beside the switch; the controls added to it open in a floating panel
	local options
	function obj:AddOptions()
		if not options then
			local size = TOUCH and 26 or 16
			local right = box and 0 or (trackW + 8)
			local gear = new("TextButton", {
				Name = "Gear",
				Text = "",
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -right, 0.5, 0),
				Size = UDim2.fromOffset(size, size),
				Parent = r,
			})
			local icon = iconImage(gear, "settings", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(size - 4, size - 4),
			})
			bind(icon, "ImageColor3", "SubText")
			txt.Size = UDim2.new(1, -(right + size + 8 + (box and side + 6 or 0)), 1, 0)
			options = X.options(container, r, o.Name or "Toggle")
			gear.Activated:Connect(function()
				options:Toggle(gear)
			end)
		end
		return options
	end
	local held = X.tip(r, o.Tooltip)
	r.Activated:Connect(function()
		if not held() then
			obj:Set(not state)
		end
	end)
	if o.Flag then
		Lib.Flags[o.Flag] = state
	end
	X.option(self, o, "toggle", obj)
	if self.Window._toggles then
		table.insert(self.Window._toggles, obj)
	end
	if o.HUD ~= false then
		table.insert(X.features, {
			Window = self.Window,
			Id = o.Flag or o.Name or "Toggle",
			Name = o.HudName or o.Name or "Toggle",
			Icon = o.Icon or "zap",
			Toggle = function()
				obj:Set(not state)
			end,
			Active = function()
				return state
			end,
			Value = o.HudValue and function()
				local ok, v = pcall(o.HudValue)
				return ok and v or nil
			end,
		})
		X.drawHud()
	end
	return obj
end

function Container:AddSlider(o)
	o = o or {}
	local min, max = o.Min or 0, o.Max or 100
	local inc = o.Increment or 1
	local dec = #((tostring(inc)):match("%.(%d+)") or "")
	local suffix = o.Suffix or ""
	local value = math.clamp(o.Default or min, min, max)

	local barH = TOUCH and 24 or 14
	local r = holder(self, M.Head + barH, o.Name)
	X.tip(r, o.Tooltip, caption(r, o.Name or "Slider"))
	local hit = new("Frame", {
		BackgroundTransparency = 1,
		Active = true,
		Size = UDim2.new(1, 0, 0, barH),
		Position = UDim2.fromOffset(0, M.Head),
		Parent = r,
	})
	local bar = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = hit,
	}, { BackgroundColor3 = "SurfaceAlt" })
	corner(bar)
	stroke(bar)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = bar }, { BackgroundColor3 = "Accent" })
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 150)),
		Parent = fill,
	})
	X.gradient(fill)
	local val = label(bar, "", {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 12,
		TextStrokeTransparency = 0.3,
		ZIndex = 2,
	})

	local function fmt(v)
		return string.format("%." .. dec .. "f", v) .. suffix .. " / " .. string.format("%." .. dec .. "f", max) .. suffix
	end
	local function setValue(v, silent, instant)
		v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
		v = tonumber(string.format("%." .. dec .. "f", v))
		local changed = v ~= value
		value = v
		local a = (max == min) and 0 or (v - min) / (max - min)
		if instant then
			fill.Size = UDim2.fromScale(a, 1)
		else
			tween(fill, 0.12, { Size = UDim2.fromScale(a, 1) })
		end
		val.Text = fmt(v)
		if o.Flag then
			Lib.Flags[o.Flag] = v
		end
		if changed and not silent then
			safe(o.Callback, v)
		end
		if changed then
			X.drawHud()
		end
	end
	setValue(value, true, true)
	alphaDrag(hit, function(ax)
		setValue(min + (max - min) * ax)
	end, pageOf(self), "x")

	local obj = {}
	function obj:Set(v, silent)
		setValue(v, silent)
	end
	function obj:Get()
		return value
	end
	X.option(self, o, "slider", obj)
	return obj
end

function Container:AddDropdown(o)
	o = o or {}
	local multi = o.Multi == true
	local options = o.Options or {}
	local selected = {}
	local single = nil
	if multi then
		for _, v in ipairs(o.Default or {}) do
			selected[v] = true
		end
	else
		single = o.Default
	end

	local closed = M.Head + M.Box
	local root = holder(self, closed, o.Name)
	root.ClipsDescendants = true
	X.tip(root, o.Tooltip, caption(root, o.Name or "Dropdown"))
	local head = flatButton(root, {
		Position = UDim2.fromOffset(0, M.Head),
		Size = UDim2.new(1, 0, 0, M.Box),
	})
	local valLbl = label(head, "", {
		Size = UDim2.new(1, -30, 1, 0),
		Position = UDim2.fromOffset(8, 0),
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, "SubText")
	local arrow = label(head, "v", {
		Size = UDim2.new(0, 20, 1, 0),
		Position = UDim2.new(1, -22, 0, 0),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, "SubText")

	-- Search = true adds a box that filters the list while typing
	local rowH = o.RowHeight or (TOUCH and 36 or 20)
	local find, findH = nil, 0
	if o.Search then
		findH = (TOUCH and 32 or 24) + 4
		find = new("TextBox", {
			Name = "Find",
			Position = UDim2.fromOffset(2, closed + 2),
			Size = UDim2.new(1, -4, 0, findH - 4),
			Text = "",
			PlaceholderText = "type to search...",
			ClearTextOnFocus = false,
			Font = FONT,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			BorderSizePixel = 0,
			Parent = root,
		}, { BackgroundColor3 = "SurfaceAlt", TextColor3 = "Text", PlaceholderColor3 = "SubText" })
		corner(find, 4)
		new("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = find })
	end

	local list = new("ScrollingFrame", {
		Position = UDim2.fromOffset(2, closed + 2 + findH),
		Size = UDim2.new(1, -4, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = root,
	}, { ScrollBarImageColor3 = "Accent" })
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })

	local open = false
	local buttons = {}
	local paints = {} -- custom rows (o.Row) repaint themselves

	local function isSel(opt)
		if multi then
			return selected[opt] == true
		end
		return single == opt
	end
	local function current()
		if multi then
			local t = {}
			for _, opt in ipairs(options) do
				if selected[opt] then
					table.insert(t, opt)
				end
			end
			return t
		end
		return single
	end
	local function summary()
		if multi then
			local t = {}
			for _, opt in ipairs(options) do
				if selected[opt] then
					table.insert(t, tostring(opt))
				end
			end
			return #t > 0 and table.concat(t, ", ") or "None"
		end
		return single ~= nil and tostring(single) or "None"
	end
	local function render()
		local t = TH()
		valLbl.Text = summary()
		for opt, b in pairs(buttons) do
			local sel = isSel(opt)
			if paints[opt] then
				paints[opt](sel and t.Accent or t.Text)
			end
			b.TextColor3 = sel and t.Accent or t.SubText
			b.BackgroundColor3 = t.Hover
			b.BackgroundTransparency = sel and 0 or 1
		end
	end
	local shown = 0
	local function filter()
		local query = find and string.lower(find.Text) or ""
		shown = 0
		for _, opt in ipairs(options) do
			local b = buttons[opt]
			if b then
				b.Visible = query == "" or string.find(string.lower(plain(tostring(opt))), query, 1, true) ~= nil
				shown = shown + (b.Visible and 1 or 0)
			end
		end
	end
	local function listHeight()
		return math.max(math.min(shown, TOUCH and 4 or 6), 1) * rowH
	end
	local function setOpen(v)
		if find and v ~= open then
			find.Text = ""
			filter()
		end
		open = v
		tween(arrow, 0.2, { Rotation = v and 180 or 0 })
		list.Size = UDim2.new(1, -4, 0, listHeight())
		tween(root, 0.2, { Size = UDim2.new(1, 0, 0, v and (closed + 4 + findH + listHeight()) or closed) })
	end
	local function fire()
		if o.Flag then
			Lib.Flags[o.Flag] = current()
		end
		safe(o.Callback, current())
	end
	local function build()
		for _, b in pairs(buttons) do
			b:Destroy()
		end
		buttons, paints = {}, {}
		for i, opt in ipairs(options) do
			local b = new("TextButton", {
				Size = UDim2.new(1, -4, 0, rowH),
				Text = o.Row and "" or tostring(opt),
				Font = FONT,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				LayoutOrder = i,
				Parent = list,
			})
			corner(b, 3)
			if o.Row then
				paints[opt] = o.Row(b, opt)
			else
				new("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = b })
			end
			b.Activated:Connect(function()
				if multi then
					selected[opt] = (not selected[opt]) or nil
				else
					single = opt
					setOpen(false)
				end
				render()
				fire()
			end)
			buttons[opt] = b
		end
		filter()
		render()
	end
	build()
	if find then
		find:GetPropertyChangedSignal("Text"):Connect(function()
			filter()
			if open then
				list.Size = UDim2.new(1, -4, 0, listHeight())
				root.Size = UDim2.new(1, 0, 0, closed + 4 + findH + listHeight())
			end
		end)
	end
	hook(root, function()
		render()
	end)
	head.Activated:Connect(function()
		setOpen(not open)
	end)
	if o.Flag then
		Lib.Flags[o.Flag] = current()
	end

	local obj = {}
	function obj:Set(v, silent)
		if multi then
			selected = {}
			for _, x in ipairs(v or {}) do
				selected[x] = true
			end
		else
			single = v
		end
		render()
		if not silent then
			fire()
		end
	end
	function obj:Get()
		return current()
	end
	function obj:Refresh(newOptions)
		options = newOptions or {}
		build()
		if open then
			setOpen(true)
		end
	end
	X.option(self, o, "dropdown", obj)
	return obj
end

function Container:AddTextbox(o)
	o = o or {}
	local r = holder(self, M.Head + M.Box, o.Name)
	local win = self.Window
	X.tip(r, o.Tooltip, caption(r, o.Name or "Textbox"))
	local box = new("TextBox", {
		Position = UDim2.fromOffset(0, M.Head),
		Size = UDim2.new(1, 0, 0, M.Box),
		Text = o.Default or "",
		PlaceholderText = o.Placeholder or "type here...",
		ClearTextOnFocus = o.ClearOnFocus == true,
		Font = FONT,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = r,
	}, { BackgroundColor3 = "SurfaceAlt", TextColor3 = "Text", PlaceholderColor3 = "SubText" })
	corner(box)
	local st = stroke(box)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = box })
	box.Focused:Connect(function()
		tween(st, 0.15, { Color = TH().Accent })
		win:_avoidKeyboard(box)
	end)
	box.FocusLost:Connect(function(enter)
		tween(st, 0.15, { Color = TH().Stroke })
		win:_restorePosition()
		if o.Flag then
			Lib.Flags[o.Flag] = box.Text
		end
		safe(o.Callback, box.Text, enter)
	end)
	if o.Flag then
		Lib.Flags[o.Flag] = box.Text
	end
	local obj = {}
	function obj:Set(t)
		box.Text = t
	end
	function obj:Get()
		return box.Text
	end
	function obj:Load(t)
		box.Text = t
		if o.Flag then
			Lib.Flags[o.Flag] = t
		end
		safe(o.Callback, t, false)
	end
	X.option(self, o, "textbox", obj)
	return obj
end

function Container:AddKeybind(o)
	o = o or {}
	local win = self.Window
	local key = o.Default
	local mode = o.Mode or "Press" -- Press | Hold | Toggle | Always
	local state = false
	local listening = false
	local NEXT = { Toggle = "Hold", Hold = "Always", Always = "Toggle" }
	local SHORT = { Toggle = "T", Hold = "H", Always = "A" }

	local r = holder(self, M.Row, o.Name)
	local touchOnly = TOUCH and not UserInputService.KeyboardEnabled
	local cap = caption(r, o.Name or "Keybind", { Size = UDim2.new(1, -92, 1, 0) })
	local btn = flatButton(r, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 86, 1, TOUCH and -2 or 0),
	})
	bind(btn, "TextColor3", "SubText")
	local tipText = o.Tooltip
	if not tipText and mode ~= "Press" and not touchOnly then
		tipText = "Click to set the key. Right click: Toggle, Hold or Always."
	end
	X.tip(r, tipText, cap)
	local warning = new("Frame", {
		Name = "KeyConflict",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -90, 0.5, 0),
		Size = UDim2.fromOffset(7, 7),
		BorderSizePixel = 0,
		Visible = false,
		Parent = r,
	}, { BackgroundColor3 = "Warning" })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = warning })

	local function show()
		if touchOnly then
			-- no keyboard: the key slot becomes an on-screen action button
			if mode == "Toggle" then
				btn.Text = state and "ON" or "OFF"
			elseif mode == "Always" then
				btn.Text = "ALWAYS"
			else
				btn.Text = mode == "Hold" and "HOLD" or "RUN"
			end
		elseif listening then
			btn.Text = "..."
		else
			local name = key and key.Name or "None"
			btn.Text = SHORT[mode] and (name .. "  " .. SHORT[mode]) or name
		end
	end
	local function setState(v)
		if state == v then
			return
		end
		state = v
		if o.Flag then
			Lib.Flags[o.Flag] = v
		end
		safe(o.Callback, v)
		show()
		X.drawBinds()
		X.drawHud()
	end
	-- "Press" is a one-shot action, so it has no other modes
	local function setMode(m)
		if mode == "Press" or not NEXT[m] or m == mode then
			return
		end
		setState(false)
		mode = m
		if m == "Always" then
			setState(true)
		end
		show()
		X.drawBinds()
		X.queueKeyCheck(win)
	end
	show()
	if touchOnly then
		btn.InputBegan:Connect(function(input)
			if mode ~= "Hold" or not isDown(input) or state then
				return
			end
			setState(true)
			watchPointer(input, function() end, function()
				setState(false)
			end)
		end)
		btn.Activated:Connect(function()
			if mode == "Toggle" then
				setState(not state)
			elseif mode == "Press" then
				safe(o.Callback)
			end
		end)
	else
		btn.Activated:Connect(function()
			listening = true
			win.Rebinding = true
			show()
		end)
		btn.MouseButton2Click:Connect(function()
			setMode(NEXT[mode])
		end)
	end
	win:_conn(UserInputService.InputBegan, function(input, gp)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				win.Rebinding = false
				if input.KeyCode ~= Enum.KeyCode.Escape then
					if mode ~= "Always" then
						setState(false)
					end
					if input.KeyCode == Enum.KeyCode.Backspace then
						key = nil
					else
						key = input.KeyCode
					end
					safe(o.OnChange, key)
				end
				show()
				X.drawBinds()
				X.queueKeyCheck(win)
			end
			return
		end
		if gp or not key or input.KeyCode ~= key then
			return
		end
		if mode == "Hold" then
			setState(true)
		elseif mode == "Toggle" then
			setState(not state)
		elseif mode == "Press" then
			safe(o.Callback)
		end
	end)
	win:_conn(UserInputService.InputEnded, function(input)
		if mode == "Hold" and key and input.KeyCode == key then
			setState(false)
		end
	end)
	table.insert(X.binds, {
		Window = win,
		IsMenu = o.IsMenuKey == true,
		Used = function()
			-- "Always" never reads the key
			return mode ~= "Always" and key or nil
		end,
		Mark = function(on)
			warning.Visible = on
		end,
		Name = o.Name or "Keybind",
		Active = function()
			return state
		end,
		KeyName = function()
			if mode == "Always" then
				return "Always"
			end
			return key and key.Name or (touchOnly and "Touch" or "None")
		end,
		Release = function()
			setState(false)
		end,
	})
	if mode ~= "Press" and o.HUD ~= false then
		table.insert(X.features, {
			Window = win,
			Id = o.Flag or o.Name or "Keybind",
			Name = o.HudName or o.Name or "Keybind",
			Icon = o.Icon or "key",
			Toggle = function()
				if mode == "Always" then
					setMode("Toggle")
				elseif mode == "Toggle" then
					setState(not state)
				end
			end,
			Active = function()
				return state
			end,
			Key = function()
				if mode == "Always" then
					return "Always"
				end
				return key and key.Name or nil
			end,
		})
	end
	if mode == "Always" then
		task.defer(setState, true)
	end
	local obj = {}
	function obj:Set(k)
		if mode ~= "Always" then
			setState(false)
		end
		key = k
		show()
		X.drawBinds()
		X.queueKeyCheck(win)
	end
	function obj:Get()
		return key
	end
	function obj:GetMode()
		return mode
	end
	function obj:SetMode(m)
		setMode(m)
	end
	function obj:GetState()
		return state
	end
	function obj:Load(k, m)
		setMode(m)
		obj:Set(k)
		safe(o.OnChange, k)
	end
	X.option(self, o, "keybind", obj)
	X.queueKeyCheck(win)
	return obj
end

-- marks the rows and warns once for each new clash; waits for changes to settle
function X.queueKeyCheck(win)
	win._keyToken = (win._keyToken or 0) + 1
	local mine = win._keyToken
	task.delay(0.6, function()
		if win._keyToken ~= mine or not (win.Gui and win.Gui.Parent) then
			return
		end
		local conflicts, binds = win:GetKeyConflicts()
		local marked, fresh, warned = {}, {}, {}
		for _, clash in ipairs(conflicts) do
			for _, entry in ipairs(clash.Binds) do
				marked[entry] = true
			end
			local sig = clash.Key.Name .. ":" .. table.concat(clash.Names, ",")
			warned[sig] = true
			if not (win._keyWarned and win._keyWarned[sig]) then
				table.insert(fresh, clash.Key.Name .. ": " .. table.concat(clash.Names, " + "))
			end
		end
		win._keyWarned = warned
		for _, entry in ipairs(binds) do
			entry.Mark(marked[entry] == true)
		end
		local keyboard = not TOUCH or UserInputService.KeyboardEnabled
		if #fresh > 0 and win.KeyWarnings ~= false and keyboard then
			Lib:Notify({
				Title = "Same key twice",
				Content = table.concat(fresh, "\n"),
				Type = "Warning",
				Duration = 6,
			})
		end
	end)
end

function Container:AddColorPicker(o)
	o = o or {}
	local color = o.Default or Color3.fromRGB(255, 255, 255)
	local h, s, v = color:ToHSV()

	local root = holder(self, M.Row, o.Name)
	root.ClipsDescendants = true
	local head = new("TextButton", {
		Size = UDim2.new(1, 0, 0, M.Row),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = root,
	})
	caption(head, o.Name or "Color", { Size = UDim2.new(1, -40, 1, 0) })
	local held = X.tip(head, o.Tooltip)
	local swatch = new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -2, 0.5, 0),
		Size = UDim2.fromOffset(30, TOUCH and 20 or 13),
		BorderSizePixel = 0,
		Parent = head,
	})
	corner(swatch, 3)
	stroke(swatch)

	local sv = new("Frame", {
		Position = UDim2.fromOffset(1, M.Row + 6),
		Size = UDim2.new(1, -36, 0, 120),
		BorderSizePixel = 0,
		Parent = root,
	})
	corner(sv, 3)
	local white = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = sv,
	})
	corner(white, 3)
	new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local black = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Parent = sv,
	})
	corner(black, 3)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
	local svCursor = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = sv,
	})
	corner(svCursor, 5)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Parent = svCursor })

	local hueBar = new("Frame", {
		Position = UDim2.new(1, -28, 0, M.Row + 6),
		Size = UDim2.fromOffset(27, 120),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = root,
	})
	corner(hueBar, 3)
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
	end
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(keys), Parent = hueBar })
	local hueCursor = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 4, 0, 4),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = hueBar,
	})
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Parent = hueCursor })

	local function update(silent)
		color = Color3.fromHSV(h, s, v)
		swatch.BackgroundColor3 = color
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.fromScale(s, 1 - v)
		hueCursor.Position = UDim2.fromScale(0.5, h)
		if o.Flag then
			Lib.Flags[o.Flag] = color
		end
		if not silent then
			safe(o.Callback, color)
		end
	end
	update(true)
	alphaDrag(sv, function(ax, ay)
		s = ax
		v = 1 - ay
		update()
	end, pageOf(self))
	alphaDrag(hueBar, function(_, ay)
		h = math.clamp(ay, 0, 0.999)
		update()
	end, pageOf(self))

	local open = false
	head.Activated:Connect(function()
		if held() then
			return
		end
		open = not open
		tween(root, 0.22, { Size = UDim2.new(1, 0, 0, open and (M.Row + 130) or M.Row) })
	end)

	local obj = {}
	function obj:Set(c, silent)
		h, s, v = c:ToHSV()
		update(silent)
	end
	function obj:Get()
		return color
	end
	X.option(self, o, "color", obj)
	return obj
end

function Container:AddGraph(o)
	o = o or {}
	local height = o.Height or 110
	local maxPts = o.Points or 60
	local kind = o.Type or "Line" -- Line | Bar
	local fixedMin, fixedMax = o.Min, o.Max
	local suffix = o.Suffix or ""

	local r = rowFrame(self, height + 36, o.Name or "Graph")
	label(r, o.Name or "Graph", { Size = UDim2.new(0.6, -12, 0, 18), Position = UDim2.fromOffset(12, 6), TextSize = 12 })
	local valLbl = label(r, "--", {
		Size = UDim2.new(0.4, -12, 0, 18),
		Position = UDim2.new(0.6, 0, 0, 6),
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = FONT,
		TextSize = 12,
	}, "Accent")
	local canvas = new("Frame", {
		Position = UDim2.fromOffset(10, 28),
		Size = UDim2.new(1, -20, 0, height),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = r,
	}, { BackgroundColor3 = "Background" })
	corner(canvas, 3)
	stroke(canvas)
	for i = 1, 3 do
		new("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, i / 4, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 0.6,
			Parent = canvas,
		}, { BackgroundColor3 = "Stroke" })
	end
	local rangeHi = label(canvas, "", { Size = UDim2.fromOffset(60, 12), Position = UDim2.fromOffset(4, 2), TextSize = 9, Font = FONT }, "SubText")
	local rangeLo = label(canvas, "", { Size = UDim2.fromOffset(60, 12), Position = UDim2.new(0, 4, 1, -14), TextSize = 9, Font = FONT }, "SubText")

	local stats = label(canvas, "", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 2),
		Size = UDim2.new(1, -74, 0, 12),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextSize = 9,
		ZIndex = 4,
	}, "SubText")
	-- newest value: a dot with a soft halo
	local halo = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 0.7, BorderSizePixel = 0, Visible = false, ZIndex = 3, Parent = canvas })
	local dot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BorderSizePixel = 0, Visible = false, ZIndex = 4, Parent = canvas })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = halo })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
	-- hover or touch: a guide line with the value under the pointer
	local guide = new("Frame", { Size = UDim2.new(0, 1, 1, 0), BorderSizePixel = 0, BackgroundTransparency = 0.3, Visible = false, ZIndex = 3, Parent = canvas }, { BackgroundColor3 = "Text" })
	local readout = label(canvas, "", { Size = UDim2.fromOffset(64, 14), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3, Visible = false, ZIndex = 5 })

	local data, items, fills = {}, {}, {}
	local pointer = nil

	local function colorAt(t)
		if o.Color then
			return o.Color
		end
		if X.gradientMode() ~= "Off" then
			return X.gradientAt(t)
		end
		return TH().Accent
	end

	-- the shaded area under the line: one fading column per segment
	local function fill(i)
		local f = fills[i]
		if not f then
			f = new("Frame", { BorderSizePixel = 0, ZIndex = 1, Parent = canvas })
			new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.65, 1), Parent = f })
			fills[i] = f
		end
		return f
	end

	local function hideExtras()
		for _, f in ipairs(fills) do
			f.Visible = false
		end
		halo.Visible, dot.Visible, guide.Visible, readout.Visible = false, false, false, false
		stats.Text = ""
	end
	local function item(i)
		local it = items[i]
		if not it then
			it = new("Frame", {
				BorderSizePixel = 0,
				AnchorPoint = (kind == "Bar") and Vector2.new(0, 1) or Vector2.new(0.5, 0.5),
				ZIndex = 2,
				Parent = canvas,
			})
			if o.Color then
				it.BackgroundColor3 = o.Color
			else
				bind(it, "BackgroundColor3", "Accent")
			end
			if kind == "Bar" then
				it.BackgroundTransparency = 0.15
				corner(it, 2)
			else
				new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = it })
			end
			items[i] = it
		end
		return it
	end

	local function render()
		local n = #data
		local w, hgt = canvas.AbsoluteSize.X, canvas.AbsoluteSize.Y
		if n == 0 or w <= 0 or hgt <= 0 then
			return
		end
		local lo, hi = fixedMin, fixedMax
		if lo == nil or hi == nil then
			local mn, mx = math.huge, -math.huge
			for _, x in ipairs(data) do
				mn = math.min(mn, x)
				mx = math.max(mx, x)
			end
			if mx - mn < 1e-6 then
				mx = mn + 1
			end
			local padv = (mx - mn) * 0.1
			lo = fixedMin or (mn - padv)
			hi = fixedMax or (mx + padv)
		end
		if hi - lo < 1e-6 then
			hi = lo + 1
		end
		rangeHi.Text = string.format("%.0f", hi)
		rangeLo.Text = string.format("%.0f", lo)
		local function yOf(x)
			return hgt - math.clamp((x - lo) / (hi - lo), 0, 1) * hgt
		end
		local offset = maxPts - n
		local sum, low, high = 0, math.huge, -math.huge
		for _, v in ipairs(data) do
			sum, low, high = sum + v, math.min(low, v), math.max(high, v)
		end
		stats.Text = string.format("min %.0f   avg %.0f   max %.0f", low, sum / n, high)
		if kind == "Bar" then
			local slot = w / maxPts
			local bw = math.max(1, slot - 1)
			for i = 1, n do
				local it = item(i)
				local top = yOf(data[i])
				it.Visible = true
				it.Size = UDim2.fromOffset(bw, hgt - top)
				it.BackgroundColor3 = colorAt(i / n)
				it.Position = UDim2.fromOffset((offset + i - 1) * slot, hgt)
			end
			for i = n + 1, #items do
				items[i].Visible = false
			end
		else
			local step = w / (maxPts - 1)
			for i = 1, n - 1 do
				local x1, y1 = (offset + i - 1) * step, yOf(data[i])
				local x2, y2 = (offset + i) * step, yOf(data[i + 1])
				local dx, dy = x2 - x1, y2 - y1
				local it = item(i)
				it.Visible = true
				it.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 1, 2)
				it.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
				it.Rotation = math.deg(math.atan2(dy, dx))
				it.BackgroundColor3 = colorAt(i / n)
				local f = fill(i)
				f.Visible = true
				f.BackgroundColor3 = it.BackgroundColor3
				f.Position = UDim2.fromOffset(x1, (y1 + y2) / 2)
				f.Size = UDim2.fromOffset(math.max(dx, 1), hgt - (y1 + y2) / 2)
			end
			for i = math.max(n, 1), #fills do
				fills[i].Visible = false
			end
			local last = UDim2.fromOffset((offset + n - 1) * step - 2, yOf(data[n]))
			dot.Position, halo.Position = last, last
			dot.BackgroundColor3, halo.BackgroundColor3 = colorAt(1), colorAt(1)
			dot.Visible, halo.Visible = true, true
			for i = math.max(n, 1), #items do
				items[i].Visible = false
			end
		end
		if pointer then
			local slot = (kind == "Bar") and (w / maxPts) or (w / (maxPts - 1))
			local i = math.clamp(math.floor(pointer / slot - offset) + 1, 1, n)
			local x = (offset + i - 1) * slot + ((kind == "Bar") and slot / 2 or 0)
			guide.Position = UDim2.fromOffset(x, 0)
			readout.Position = UDim2.fromOffset(math.clamp(x - 32, 0, math.max(w - 64, 0)), hgt / 2 - 7)
			readout.Text = string.format("%.1f", data[i]) .. suffix
			guide.Visible, readout.Visible = true, true
		else
			guide.Visible, readout.Visible = false, false
		end
	end
	canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(render)
	local function point(input)
		local kindOf = input.UserInputType
		if kindOf == Enum.UserInputType.MouseMovement or kindOf == Enum.UserInputType.Touch then
			pointer = input.Position.X - canvas.AbsolutePosition.X
			render()
		end
	end
	canvas.InputBegan:Connect(point)
	canvas.InputChanged:Connect(point)
	canvas.InputEnded:Connect(function(input)
		local kindOf = input.UserInputType
		if kindOf == Enum.UserInputType.MouseMovement or kindOf == Enum.UserInputType.Touch then
			pointer = nil
			render()
		end
	end)

	local obj = {}
	function obj:Push(x)
		table.insert(data, x)
		if #data > maxPts then
			table.remove(data, 1)
		end
		valLbl.Text = string.format("%.1f", x) .. suffix
		render()
	end
	function obj:SetData(t)
		data = {}
		for _, x in ipairs(t or {}) do
			table.insert(data, x)
		end
		while #data > maxPts do
			table.remove(data, 1)
		end
		for _, it in ipairs(items) do
			it.Visible = false
		end
		hideExtras()
		if #data > 0 then
			valLbl.Text = string.format("%.1f", data[#data]) .. suffix
		end
		render()
	end
	function obj:Clear()
		data = {}
		for _, it in ipairs(items) do
			it.Visible = false
		end
		hideExtras()
		valLbl.Text = "--"
	end
	return obj
end

-- body parts used to frame the camera (accessories are ignored on purpose,
-- so a huge hat or wing never pushes the camera away)
local BODY_PARTS = {
	Head = true, UpperTorso = true, LowerTorso = true,
	LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
	RightUpperArm = true, RightLowerArm = true, RightHand = true,
	LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
	RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
	Torso = true, ["Left Arm"] = true, ["Right Arm"] = true,
	["Left Leg"] = true, ["Right Leg"] = true,
}

local function removeClutter(model)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Tool") or d:IsA("LuaSourceContainer") or d:IsA("BillboardGui")
			or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("Highlight") then
			d:Destroy()
		end
	end
end

local function bodyBounds(model)
	local mn = Vector3.new(math.huge, math.huge, math.huge)
	local mx = Vector3.new(-math.huge, -math.huge, -math.huge)
	local found = false
	for _, d in ipairs(model:GetChildren()) do
		if d:IsA("BasePart") and BODY_PARTS[d.Name] then
			found = true
			local cf, half = d.CFrame, d.Size / 2
			for x = -1, 1, 2 do
				for y = -1, 1, 2 do
					for z = -1, 1, 2 do
						local p = cf:PointToWorldSpace(Vector3.new(half.X * x, half.Y * y, half.Z * z))
						mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
						mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
					end
				end
			end
		end
	end
	if not found then
		local cf, size = model:GetBoundingBox()
		return cf.Position, size
	end
	return (mn + mx) / 2, mx - mn
end

function Container:AddAvatar(o)
	o = o or {}
	local height = o.Height or 240
	local win = self.Window
	local tab = self.Tab
	local useCharacter = o.UseCharacter == true
	local showAccessories = o.Accessories ~= false

	local r = new("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(self),
		Parent = self.Frame,
	}, { BackgroundColor3 = "SurfaceAlt" })
	corner(r)
	stroke(r)
	register(self, r, "avatar")
	local vp = new("ViewportFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, -34),
		Ambient = Color3.fromRGB(170, 170, 185),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-0.5, -1, -0.8),
		Parent = r,
	})
	local cam = Instance.new("Camera")
	cam.FieldOfView = 32
	cam.Parent = vp
	vp.CurrentCamera = cam
	-- accessory welds and body scale only resolve when the rig goes through a
	-- physics step, so the rig lives inside a WorldModel
	local world = Instance.new("WorldModel")
	world.Parent = vp

	local status = label(r, "loading avatar...", {
		Size = UDim2.new(1, 0, 1, -34),
		Font = FONT,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, "SubText")
	local nameLbl = label(r, "", {
		Size = UDim2.new(0.6, -12, 0, 18),
		Position = UDim2.new(0, 12, 1, -28),
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	label(r, TOUCH and "swipe / pinch" or "drag / scroll", {
		Size = UDim2.new(0.4, -10, 0, 18),
		Position = UDim2.new(0.6, 0, 1, -28),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = FONT,
		TextSize = 10,
	}, "SubText")

	local caption = ""
	local function privacy(on)
		if on then
			vp.Visible = false
			nameLbl.Text = ""
			status.Visible = true
			status.Text = "hidden in streamer mode"
		elseif status.Text == "hidden in streamer mode" then
			status.Visible = caption == ""
			status.Text = "loading avatar..."
			vp.Visible = caption ~= ""
			nameLbl.Text = caption
		end
	end

	local model, accessories = nil, {}
	local center, size = Vector3.new(), Vector3.new(4, 6, 2)
	local yaw, dist, zoom = math.pi, 10, 1
	local auto = o.AutoRotate ~= false
	local speed = o.Speed or 0.7
	local token = 0
	local currentWho = nil

	local function placeCamera()
		if not model then
			return
		end
		local pos = center + Vector3.new(math.sin(yaw) * dist * zoom, size.Y * 0.04, math.cos(yaw) * dist * zoom)
		cam.CFrame = CFrame.lookAt(pos, center)
	end

	local function frameCamera()
		local fov = math.rad(cam.FieldOfView)
		local aspect = math.max(vp.AbsoluteSize.X, 1) / math.max(vp.AbsoluteSize.Y, 1)
		local wide = math.max(size.X, size.Z)
		local distH = (math.max(size.Y, 1) * 1.28 / 2) / math.tan(fov / 2)
		local distW = (wide * 1.3 / 2) / (math.tan(fov / 2) * aspect)
		dist = math.max(distH, distW) + wide / 2
	end

	local function clearModel()
		if model then
			model:Destroy()
		end
		model, accessories = nil, {}
	end

	local function applyAccessories()
		for _, acc in ipairs(accessories) do
			acc.Parent = showAccessories and model or nil
		end
	end

	local function cloneCharacter(userId)
		local owner = LocalPlayer
		if userId and userId ~= LocalPlayer.UserId then
			owner = Players:GetPlayerByUserId(userId)
		end
		local ch = owner and owner.Character
		if not ch or not ch:FindFirstChild("HumanoidRootPart") then
			return nil
		end
		local was = ch.Archivable
		ch.Archivable = true
		local ok, c = pcall(function()
			return ch:Clone()
		end)
		ch.Archivable = was
		return ok and c or nil
	end

	local function buildFromDescription(userId)
		local okD, desc = pcall(function()
			return Players:GetHumanoidDescriptionFromUserId(userId)
		end)
		if not (okD and desc) then
			return nil
		end
		local okM, built = pcall(function()
			return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
		end)
		return okM and built or nil
	end

	local function load(who)
		token = token + 1
		local my = token
		currentWho = who
		status.Visible = true
		status.Text = "loading avatar..."
		nameLbl.Text = ""
		caption = ""
		vp.Visible = false
		clearModel()
		task.spawn(function()
			local userId = who
			if type(userId) == "string" then
				local ok, id = pcall(function()
					return Players:GetUserIdFromNameAsync(who)
				end)
				userId = ok and id or nil
			end
			if not userId then
				if my == token then
					status.Text = "user not found"
				end
				return
			end
			if userId == LocalPlayer.UserId then
				caption = LocalPlayer.DisplayName .. "  (@" .. LocalPlayer.Name .. ")"
			else
				local okN, uname = pcall(function()
					return Players:GetNameFromUserIdAsync(userId)
				end)
				caption = okN and ("@" .. uname) or tostring(userId)
			end

			local own = userId == LocalPlayer.UserId
			local m = nil
			-- optional: clone your in-game character (only if UseCharacter = true)
			if useCharacter then
				m = cloneCharacter(userId) -- what that player is wearing right now
			end
			-- default for everyone: build the rig from the Roblox avatar description
			if not m then
				m = buildFromDescription(userId)
			end
			-- last resort for yourself: the in-game character
			if not m and own then
				m = cloneCharacter(userId)
			end
			if my ~= token or not r.Parent then
				if m then
					m:Destroy()
				end
				return
			end
			if not m then
				status.Text = "avatar unavailable"
				return
			end

			removeClutter(m)
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("Motor6D") then
					pcall(function()
						d.Transform = CFrame.new() -- neutral pose (no animation frame)
					end)
				end
			end
			local hrp = m:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.Anchored = true -- keeps the rig from falling while the joints settle
			end
			pcall(function()
				m:PivotTo(CFrame.new(0, 0, 0))
			end)
			m.Parent = world

			-- let accessory welds / scale resolve through physics
			for _ = 1, 2 do
				RunService.Heartbeat:Wait()
				pcall(function()
					world:StepPhysics(1 / 30, { m })
				end)
			end
			if my ~= token or not r.Parent then
				m:Destroy()
				return
			end

			-- freeze the final pose
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
				end
			end
			-- keep the Humanoid: shirts, pants and skin colors only render on a rig that has one
			local hum = m:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function()
					hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				end)
			end

			model = m
			accessories = {}
			for _, c in ipairs(m:GetChildren()) do
				if c:IsA("Accessory") then
					table.insert(accessories, c)
				end
			end
			applyAccessories()
			center, size = bodyBounds(m)
			frameCamera()
			status.Visible = false
			vp.Visible = true
			nameLbl.Text = caption
			placeCamera()
			if Lib.Streamer then
				privacy(true)
			end
		end)
	end
	load(o.Username or LocalPlayer.UserId)
	X.onStream(r, privacy)

	-- interaction: drag to rotate, scroll or pinch to zoom
	local hover, dragging = false, false
	if not TOUCH then
		r.MouseEnter:Connect(function()
			hover = true
			tab.Frame.ScrollingEnabled = false
		end)
		r.MouseLeave:Connect(function()
			hover = false
			tab.Frame.ScrollingEnabled = true
		end)
	end
	vp.InputBegan:Connect(function(input)
		if not isDown(input) then
			return
		end
		local start, lastX = input.Position, input.Position.X
		local decided = input.UserInputType ~= Enum.UserInputType.Touch
		local rejected = false
		dragging = true
		watchPointer(input, function(i)
			if rejected then
				return
			end
			if not decided then
				local d = i.Position - start
				if math.abs(d.X) < DRAG_SLOP and math.abs(d.Y) < DRAG_SLOP then
					return
				end
				decided = true
				if math.abs(d.Y) > math.abs(d.X) then
					rejected = true
					dragging = false
					return
				end
				tab.Frame.ScrollingEnabled = false
			end
			yaw = yaw - (i.Position.X - lastX) * 0.012
			lastX = i.Position.X
			placeCamera()
		end, function()
			dragging = false
			tab.Frame.ScrollingEnabled = true
		end)
	end)
	local pinchStart = 1
	win:_conn(UserInputService.TouchPinch, function(points, scaleFactor, _, pinchState)
		if not (win.Open and tab.Active and points[1]) then
			return
		end
		local p, origin, area = points[1], vp.AbsolutePosition, vp.AbsoluteSize
		if pinchState == Enum.UserInputState.Begin then
			local inside = p.X >= origin.X and p.X <= origin.X + area.X and p.Y >= origin.Y and p.Y <= origin.Y + area.Y
			pinchStart = inside and zoom or nil
		elseif pinchStart then
			zoom = math.clamp(pinchStart / math.max(scaleFactor, 0.01), 0.55, 1.6)
			placeCamera()
		end
	end)
	win:_conn(UserInputService.InputChanged, function(input)
		if hover and input.UserInputType == Enum.UserInputType.MouseWheel then
			zoom = math.clamp(zoom - input.Position.Z * 0.08, 0.55, 1.6)
			placeCamera()
		end
	end)
	win:_conn(RunService.RenderStepped, function(dt)
		if auto and not dragging and model and win.Open and tab.Active then
			yaw = yaw + dt * speed
			placeCamera()
		end
	end)

	local obj = {}
	function obj:SetUser(who)
		load(who)
	end
	function obj:SetAutoRotate(b)
		auto = b and true or false
	end
	function obj:SetSpeed(x)
		speed = x
	end
	function obj:SetAccessories(b)
		showAccessories = b and true or false
		applyAccessories()
	end
	-- true: your own avatar is cloned from your in-game character;
	-- false (default): built from your Roblox avatar, like any other user
	function obj:SetUseCharacter(b)
		useCharacter = b and true or false
		load(currentWho)
	end
	function obj:ResetView()
		yaw, zoom = math.pi, 1
		placeCamera()
	end
	return obj
end

---------------------------------------------------------------------------
-- WINDOW
---------------------------------------------------------------------------
local Window = {}
Window.__index = Window

function Window:_conn(signal, fn)
	local c = signal:Connect(fn)
	table.insert(self._conns, c)
	return c
end

-- small grey heading between tabs (side rail only)
function Window:AddCategory(name)
	self._navOrder = self._navOrder + 1
	local head = label(self.TabList, "   " .. string.upper(plain(name)), {
		Size = UDim2.new(1, 0, 0, 22),
		TextSize = 10,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		LayoutOrder = self._navOrder,
	}, "SubText")
	table.insert(self._categories, head)
	self:_relayout()
	return head
end

function Window:AddTab(name, icon)
	self._navOrder = self._navOrder + 1
	local btn = new("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		LayoutOrder = self._navOrder,
		Parent = self.TabList,
	}, { BackgroundColor3 = "Surface" })
	corner(btn, 5)
	local bar = new("Frame", { BorderSizePixel = 0, Parent = btn }, { BackgroundColor3 = "Accent" })
	icon = icon or TAB_ICONS[string.lower(plain(name))] or "list"
	local mark = iconImage(btn, icon, { Size = UDim2.fromOffset(17, 17) })
	local txt = label(btn, name or "Tab", {
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, false)

	local page = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = self.Content,
	}, { ScrollBarImageColor3 = "Accent" })
	new("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		Parent = page,
	})
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page })

	local tab = setmetatable({ Window = self, Frame = page, Button = btn, Name = name, Icon = icon, Active = false, _items = {} }, Container)
	tab.Tab = tab

	-- side rail (wide screens) or bottom navigation (narrow screens)
	function tab._layout(bottom)
		local left = bottom and 2 or 36
		if bottom then
			bar.Size = UDim2.new(1, 0, 0, 2)
			bar.Position = UDim2.new()
		else
			bar.Size = UDim2.new(0, 3, 1, -14)
			bar.Position = UDim2.fromOffset(0, 7)
		end
		mark.AnchorPoint = Vector2.new(bottom and 0.5 or 0, bottom and 0 or 0.5)
		mark.Position = bottom and UDim2.new(0.5, 0, 0, 5) or UDim2.new(0, 11, 0.5, 0)
		tab._textX, tab._isBottom = left, bottom
		txt.Position = UDim2.new(0, left + ((tab.Active and not bottom) and 3 or 0), 0, bottom and 21 or 0)
		txt.Size = UDim2.new(1, -(left + 2), 1, bottom and -21 or 0)
		txt.TextXAlignment = bottom and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
		local rail = self.Style == "Rail" and not bottom
		txt.Visible = not rail
		if rail then
			mark.AnchorPoint = Vector2.new(0.5, 0.5)
			mark.Position = UDim2.fromScale(0.5, 0.5)
		end
	end
	local function render(animate)
		local t = TH()
		apply(btn, animate, { BackgroundTransparency = tab.Active and 0 or 1, BackgroundColor3 = t.SurfaceAlt })
		apply(bar, animate, { BackgroundTransparency = tab.Active and 0 or 1 })
		apply(txt, animate, { TextColor3 = tab.Active and t.Text or t.SubText })
		apply(mark, animate, { ImageColor3 = tab.Active and t.Accent or t.SubText })
		if tab._textX then
			-- the active label slides a little to the right (side rail only)
			local x = tab._textX + ((tab.Active and not tab._isBottom) and 3 or 0)
			apply(txt, animate, { Position = UDim2.new(0, x, 0, txt.Position.Y.Offset) })
		end
	end
	tab._render = render
	-- the indicator arrives from the side of the tab that was open before
	function tab._slide(dir)
		if tab._isBottom then
			bar.Position = UDim2.fromOffset(dir * 40, 0)
			tween(bar, 0.32, { Position = UDim2.new() })
		else
			bar.Position = UDim2.fromOffset(0, 7 + dir * 26)
			tween(bar, 0.32, { Position = UDim2.fromOffset(0, 7) })
		end
	end
	hook(btn, render)
	btn.MouseEnter:Connect(function()
		if not tab.Active and not TOUCH then
			tween(btn, 0.12, { BackgroundTransparency = 0.6 })
		end
	end)
	btn.MouseLeave:Connect(function()
		if not tab.Active then
			tween(btn, 0.12, { BackgroundTransparency = 1 })
		end
	end)
	btn.Activated:Connect(function()
		self:SelectTab(tab)
	end)

	table.insert(self.Tabs, tab)
	self:_relayout()
	if #self.Tabs == 1 then
		self:SelectTab(tab, true)
	end
	return tab
end

function Window:SelectTab(tab, instant)
	X.hideTip()
	self:ClosePopup()
	if not instant and self.Search and self.Search.Text ~= "" then
		self.Search.Text = ""
		self:_closeResults()
	end
	local from = self.CurrentTab and table.find(self.Tabs, self.CurrentTab)
	local to = table.find(self.Tabs, tab)
	for _, t in ipairs(self.Tabs) do
		if t ~= tab and t.Active then
			t.Active = false
			t.Frame.Visible = false
			t._render(true)
		end
	end
	if tab.Active then
		return
	end
	tab.Active = true
	tab.Frame.Visible = true
	tab._render(not instant)
	if not instant and from and to then
		tab._slide(from < to and -1 or 1)
	end
	if not instant then
		tab.Frame.Position = UDim2.fromOffset(22, 0)
		tween(tab.Frame, 0.35, { Position = UDim2.fromOffset(0, 0) })
		if self._veil then
			self._veil(self.Content, 0.28)
		end
		X.cascade(self, tab)
	end
	self.CurrentTab = tab
	if self._onTab then
		self._onTab(tab)
	end
end

-- collapses or expands one element smoothly
local function reveal(item, show)
	if (item.Shown ~= false) == show then
		return
	end
	item.Shown = show
	item.Token = (item.Token or 0) + 1
	local mine, frame = item.Token, item.Frame
	if frame.AutomaticSize == Enum.AutomaticSize.Y then
		frame.Visible = show -- text blocks size themselves
		return
	end
	if not item.Full then
		item.Full = frame.Size
		item.Clip = frame.ClipsDescendants
	end
	local full = item.Full
	local flat = UDim2.new(full.X.Scale, full.X.Offset, 0, 0)
	frame.ClipsDescendants = true
	if show then
		frame.Size = flat
		frame.Visible = true
	end
	tween(frame, 0.28, { Size = show and full or flat })
	if frame:IsA("TextButton") then
		tween(frame, 0.2, { TextTransparency = show and 0 or 1 })
	end
	task.delay(0.28, function()
		if item.Token ~= mine then
			return
		end
		if show then
			frame.ClipsDescendants = item.Clip
			item.Full = nil
		else
			frame.Visible = false
		end
	end)
end

-- shows only the elements whose name (or group title) contains the text
function Window:Filter(text)
	text = string.lower(text or "")
	self._search = (self._search or 0) + 1
	local mine = self._search
	for _, tab in ipairs(self.Tabs) do
		local groups = {}
		for _, item in ipairs(tab._items) do
			if item.Nested then
				continue
			end
			local group = item.Group
			local hit = text == ""
				or string.find(item.Name, text, 1, true) ~= nil
				or (group ~= nil and string.find(group.Name, text, 1, true) ~= nil)
			reveal(item, hit)
			if group then
				groups[group] = groups[group] or hit
			end
		end
		for group, visible in pairs(groups) do
			if visible then
				group.Frame.Visible = true
			else
				task.delay(0.3, function()
					if self._search == mine then
						group.Frame.Visible = false
					end
				end)
			end
		end
	end
end

---------------------------------------------------------------------------
-- SEARCH: one result list for every tab; picking one jumps to the control
---------------------------------------------------------------------------
-- matches by control name first, then by section or tab name
function Window:FindFeatures(text)
	text = string.lower(text or "")
	local hits = {}
	if text == "" then
		return hits
	end
	for t, tab in ipairs(self.Tabs) do
		for i, item in ipairs(tab._items) do
			local at = string.find(item.Name, text, 1, true)
			local rank = at and (at == 1 and 1 or 2)
			if not rank and item.Group and string.find(item.Group.Name, text, 1, true) then
				rank = 3
			end
			if not rank and string.find(string.lower(plain(tab.Name)), text, 1, true) then
				rank = 4
			end
			if rank and item.Label ~= "" then
				table.insert(hits, { Tab = tab, Item = item, Rank = rank, Order = t * 10000 + i })
			end
		end
	end
	table.sort(hits, function(a, b)
		if a.Rank ~= b.Rank then
			return a.Rank < b.Rank
		end
		return a.Order < b.Order
	end)
	return hits
end

function Window:JumpTo(hit)
	self.Search.Text = ""
	self:_closeResults()
	self:SelectTab(hit.Tab)
	if hit.Item.Sub then
		hit.Item.Sub:Select()
	end
	local frame, page = hit.Item.Frame, hit.Tab.Frame
	if hit.Item.Gate and not hit.Item.Gate.Open() then
		frame = hit.Item.Gate.Row -- hidden option: point at the switch that shows it
	end
	-- a moment for the page to be laid out before measuring
	task.delay(0.08, function()
		if not frame.Parent then
			return
		end
		local y = frame.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
		tween(page, 0.3, { CanvasPosition = Vector2.new(0, math.max(y - 24, 0)) })
		if hit.Item.Open then
			task.delay(0.32, hit.Item.Open)
		end
		if frame:FindFirstChildOfClass("UIListLayout") then
			return
		end
		local glow = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = TH().Accent,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = frame,
		})
		corner(glow)
		tween(glow, 1.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
		task.delay(1.2, function()
			glow:Destroy()
		end)
	end)
end

function Window:_closeResults()
	self._hits = nil
	if self._results then
		self._results.Visible = false
	end
end

function Window:ShowResults(text)
	local hits = self:FindFeatures(text)
	if (text or "") == "" then
		self:_closeResults()
		return
	end
	X.hideTip()
	local panel = self._results
	if not panel then
		panel = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(),
			ZIndex = 20,
			Active = true,
			Parent = self.Content,
		}, { BackgroundColor3 = "Background", ScrollBarImageColor3 = "Accent" })
		self._results, self._resultRows = panel, {}
	end
	for _, row in ipairs(self._resultRows) do
		row:Destroy()
	end
	self._resultRows = {}
	local appearing = not panel.Visible or self._hits == nil
	self._hits = hits
	panel.Visible = true
	panel.CanvasPosition = Vector2.new(0, 0)

	local head = label(panel, #hits == 0 and "Nothing found" or (#hits .. (#hits == 1 and " result" or " results") .. " in all tabs"), {
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(1, -28, 0, 20),
		TextSize = 13,
	}, "SubText")
	table.insert(self._resultRows, head)

	local ROW = TOUCH and 48 or 44
	for i = 1, math.min(#hits, 60) do
		local hit = hits[i]
		local at = UDim2.fromOffset(10, 30 + (i - 1) * (ROW + 6))
		local row = new("TextButton", {
			Position = at,
			Size = UDim2.new(1, -20, 0, ROW),
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Parent = panel,
		}, { BackgroundColor3 = "Surface" })
		corner(row, 7)
		local edge = stroke(row)
		hoverRow(row)
		X.fx(row, edge)
		local icon = iconImage(row, hit.Tab.Icon, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
		})
		bind(icon, "ImageColor3", "Accent")
		label(row, hit.Item.Label, {
			Position = UDim2.fromOffset(40, 5),
			Size = UDim2.new(1, -52, 0, 18),
			TextSize = 14,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local path = hit.Tab.Name
		if hit.Item.Group and hit.Item.Group.Title then
			path = path .. "  >  " .. hit.Item.Group.Title
		end
		label(row, path, {
			Position = UDim2.fromOffset(40, ROW - 20),
			Size = UDim2.new(1, -52, 0, 15),
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, "SubText")
		row.Activated:Connect(function()
			self:JumpTo(hit)
		end)
		-- rows slide in one after the other when the list opens
		if appearing and i <= 8 then
			row.Position = UDim2.fromOffset(28, 30 + (i - 1) * (ROW + 6))
			task.delay((i - 1) * 0.03, function()
				if row.Parent then
					tween(row, 0.22, { Position = at })
				end
			end)
		end
		table.insert(self._resultRows, row)
	end
	panel.CanvasSize = UDim2.fromOffset(0, 36 + math.min(#hits, 60) * (ROW + 6))
end

---------------------------------------------------------------------------
-- CUSTOM CURSOR (mouse only): a dot with a ring that trails it
-- Shown only over the menu; the game's cursor comes back everywhere else.
---------------------------------------------------------------------------
-- gives the system cursor back exactly as it was
function Window:_releaseCursor()
	if self._iconBefore ~= nil then
		UserInputService.MouseIconEnabled = self._iconBefore
		self._iconBefore = nil
	end
	if self._cursor then
		self._cursor.Gui.Enabled = false
		self._cursor.At = nil
	end
end

local function buildCursor()
	local gui = makeGui("Cursor", 4000)
	local ring = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ring })
	local edge = new("UIStroke", { Thickness = 1.5, Transparency = 0.15, Parent = ring })
	tinted(edge, "Color", "Accent")
	local dot = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(5, 5),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = gui,
	})
	tinted(dot, "BackgroundColor3", "Accent")
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
	new("UIStroke", { Thickness = 1, Color = Color3.new(0, 0, 0), Transparency = 0.4, Parent = dot })
	return { Gui = gui, Ring = ring, Dot = dot, Mode = "idle" }
end

local function overMenu(win, point)
	if win._dialog then
		return true
	end
	if not (win.Open and win.Main.Visible) then
		return false
	end
	local at, size = win.Main.AbsolutePosition, win.Main.AbsoluteSize
	return point.X >= at.X and point.X <= at.X + size.X and point.Y >= at.Y and point.Y <= at.Y + size.Y
end

-- what is under the mouse decides the shape
local function cursorMode(point)
	if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
		return "press"
	end
	local ok, list = pcall(function()
		return LocalPlayer:WaitForChild("PlayerGui"):GetGuiObjectsAtPosition(point.X, point.Y)
	end)
	for _, obj in ipairs(ok and list or {}) do
		if obj.ClassName == "TextBox" then
			return "text"
		elseif obj.ClassName == "TextButton" or obj.ClassName == "ImageButton" then
			return "hover"
		end
	end
	return "idle"
end

local SHAPES = {
	idle = { ring = 22, dot = Vector2.new(5, 5) },
	hover = { ring = 32, dot = Vector2.new(4, 4) },
	press = { ring = 15, dot = Vector2.new(8, 8) },
	text = { ring = 0, dot = Vector2.new(2, 18) },
}

function Window:_stepCursor(dt)
	local point = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
	if not overMenu(self, point) then
		self:_releaseCursor()
		return
	end
	local c = self._cursor
	if not (c and c.Gui.Parent) then
		c = buildCursor()
		self._cursor = c
	end
	if self._iconBefore == nil then
		self._iconBefore = UserInputService.MouseIconEnabled
	end
	UserInputService.MouseIconEnabled = false
	c.Gui.Enabled = true
	-- the dot is exact, the ring catches up
	local from = c.At or point
	c.At = from:Lerp(point, math.min(1, dt * 22))
	c.Dot.Position = UDim2.fromOffset(point.X, point.Y)
	c.Ring.Position = UDim2.fromOffset(c.At.X, c.At.Y)
	local mode = cursorMode(point)
	if mode ~= c.Mode then
		c.Mode = mode
		local shape = SHAPES[mode]
		tween(c.Ring, 0.16, { Size = UDim2.fromOffset(shape.ring, shape.ring) })
		tween(c.Dot, 0.16, { Size = UDim2.fromOffset(shape.dot.X, shape.dot.Y) })
		c.Ring.Visible = shape.ring > 0
	end
end

-- no effect on touch devices or without a mouse
function Window:SetCursor(v)
	self.CursorEnabled = v == true
	if self._cursorLoop then
		self._cursorLoop:Disconnect()
		self._cursorLoop = nil
	end
	if not self.CursorEnabled or TOUCH or not UserInputService.MouseEnabled then
		self:_releaseCursor()
		return
	end
	self._cursorLoop = RunService.RenderStepped:Connect(function(dt)
		self:_stepCursor(dt)
	end)
end

---------------------------------------------------------------------------
-- CONFIRM DIALOG
--   Window:Confirm({ Title, Text, ConfirmText, CancelText, Danger,
--                    Callback, OnCancel })
---------------------------------------------------------------------------
function Window:CloseDialog()
	if self._dialog then
		self._dialog:Destroy()
		self._dialog = nil
	end
end

function Window:Confirm(o)
	o = o or {}
	self:CloseDialog()
	X.hideTip()
	local gui = makeGui("Dialog", 1500, true)
	self._dialog = gui

	-- the dimmer swallows clicks, so nothing behind it can be pressed
	local dim = new("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = gui,
	})
	tween(dim, 0.2, { BackgroundTransparency = 0.45 })

	local text = tostring(o.Text or "")
	local width = math.min(330, math.max(gui.AbsoluteSize.X - 24, 240))
	if gui.AbsoluteSize.X <= 0 then
		width = 330
	end
	local bounds = TextService:GetTextSize(plain(text), 15, FONT, Vector2.new(width - 36, 1000))
	local textH = math.max(bounds.Y, 16)
	local height = 108 + textH

	local holder_ = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(width, height),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local pop = new("UIScale", { Scale = 0.86, Parent = holder_ })
	tween(pop, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	X.shadow(holder_, 10)
	local card = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		Active = true,
		Parent = holder_,
	}, { BackgroundColor3 = "Surface" })
	new("UICorner", { CornerRadius = UDim.new(0, 10), Parent = card })
	stroke(card)
	makeBar(card, UDim2.new(1, -28, 0, 2), false, o.Danger and "Error" or "Accent").Position = UDim2.fromOffset(14, 0)

	label(card, o.Title or "Are you sure?", {
		Position = UDim2.fromOffset(18, 14),
		Size = UDim2.new(1, -36, 0, 20),
		Font = FONT_BOLD,
		TextSize = 17,
	})
	label(card, text, {
		Position = UDim2.fromOffset(18, 40),
		Size = UDim2.new(1, -36, 0, textH),
		TextSize = 14,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, "SubText")

	local done = false
	local function finish(callback)
		if done then
			return
		end
		done = true
		if self._dialog == gui then
			self._dialog = nil
		end
		gui:Destroy()
		safe(callback)
	end
	local function choice(caption_, x, filled, callback)
		local b = new("TextButton", {
			Position = UDim2.new(x, x == 0 and 18 or 4, 1, -48),
			Size = UDim2.new(0.5, -22, 0, 34),
			Text = caption_,
			Font = FONT_BOLD,
			TextSize = 15,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Parent = card,
		}, filled and { BackgroundColor3 = o.Danger and "Error" or "Accent", TextColor3 = "OnAccent" }
			or { BackgroundColor3 = "SurfaceAlt", TextColor3 = "Text" })
		corner(b, 7)
		local edge = stroke(b)
		X.fx(b, edge)
		b.Activated:Connect(function()
			finish(callback)
		end)
		return b
	end
	choice(o.CancelText or "Cancel", 0, false, o.OnCancel)
	choice(o.ConfirmText or "Confirm", 0.5, true, o.Callback)
	-- tapping outside is the same as cancel
	dim.Activated:Connect(function()
		finish(o.OnCancel)
	end)
	return gui
end

function Window:Toggle(state)
	if state == nil then
		state = not self.Open
	end
	if state == self.Open then
		return
	end
	self.Open = state
	if state and X.arrange then
		X.arrange.Finish()
	end
	X.hideTip()
	self:ClosePopup()
	self:_applyBlur()
	Lib:PlaySound(state and "Open" or "Close")
	self:CloseDialog()
	if self._onToggle then
		self._onToggle(state)
	end
	local target = self._targetScale()
	self.Scale.Scale = target
	if state then
		self.Main.Visible = true
		self:_unfold()
		task.delay(0.9, function()
			self:_maybeTour()
		end)
	else
		self:EndTour()
		self:_fold()
	end
end

-- shows a window created with Hidden = true, without the opening animation
function Window:Reveal()
	if self.Open then
		return
	end
	self.Open = true
	self._anim = (self._anim or 0) + 1
	local size = self._fullSize()
	self.Main.Size = UDim2.fromOffset(size.X, size.Y)
	self.Scale.Scale = self._targetScale()
	self.Main.Visible = true
	self:_applyBlur()
	task.delay(0.8, function()
		self:_maybeTour()
	end)
end

-- open: a gold line stretches sideways, then unrolls downward
function Window:_unfold()
	if self:_canShatter() then
		return self:_shatter(true)
	end
	self:_clearShards()
	self._anim = (self._anim or 0) + 1
	local mine = self._anim
	local main = self.Main
	local size = self._fullSize()
	main.Size = UDim2.fromOffset(size.X * 0.15, 3)
	self._edge(1)
	tween(main, 0.22, { Size = UDim2.fromOffset(size.X, 3) })
	task.delay(0.2, function()
		if self._anim == mine and main.Parent then
			local full = self._fullSize()
			tween(main, 0.45, { Size = UDim2.fromOffset(full.X, full.Y) }, Enum.EasingStyle.Back)
			self._veil(self._clip, 0.55)
			self._edge(0)
		end
	end)
end

-- close: rolls up to the line, then the line collapses
function Window:_fold()
	if self:_canShatter() then
		return self:_shatter(false)
	end
	self:_clearShards()
	self._anim = (self._anim or 0) + 1
	local mine = self._anim
	local main = self.Main
	local width = self._fullSize().X
	self._edge(1)
	tween(main, 0.24, { Size = UDim2.fromOffset(width, 3) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	task.delay(0.24, function()
		if self._anim ~= mine or not main.Parent then
			return
		end
		tween(main, 0.18, { Size = UDim2.fromOffset(0, 3) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.18, function()
			if self._anim == mine and main.Parent then
				main.Visible = false
			end
		end)
	end)
end

function Window:SetScale(n)
	self.UserScale = n
	self:_relayout()
	tween(self.Scale, 0.15, { Scale = self._targetScale() })
end

function Window:Notify(o)
	return Lib:Notify(o)
end

function Window:Destroy()
	self:EndTour()
	self:SetDangerTheme(false)
	self:SetMascot(false)
	self:_clearShards()
	X.hideTip()
	self:CloseWheel(false)
	self:ClosePopup()
	self.BlurEnabled = false
	self:_applyBlur()
	self:SetCursor(false)
	self:CloseDialog()
	-- held and toggled binds are released so no feature stays stuck on
	for i = #X.binds, 1, -1 do
		if X.binds[i].Window == self then
			X.binds[i].Release()
			table.remove(X.binds, i)
		end
	end
	X.drawBinds()
	for i = #X.features, 1, -1 do
		if X.features[i].Window == self then
			table.remove(X.features, i)
		end
	end
	X.drawHud()
	for _, c in ipairs(self._conns) do
		c:Disconnect()
	end
	self._conns = {}
	if self.Gui then
		self.Gui:Destroy()
	end
	for i, w in ipairs(Lib.Windows) do
		if w == self then
			table.remove(Lib.Windows, i)
			break
		end
	end
end

-- id of a decal or image; "" or nil removes it. done(ok, message) is optional.
function Window:SetBackground(value, done)
	local text = tostring(value or "")
	self._bgRequest = (self._bgRequest or 0) + 1
	local mine = self._bgRequest
	if text == "" or text == "0" then
		self.Look.Image = ""
		self._background.Image = ""
		self._background.Visible = false
		X.paintPanels(self)
		if done then
			done(true, "Background removed.")
		end
		return
	end
	local previous = self.Look.Image
	self.Look.Image = text -- recorded now, so a config saved meanwhile has it
	task.spawn(function()
		local cache = self.Look.Resolved
		local address, kind
		if type(cache) == "table" and cache.id == text and type(cache.address) == "string" then
			address, kind = cache.address, cache.kind
		else
			address, kind = X.resolveImage(text)
			if address then
				self.Look.Resolved = { id = text, address = address, kind = kind }
			end
		end
		-- a newer request (or a closed menu) wins over this one
		if self._bgRequest ~= mine or not self._background.Parent then
			return
		end
		if not address then
			self.Look.Image = previous
			X.paintPanels(self)
			if done then
				done(false, kind)
			end
			return
		end
		self._background.Image = address
		self._background.ImageTransparency = 1
		self._background.Visible = true
		tween(self._background, 0.5, { ImageTransparency = 1 - self.Look.Visibility })
		X.paintPanels(self)
		if done then
			done(true, "Background loaded as " .. tostring(kind) .. ".")
		end
	end)
end

function Window:SetBackgroundVisibility(n)
	self.Look.Visibility = math.clamp(tonumber(n) or 0.45, 0.05, 1)
	self._background.ImageTransparency = 1 - self.Look.Visibility
end

function Window:SetPanelOpacity(n)
	self.Look.Panels = math.clamp(tonumber(n) or 0.75, 0.2, 1)
	X.paintPanels(self)
end

function Window:SetBackgroundFit(name)
	if not table.find(X.fits, name) then
		return
	end
	self.Look.Fit = name
	self._background.ScaleType = Enum.ScaleType[name]
	self._background.TileSize = UDim2.fromOffset(160, 160)
end

function Window:SetTitle(text)
	text = tostring(text or "")
	if plain(text) == text then
		text = string.sub(text, 1, 24) -- cutting a tagged title would break its tags
	end
	if text == "" then
		return
	end
	self.Look.Title = text
	self._brand.Text = text
	if Lib._wm then
		Lib._wm:SetTitle(text)
	end
end

function Window:ListConfigs()
	local dir, out = X.folder(self), {}
	local paths = {}
	if X.hasFiles() then
		local ok, list = pcall(listfiles, dir)
		if ok and type(list) == "table" then
			paths = list
		end
	else
		for path in pairs(X.memory) do
			table.insert(paths, path)
		end
	end
	for _, path in ipairs(paths) do
		local name = string.match(path, "([^/\\]+)%.json$")
		if name then
			table.insert(out, name)
		end
	end
	table.sort(out)
	return out
end

function Window:_saveConfig(name)
	name = X.clean(name)
	if name == "" then
		return false, "Type a config name first."
	end
	-- the font may have been changed from code, not from the menu
	self.Look.Font = Lib.FontName or self.Look.Font
	local data = { options = {}, ui = {
		theme = Lib.CurrentTheme,
		accent = Lib.AccentOverride and Lib.AccentOverride:ToHex() or false,
		rainbow = Lib.Rainbow,
		speed = Lib.RainbowSpeed,
		scale = self.UserScale,
		key = self.ToggleKey.Name,
		watermark = Lib._wm ~= nil and Lib._wm.Visible,
		binds = Lib.KeybindListVisible,
		hud = Lib.HUDVisible,
		hudPos = X.hudPos and { x = X.hudPos.x, y = X.hudPos.y } or false,
		hudFolded = X.hudCollapsed == true,
		pins = X.pins,
		look = self.Look,
		cursor = self.CursorEnabled,
		island = Lib.IslandEnabled == true,
		blur = self.BlurEnabled == true,
		sounds = Lib.SoundsEnabled ~= false,
		gradient = Lib.Gradient and { Lib.Gradient[1]:ToHex(), Lib.Gradient[2]:ToHex() } or false,
		gradientMode = Lib.GradientMode or false,
		gradientSpeed = Lib.GradientSpeed,
		compact = self.Compact == true,
		style = self.Style or "Default",
		borderLight = self.BorderLight == true,
		spotlight = self.Spotlight == true,
		constellation = self.Constellation == true,
		wave = self.Wave ~= false,
		crosshair = X.packCrosshair(),
		autoLite = self.AutoLite ~= false,
		wheel = self.WheelEnabled == true,
		streamer = Lib.Streamer == true,
		shatter = self.Shatter ~= false,
		mascot = self._pet ~= nil,
		danger = self.DangerTheme == true,
		wheelKey = self.WheelKey and self.WheelKey.Name or "Q",
		wheelPins = self.WheelPins or {},
		layout = X.layout or {},
		animations = self.Animations ~= false,
		size = self.BaseSize and { x = self.BaseSize.X, y = self.BaseSize.Y } or false,
	} }
	for _, opt in ipairs(self._options) do
		data.options[opt.Key] = X.encode(opt.Kind, opt.Obj)
	end
	local ok, json = pcall(HttpService.JSONEncode, HttpService, data)
	if not ok then
		return false, "Could not encode the config."
	end
	X.ensure(X.folder(self))
	if not X.write(X.folder(self) .. "/" .. name .. ".json", json) then
		return false, "Could not write the file."
	end
	return true, name
end

-- what is saved is what the user chose, not what lite mode switched off
function Window:SaveConfig(name)
	local lite = self._lite
	if lite then
		self:_leaveLite()
	end
	local ok, message = self:_saveConfig(name)
	if lite then
		self:_enterLite()
	end
	return ok, message
end

function X.same(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, v in pairs(a) do
		if not X.same(v, b[k]) then
			return false
		end
	end
	for k in pairs(b) do
		if a[k] == nil then
			return false
		end
	end
	return true
end

function Window:LoadConfig(name)
	name = X.clean(name)
	local raw = name ~= "" and X.read(X.folder(self) .. "/" .. name .. ".json")
	if not raw then
		return false, "Config not found."
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(data) ~= "table" or type(data.options) ~= "table" then
		return false, "The config file is damaged."
	end
	if self._loading then
		return false, "A config is already loading."
	end
	self._loading = true
	self:_leaveLite() -- the config decides; the monitor turns it on again if needed
	self._liteGrace = os.clock() + 5

	-- how long each step held the game, so a freeze can be traced to its cause
	local slowest, slowTime = nil, 0
	local function timed(what, fn, ...)
		local started = os.clock()
		-- spawned: a callback that waits or loops with task.wait cannot hold the rest
		task.spawn(safe, fn, ...)
		local took = os.clock() - started
		if took > slowTime then
			slowest, slowTime = what, took
		end
		if took > 0.5 then
			warn(string.format("[ZenWareUI] config load: '%s' froze the game for %.1fs", what, took))
		end
	end

	local ui = type(data.ui) == "table" and data.ui or {}
	if ui.theme and ui.theme ~= Lib.CurrentTheme then
		timed("theme", Lib.SetTheme, Lib, ui.theme, true)
	end
	if type(ui.accent) == "string" then
		safe(function()
			Lib:SetAccent(Color3.fromHex(ui.accent))
		end)
	end
	if type(ui.speed) == "number" then
		Lib:SetRainbow(ui.rainbow == true, ui.speed)
	end
	if type(ui.scale) == "number" then
		self:SetScale(math.clamp(ui.scale, 0.7, 1.3))
	end
	if type(ui.key) == "string" then
		safe(function()
			self.ToggleKey = Enum.KeyCode[ui.key]
		end)
	end
	if type(ui.watermark) == "boolean" and not TOUCH then
		Lib:SetWatermarkVisible(ui.watermark)
	end
	Lib:SetKeybindList(ui.binds == true)
	local function point(v)
		if type(v) == "table" and type(v.x) == "number" and type(v.y) == "number" then
			return { x = math.clamp(v.x, 0, 0.98), y = math.clamp(v.y, 0, 0.98) }
		end
		return nil
	end
	X.hudPos = point(ui.hudPos) or X.hudPos
	X.hudCollapsed = ui.hudFolded == true
	if type(ui.pins) == "table" then
		-- rebuilt from scratch so buttons move to the saved places
		for _, bubble in pairs(X.bubbles) do
			bubble.Frame:Destroy()
		end
		X.bubbles, X.pins = {}, {}
		for id, v in pairs(ui.pins) do
			X.pins[id] = point(v)
		end
	end
	X.placeDeck()
	if type(ui.cursor) == "boolean" then
		self:SetCursor(ui.cursor)
	end
	local look = ui.look
	if type(look) == "table" then
		timed("appearance", function()
			self:SetBackgroundVisibility(look.Visibility)
			self:SetPanelOpacity(look.Panels)
			self:SetBackgroundFit(look.Fit)
			if look.Font ~= (Lib.FontName or "Builder Sans") then
				Lib:SetFont(look.Font)
			end
			self.Look.Font = Lib.FontName or self.Look.Font
			self:SetTitle(look.Title)
			if type(look.Resolved) == "table" then
				self.Look.Resolved = look.Resolved
			end
			if look.Image ~= self.Look.Image then
				self:SetBackground(look.Image)
			end
		end)
	end
	if type(ui.hud) == "boolean" then
		timed("HUD", Lib.SetHUD, Lib, ui.hud)
	end
	timed("window extras", function()
		if type(ui.island) == "boolean" then
			Lib:SetIsland(ui.island)
		end
		if type(ui.blur) == "boolean" then
			self:SetBlur(ui.blur)
		end
		if type(ui.sounds) == "boolean" then
			Lib.SoundsEnabled = ui.sounds
		end
		Lib.GradientSpeed = tonumber(ui.gradientSpeed) or Lib.GradientSpeed
		if type(ui.gradient) == "table" then
			Lib.Gradient = { Color3.fromHex(ui.gradient[1]), Color3.fromHex(ui.gradient[2]) }
			Lib:SetGradientMode(ui.gradientMode or "Static")
		elseif ui.gradientMode then
			Lib.Gradient = nil
			Lib:SetGradientMode(ui.gradientMode)
		end
		if type(ui.autoLite) == "boolean" then
			self:SetAutoLite(ui.autoLite)
		end
		if type(ui.shatter) == "boolean" then
			self.Shatter = ui.shatter
		end
		if type(ui.mascot) == "boolean" then
			self:SetMascot(ui.mascot)
		end
		if type(ui.danger) == "boolean" then
			self:SetDangerTheme(ui.danger)
		end
		if type(ui.streamer) == "boolean" then
			Lib:SetStreamer(ui.streamer)
		end
		if type(ui.wheel) == "boolean" then
			self:SetQuickWheel(ui.wheel, ui.wheelKey and Enum.KeyCode[ui.wheelKey])
		end
		if type(ui.wheelPins) == "table" then
			self.WheelPins = ui.wheelPins
		end
		if type(ui.layout) == "table" then
			X.layout = ui.layout
			X.applyLayout()
		end
		if ui.style then
			self:SetStyle(ui.style)
		end
		if type(ui.borderLight) == "boolean" then
			self:SetBorderLight(ui.borderLight)
		end
		if type(ui.spotlight) == "boolean" then
			self:SetSpotlight(ui.spotlight)
		end
		if type(ui.constellation) == "boolean" then
			self:SetConstellation(ui.constellation)
		end
		if type(ui.wave) == "boolean" then
			self.Wave = ui.wave
		end
		if type(ui.crosshair) == "table" then
			X.unpackCrosshair(ui.crosshair)
		end
		if type(ui.compact) == "boolean" then
			self:SetCompact(ui.compact)
		end
		if type(ui.animations) == "boolean" then
			self.Animations = ui.animations
		end
		if type(ui.size) == "table" then
			self:SetSize(ui.size.x, ui.size.y)
		end
	end)
	-- one broken entry must not stop the others
	local applied = 0
	for _, opt in ipairs(self._options) do
		local v = data.options[opt.Key]
		-- unchanged values are skipped, so their callbacks do not run again
		if v ~= nil and not X.same(X.encode(opt.Kind, opt.Obj), v) then
			timed(opt.Key, X.decode, opt.Kind, opt.Obj, v)
			applied = applied + 1
			-- a few per frame keeps the game responsive
			if applied % 3 == 0 then
				task.wait()
				if not (self.Gui and self.Gui.Parent) then
					break
				end
			end
		end
	end
	if self._syncSettings and self.Gui and self.Gui.Parent then
		timed("settings controls", self._syncSettings)
	end
	self._loading = false
	self.LastLoad = { Applied = applied, Slowest = slowest, Seconds = slowTime }
	if slowTime > 1 then
		Lib:Notify({
			Title = "Slow config step",
			Content = string.format("%s took %.1fs", tostring(slowest), slowTime),
			Type = "Warning",
			Duration = 15,
		})
	end
	return true, name
end

function Window:DeleteConfig(name)
	name = X.clean(name)
	local path = X.folder(self) .. "/" .. name .. ".json"
	if name == "" or not X.read(path) then
		return false, "Config not found."
	end
	if X.hasFiles() then
		if type(delfile) ~= "function" or not pcall(delfile, path) then
			return false, "This executor cannot delete files."
		end
	else
		X.memory[path] = nil
	end
	if self:GetAutoLoad() == name then
		self:SetAutoLoad(nil)
	end
	return true, name
end

function Window:GetAutoLoad()
	local v = X.clean(X.read(X.folder(self) .. "/autoload.txt"))
	return v ~= "" and v or nil
end

function Window:SetAutoLoad(name)
	X.ensure(X.folder(self))
	return X.write(X.folder(self) .. "/autoload.txt", X.clean(name))
end

function Window:LoadAutoConfig()
	local name = self:GetAutoLoad()
	if not name then
		return false
	end
	local ok, msg = self:LoadConfig(name)
	Lib:Notify({ Title = "Config", Content = ok and ("Auto-loaded: " .. name) or msg, Type = ok and "Success" or "Error" })
	return ok
end

-- ready-made config tab. Add it after your other tabs: the auto-load runs
-- once the script has finished creating its controls.
function Window:AddConfigTab()
	local tab = self:AddTab("Configs", "save")
	local files = tab:AddSection("Profiles", "Left")
	local auto = tab:AddSection("Auto-load", "Right")
	local nameBox, list, autoLabel

	local function report(ok, msg, done)
		Lib:Notify({ Title = "Config", Content = ok and (done .. ": " .. msg) or msg, Type = ok and "Success" or "Error" })
	end
	local function refreshList(select)
		list:Refresh(self:ListConfigs())
		list:Set(select, true)
		local current = self:GetAutoLoad()
		autoLabel:Set(current and ("Current: " .. current) or "Current: none")
	end

	nameBox = files:AddTextbox({ Name = "Config name", Placeholder = "my config", NoSave = true })
	files:AddButton({
		Name = "Save",
		Tooltip = "Creates the config, or overwrites the selected one if the name is empty.",
		Callback = function()
			local name = nameBox:Get()
			if name == "" then
				name = list:Get()
			end
			local function save()
				local ok, msg = self:SaveConfig(name)
				report(ok, msg, "Saved")
				if ok then
					nameBox:Set("")
					refreshList(msg)
				end
			end
			if table.find(self:ListConfigs(), X.clean(name)) then
				self:Confirm({
					Title = "Overwrite config?",
					Text = "\"" .. X.clean(name) .. "\" already exists.",
					ConfirmText = "Overwrite",
					Callback = save,
				})
			else
				save()
			end
		end,
	})
	list = files:AddDropdown({ Name = "Saved configs", Options = self:ListConfigs(), NoSave = true })
	files:AddButton({
		Name = "Load",
		Callback = function()
			local ok, msg = self:LoadConfig(list:Get())
			report(ok, msg, "Loaded")
		end,
	})
	files:AddButton({
		Name = "Delete",
		Callback = function()
			local name = list:Get()
			if not name then
				report(false, "Select a config first.")
				return
			end
			self:Confirm({
				Title = "Delete config?",
				Text = "\"" .. name .. "\" will be removed for good.",
				ConfirmText = "Delete",
				Danger = true,
				Callback = function()
					local ok, msg = self:DeleteConfig(name)
					report(ok, msg, "Deleted")
					if ok then
						refreshList(nil)
					end
				end,
			})
		end,
	})

	autoLabel = auto:AddLabel("")
	auto:AddButton({
		Name = "Auto-load selected",
		Tooltip = "Loads this config every time the script starts.",
		Callback = function()
			local name = list:Get()
			if not name then
				report(false, "Select a config first.")
				return
			end
			self:SetAutoLoad(name)
			refreshList(name)
		end,
	})
	auto:AddButton({
		Name = "Disable auto-load",
		Callback = function()
			self:SetAutoLoad(nil)
			refreshList(list:Get())
		end,
	})
	if not X.hasFiles() then
		auto:AddLabel("No file access here: configs last only for this session.")
	end
	refreshList(nil)
	task.defer(function()
		if self.Gui and self.Gui.Parent then
			self:LoadAutoConfig()
		end
	end)
	return tab
end

-- ready-made settings tab (theme, accent, scale, key, watermark)
function Window:AddSettingsTab()
	local tab = self:AddTab("Settings", "settings")

	local look = tab:AddSection("Appearance", "Left")
	local accentPicker
	local themeList = look:AddDropdown({
		NoSave = true,
		Name = "Theme",
		Options = Lib.ThemeOrder,
		Default = Lib.CurrentTheme,
		Callback = function(v)
			self:ThemeWave(v, function()
				if X.onTheme then
					X.onTheme()
				end
				if accentPicker then
					accentPicker:Set(Lib:GetAccent(), true)
				end
			end)
		end,
	})
	accentPicker = look:AddColorPicker({
		NoSave = true,
		Name = "Accent color",
		Default = Lib:GetAccent(),
		Callback = function(c)
			Lib:SetAccent(c)
		end,
	})
	look:AddButton({
		Name = "Reset accent color",
		Callback = function()
			Lib:ResetAccent()
			accentPicker:Set(Lib:GetAccent(), true)
		end,
	})
	local rainbow = look:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Rainbow",
		Default = Lib.Rainbow,
		Callback = function(v)
			Lib:SetRainbow(v)
		end,
	})
	local speed = look:AddSlider({
		NoSave = true,
		Name = "Rainbow speed",
		Min = 0.05,
		Max = 1,
		Default = Lib.RainbowSpeed,
		Increment = 0.05,
		Callback = function(v)
			Lib.RainbowSpeed = v
		end,
	})

	local ui = tab:AddSection("Interface", "Right")
	local scaleSlider = ui:AddSlider({
		NoSave = true,
		Name = "UI scale",
		Min = 0.7,
		Max = 1.3,
		Default = self.UserScale,
		Increment = 0.05,
		Callback = function(v)
			self:SetScale(v)
		end,
	})
	local menuKey
	if UserInputService.KeyboardEnabled then
		menuKey = ui:AddKeybind({
			IsMenuKey = true,
			NoSave = true,
			Name = "Menu key",
			Default = self.ToggleKey,
			OnChange = function(k)
				if k then
					self.ToggleKey = k
				end
			end,
		})
	end
	local watermark = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Watermark",
		Default = Lib._wm ~= nil and Lib._wm.Visible,
		Callback = function(v)
			Lib:SetWatermarkVisible(v)
		end,
	})

	local bindList = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Keybind list",
		Tooltip = "Small draggable window with the binds that are active.",
		Default = Lib.KeybindListVisible,
		Callback = function(v)
			Lib:SetKeybindList(v)
		end,
	})
	local hudToggle = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Active features HUD",
		Tooltip = "Drag the header to move it. Drag a row out to make a floating button.",
		Default = Lib.HUDVisible,
		Callback = function(v)
			Lib:SetHUD(v)
		end,
	})
	ui:AddButton({
		Name = "Remove floating buttons",
		Callback = function()
			self:Confirm({
				Title = "Remove floating buttons?",
				Text = "You can pin them again from the HUD.",
				ConfirmText = "Remove",
				Callback = function()
					Lib:ClearPins()
				end,
			})
		end,
	})
	local custom = tab:AddSection("Customize", "Left")
	local titleBox = custom:AddTextbox({
		NoSave = true,
		Name = "Menu title",
		Default = self.Look.Title,
		Callback = function(text)
			self:SetTitle(text)
		end,
	})
	local lastImage = self.Look.Image
	local imageBox = custom:AddTextbox({
		NoSave = true,
		Name = "Background image (id)",
		Placeholder = "decal or image id",
		Tooltip = "Paste a decal or image id. Leave empty to remove the picture.",
		Callback = function(text)
			if text == lastImage then
				return
			end
			lastImage = text
			self:SetBackground(text, function(ok, message)
				Lib:Notify({ Title = "Background", Content = message, Type = ok and "Success" or "Error" })
			end)
		end,
	})
	local visibility = custom:AddSlider({
		NoSave = true,
		Name = "Image visibility",
		Min = 0.05,
		Max = 1,
		Default = self.Look.Visibility,
		Increment = 0.05,
		Callback = function(v)
			self:SetBackgroundVisibility(v)
		end,
	})
	local panels = custom:AddSlider({
		NoSave = true,
		Name = "Panel opacity",
		Min = 0.2,
		Max = 1,
		Default = self.Look.Panels,
		Increment = 0.05,
		Tooltip = "How solid the panels are over the background image.",
		Callback = function(v)
			self:SetPanelOpacity(v)
		end,
	})
	local fit = custom:AddDropdown({
		NoSave = true,
		Name = "Image fit",
		Options = X.fits,
		Default = self.Look.Fit,
		Callback = function(v)
			self:SetBackgroundFit(v)
		end,
	})
	local font = custom:AddDropdown({
		NoSave = true,
		Name = "Font",
		Options = X.fontOrder,
		Default = self.Look.Font,
		Callback = function(v)
			if Lib:SetFont(v) then
				self.Look.Font = v
			end
		end,
	})

	local cursorToggle
	if not TOUCH and UserInputService.MouseEnabled then
		cursorToggle = ui:AddToggle({
			NoSave = true,
			HUD = false,
			Name = "Custom cursor",
			Tooltip = "Replaces the mouse pointer while it is over the menu.",
			Default = self.CursorEnabled,
			Callback = function(v)
				self:SetCursor(v)
			end,
		})
	end
	local island = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Status island",
		Tooltip = "The pill at the top of the screen.",
		Default = Lib.IslandEnabled == true,
		Callback = function(v)
			Lib:SetIsland(v)
		end,
	})
	local glass = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Frosted glass",
		Tooltip = "Blurs the game while the menu is open. Costs some FPS.",
		Default = self.BlurEnabled == true,
		Callback = function(v)
			self:SetBlur(v)
		end,
	})
	local sounds = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Interface sounds",
		Default = Lib.SoundsEnabled ~= false,
		Callback = function(v)
			Lib.SoundsEnabled = v
		end,
	})
	local function pair()
		return Lib.Gradient or X.gradientPair() or { Lib:GetAccent(), Color3.fromRGB(150, 100, 255) }
	end
	local gradientMode = custom:AddDropdown({
		NoSave = true,
		Name = "Gradient",
		Options = Lib.GradientModes,
		Default = X.gradientMode(),
		Callback = function(v)
			Lib.Gradient = pair()
			Lib:SetGradientMode(v)
		end,
	})
	local gradientStart, gradientEnd
	gradientStart = custom:AddColorPicker({
		NoSave = true,
		Name = "Gradient color 1",
		Default = pair()[1],
		Callback = function(c)
			local mode = X.gradientMode()
			Lib:SetGradient(c, pair()[2], (mode == "Off" or mode == "Rainbow") and "Static" or mode)
			gradientMode:Set(X.gradientMode(), true)
		end,
	})
	gradientEnd = custom:AddColorPicker({
		NoSave = true,
		Name = "Gradient color 2",
		Default = pair()[2],
		Callback = function(c)
			local mode = X.gradientMode()
			Lib:SetGradient(pair()[1], c, (mode == "Off" or mode == "Rainbow") and "Static" or mode)
			gradientMode:Set(X.gradientMode(), true)
		end,
	})
	local gradientSpeed = custom:AddSlider({
		NoSave = true,
		Name = "Gradient speed",
		Min = 0.05,
		Max = 1.5,
		Increment = 0.05,
		Default = Lib.GradientSpeed,
		Callback = function(v)
			Lib.GradientSpeed = v
		end,
	})

	local compact = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Compact mode",
		Tooltip = "Tighter spacing, so more fits on screen.",
		Default = self.Compact == true,
		Callback = function(v)
			self:SetCompact(v)
		end,
	})
	local animations = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Tab animations",
		Default = self.Animations ~= false,
		Callback = function(v)
			self.Animations = v
		end,
	})

	ui:AddButton({
		Name = "Arrange screen",
		Callback = function()
			self:ArrangeScreen()
		end,
	})
	local lite = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Auto lite mode",
		Tooltip = "Turns heavy effects off if the FPS stays low.",
		Default = self.AutoLite ~= false,
		Callback = function(v)
			self:SetAutoLite(v)
		end,
	})

	local wheelOn = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Quick wheel",
		Tooltip = "Hold the key, point, release. Right click a toggle to choose what is on it.",
		Default = self.WheelEnabled == true,
		Callback = function(v)
			self:SetQuickWheel(v)
		end,
	})
	local wheelKey = ui:AddDropdown({
		NoSave = true,
		Name = "Wheel key",
		Options = { "Q", "V", "G", "X", "Z", "C", "LeftAlt" },
		Default = self.WheelKey and self.WheelKey.Name or "Q",
		Callback = function(v)
			self.WheelKey = Enum.KeyCode[v]
			X.queueKeyCheck(self)
		end,
	})

	local streamer = ui:AddToggle({
		NoSave = true,
		Name = "Streamer mode",
		Tooltip = "Hides names and avatars in the menu, watermark and target card.",
		Default = Lib.Streamer == true,
		Callback = function(v)
			Lib:SetStreamer(v)
		end,
	})
	self._settingsTab = tab
	local shatter = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Shatter open and close",
		Default = self.Shatter ~= false,
		Callback = function(v)
			self.Shatter = v
		end,
	})
	local mascot = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Mascot",
		Tooltip = "A little sprout that walks on top of the menu. Tap it.",
		Default = self._pet ~= nil,
		Callback = function(v)
			self:SetMascot(v)
		end,
	})
	local danger = ui:AddToggle({
		NoSave = true,
		HUD = false,
		Name = "Low health theme",
		Tooltip = "The whole UI turns red and pulses when your health is low.",
		Default = self.DangerTheme == true,
		Callback = function(v)
			self:SetDangerTheme(v)
		end,
	})
	ui:AddButton({
		Name = "Replay the tour",
		Callback = function()
			self:StartTour()
		end,
	})

	-- THEME EDITOR: live colors, saved as a new theme
	local editor = tab:AddSection("Theme editor", "Right")
	local parts = {
		{ "Background", "Background" }, { "Surface", "Panels" }, { "SurfaceAlt", "Controls" },
		{ "Stroke", "Borders" }, { "Accent", "Accent" }, { "Text", "Text" }, { "SubText", "Secondary text" },
	}
	local pickers = {}
	for _, part in ipairs(parts) do
		pickers[part[1]] = editor:AddColorPicker({
			NoSave = true,
			Name = part[2],
			Default = Lib.Active[part[1]],
			Callback = function(c)
				Lib:EditTheme(part[1], c)
			end,
		})
	end
	local function showColors()
		for key, picker in pairs(pickers) do
			picker:Set(Lib.Active[key], true)
		end
	end
	local themeName = editor:AddTextbox({ NoSave = true, Name = "Theme name", Placeholder = "My theme" })
	editor:AddButton({
		Name = "Save theme",
		Callback = function()
			local ok, message = self:SaveTheme(themeName:Get())
			if ok then
				themeList:Refresh(Lib.ThemeOrder)
				themeList:Set(message, true)
			end
			Lib:Notify({ Title = "Theme", Content = ok and (message .. " saved.") or message, Type = ok and "Success" or "Error" })
		end,
	})
	editor:AddButton({
		Name = "Discard changes",
		Callback = function()
			Lib:SetTheme(Lib.CurrentTheme)
			showColors()
		end,
	})
	editor:AddButton({
		Name = "Delete this theme",
		Callback = function()
			local name = Lib.CurrentTheme
			self:Confirm({
				Title = "Delete theme " .. name .. "?",
				Text = "Built-in themes cannot be deleted.",
				ConfirmText = "Delete",
				Danger = true,
				Callback = function()
					local ok, message = self:DeleteTheme(name)
					if ok then
						themeList:Refresh(Lib.ThemeOrder)
						themeList:Set(Lib.CurrentTheme, true)
						showColors()
					end
					Lib:Notify({ Title = "Theme", Content = message, Type = ok and "Success" or "Error" })
				end,
			})
		end,
	})
	X.onTheme = function()
		showColors()
		local colors = pair()
		gradientStart:Set(colors[1], true)
		gradientEnd:Set(colors[2], true)
		gradientMode:Set(X.gradientMode(), true)
	end

	local fx = tab:AddSection("Style and effects", "Left")
	local style = fx:AddDropdown({
		NoSave = true,
		Name = "Window style",
		Options = Lib.Styles,
		Default = self.Style or "Default",
		Callback = function(v)
			self:SetStyle(v)
		end,
	})
	local function switch(name, value, apply, tip)
		return fx:AddToggle({ NoSave = true, HUD = false, Name = name, Default = value, Tooltip = tip, Callback = apply })
	end
	local border = switch("Border light", self.BorderLight == true, function(v)
		self:SetBorderLight(v)
	end)
	local spot = switch("Spotlight", self.Spotlight == true, function(v)
		self:SetSpotlight(v)
	end, "A soft glow that follows the pointer. Costs a little FPS.")
	local stars = switch("Constellation", self.Constellation == true, function(v)
		self:SetConstellation(v)
	end, "Linked dots floating behind the menu. Costs some FPS.")
	local wave = switch("Toggle pulse", self.Wave ~= false, function(v)
		self.Wave = v
	end)
	fx:AddButton({
		Name = "Preview target card",
		Callback = function()
			local card = Lib:TargetHUD()
			card:Set({ Name = LocalPlayer.DisplayName, UserId = LocalPlayer.UserId, Health = 72, MaxHealth = 100, Distance = 24 })
			task.delay(6, function()
				card:Hide()
			end)
		end,
	})

	local sight = tab:AddSection("Crosshair", "Right")
	local box = holder(sight, 84)
	corner(box, 6)
	local stage = new("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ClipsDescendants = true, Parent = box }, { BackgroundColor3 = "Background" })
	corner(stage, 6)
	X.preview = X.drawCrosshair(stage)
	local function cross(key)
		return function(v)
			Lib:SetCrosshair({ [key] = v })
		end
	end
	local c = Lib.Crosshair
	local sightOn = sight:AddToggle({ NoSave = true, HUD = false, Name = "Show crosshair", Default = c.Enabled, Callback = cross("Enabled") })
	local sightDot = sight:AddToggle({ NoSave = true, HUD = false, Name = "Center dot", Default = c.Dot, Callback = cross("Dot") })
	local sightOutline = sight:AddToggle({ NoSave = true, HUD = false, Name = "Outline", Default = c.Outline, Callback = cross("Outline") })
	local sightSize = sight:AddSlider({ NoSave = true, Name = "Length", Min = 0, Max = 30, Default = c.Size, Callback = cross("Size") })
	local sightGap = sight:AddSlider({ NoSave = true, Name = "Gap", Min = 0, Max = 20, Default = c.Gap, Callback = cross("Gap") })
	local sightThick = sight:AddSlider({ NoSave = true, Name = "Thickness", Min = 1, Max = 8, Default = c.Thickness, Callback = cross("Thickness") })
	local sightColor = sight:AddColorPicker({ NoSave = true, Name = "Color", Default = c.Color, Callback = cross("Color") })
	local function showLook()
		style:Set(self.Style or "Default", true)
		border:Set(self.BorderLight == true, true)
		spot:Set(self.Spotlight == true, true)
		stars:Set(self.Constellation == true, true)
		wave:Set(self.Wave ~= false, true)
		local now = Lib.Crosshair
		sightOn:Set(now.Enabled, true)
		sightDot:Set(now.Dot, true)
		sightOutline:Set(now.Outline, true)
		sightSize:Set(now.Size, true)
		sightGap:Set(now.Gap, true)
		sightThick:Set(now.Thickness, true)
		sightColor:Set(now.Color, true)
	end

	-- shows the values a loaded config applied, without firing callbacks again
	self._syncSettings = function()
		lite:Set(self.AutoLite ~= false, true)
		wheelOn:Set(self.WheelEnabled == true, true)
		streamer:Set(Lib.Streamer == true, true)
		shatter:Set(self.Shatter ~= false, true)
		mascot:Set(self._pet ~= nil, true)
		danger:Set(self.DangerTheme == true, true)
		wheelKey:Set(self.WheelKey and self.WheelKey.Name or "Q", true)
		showLook()
		compact:Set(self.Compact == true, true)
		animations:Set(self.Animations ~= false, true)
		showColors()
		island:Set(Lib.IslandEnabled == true, true)
		glass:Set(self.BlurEnabled == true, true)
		sounds:Set(Lib.SoundsEnabled ~= false, true)
		gradientMode:Set(X.gradientMode(), true)
		gradientSpeed:Set(Lib.GradientSpeed, true)
		if Lib.Gradient then
			gradientStart:Set(Lib.Gradient[1], true)
			gradientEnd:Set(Lib.Gradient[2], true)
		end
		themeList:Set(Lib.CurrentTheme, true)
		accentPicker:Set(Lib:GetAccent(), true)
		rainbow:Set(Lib.Rainbow, true)
		speed:Set(Lib.RainbowSpeed, true)
		scaleSlider:Set(self.UserScale, true)
		if menuKey then
			menuKey:Set(self.ToggleKey)
		end
		watermark:Set(Lib._wm ~= nil and Lib._wm.Visible, true)
		bindList:Set(Lib.KeybindListVisible, true)
		hudToggle:Set(Lib.HUDVisible, true)
		if cursorToggle then
			cursorToggle:Set(self.CursorEnabled, true)
		end
		-- the image is applied asynchronously: show what was asked for
		local asked = self.Look.Image
		lastImage = asked
		imageBox:Set(asked)
		titleBox:Set(self.Look.Title)
		visibility:Set(self.Look.Visibility, true)
		panels:Set(self.Look.Panels, true)
		fit:Set(self.Look.Fit, true)
		font:Set(self.Look.Font, true)
	end

	local sys = tab:AddSection("System", "Right")
	sys:AddButton({
		Name = "Test notification",
		Callback = function()
			Lib:Notify({ Title = "Notification", Content = "Everything is working as expected.", Type = "Success" })
		end,
	})
	sys:AddButton({
		Name = "Unload UI",
		Callback = function()
			self:Confirm({
				Title = "Unload the UI?",
				Text = "Everything that is on will be switched off and the UI removed.",
				ConfirmText = "Unload",
				Danger = true,
				Callback = function()
					Lib:Unload()
				end,
			})
		end,
	})
	return tab
end

function Lib:CreateWindow(o)
	o = o or {}
	-- running the script again replaces the previous copy instead of stacking
	if type(shared) == "table" then
		local previous = shared.ZenWareUnload
		if previous and previous ~= X.unloadSelf then
			pcall(previous)
		end
		X.unloadSelf = X.unloadSelf or function()
			Lib:Unload()
		end
		shared.ZenWareUnload = X.unloadSelf
	end
	if o.Logo then
		Lib.Logo = o.Logo
	end
	X.loadThemes(o.ConfigFolder or "ZenWareUI")
	if o.Theme then
		Lib:SetTheme(o.Theme, true)
	end
	if o.Accent then
		Lib:SetAccent(o.Accent)
	end
	if o.Rainbow ~= nil then
		Lib:SetRainbow(o.Rainbow)
	end
	local win = setmetatable({
		_conns = {},
		Tabs = {},
		_categories = {},
		_navOrder = 0,
		Open = true,
		ToggleKey = o.ToggleKey or Enum.KeyCode.RightShift,
		UserScale = 1,
		Rebinding = false,
		ConfigFolder = o.ConfigFolder or "ZenWareUI",
		_options = {},
		_keys = {},
		_toggles = {},
		_panels = {},
		Look = { Image = "", Visibility = 0.45, Panels = 0.75, Fit = "Crop", Font = "Builder Sans", Title = o.Title or "ZenWare V2" },
	}, Window)

	local W = (o.Size and o.Size.X.Offset) or 720
	local H = (o.Size and o.Size.Y.Offset) or 600

	local gui = makeGui("Main_" .. tostring(o.Title or "Window"), 100)
	win.Gui = gui
	-- internal build mark
	local BUILD = { id = "k1", a = "gustaaav0" }
	gui:SetAttribute("_b", BUILD.a .. ":" .. BUILD.id)

	-- the window is SIZED to the screen (never shrunk), so touch targets keep
	-- their real size; UserScale is the only zoom
	local function targetScale()
		return win.UserScale
	end
	win._targetScale = targetScale

	local main = new("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H),
		BorderSizePixel = 0,
		Active = true,
		Parent = gui,
	}, { BackgroundColor3 = "Background" })
	X.shadow(main)
	doubleBorder(main)
	-- optional picture, above the window color and under everything else
	local background = new("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Visible = false,
		ZIndex = 0,
		Parent = main,
	})
	win._background = background
	local scale = new("UIScale", { Scale = targetScale() * 0.92, Parent = main })
	tween(scale, 0.3, { Scale = targetScale() }, Enum.EasingStyle.Back)
	win.Main, win.Scale = main, scale

	-- everything inside is clipped here, so the corner contacts stay visible
	local clip = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = main,
	})

	-- accent line, then title + search + window buttons
	local TOP = TOUCH and 56 or 62
	local top = new("Frame", { Size = UDim2.new(1, 0, 0, TOP), BorderSizePixel = 0, Active = true, Parent = clip }, { BackgroundColor3 = "Background" })
	makeBar(top, UDim2.new(1, -4, 0, 2), true).Position = UDim2.fromOffset(2, 2)
	new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BorderSizePixel = 0, Parent = top }, { BackgroundColor3 = "Stroke" })

	local btnW = TOUCH and 40 or 24
	local brand = new("Frame", {
		Size = UDim2.new(0, 164, 1, 0),
		BackgroundTransparency = 1,
		Parent = top,
	})
	logoSlot(brand, o.Logo, o.Title, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 1),
		Size = UDim2.fromOffset(34, 34),
	})
	local brandName = label(brand, o.Title or "ZenWare V2", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.new(1, -58, 0, 28),
		Position = UDim2.new(0, 52, 0.5, 1),
		Font = FONT_BOLD,
		TextScaled = true,
	})
	new("UITextSizeConstraint", { MaxTextSize = 22, Parent = brandName })

	local search = new("TextBox", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 164, 0.5, 1),
		Size = UDim2.new(1, -224, 0, 38),
		Text = "",
		PlaceholderText = "Search features...",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = FONT,
		TextSize = 15,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = top,
	}, { BackgroundColor3 = "SurfaceAlt", TextColor3 = "Text", PlaceholderColor3 = "SubText" })
	new("UICorner", { CornerRadius = UDim.new(0, 8), Parent = search })
	local searchEdge = stroke(search)
	local lens = iconImage(top, "search", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 176, 0.5, 1),
		Size = UDim2.fromOffset(17, 17),
		ZIndex = 3,
	})
	bind(lens, "ImageColor3", "SubText")
	search.Focused:Connect(function()
		tween(searchEdge, 0.25, { Color = TH().Accent })
		tween(lens, 0.25, { ImageColor3 = TH().Accent, Size = UDim2.fromOffset(20, 20) }, Enum.EasingStyle.Back)
	end)
	search.FocusLost:Connect(function()
		tween(searchEdge, 0.25, { Color = TH().Stroke })
		tween(lens, 0.25, { ImageColor3 = TH().SubText, Size = UDim2.fromOffset(17, 17) })
	end)
	new("UIPadding", { PaddingLeft = UDim.new(0, 40), PaddingRight = UDim.new(0, 10), Parent = search })
	win.Search = search
	win:_conn(search:GetPropertyChangedSignal("Text"), function()
		win:ShowResults(search.Text)
	end)
	-- Enter opens the best match
	search.FocusLost:Connect(function(enter)
		if enter and win._hits and win._hits[1] then
			win:JumpTo(win._hits[1])
		end
	end)

	local function topBtn(txt, x)
		return new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Size = UDim2.new(0, btnW, 1, -6),
			Position = UDim2.new(1, x, 0.5, 2),
			Text = txt,
			Font = FONT,
			TextSize = 22,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Parent = top,
		}, { TextColor3 = "SubText" })
	end
	local closeBtn = topBtn("×", -3)
	local minBtn = topBtn("–", -(3 + btnW))
	-- closing destroys the menu, so it asks first
	closeBtn.Activated:Connect(function()
		win:Confirm({
			Title = "Close the menu?",
			Text = "Everything that is on will be switched off and the UI removed.",
			ConfirmText = "Close",
			Danger = true,
			Callback = function()
				-- play the closing animation, then remove
				win:Toggle(false)
				task.delay(0.5, function()
					if #Lib.Windows <= 1 then
						Lib:Unload()
					else
						win:Destroy()
					end
				end)
			end,
		})
	end)
	draggable(main, top)

	-- body
	local body = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, TOP),
		Size = UDim2.new(1, 0, 1, -TOP),
		ClipsDescendants = true,
		Parent = clip,
	})
	local side = new("Frame", { BorderSizePixel = 0, Parent = body }, { BackgroundColor3 = "Surface" })
	local sideLine = new("Frame", { BorderSizePixel = 0, Parent = side }, { BackgroundColor3 = "Stroke" })
	local tabList = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		Parent = side,
	})
	local tabLayout = new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = tabList })

	-- name of the open tab, above the list
	local BRAND = 52
	local heading = new("Frame", {
		Size = UDim2.new(1, -1, 0, BRAND - 6),
		BackgroundTransparency = 1,
		Parent = side,
	})
	new("Frame", { Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 1, 0), BorderSizePixel = 0, Parent = heading }, { BackgroundColor3 = "Stroke" })
	local headIcon = iconImage(heading, "house", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
	})
	bind(headIcon, "ImageColor3", "Accent")
	local title = label(heading, "", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 44, 0.5, 0),
		Size = UDim2.new(1, -50, 0, 22),
		Font = FONT_BOLD,
		TextSize = 18,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local function showHeading(tab, animate)
		title.Text = tab.Name or ""
		local data = ICONS[tab.Icon]
		if data then
			headIcon.Image = SHEETS[data[1]]
			headIcon.ImageRectOffset = Vector2.new(data[2], data[3])
			headIcon.ImageRectSize = Vector2.new(24, 24)
		else
			headIcon.Image = assetImage(tonumber(tab.Icon) or tab.Icon) or ""
			headIcon.ImageRectOffset = Vector2.new(0, 0)
			headIcon.ImageRectSize = Vector2.new(0, 0)
		end
		if animate then
			title.Position = UDim2.new(0, 58, 0.5, 0)
			tween(title, 0.35, { Position = UDim2.new(0, 44, 0.5, 0) })
			headIcon.Size = UDim2.fromOffset(10, 10)
			tween(headIcon, 0.35, { Size = UDim2.fromOffset(20, 20) }, Enum.EasingStyle.Back)
		end
	end

	-- profile at the bottom of the side rail
	local card = new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, -1, 0, 46),
		BackgroundTransparency = 1,
		Parent = side,
	})
	new("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = card }, { BackgroundColor3 = "Stroke" })
	local face = new("ImageLabel", {
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.fromOffset(8, 10),
		BorderSizePixel = 0,
		Parent = card,
	}, { BackgroundColor3 = "SurfaceAlt" })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = face })
	stroke(face, "Accent")
	local myName = label(card, LocalPlayer.DisplayName, {
		Size = UDim2.new(1, -46, 0, 14),
		Position = UDim2.fromOffset(42, 10),
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	label(card, o.SubTitle or ("v" .. Lib.Version), {
		Size = UDim2.new(1, -46, 0, 13),
		Position = UDim2.fromOffset(42, 25),
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, "Accent")
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if ok and face.Parent then
			face.Image = img
		end
	end)

	-- footer (only with the bottom navigation, where there is no profile)
	local FOOT = 18
	local foot = new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, FOOT),
		BorderSizePixel = 0,
		Parent = clip,
	}, { BackgroundColor3 = "Background" })
	new("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = foot }, { BackgroundColor3 = "Stroke" })
	label(foot, o.SubTitle or ("ZenWare UI " .. Lib.Version), {
		Size = UDim2.new(0.5, -10, 1, 0),
		Position = UDim2.fromOffset(8, 0),
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, "SubText")
	local myTag = label(foot, "@" .. LocalPlayer.Name, {
		Size = UDim2.new(0.5, -10, 1, 0),
		Position = UDim2.new(0.5, 2, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, "SubText")

	X.onStream(face, function(on)
		myName.Text = on and "Hidden" or LocalPlayer.DisplayName
		myTag.Text = on and "" or ("@" .. LocalPlayer.Name)
		face.ImageTransparency = on and 1 or 0
	end)

	win.TabList = tabList
	win._brand = brandName
	X.panel(win, top)
	X.panel(win, side)
	X.panel(win, foot)

	-- a sheet of background color that fades away (does not block input)
	local function veil(parent, time)
		local v = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = TH().Background,
			ZIndex = 25,
			Parent = parent,
		})
		tween(v, time, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
		task.delay(time, function()
			v:Destroy()
		end)
	end
	win._veil = veil
	win.Content = new("Frame", {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = body,
	})

	-- usable area in pixels (respects the device safe area)
	local function screenSize()
		local a = gui.AbsoluteSize
		if a.X > 0 and a.Y > 0 then
			return a
		end
		local cam = workspace.CurrentCamera
		return cam and cam.ViewportSize or Vector2.new(1280, 720)
	end

	local minimized = false

	function win._fullSize()
		return Vector2.new(win._size.X, minimized and TOP or win._size.Y)
	end

	-- accent sheet that shows only while the window is a thin line
	local edgeSheet = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ZIndex = 40,
		Parent = main,
	}, { BackgroundColor3 = "Accent" })
	function win._edge(alpha)
		tween(edgeSheet, alpha == 1 and 0.08 or 0.25, { BackgroundTransparency = 1 - alpha })
	end
	function win:_relayout()
		local area = screenSize()
		local us = math.max(win.UserScale, 0.1)
		local room = win._kitten and 24 or 0 -- whiskers stick out of both sides
		local availW = math.floor((area.X - 16 - room * 2) / us)
		local availH = math.floor((area.Y - 16) / us)
		local w = math.max(math.min(W, availW), 260)
		local h = math.max(math.min(H, availH), 220)
		local bottom = w < 460 -- phone held upright
		if bottom then
			h = math.max(math.min(math.max(H, 580), availH), 220)
		end
		win._size = Vector2.new(w, h)
		main.Size = UDim2.fromOffset(w, minimized and TOP or h)
		foot.Visible = bottom and not minimized
		body.Size = UDim2.new(1, 0, 1, -(TOP + (bottom and FOOT or 0)))
		heading.Visible = not bottom
		local brandW = bottom and 138 or (w < 560 and 144 or 176)
		brand.Size = UDim2.new(0, brandW, 1, 0)
		search.Position = UDim2.new(0, brandW, 0.5, 1)
		search.Size = UDim2.new(1, -(brandW + btnW * 2 + 14), 0, TOUCH and 36 or 38)
		lens.Position = UDim2.new(0, brandW + 12, 0.5, 1)
		for _, head in ipairs(win._categories) do
			head.Visible = not bottom
		end
		win._bottom = bottom
		if win.Style == "Rail" and not bottom then
			heading.Visible = false
		end
		if win._grip then
			win._grip.Visible = not bottom and not minimized
		end
		if win.CurrentTab then
			showHeading(win.CurrentTab, false)
		end

		local n = math.max(#win.Tabs, 1)
		local contentW
		if bottom then
			local NAV = TOUCH and 44 or 40
			side.Position = UDim2.new(0, 0, 1, -NAV)
			side.Size = UDim2.new(1, 0, 0, NAV)
			sideLine.Position = UDim2.new()
			sideLine.Size = UDim2.new(1, 0, 0, 1)
			tabList.Position = UDim2.fromOffset(0, 1)
			tabList.Size = UDim2.new(1, 0, 1, -1)
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			card.Visible = false
			win.Content.Position = UDim2.new()
			win.Content.Size = UDim2.new(1, 0, 1, -NAV)
			contentW = w
			-- tabs share the width; many tabs scroll sideways
			local each = math.max(64, math.floor(w / n))
			for _, t in ipairs(win.Tabs) do
				t.Button.Size = UDim2.new(0, each, 1, 0)
				t._layout(true)
			end
			tabList.ScrollingDirection = Enum.ScrollingDirection.X
			tabList.CanvasSize = UDim2.fromOffset(n * each, 0)
		else
			local rail = win.Style == "Rail"
			local SIDE = rail and 52 or (w < 560 and 144 or 176)
			for _, d in ipairs(card:GetChildren()) do
				if d:IsA("TextLabel") then
					d.Visible = not rail
				end
			end
			for _, head in ipairs(win._categories) do
				head.Visible = not rail
			end
			side.Position = UDim2.new()
			side.Size = UDim2.new(0, SIDE, 1, 0)
			sideLine.Position = UDim2.new(1, -1, 0, 0)
			sideLine.Size = UDim2.new(0, 1, 1, 0)
			local showCard = h - TOP >= 270
			card.Visible = showCard
			tabList.Position = UDim2.fromOffset(6, BRAND)
			tabList.Size = UDim2.new(1, -12, 1, -(BRAND + (showCard and 48 or 4)))
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			win.Content.Position = UDim2.fromOffset(SIDE, 0)
			win.Content.Size = UDim2.new(1, -SIDE, 1, 0)
			contentW = w - SIDE
			local tabH = TOUCH and 40 or 34
			for _, t in ipairs(win.Tabs) do
				t.Button.Size = UDim2.new(1, 0, 0, tabH)
				t._layout(false)
			end
			tabList.ScrollingDirection = Enum.ScrollingDirection.Y
			tabList.CanvasSize = UDim2.fromOffset(0, n * (tabH + 2) + #win._categories * 24)
		end

		-- groupbox columns: side by side only when there is room
		local two = contentW >= 420
		local pages = {}
		for _, t in ipairs(win.Tabs) do
			table.insert(pages, t)
			for _, sub in ipairs(t._subs or {}) do
				table.insert(pages, sub)
			end
		end
		for _, t in ipairs(pages) do
			local cols = t._columns
			if cols then
				cols.Layout.FillDirection = two and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
				cols.Layout.Padding = UDim.new(0, 8)
				-- a tab with groups on one side only uses the full width
				local split = two and cols.Count[1] > 0 and cols.Count[2] > 0
				for i = 1, 2 do
					cols[i].Visible = cols.Count[i] > 0
					cols[i].Size = split and UDim2.new(0.5, -4, 0, 0) or UDim2.new(1, 0, 0, 0)
				end
			end
		end
	end
	win._onTab = function(tab)
		showHeading(tab, true)
	end

	function win:SetSize(width, height)
		W = math.floor(math.clamp(tonumber(width) or W, 460, 1100))
		H = math.floor(math.clamp(tonumber(height) or H, 340, 800))
		self.BaseSize = Vector2.new(W, H)
		self:_relayout()
	end
	win.BaseSize = Vector2.new(W, H)

	-- drag the lower right corner; the upper left one stays where it is
	local grip = new("TextButton", {
		Name = "Grip",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(TOUCH and 30 or 16, TOUCH and 30 or 16),
		ZIndex = 35,
		Parent = main,
	})
	for i = 0, 2 do
		local dot = new("Frame", {
			Size = UDim2.fromOffset(3, 3),
			Position = UDim2.new(1, -5 - (i % 2) * 5, 1, -5 - math.floor(i / 2) * 5),
			BorderSizePixel = 0,
			ZIndex = 35,
			Parent = grip,
		})
		bind(dot, "BackgroundColor3", "SubText")
	end
	grip.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if minimized or win._bottom then
			return
		end
		local from, size, at = input.Position, win._size, main.Position
		watchPointer(input, function(i)
			local s = math.max(win.UserScale, 0.1)
			win:SetSize(size.X + (i.Position.X - from.X) / s, size.Y + (i.Position.Y - from.Y) / s)
			local grown = (win._size - size) * s / 2
			main.Position = UDim2.new(at.X.Scale, at.X.Offset + grown.X, at.Y.Scale, at.Y.Offset + grown.Y)
		end)
	end)
	win._grip = grip
	win:_relayout()
	win._clip = clip
	X.kitten(win, main)
	X.season(win, main)
	X.backdrop(win, main)
	X.styleParts(win, main, clip, top, side, foot, o)
	if o.Island ~= false then
		Lib:SetIsland(true, o.Title)
	end
	if o.Blur then
		win:SetBlur(true)
	end
	win:SetAutoLite(o.AutoLite ~= false)
	if o.QuickWheel ~= false then
		win:SetQuickWheel(true, o.WheelKey)
	end
	if o.Compact then
		win:SetCompact(true)
	end
	win.TourEnabled = o.Tour ~= false
	win.KeyWarnings = o.KeyWarnings ~= false
	win.Shatter = o.Shatter ~= false
	-- remembers where the last click or tap was, for the theme wave
	win:_conn(UserInputService.InputBegan, function(input)
		if isDown(input) then
			win._lastPoint = input.Position
		end
	end)
	if o.Mascot then
		win:SetMascot(true)
	end
	if o.DangerTheme then
		win:SetDangerTheme(true)
	end
	if not o.Hidden then
		task.delay(1.4, function()
			win:_maybeTour()
		end)
	end
	if o.Hidden then
		win.Open = false -- a loader reveals it (the toggle key works too)
		main.Visible = false
	else
		win:_unfold()
	end

	-- rotation / resize
	win:_conn(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		win:_relayout()
		main.Position = UDim2.fromScale(0.5, 0.5)
		scale.Scale = targetScale()
	end)

	-- lift the window while the on-screen keyboard would cover a textbox
	local homePosition = nil
	function win:_avoidKeyboard(box)
		if not TOUCH then
			return
		end
		task.delay(0.35, function()
			if not (box.Parent and box:IsFocused() and UserInputService.OnScreenKeyboardVisible) then
				return
			end
			local keyboardTop = UserInputService.OnScreenKeyboardPosition.Y
			local overlap = box.AbsolutePosition.Y + box.AbsoluteSize.Y + 12 - keyboardTop
			if overlap > 0 then
				homePosition = homePosition or main.Position
				local p = main.Position
				tween(main, 0.2, { Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset - overlap) })
			end
		end)
	end
	function win:_restorePosition()
		if homePosition then
			tween(main, 0.2, { Position = homePosition })
			homePosition = nil
		end
	end

	-- minimize: phones hide to the chip button, desktop collapses to the header
	minBtn.Activated:Connect(function()
		if TOUCH then
			win:Toggle(false)
		else
			minimized = not minimized
			body.Visible = not minimized
			foot.Visible = win._bottom and not minimized
			tween(main, 0.25, { Size = UDim2.fromOffset(win._size.X, minimized and TOP or win._size.Y) })
		end
	end)

	-- key to open/close
	win:_conn(UserInputService.InputBegan, function(input, gp)
		if gp or win.Rebinding then
			return
		end
		if input.KeyCode == win.ToggleKey then
			win:Toggle()
		end
	end)

	-- floating chip button: tap opens/closes, drag moves it
	if TOUCH then
		local tb = new("TextButton", {
			Size = UDim2.fromOffset(46, 46),
			Position = UDim2.new(0, 10, 0.3, 0),
			Text = "",
			Font = FONT,
			TextSize = 22,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Parent = gui,
		}, { BackgroundColor3 = "Background", TextColor3 = "Accent" })
		doubleBorder(tb)
		logoSlot(tb, o.Logo, o.Title, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(34, 34),
		})
		makeBar(tb, UDim2.new(1, -4, 0, 2), true).Position = UDim2.fromOffset(2, 2)
		local wasDragged = draggable(tb, tb)
		tb.Activated:Connect(function()
			if not wasDragged() then
				win:Toggle()
			end
		end)
		-- hidden while the menu is open so it never covers a control
		tb.Visible = false
		win._onToggle = function(open)
			tb.Visible = not open
			if Lib._wm then
				Lib._wm.Gui.Enabled = Lib._wm.Visible and not open
			end
		end
	end

	if o.Watermark ~= false then
		Lib:CreateWatermark({ Title = o.WatermarkTitle or o.Title or "ZenWare V2", Logo = o.Logo })
		if TOUCH then
			Lib._wm.Gui.Enabled = false -- shown once the menu is closed
		end
	end

	table.insert(Lib.Windows, win)
	win:SetCursor(o.Cursor ~= false)
	if o.Background then
		win:SetBackground(o.Background)
	end
	if o.Effect then
		Lib:PlayEffect(o.Effect, o.EffectTime)
	end
	return win
end

function Lib:Unload()
	if Lib._unloading then
		return
	end
	Lib._unloading = true
	-- every step is isolated: one failure must not leave the rest on screen
	local function step(fn)
		local ok, err = pcall(fn)
		if not ok then
			warn("[ZenWareUI] unload: " .. tostring(err))
		end
	end
	-- features are switched off first, so nothing keeps running without a menu
	for _, win in ipairs(Lib.Windows) do
		for _, toggle in ipairs(win._toggles) do
			step(function()
				if toggle:Get() then
					toggle:Set(false)
				end
			end)
		end
	end
	step(function()
		if Lib._fireworks then
			Lib._fireworks()
		end
	end)
	step(function()
		if Lib._loader then
			Lib._loader:Destroy()
		end
	end)
	for i = #Lib.Windows, 1, -1 do
		local win = Lib.Windows[i]
		step(function()
			win:Destroy()
		end)
	end
	Lib.Windows = {}
	step(function()
		if Lib._wm then
			Lib._wm:Destroy()
		end
	end)
	step(X.removeExtras)
	Lib.KeybindListVisible = false
	Lib.HUDVisible = true
	X.binds, X.features = {}, {}
	X.hudPos, X.hudRows, X.hudCount = nil, {}, 0
	X.pins, X.bubbles, X.hudCollapsed, X.hudBorn = {}, {}, false, nil
	X.listGui, X.tipGui, X.hudGui = nil, nil, nil
	Lib._notifGui, Lib._notifHolder, Lib._wm = nil, nil, nil
	step(function()
		if Lib._step then
			Lib._step:Disconnect()
			Lib._step = nil
		end
	end)
	-- sweep every screen of the library, including ones left by an older run
	step(X.sweep)
	Lib._unloading = false
end

---------------------------------------------------------------------------
-- OPTIONS PANEL (the gear beside a toggle)
---------------------------------------------------------------------------
-- hides every open options panel (menu closed, tab changed)
function Window:ClosePopup()
	for handle in pairs(self._popups or {}) do
		handle.Card.Visible = false
	end
	self._popups = {}
end

function X.options(container, row, name)
	local win, tab = container.Window, container.Tab
	-- a button, so clicks on it do not reach what is behind
	local card = new("TextButton", {
		Name = "Popup",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(250, 120),
		BorderSizePixel = 0,
		Active = true,
		Visible = false,
		ZIndex = 51,
		Parent = win.Gui,
	}, { BackgroundColor3 = "Surface" })
	corner(card, 8)
	stroke(card, "Accent")
	local scale = new("UIScale", { Parent = card })
	local header = new("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Active = true,
		Parent = card,
	})
	label(header, name, {
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -46, 0, 22),
		Font = FONT_BOLD,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local close = new("TextButton", {
		Name = "Close",
		Text = "×",
		Font = FONT,
		TextSize = 20,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -4, 0.5, 1),
		Size = UDim2.fromOffset(TOUCH and 30 or 22, TOUCH and 30 or 22),
		Parent = header,
	}, { TextColor3 = "SubText" })
	local placed = false
	local moved = draggable(card, header)
	local scroll = new("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 1, -36),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = card,
	})
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 6), Parent = scroll })
	local layout = new("UIListLayout", { Padding = UDim.new(0, M.Gap), SortOrder = Enum.SortOrder.LayoutOrder, Parent = scroll })

	local groupName = container.Group and container.Group.Name or ""
	local panel = setmetatable({
		Window = win,
		Tab = { Window = win, Name = tab.Name, Icon = tab.Icon, Frame = scroll },
		Frame = scroll,
		Group = { Name = groupName .. "/" .. string.lower(plain(name)), Title = name },
		_order = 0,
	}, Container)

	local function fit()
		local screen = win.Gui.AbsoluteSize
		if screen.X <= 0 then
			screen = workspace.CurrentCamera.ViewportSize
		end
		local zoom = math.max(win.UserScale, 0.1)
		scale.Scale = zoom
		local content = layout.AbsoluteContentSize.Y / zoom
		local height = math.clamp(content + 44, 80, math.min(360, (screen.Y - 16) / zoom))
		card.Size = UDim2.fromOffset(250, height)
		if placed or moved() then
			placed = true -- the user chose a spot: keep it
			clampToScreen(card)
			return
		end
		local main = win.Main
		local at, size = main.AbsolutePosition - win.Gui.AbsolutePosition, main.AbsoluteSize
		local w, h = 250 * zoom, height * zoom
		local x = at.X + size.X + 8
		if x + w > screen.X - 8 then
			x = at.X - w - 8
		end
		if x < 8 then
			x = (screen.X - w) / 2 -- no room beside the menu
		end
		local y = math.clamp(row.AbsolutePosition.Y - win.Gui.AbsolutePosition.Y - 30, 8, math.max(screen.Y - h - 8, 8))
		-- below the panels already open, so they do not stack on each other
		for other in pairs(win._popups or {}) do
			local c = other.Card
			if c ~= card and math.abs(c.Position.X.Offset - x) < w and y < c.Position.Y.Offset + c.AbsoluteSize.Y + 6
				and y + h > c.Position.Y.Offset then
				y = math.min(c.Position.Y.Offset + c.AbsoluteSize.Y + 6, math.max(screen.Y - h - 8, 8))
			end
		end
		card.Position = UDim2.fromOffset(x, y)
	end

	local handle = { Card = card }
	local function isOpen()
		return win._popups ~= nil and win._popups[handle] == true
	end
	-- options that appear or vanish change the height
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if isOpen() then
			fit()
		end
	end)
	local function front()
		win._popupZ = (win._popupZ or 51) + 1
		card.ZIndex = win._popupZ
	end
	function panel:Open()
		if isOpen() then
			front()
			return
		end
		win._popups = win._popups or {}
		card.Visible = true
		front()
		fit()
		win._popups[handle] = true
		task.delay(0.05, function()
			if isOpen() then
				fit()
			end
		end)
	end
	function panel:Close()
		card.Visible = false
		if win._popups then
			win._popups[handle] = nil
		end
	end
	function panel:Toggle()
		if isOpen() then
			panel:Close()
		else
			panel:Open()
		end
	end
	function panel:IsOpen()
		return isOpen()
	end
	close.Activated:Connect(function()
		panel:Close()
	end)
	header.InputBegan:Connect(function(input)
		if isDown(input) then
			front()
		end
	end)

	panel.Anchor = {
		Items = tab._items,
		Row = row,
		Name = name,
		Group = container.Group,
		Sub = tab.Owner and tab or nil,
		Open = function()
			panel:Open()
		end,
	}
	return panel
end

---------------------------------------------------------------------------
-- SUB-TABS
---------------------------------------------------------------------------
function Container:AddSubTab(name)
	local tab = self.Tab
	assert(tab and tab.Button, "AddSubTab is called on a tab")
	local win = tab.Window
	if not tab._subs then
		tab._subs = {}
		tab._subBar = new("ScrollingFrame", {
			Name = "SubTabs",
			Size = UDim2.new(1, 0, 0, TOUCH and 36 or 28),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			ScrollingDirection = Enum.ScrollingDirection.X,
			LayoutOrder = 0,
			Parent = tab.Frame,
		})
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = tab._subBar,
		})
	end
	local index = #tab._subs + 1
	local button = new("TextButton", {
		Text = tostring(name or ("Page " .. index)),
		Font = FONT,
		TextSize = 14,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, -4),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = index,
		Parent = tab._subBar,
	})
	corner(button, 6)
	new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), Parent = button })
	local edge = new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = button })
	local page = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = index == 1,
		LayoutOrder = index,
		Parent = tab.Frame,
	})
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page })

	local sub = setmetatable({
		Window = win,
		Frame = page,
		Scroll = tab.Frame,
		Name = tostring(tab.Name) .. "/" .. tostring(name),
		Icon = tab.Icon,
		Owner = tab,
		Active = index == 1,
		_items = tab._items,
	}, Container)
	sub.Tab = sub

	local function render()
		local t = TH()
		button.BackgroundColor3 = sub.Active and t.SurfaceAlt or t.Surface
		button.TextColor3 = sub.Active and t.Text or t.SubText
		edge.Color = sub.Active and t.Accent or t.Stroke
	end
	hook(button, render)
	sub._render = render
	function sub:Select()
		win:ClosePopup()
		for _, other in ipairs(tab._subs) do
			other.Active = other == sub
			other.Frame.Visible = other.Active
			other._render()
		end
		tab.Frame.CanvasPosition = Vector2.new(0, 0)
		X.cascade(win, sub)
	end
	button.Activated:Connect(function()
		Lib:PlaySound("Click")
		sub:Select()
	end)
	table.insert(tab._subs, sub)
	return sub
end

---------------------------------------------------------------------------
-- STATUS ISLAND
---------------------------------------------------------------------------
function Lib:SetIsland(on, title)
	Lib.IslandTitle = title or Lib.IslandTitle or "ZenWare"
	Lib.IslandEnabled = on == true
	if not on then
		if X.island then
			X.island.Gui:Destroy()
			X.island = nil
		end
		return
	end
	if X.island and X.island.Gui.Parent then
		return
	end
	local gui = makeGui("Island", 1500, true)
	local pill = new("Frame", {
		Name = "Island",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(120, 26),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = gui,
	}, { BackgroundColor3 = "Background" })
	new("UICorner", { CornerRadius = UDim.new(0, 17), Parent = pill })
	stroke(pill, "Stroke")
	local dot = new("Frame", {
		Size = UDim2.fromOffset(7, 7),
		Position = UDim2.new(0, 12, 0.5, -3),
		BorderSizePixel = 0,
		Parent = pill,
	}, { BackgroundColor3 = "Accent" })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
	local text = label(pill, Lib.IslandTitle, {
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -36, 1, 0),
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	X.island = { Gui = gui, Pill = pill, Text = text, Dot = dot, Ticket = 0, Queue = {} }
	X.placeWidget("Island", pill)
end

-- grows the pill to show a message, then shrinks back
function Lib:Island(message, duration)
	local island = X.island
	if not island or not island.Gui.Parent or island.Busy then
		return
	end
	island.Ticket = island.Ticket + 1
	local mine = island.Ticket
	island.Text.Text = tostring(message)
	local width = TextService:GetTextSize(plain(message), 15, FONT, Vector2.new(400, 100)).X
	tween(island.Pill, 0.35, { Size = UDim2.fromOffset(math.clamp(width + 52, 150, 320), 34) }, Enum.EasingStyle.Back)
	task.delay(duration or 2.2, function()
		if island.Ticket == mine and island.Pill.Parent then
			island.Text.Text = Lib.IslandTitle
			tween(island.Pill, 0.3, { Size = UDim2.fromOffset(120, 26) })
		end
	end)
end

-- a notification grows out of the pill, one at a time
function X.islandNotify(o)
	local island = X.island
	local item = { Options = o }
	local function show()
		local current = table.remove(island.Queue, 1)
		if not current or not island.Pill.Parent then
			island.Busy = nil
			return
		end
		island.Busy = current
		island.Ticket = island.Ticket + 1
		local data = current.Options
		local title = data.Title or "Notice"
		local content = data.Content or ""
		local area = island.Gui.AbsoluteSize.X
		local width = area > 0 and math.min(310, area - 20) or 310
		local textH = content ~= ""
				and TextService:GetTextSize(plain(content), 15, FONT, Vector2.new(width - 58, 400)).Y
			or 0
		local height = math.max(48, 30 + textH + 10)
		island.Text.Visible, island.Dot.Visible = false, false
		local box = new("Frame", { Name = "Note", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = island.Pill })
		local icon = data.Icon
			or ({ Success = "circle-check", Warning = "circle-alert", Error = "circle-x" })[data.Type]
			or "bell"
		tinted(iconImage(box, icon, { Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(14, 14) }), "ImageColor3", "Accent")
		label(box, title, {
			Position = UDim2.fromOffset(44, content ~= "" and 7 or 15),
			Size = UDim2.new(1, -54, 0, 18),
			Font = FONT_BOLD,
			TextSize = 14,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		label(box, content, {
			Position = UDim2.fromOffset(44, 27),
			Size = UDim2.fromOffset(width - 58, textH),
			TextSize = 14,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, "SubText")
		tween(island.Pill, 0.4, { Size = UDim2.fromOffset(width, height) }, Enum.EasingStyle.Back)
		local closed = false
		function current.Finish()
			if closed then
				return
			end
			closed = true
			tween(island.Pill, 0.25, { Size = UDim2.fromOffset(120, 26) })
			task.delay(0.26, function()
				box:Destroy()
				if not island.Pill.Parent then
					return
				end
				island.Text.Text = Lib.IslandTitle
				island.Text.Visible, island.Dot.Visible = true, true
				island.Busy = nil
				show()
			end)
		end
		local dur = data.Duration or 4
		if dur > 0 then
			task.delay(dur, current.Finish)
		end
	end
	function item.Close()
		local at = table.find(island.Queue, item)
		if at then
			table.remove(island.Queue, at)
		elseif item.Finish then
			item.Finish()
		end
	end
	table.insert(island.Queue, item)
	if not island.Busy then
		show()
	end
	return item
end

---------------------------------------------------------------------------
-- FROSTED GLASS
---------------------------------------------------------------------------
function Window:_applyBlur()
	local on = self.BlurEnabled and self.Open
	if on and not (self._blur and self._blur.Parent) then
		self._blur = new("BlurEffect", { Name = "ZenWareUI_Blur", Size = 0, Parent = game:GetService("Lighting") })
		tween(self._blur, 0.3, { Size = 18 })
	elseif not on and self._blur then
		self._blur:Destroy()
		self._blur = nil
	end
end

-- blurs the game behind the menu and makes the window slightly see-through
function Window:SetBlur(on)
	self.BlurEnabled = on == true
	self.Main.BackgroundTransparency = self.BlurEnabled and 0.15 or 0
	X.paintPanels(self)
	self:_applyBlur()
end

---------------------------------------------------------------------------
-- SOUNDS AND GRADIENT
---------------------------------------------------------------------------
-- FILL: sound ids. In Studio or create.roblox.com open Toolbox > Audio, pick a
-- short sound and copy its id; then Lib:SetSounds({ Click = id, Open = id, Close = id })
Lib.Sounds = { Click = "", Open = "", Close = "" }
Lib.SoundsEnabled = true
Lib.SoundVolume = 0.4

function Lib:SetSounds(list)
	for k, v in pairs(list or {}) do
		Lib.Sounds[k] = v
	end
end

function Lib:PlaySound(kind)
	local id = Lib.Sounds[kind]
	if not Lib.SoundsEnabled or Lib._unloading or id == nil or id == "" then
		return
	end
	X.soundCache = X.soundCache or {}
	local sound = X.soundCache[kind]
	if not (sound and sound.Parent and X.soundCache[kind .. "Id"] == id) then
		if sound then
			sound:Destroy()
		end
		local asset = tonumber(id) and ("rbxassetid://" .. id) or tostring(id)
		sound = new("Sound", { Name = "ZenWareUI_Sound", SoundId = asset, Parent = game:GetService("SoundService") })
		X.soundCache[kind], X.soundCache[kind .. "Id"] = sound, id
	end
	sound.Volume = Lib.SoundVolume
	sound:Play()
end

function X.removeExtras()
	Lib:SetIsland(false)
	for key, sound in pairs(X.soundCache or {}) do
		if not string.find(key, "Id$") then
			sound:Destroy()
		end
	end
	X.soundCache = nil
	X.cross, X.preview, X.target = nil, nil, nil
	X.selectionListeners = {}
	Lib.SelectedPlayer = nil
	X.wheelButton = nil
	X.streamUpdates = {}
	Lib._toured = nil
	if X.arrange then
		X.arrange.Gui:Destroy()
		X.arrange = nil
	end
	X.layout = {}
	Lib.Crosshair.Enabled = false
	Lib.Gradient, Lib.GradientMode = nil, nil
	if X.gradientConn then
		X.gradientConn:Disconnect()
		X.gradientConn = nil
	end
	X.grads = {}
end

-- moving modes repaint at 30 Hz, and only while one of them is selected
function X.animateGradient()
	local mode = X.gradientMode()
	local moving = mode == "Moving" or mode == "Rainbow"
	if not moving then
		if X.gradientConn then
			X.gradientConn:Disconnect()
			X.gradientConn = nil
		end
		return
	end
	if X.gradientConn then
		return
	end
	local acc = 0
	X.gradientConn = RunService.RenderStepped:Connect(function(dt)
		acc = acc + dt
		if acc < 1 / 30 then
			return
		end
		X.phase = (X.phase + math.min(acc, 0.1) * Lib.GradientSpeed) % 1
		acc = 0
		local seq = X.sequence()
		for i = #X.grads, 1, -1 do
			local g = X.grads[i]
			if not g.Sheet.Parent then
				table.remove(X.grads, i)
			elseif g.Sheet.Visible then
				g.Grad.Color = seq
			end
		end
		if not Lib.Rainbow then
			for _, bar in ipairs(bars) do
				if not bar.Token then
					bar.Grad.Color = seq
				end
			end
		end
	end)
end

local function applyGradient()
	refresh(true)
	X.animateGradient()
end

-- SetGradient(a, b [, mode]); SetGradient(nil) turns it off
function Lib:SetGradient(from, to, mode)
	if from and to then
		Lib.Gradient = { from, to }
		Lib.GradientMode = mode or "Static"
	else
		Lib.GradientMode = "Off"
	end
	applyGradient()
end

function Lib:SetGradientMode(mode)
	if not table.find(Lib.GradientModes, mode) then
		return false
	end
	Lib.GradientMode = mode
	applyGradient()
	return true
end

---------------------------------------------------------------------------
-- THEME EDITOR
---------------------------------------------------------------------------
X.builtin = {}
for name in pairs(Lib.Themes) do
	X.builtin[name] = true
end
X.colorKeys = { "Background", "Surface", "SurfaceAlt", "Hover", "Stroke", "Accent", "AccentDark",
	"Text", "SubText", "OnAccent", "Success", "Warning", "Error" }

-- changes one color right away; the shades that depend on it follow
function Lib:EditTheme(key, color)
	Lib.Draft = Lib.Draft or {}
	Lib.Draft[key] = color
	if key == "Accent" then
		Lib.AccentOverride = nil
		Lib.Draft.AccentDark = color:Lerp(Color3.new(0, 0, 0), 0.5)
		local bright = color.R * 0.3 + color.G * 0.59 + color.B * 0.11 > 0.55
		Lib.Draft.OnAccent = bright and Color3.fromRGB(20, 18, 14) or Color3.new(1, 1, 1)
	elseif key == "SurfaceAlt" then
		Lib.Draft.Hover = color:Lerp(Lib.Active.Text, 0.08)
	end
	buildActive()
	refresh(true)
end

local function themesPath(folder)
	return folder .. "/themes.json"
end

local function writeThemes(folder)
	local data = {}
	for name, theme in pairs(Lib.Themes) do
		if theme.Saved then
			local entry = { Season = theme.Season, Kitten = theme.Kitten, Logo = theme.Logo, colors = {} }
			for _, key in ipairs(X.colorKeys) do
				entry.colors[key] = theme[key]:ToHex()
			end
			if theme.Gradient then
				entry.gradient = { theme.Gradient[1]:ToHex(), theme.Gradient[2]:ToHex() }
			end
			data[name] = entry
		end
	end
	X.ensure(folder)
	local ok, json = pcall(HttpService.JSONEncode, HttpService, data)
	return ok and X.write(themesPath(folder), json)
end

function X.loadThemes(folder)
	local raw = X.read(themesPath(folder))
	if not raw then
		return
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(data) ~= "table" then
		warn("[ZenWareUI] themes.json could not be read")
		return
	end
	for name, entry in pairs(data) do
		if not X.builtin[name] and type(entry) == "table" and type(entry.colors) == "table" then
			local colors = { Saved = true, Season = entry.Season, Kitten = entry.Kitten, Logo = entry.Logo }
			for _, key in ipairs(X.colorKeys) do
				local good, color = pcall(Color3.fromHex, entry.colors[key])
				if good then
					colors[key] = color
				end
			end
			local g = entry.gradient
			if type(g) == "table" then
				local ok1, a = pcall(Color3.fromHex, g[1])
				local ok2, b = pcall(Color3.fromHex, g[2])
				if ok1 and ok2 then
					colors.Gradient = { a, b }
				end
			end
			Lib:RegisterTheme(name, colors)
		end
	end
end

function Window:SaveTheme(name)
	name = X.clean(name)
	if name == "" then
		return false, "Type a theme name first."
	end
	if X.builtin[name] then
		return false, "That name belongs to a built-in theme."
	end
	local base = Lib.Themes[Lib.CurrentTheme]
	local theme = { Saved = true, Season = base.Season, Kitten = base.Kitten, Logo = base.Logo }
	local danger = Lib.Danger
	Lib.Danger = 0 -- never save the low health tint into a theme
	buildActive()
	for _, key in ipairs(X.colorKeys) do
		theme[key] = Lib.Active[key]
	end
	Lib.Danger = danger
	local used = Lib.Gradient or base.Gradient
	theme.Gradient = used and { used[1], used[2] }
	Lib:RegisterTheme(name, theme)
	Lib:SetTheme(name, true)
	if not writeThemes(self.ConfigFolder) then
		return false, "Could not write themes.json."
	end
	return true, name
end

function Window:DeleteTheme(name)
	local theme = Lib.Themes[name]
	if not theme or X.builtin[name] or not theme.Saved then
		return false, "Only themes you saved can be deleted."
	end
	Lib.Themes[name] = nil
	local at = table.find(Lib.ThemeOrder, name)
	if at then
		table.remove(Lib.ThemeOrder, at)
	end
	if Lib.CurrentTheme == name then
		Lib:SetTheme("Zen")
	end
	writeThemes(self.ConfigFolder)
	return true, name .. " deleted."
end

---------------------------------------------------------------------------
-- COMPACT MODE AND TAB CASCADE
---------------------------------------------------------------------------
-- spacing only: text and touch targets stay readable
function Window:_compact()
	self._spacing = self._spacing or {}
	local saved = self._spacing
	local on = self.Compact == true
	local function apply(inst, props)
		if not saved[inst] then
			saved[inst] = {}
			for p in pairs(props) do
				saved[inst][p] = inst[p]
			end
		end
		for p, fn in pairs(props) do
			local normal = saved[inst][p]
			if normal ~= nil then
				inst[p] = on and fn(normal) or normal
			end
		end
	end
	local function tight(u)
		return UDim.new(u.Scale, math.floor(u.Offset * 0.35))
	end
	local function half(u)
		return UDim.new(u.Scale, math.floor(u.Offset * 0.5))
	end
	for _, tab in ipairs(self.Tabs) do
		for _, d in ipairs(tab.Frame:GetDescendants()) do
			if d:IsA("UIListLayout") then
				apply(d, { Padding = tight })
			elseif d:IsA("UIPadding") then
				apply(d, { PaddingTop = half, PaddingBottom = half })
			end
		end
	end
	for _, row in ipairs(self._rows or {}) do
		apply(row, { Size = function(size)
			return UDim2.new(size.X.Scale, size.X.Offset, 0, size.Y.Offset - (TOUCH and 6 or 2))
		end })
	end
end

function Window:_compactLater()
	if self._compactQueued then
		return
	end
	self._compactQueued = true
	task.defer(function()
		self._compactQueued = false
		if self.Gui and self.Gui.Parent then
			self:_compact()
		end
	end)
end

function Window:SetCompact(on)
	self.Compact = on == true
	self:_compact()
end

-- sections of the page come in one after the other
function X.cascade(win, page)
	if win.Animations == false then
		return
	end
	local boxes = {}
	local function add(p)
		for _, box in ipairs(p._boxes or {}) do
			table.insert(boxes, box)
		end
	end
	add(page)
	for _, sub in ipairs(page._subs or {}) do
		if sub.Active then
			add(sub)
		end
	end
	for i, box in ipairs(boxes) do
		box.Position = UDim2.fromOffset(34, 7)
		task.delay((i - 1) * 0.06, function()
			if box.Parent then
				tween(box, 0.4, { Position = UDim2.fromOffset(0, 7) })
			end
		end)
	end
end

---------------------------------------------------------------------------
-- WINDOW STYLES
---------------------------------------------------------------------------
Lib.Styles = { "Default", "Skeet", "Rail", "Glass" }

function X.styleParts(win, main, clip, top, side, foot, o)
	win._clip, win._frameParts = clip, { top, side, foot }
	win._mainCorner = new("UICorner", { CornerRadius = UDim.new(0, 0), Parent = main })
	local border = main:FindFirstChild("Border")
	if border then
		new("UICorner", { CornerRadius = UDim.new(0, 0), Parent = border })
	end
	if o.Style then
		win:SetStyle(o.Style)
	end
	win:SetBorderLight(o.BorderLight == true)
	win:SetSpotlight(o.Spotlight == true)
	win:SetConstellation(o.Constellation == true)
end

function Window:_style()
	local style = self.Style or "Default"
	self._radius = self._radius or {}
	for _, d in ipairs(self.Gui:GetDescendants()) do
		if d:IsA("UICorner") and d.CornerRadius.Scale == 0 then
			local normal = self._radius[d]
			if not normal then
				normal = d.CornerRadius
				self._radius[d] = normal
			end
			local r = normal.Offset
			if style == "Skeet" then
				r = 0
			elseif style == "Glass" then
				r = math.min(r * 2 + 2, 12)
			end
			d.CornerRadius = UDim.new(0, r)
		end
	end
	local round = style == "Glass" and 14 or 0
	for _, d in ipairs({ self.Main, self.Main:FindFirstChild("Border") }) do
		local c = d and d:FindFirstChildOfClass("UICorner")
		if c then
			c.CornerRadius = UDim.new(0, round)
		end
	end
end

function Window:_styleLater()
	if self._styleQueued then
		return
	end
	self._styleQueued = true
	task.defer(function()
		self._styleQueued = false
		if self.Gui and self.Gui.Parent then
			self:_style()
		end
	end)
end

function Window:SetStyle(name)
	if not table.find(Lib.Styles, name) then
		return false
	end
	self.Style = name
	self:_style()
	X.paintPanels(self)
	self:_relayout()
	return true
end

---------------------------------------------------------------------------
-- WINDOW EFFECTS: one loop, running only while something needs it
---------------------------------------------------------------------------
function Window:_effects()
	local needed = self.BorderLight or self.Constellation
	if needed and not self._fxConn then
		local elapsed = 0
		self._fxConn = RunService.RenderStepped:Connect(function(dt)
			if not self.Main.Visible then
				return
			end
			dt = math.min(dt, 0.05)
			elapsed = elapsed + dt
			if self.BorderLight and self._light then
				self._light.Grad.Rotation = (elapsed * 90) % 360
				if X.gradientMode() ~= "Off" then
					self._light.Stroke.Color = Color3.new(1, 1, 1)
					self._light.Grad.Color = X.sequence()
				else
					self._light.Stroke.Color = TH().Accent
					self._light.Grad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1))
				end
			end
			if self.Constellation and self._stars then
				self._stars.Step(dt)
			end
		end)
		table.insert(self._conns, self._fxConn)
	elseif not needed and self._fxConn then
		self._fxConn:Disconnect()
		local at = table.find(self._conns, self._fxConn)
		if at then
			table.remove(self._conns, at)
		end
		self._fxConn = nil
	end
end

-- a bright stretch of outline that goes round the window
function Window:SetBorderLight(on)
	self.BorderLight = on == true
	if self.BorderLight and not self._light then
		local frame = new("Frame", { Name = "BorderLight", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 31, Parent = self.Main })
		new("UICorner", { CornerRadius = UDim.new(0, self.Style == "Glass" and 14 or 0), Parent = frame })
		local line = new("UIStroke", { Thickness = 2, Parent = frame })
		local grad = new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.55, 1),
				NumberSequenceKeypoint.new(0.8, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = line,
		})
		self._light = { Frame = frame, Stroke = line, Grad = grad }
	end
	if self._light then
		self._light.Frame.Visible = self.BorderLight
	end
	self:_effects()
end

-- stacked faint circles make a soft glow; they never block input
function Window:SetSpotlight(on)
	self.Spotlight = on == true
	if self.Spotlight and not self._spot then
		local glow = new("Frame", {
			Name = "Spotlight",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(2, 2),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 18,
			Parent = self._clip,
		})
		for i = 1, 6 do
			local ring = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(i * 34, i * 34),
				BackgroundTransparency = 0.975,
				BorderSizePixel = 0,
				ZIndex = 18,
				Parent = glow,
			}, { BackgroundColor3 = "Accent" })
			new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ring })
		end
		self._spot = glow
		self:_conn(UserInputService.InputChanged, function(input)
			local kind = input.UserInputType
			if not self.Spotlight or (kind ~= Enum.UserInputType.MouseMovement and kind ~= Enum.UserInputType.Touch) then
				return
			end
			local at, size = self._clip.AbsolutePosition, self._clip.AbsoluteSize
			local x, y = input.Position.X - at.X, input.Position.Y - at.Y
			local zoom = math.max(self.UserScale, 0.1)
			glow.Visible = x >= 0 and y >= 0 and x <= size.X and y <= size.Y
			glow.Position = UDim2.fromOffset(x / zoom, y / zoom)
		end)
	end
	if self._spot and not self.Spotlight then
		self._spot.Visible = false
	end
end

-- dots drifting behind the content, linked when close to each other
function Window:SetConstellation(on)
	self.Constellation = on == true
	if self.Constellation and not self._stars then
		local layer = new("Frame", { Name = "Constellation", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1, Parent = self.Main })
		local random = Random.new()
		local dots, lines = {}, {}
		for i = 1, (TOUCH and 12 or 22) do
			local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(3, 3), BorderSizePixel = 0, Parent = layer }, { BackgroundColor3 = "Accent" })
			new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
			dots[i] = {
				f = f,
				x = random:NextNumber(0.02, 0.98),
				y = random:NextNumber(0.02, 0.98),
				vx = random:NextNumber(-18, 18),
				vy = random:NextNumber(-18, 18),
			}
		end
		for i = 1, 40 do
			lines[i] = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false, Parent = layer }, { BackgroundColor3 = "Accent" })
		end
		local function step(dt)
			local size = layer.AbsoluteSize
			local zoom = math.max(self.UserScale, 0.1)
			local w, h = size.X / zoom, size.Y / zoom
			if w <= 0 or h <= 0 then
				return
			end
			for _, d in ipairs(dots) do
				d.x, d.y = d.x + d.vx * dt / w, d.y + d.vy * dt / h
				-- bounce before the edge: rotated lines are not clipped
				if d.x < 0.02 or d.x > 0.98 then
					d.vx, d.x = -d.vx, math.clamp(d.x, 0.02, 0.98)
				end
				if d.y < 0.02 or d.y > 0.98 then
					d.vy, d.y = -d.vy, math.clamp(d.y, 0.02, 0.98)
				end
				d.f.Position = UDim2.fromOffset(d.x * w, d.y * h)
			end
			local used, reach = 0, 110
			for i = 1, #dots do
				for j = i + 1, #dots do
					local dx, dy = (dots[j].x - dots[i].x) * w, (dots[j].y - dots[i].y) * h
					local length = math.sqrt(dx * dx + dy * dy)
					if length < reach and used < #lines then
						used = used + 1
						local line = lines[used]
						line.Visible = true
						line.Size = UDim2.fromOffset(length, 1)
						line.Position = UDim2.fromOffset(dots[i].x * w + dx / 2, dots[i].y * h + dy / 2)
						line.Rotation = math.deg(math.atan2(dy, dx))
						line.BackgroundTransparency = 0.3 + 0.7 * (length / reach)
					end
				end
			end
			for i = used + 1, #lines do
				lines[i].Visible = false
			end
		end
		self._stars = { Layer = layer, Step = step }
		step(0)
	end
	if self._stars then
		self._stars.Layer.Visible = self.Constellation
	end
	X.paintPanels(self)
	self:_effects()
end

-- a ring that leaves the switch when it turns on
function X.wave(win, from)
	local clip = win and win._clip
	if not clip or win.Wave == false or not win.Open then
		return
	end
	local zoom = math.max(win.UserScale, 0.1)
	local pos, size, origin = from.AbsolutePosition, from.AbsoluteSize, clip.AbsolutePosition
	local at = Vector2.new(pos.X + size.X / 2 - origin.X, pos.Y + size.Y / 2 - origin.Y)
	local ring = new("Frame", {
		Name = "Wave",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(at.X / zoom, at.Y / zoom),
		Size = UDim2.fromOffset(8, 8),
		BackgroundTransparency = 1,
		ZIndex = 20,
		Parent = clip,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ring })
	local line = new("UIStroke", { Color = TH().Accent, Thickness = 2, Parent = ring })
	tween(ring, 0.5, { Size = UDim2.fromOffset(120, 120) })
	tween(line, 0.5, { Transparency = 1 })
	task.delay(0.55, function()
		ring:Destroy()
	end)
end

---------------------------------------------------------------------------
-- CROSSHAIR
---------------------------------------------------------------------------
Lib.Crosshair = { Enabled = false, Size = 8, Gap = 4, Thickness = 2, Dot = false, Outline = true, Color = Color3.fromRGB(0, 255, 140) }

-- builds a crosshair centred in parent and returns its repaint function
function X.drawCrosshair(parent, screen)
	local function piece()
		local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Parent = parent })
		return f, new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Parent = f })
	end
	local pieces = {}
	for i = 1, 5 do
		local f, line = piece()
		pieces[i] = { f = f, line = line }
	end
	local sides = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
	local function paint()
		local c = Lib.Crosshair
		local on = not screen or c.Enabled
		for i, p in ipairs(pieces) do
			local f = p.f
			f.BackgroundColor3 = c.Color
			p.line.Enabled = c.Outline
			if i <= 4 then
				local dx, dy = sides[i][1], sides[i][2]
				local reach = c.Gap + c.Size / 2
				f.Visible = on and c.Size > 0
				f.Position = UDim2.new(0.5, dx * reach, 0.5, dy * reach)
				f.Size = dx ~= 0 and UDim2.fromOffset(c.Size, c.Thickness) or UDim2.fromOffset(c.Thickness, c.Size)
			else
				f.Visible = on and c.Dot
				f.Position = UDim2.fromScale(0.5, 0.5)
				f.Size = UDim2.fromOffset(c.Thickness + 1, c.Thickness + 1)
			end
		end
	end
	paint()
	return paint
end

function Lib:SetCrosshair(o)
	for k, v in pairs(o or {}) do
		if Lib.Crosshair[k] ~= nil then
			Lib.Crosshair[k] = v
		end
	end
	if Lib.Crosshair.Enabled and not (X.cross and X.cross.Gui.Parent) then
		local gui = makeGui("Crosshair", 900, true)
		X.cross = { Gui = gui, Paint = X.drawCrosshair(gui, true) }
	end
	if X.cross then
		X.cross.Paint()
	end
	if X.preview then
		X.preview()
	end
end

function X.packCrosshair()
	local copy = table.clone(Lib.Crosshair)
	copy.Color = copy.Color:ToHex()
	return copy
end

function X.unpackCrosshair(data)
	local copy = table.clone(data)
	local ok, color = pcall(Color3.fromHex, copy.Color)
	copy.Color = ok and color or nil
	Lib:SetCrosshair(copy)
end

---------------------------------------------------------------------------
-- TARGET CARD: shows what the calling script tells it
---------------------------------------------------------------------------
function Lib:TargetHUD()
	if X.target and X.target.Gui.Parent then
		return X.target
	end
	local gui = makeGui("Target", 800)
	local card = new("TextButton", {
		Name = "TargetCard",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromOffset(210, 62),
		Position = UDim2.new(0.5, 60, 0.6, 0),
		BorderSizePixel = 0,
		Visible = false,
		Parent = gui,
	}, { BackgroundColor3 = "Background" })
	corner(card, 8)
	stroke(card)
	local face = new("ImageLabel", { Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(8, 8), BorderSizePixel = 0, Parent = card }, { BackgroundColor3 = "SurfaceAlt" })
	corner(face, 6)
	local who = label(card, "", { Position = UDim2.fromOffset(62, 6), Size = UDim2.new(1, -70, 0, 18), Font = FONT_BOLD, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd })
	local info = label(card, "", { Position = UDim2.fromOffset(62, 24), Size = UDim2.new(1, -70, 0, 15), TextSize = 11 }, "SubText")
	local track = new("Frame", { Position = UDim2.fromOffset(62, 45), Size = UDim2.new(1, -72, 0, 8), BorderSizePixel = 0, Parent = card }, { BackgroundColor3 = "SurfaceAlt" })
	corner(track, 4)
	local bar = new("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = track })
	corner(bar, 4)
	draggable(card, card)
	X.placeWidget("Target card", card)

	local hud = { Gui = gui, Card = card }
	local shownId = nil
	-- data = { Name, UserId, Health, MaxHealth, Distance }
	local last = nil
	function hud:Set(data)
		if not data then
			return self:Hide()
		end
		last = data
		card.Visible = true
		who.Text = Lib.Streamer and "Player" or tostring(data.Name or "?")
		local max = math.max(tonumber(data.MaxHealth) or 100, 1)
		local health = math.clamp(tonumber(data.Health) or 0, 0, max)
		local text = string.format("%d / %d hp", math.floor(health + 0.5), math.floor(max + 0.5))
		if tonumber(data.Distance) then
			text = text .. string.format("   %.0f studs", data.Distance)
		end
		info.Text = text
		local part = health / max
		bar.BackgroundColor3 = TH().Error:Lerp(TH().Success, part)
		tween(bar, 0.2, { Size = UDim2.fromScale(part, 1) })
		local userId = not Lib.Streamer and data.UserId or nil
		if userId ~= shownId then
			shownId = userId
			face.Image = ""
			if shownId then
				local wanted = shownId
				task.spawn(function()
					local ok, image = pcall(function()
						return Players:GetUserThumbnailAsync(wanted, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
					end)
					if ok and shownId == wanted then
						face.Image = image
					end
				end)
			end
		end
	end
	function hud:Hide()
		card.Visible = false
	end
	X.onStream(card, function()
		if card.Visible and last then
			hud:Set(last)
		end
	end)
	X.target = hud
	return hud
end

---------------------------------------------------------------------------
-- SELECTED PLAYER: one selection shared by the menu and the calling script
---------------------------------------------------------------------------
X.selectionListeners = {}

-- call it from your own targeting code, or let the preview pick
function Lib:SelectPlayer(player)
	if player == Lib.SelectedPlayer then
		return
	end
	Lib.SelectedPlayer = player
	for _, listener in ipairs(X.selectionListeners) do
		if listener.Window.Gui and listener.Window.Gui.Parent then
			safe(listener.Fn, player)
		end
	end
end

local function rootOf(player)
	local ch = player and player.Character
	return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function studsTo(player)
	local mine, theirs = rootOf(LocalPlayer), rootOf(player)
	if mine and theirs then
		return (mine.Position - theirs.Position).Magnitude
	end
	return nil
end

function X.nearest()
	local best, bestDistance = nil, math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		local d = player ~= LocalPlayer and studsTo(player)
		if d and d < bestDistance then
			best, bestDistance = player, d
		end
	end
	return best
end

-- one list row per player: avatar, name and live distance
function X.playerRows(win, tab, playerOf)
	local live, clock = {}, 0
	local function distance(entry)
		local d = studsTo(entry.Player)
		entry.Label.Text = d and string.format("%.0f studs", d) or "--"
	end
	win:_conn(RunService.Heartbeat, function(dt)
		clock = clock + dt
		if clock < 0.5 or not (win.Open and tab.Active) then
			return
		end
		clock = 0
		for i = #live, 1, -1 do
			if live[i].Label.Parent and live[i].Label.Parent.Parent then
				distance(live[i])
			else
				table.remove(live, i)
			end
		end
	end)
	return function(button, opt)
		local player = playerOf(opt)
		local face = new("ImageLabel", {
			Name = "Face",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 5, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BorderSizePixel = 0,
			Visible = player ~= nil,
			Parent = button,
		}, { BackgroundColor3 = "SurfaceAlt" })
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = face })
		local name = label(button, plain(tostring(opt)), {
			Position = UDim2.fromOffset(player and 36 or 8, 0),
			Size = UDim2.new(1, player and -106 or -16, 1, 0),
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		if player then
			local far = label(button, "", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -6, 0, 0),
				Size = UDim2.new(0, 62, 1, 0),
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Right,
			}, "SubText")
			local entry = { Player = player, Label = far }
			table.insert(live, entry)
			distance(entry)
			if not Lib.Streamer then
				task.spawn(function()
					local ok, image = pcall(function()
						return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
					end)
					if ok and face.Parent and not Lib.Streamer then
						face.Image = image
					end
				end)
			end
		end
		return function(color)
			name.TextColor3 = color
		end
	end
end

-- o = { Name, Multi, Callback(player or {players}), Tooltip }
function Container:AddPlayerDropdown(o)
	o = o or {}
	local multi = o.Multi == true
	local win, tab = self.Window, self.Tab
	local byLabel, chosen = {}, {} -- chosen survives renames and list rebuilds

	local function labelOf(player)
		if Lib.Streamer then
			return Lib:Alias(player)
		end
		return player.DisplayName .. "  (@" .. player.Name .. ")"
	end
	local function options(leaving)
		byLabel = {}
		local list = {}
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player ~= leaving then
				local text = labelOf(player)
				byLabel[text] = player
				table.insert(list, text)
			end
		end
		table.sort(list)
		return list
	end
	local function picked()
		if multi then
			local t = {}
			for player in pairs(chosen) do
				table.insert(t, player)
			end
			return t
		end
		return next(chosen)
	end

	local first = options()
	local picker = self:AddDropdown({
		NoSave = true,
		Name = o.Name or "Player",
		Tooltip = o.Tooltip,
		Multi = multi,
		Search = true,
		RowHeight = TOUCH and 40 or 32,
		Row = X.playerRows(win, tab, function(text)
			return byLabel[text]
		end),
		Options = first,
		Callback = function(v)
			table.clear(chosen)
			if multi then
				for _, text in ipairs(v) do
					if byLabel[text] then
						chosen[byLabel[text]] = true
					end
				end
			elseif byLabel[v] then
				chosen[byLabel[v]] = true
			end
			safe(o.Callback, picked())
		end,
	})

	local function rebuild(leaving)
		picker:Refresh(options(leaving))
		local texts = {}
		for player in pairs(chosen) do
			table.insert(texts, labelOf(player))
		end
		if multi then
			picker:Set(texts, true)
		else
			picker:Set(texts[1], true)
		end
	end
	win:_conn(Players.PlayerAdded, function()
		rebuild()
	end)
	win:_conn(Players.PlayerRemoving, function(player)
		local had = chosen[player]
		chosen[player] = nil
		rebuild(player)
		if had then
			safe(o.Callback, picked())
		end
	end)
	X.onStream(self.Frame, function()
		rebuild()
	end)

	local obj = {}
	function obj:Get()
		return picked()
	end
	function obj:Set(v, silent)
		table.clear(chosen)
		for _, player in ipairs(multi and (v or {}) or { v }) do
			chosen[player] = true
		end
		rebuild()
		if not silent then
			safe(o.Callback, picked())
		end
	end
	return obj
end

-- 3D preview that follows the selected player, with a list to choose from.
-- o = { Height, Callback(player), Auto = true (start on "Auto (nearest)") }
function Container:AddPlayerPreview(o)
	o = o or {}
	local AUTO = "Auto (nearest)"
	local win, tab = self.Window, self.Tab
	local byLabel = {}
	local auto = o.Auto ~= false
	local picker

	local function labelOf(player)
		if Lib.Streamer then
			return Lib:Alias(player)
		end
		return player.DisplayName .. "  (@" .. player.Name .. ")"
	end
	local function options(leaving)
		byLabel = {}
		local list = {}
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player ~= leaving then
				local text = labelOf(player)
				byLabel[text] = player
				table.insert(list, text)
			end
		end
		table.sort(list)
		table.insert(list, 1, AUTO)
		return list
	end

	local view = self:AddAvatar({ Height = o.Height or 240, UseCharacter = true, AutoRotate = o.AutoRotate })
	local info = self:AddLabel("")
	local first = options()
	picker = self:AddDropdown({
		NoSave = true,
		Name = "Player",
		Search = true,
		RowHeight = TOUCH and 40 or 32,
		Row = X.playerRows(win, tab, function(text)
			return byLabel[text]
		end),
		Options = first,
		Default = auto and AUTO or nil,
		Callback = function(v)
			auto = v == AUTO
			if auto then
				Lib:SelectPlayer(X.nearest())
			elseif byLabel[v] then
				Lib:SelectPlayer(byLabel[v])
			end
		end,
	})

	local function describe()
		local player = Lib.SelectedPlayer
		if not player then
			info:Set("No player selected")
			return
		end
		local parts = { Lib:Alias(player) }
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hum then
			table.insert(parts, string.format("%.0f hp", hum.Health))
		end
		local d = studsTo(player)
		if d then
			table.insert(parts, string.format("%.0f studs", d))
		end
		if player.Team then
			table.insert(parts, player.Team.Name)
		end
		info:Set(table.concat(parts, "  |  "))
	end

	local function show(player)
		if player then
			view:SetUser(player.UserId)
		end
		describe()
		safe(o.Callback, player)
	end
	table.insert(X.selectionListeners, {
		Window = win,
		Fn = function(player)
			-- chosen by the script: the list follows and stops auto picking
			if player and picker:Get() ~= AUTO then
				picker:Set(labelOf(player), true)
			end
			show(player)
		end,
	})

	X.onStream(view.Frame or self.Frame, function()
		picker:Refresh(options())
		if not auto and Lib.SelectedPlayer then
			picker:Set(labelOf(Lib.SelectedPlayer), true)
		end
		describe()
	end)
	win:_conn(Players.PlayerAdded, function()
		picker:Refresh(options())
	end)
	win:_conn(Players.PlayerRemoving, function(player)
		picker:Refresh(options(player))
		if Lib.SelectedPlayer == player then
			Lib:SelectPlayer(nil)
		end
	end)
	-- someone who respawns gets a fresh preview
	local lastCharacter, clock = nil, 0
	win:_conn(RunService.Heartbeat, function(dt)
		clock = clock + dt
		if clock < 0.5 or not (win.Open and tab.Active) then
			return
		end
		clock = 0
		if auto then
			Lib:SelectPlayer(X.nearest())
		end
		local player = Lib.SelectedPlayer
		local character = player and player.Character
		if character and lastCharacter and lastCharacter.Player == player and lastCharacter.Model ~= character then
			view:SetUser(player.UserId)
		end
		lastCharacter = character and { Player = player, Model = character } or nil
		describe()
	end)

	if Lib.SelectedPlayer then
		show(Lib.SelectedPlayer)
	else
		describe()
		if auto then
			Lib:SelectPlayer(X.nearest())
		end
	end

	return {
		View = view,
		Set = function(_, player)
			auto = false
			if player then
				picker:Set(labelOf(player), true)
			end
			Lib:SelectPlayer(player)
		end,
		Get = function()
			return Lib.SelectedPlayer
		end,
	}
end

---------------------------------------------------------------------------
-- DEPENDENT OPTIONS
--   local aim = section:AddToggle({ Name = "Aimbot" })
--   local extra = section:When(aim)      -- When(aim, false): shown while off
--   extra:AddSlider(...)
---------------------------------------------------------------------------
function Container:When(toggle, wanted)
	assert(type(toggle) == "table" and toggle.Watch, "When() needs a toggle")
	wanted = wanted ~= false
	local wrap = new("Frame", {
		Name = "When",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(self),
		Parent = self.Frame,
	})
	new("UIListLayout", { Padding = UDim.new(0, M.Gap), SortOrder = Enum.SortOrder.LayoutOrder, Parent = wrap })
	local inner = setmetatable({
		Window = self.Window,
		Tab = self.Tab,
		Frame = wrap,
		Group = self.Group,
		Anchor = self.Anchor,
		Gate = { Row = toggle._row, Open = function()
			return wrap.Visible
		end },
		_order = 0,
	}, Container)
	toggle:Watch(function(state)
		wrap.Visible = state == wanted
	end)
	return inner
end

---------------------------------------------------------------------------
-- ARRANGE SCREEN: drag every floating widget, with magnetic guides
---------------------------------------------------------------------------
X.layout = {}

function X.widgets()
	local list = {}
	if Lib._wm and Lib._wm.Frame then
		list["Watermark"] = Lib._wm.Frame
	end
	if X.listFrame and X.listFrame.Parent then
		list["Keybinds"] = X.listFrame
	end
	if X.island and X.island.Gui.Parent then
		list["Island"] = X.island.Pill
	end
	if X.target and X.target.Gui.Parent then
		list["Target card"] = X.target.Card
	end
	if X.hudRoot and X.hudRoot.Parent then
		list["Active deck"] = X.hudRoot
	end
	if X.wheelButton and X.wheelButton.Parent then
		list["Wheel button"] = X.wheelButton
	end
	return list
end

function X.placeWidget(name, frame)
	local at = X.layout and X.layout[name]
	if type(at) == "table" and #at == 4 then
		frame.Position = UDim2.new(at[1], at[2], at[3], at[4])
		clampToScreen(frame)
	end
end

function X.applyLayout()
	for name, frame in pairs(X.widgets()) do
		X.placeWidget(name, frame)
	end
end

local function magnet(value, size, area)
	for _, stop in ipairs({ 8, (area - size) / 2, area - size - 8 }) do
		if math.abs(value - stop) < 12 then
			return stop, stop
		end
	end
	return math.clamp(value, 0, math.max(area - size, 0)), nil
end

function Window:ArrangeScreen()
	if X.arrange then
		return
	end
	self:Toggle(false)

	-- widgets that are usually hidden show up for the occasion
	local restore = {}
	if Lib._wm then
		local gui, was = Lib._wm.Gui, Lib._wm.Gui.Enabled
		gui.Enabled = true
		table.insert(restore, function()
			gui.Enabled = was
		end)
	end
	if not (Lib.KeybindListVisible and X.listGui and X.listGui.Parent) then
		Lib:SetKeybindList(true)
		table.insert(restore, function()
			Lib:SetKeybindList(false)
		end)
	end
	local card = Lib:TargetHUD()
	if not card.Card.Visible then
		card:Set({ Name = "Target", Health = 70, MaxHealth = 100, Distance = 20 })
		table.insert(restore, function()
			card:Hide()
		end)
	end

	local gui = makeGui("Arrange", 2500, true)
	local shade = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Active = true,
		Parent = gui,
	})
	local vertical = new("Frame", { Size = UDim2.new(0, 1, 1, 0), BorderSizePixel = 0, Visible = false, Parent = shade }, { BackgroundColor3 = "Accent" })
	local horizontal = new("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Visible = false, Parent = shade }, { BackgroundColor3 = "Accent" })
	label(shade, "Drag the widgets. They snap to edges and center.", {
		Position = UDim2.new(0, 0, 0.5, -46),
		Size = UDim2.new(1, 0, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Color3.new(1, 1, 1),
	})

	local handles = {}
	local function follow()
		local base = gui.AbsolutePosition
		for frame, handle in pairs(handles) do
			local pos, size = frame.AbsolutePosition, frame.AbsoluteSize
			handle.Position = UDim2.fromOffset(pos.X - base.X, pos.Y - base.Y)
			handle.Size = UDim2.fromOffset(math.max(size.X, 40), math.max(size.Y, 24))
		end
	end

	local defaults = {}
	for name, frame in pairs(X.widgets()) do
		defaults[name] = frame.Position
		local handle = new("TextButton", {
			Name = "Handle",
			Text = name,
			Font = FONT_BOLD,
			TextSize = 11,
			TextColor3 = Color3.new(1, 1, 1),
			TextTransparency = 0.2,
			AutoButtonColor = false,
			BackgroundTransparency = 0.85,
			BorderSizePixel = 0,
			Parent = gui,
		}, { BackgroundColor3 = "Accent" })
		stroke(handle, "Accent")
		handles[frame] = handle
		handle.InputBegan:Connect(function(input)
			if not isDown(input) then
				return
			end
			local start, from = input.Position, frame.Position
			local parent = frame.Parent
			local origin, area, size = parent.AbsolutePosition, parent.AbsoluteSize, frame.AbsoluteSize
			local left, top = frame.AbsolutePosition.X - origin.X, frame.AbsolutePosition.Y - origin.Y
			watchPointer(input, function(i)
				local d = i.Position - start
				local x, lineX = magnet(left + d.X, size.X, area.X)
				local y, lineY = magnet(top + d.Y, size.Y, area.Y)
				frame.Position = UDim2.new(from.X.Scale, from.X.Offset + x - left, from.Y.Scale, from.Y.Offset + y - top)
				vertical.Visible = lineX ~= nil
				horizontal.Visible = lineY ~= nil
				if lineX then
					vertical.Position = UDim2.fromOffset(lineX + size.X / 2, 0)
				end
				if lineY then
					horizontal.Position = UDim2.fromOffset(0, lineY + size.Y / 2)
				end
				follow()
			end, function()
				vertical.Visible, horizontal.Visible = false, false
				local at = frame.Position
				X.layout[name] = { at.X.Scale, at.X.Offset, at.Y.Scale, at.Y.Offset }
				if name == "Active deck" then
					local screen = X.hudArea()
					X.hudPos = { x = at.X.Offset / screen.X, y = at.Y.Offset / screen.Y }
				end
			end)
		end)
	end
	follow()
	task.delay(0.1, follow)

	local arrange = { Gui = gui }
	function arrange.Finish()
		if X.arrange ~= arrange then
			return
		end
		X.arrange = nil
		gui:Destroy()
		for _, undo in ipairs(restore) do
			safe(undo)
		end
		if not self.Open then
			self:Toggle(true)
		end
	end
	X.arrange = arrange

	local function button(text, x, fn)
		local b = new("TextButton", {
			Name = text,
			Text = text,
			Font = FONT_BOLD,
			TextSize = 14,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, x, 0.5, 0),
			Size = UDim2.fromOffset(100, 34),
			Parent = gui,
		}, { BackgroundColor3 = "Surface", TextColor3 = "Text" })
		corner(b, 8)
		stroke(b, "Accent")
		b.Activated:Connect(fn)
	end
	button("Done", -56, function()
		arrange.Finish()
	end)
	button("Reset", 56, function()
		X.layout = {}
		X.hudPos = nil
		for name, frame in pairs(X.widgets()) do
			if defaults[name] then
				frame.Position = defaults[name]
			end
		end
		X.placeDeck()
		follow()
	end)
end

---------------------------------------------------------------------------
-- AUTO LITE: heavy effects go off when the FPS stays low
---------------------------------------------------------------------------
Lib.LiteBelow = 30

-- switches off what costs frames and remembers it
function Window:_enterLite()
	if self._lite then
		return {}
	end
	local undo, names = {}, {}
	local function off(active, name, stop, start)
		if active then
			safe(stop)
			table.insert(undo, start)
			table.insert(names, name)
		end
	end
	off(self.Constellation, "constellation", function()
		self:SetConstellation(false)
	end, function()
		self:SetConstellation(true)
	end)
	off(self.Spotlight, "spotlight", function()
		self:SetSpotlight(false)
	end, function()
		self:SetSpotlight(true)
	end)
	off(self.BorderLight, "border light", function()
		self:SetBorderLight(false)
	end, function()
		self:SetBorderLight(true)
	end)
	off(self.BlurEnabled, "frosted glass", function()
		self:SetBlur(false)
	end, function()
		self:SetBlur(true)
	end)
	local mode = X.gradientMode()
	off(mode == "Moving" or mode == "Rainbow", "moving gradient", function()
		Lib:SetGradientMode("Static")
	end, function()
		Lib:SetGradientMode(mode)
	end)
	off(Lib.Rainbow, "rainbow", function()
		Lib:SetRainbow(false)
	end, function()
		Lib:SetRainbow(true)
	end)
	if #names > 0 then
		-- small ones go along only when something heavy was on
		local wave, animations = self.Wave, self.Animations
		self.Wave, self.Animations = false, false
		table.insert(undo, function()
			self.Wave, self.Animations = wave, animations
		end)
		self._lite = undo
	end
	return names
end

function Window:_leaveLite()
	local undo = self._lite
	if not undo then
		return
	end
	self._lite = nil
	for _, start in ipairs(undo) do
		safe(start)
	end
end

function Window:SetAutoLite(on)
	self.AutoLite = on == true
	if not self.AutoLite then
		if self._liteConn then
			self._liteConn:Disconnect()
			self._liteConn = nil
		end
		self:_leaveLite()
		return
	end
	if self._liteConn then
		return
	end
	self._liteGrace = os.clock() + 5 -- loading stutters do not count
	local frames, elapsed, slow = 0, 0, 0
	self._liteConn = RunService.Heartbeat:Connect(function(dt)
		frames, elapsed = frames + 1, elapsed + dt
		if elapsed < 1 then
			return
		end
		local fps = frames / elapsed
		frames, elapsed = 0, 0
		if os.clock() < self._liteGrace or self._lite then
			slow = 0
			return
		end
		slow = fps < Lib.LiteBelow and slow + 1 or 0
		if slow >= 3 then
			slow = 0
			local names = self:_enterLite()
			if #names > 0 then
				Lib:Notify({
					Title = "Lite mode",
					Content = "Low FPS. Turned off: " .. table.concat(names, ", ") .. ". Turn off Auto lite mode to bring them back.",
					Type = "Warning",
					Duration = 10,
				})
			end
		end
	end)
	table.insert(self._conns, self._liteConn)
end

---------------------------------------------------------------------------
-- QUICK WHEEL: hold the key (or the round button on touch), point at a
-- slot, release to switch it. Up to 8 slots.
--   toggle:PinToWheel("zap")     or right click a toggle in the menu
-- With nothing pinned, the first 8 toggles are used.
---------------------------------------------------------------------------
local SLOTS, R_IN, R_OUT, DEAD = 8, 84, 190, 58
local WHEEL_SIZE = R_OUT * 2 + 40

function Window:PinToWheel(id, on)
	self.WheelPins = self.WheelPins or {}
	local at = table.find(self.WheelPins, id)
	if on then
		if at then
			return true
		end
		if #self.WheelPins >= SLOTS then
			return false
		end
		table.insert(self.WheelPins, id)
	elseif at then
		table.remove(self.WheelPins, at)
	end
	return true
end

function Window:_wheelItems()
	local all, items = self._wheelAll or {}, {}
	for _, id in ipairs(self.WheelPins or {}) do
		for _, entry in ipairs(all) do
			if entry.Id == id then
				table.insert(items, entry)
				break
			end
		end
	end
	if #items == 0 then
		for i = 1, math.min(SLOTS, #all) do
			items[i] = all[i]
		end
	end
	return items
end

-- which slot the pointer is aiming at: slot 1 is on top, clockwise
local function sector(dx, dy, count)
	if dx * dx + dy * dy < DEAD * DEAD then
		return nil
	end
	local turn = (math.atan2(dx, -dy) / (math.pi * 2)) % 1
	return math.floor(turn * count + 0.5) % count + 1
end

-- Part of a ring made of thin rotated strips (Roblox has no arc shape).
-- from/to are radians, 0 pointing up, clockwise. gap is in pixels.
local function ringSlice(parent, from, to, rIn, rOut, bands, gap)
	local strips = {}
	local depth = (rOut - rIn) / bands
	local step = math.rad(1.6)
	for band = 0, bands - 1 do
		local inner = rIn + band * depth
		local mid = inner + depth / 2
		local width = math.ceil((inner + depth) * step) + 1
		local pad = (gap / 2 + width / 2) / inner -- never crosses into the gap
		local lo, hi = from + pad, to - pad
		local count = math.max(1, math.ceil((hi - lo) / step))
		for j = 0, count do
			local angle = lo + (hi - lo) * j / count
			table.insert(strips, new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, math.sin(angle) * mid, 0.5, -math.cos(angle) * mid),
				Size = UDim2.fromOffset(width, math.ceil(depth) + 1),
				Rotation = math.deg(angle),
				BorderSizePixel = 0,
				Parent = parent,
			}))
		end
	end
	-- one straight strip along each side makes the gap between slots even
	if gap > 0 then
		local edge, mid = 7, (rIn + rOut) / 2
		for _, side in ipairs({ { from, 1 }, { to, -1 } }) do
			local angle, off = side[1], side[2] * (gap / 2 + edge / 2)
			table.insert(strips, new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(
					0.5, math.sin(angle) * mid + math.cos(angle) * off,
					0.5, -math.cos(angle) * mid + math.sin(angle) * off
				),
				Size = UDim2.fromOffset(edge, math.floor(rOut - rIn)),
				Rotation = math.deg(angle),
				BorderSizePixel = 0,
				Parent = parent,
			}))
		end
	end
	return strips
end

function Window:OpenWheel()
	if self._wheel or not self.WheelEnabled then
		return
	end
	local items = self:_wheelItems()
	if #items == 0 then
		return
	end
	local gui = makeGui("Wheel", 2400, true)
	local wheel = { Gui = gui, Items = items, Slots = {} }
	self._wheel = wheel

	local shade = new("TextButton", {
		Name = "Shade",
		Text = "",
		AutoButtonColor = false,
		Modal = true, -- frees the mouse in first person games
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = gui,
	})
	tween(shade, 0.15, { BackgroundTransparency = 0.4 })
	local hub = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(WHEEL_SIZE, WHEEL_SIZE),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local screen = gui.AbsoluteSize
	local fit = 1
	if screen.X > 0 then
		fit = math.min(1, (math.min(screen.X, screen.Y) - 12) / WHEEL_SIZE)
	end
	wheel.Fit = fit
	local scale = new("UIScale", { Scale = fit * 0.82, Parent = hub })
	tween(scale, 0.18, { Scale = fit }, Enum.EasingStyle.Quint)

	-- a CanvasGroup makes the overlapping strips fade as one solid shape
	local function group(name, z)
		local g = new("CanvasGroup", {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = z,
			Parent = hub,
		})
		return g, new("UIScale", { Parent = g })
	end

	local count = #items
	local slice = math.pi * 2 / count
	local gap = count > 1 and 6 or 0

	for i, entry in ipairs(items) do
		local angle = (i - 1) * slice
		local body, grow = group("Slot", 1)
		local fill = ringSlice(body, angle - slice / 2, angle + slice / 2, R_IN, R_OUT, 3, gap)
		-- outer arc, lit while the feature is on
		local rim = ringSlice(body, angle - slice / 2, angle + slice / 2, R_OUT + 3, R_OUT + 9, 1, gap + 6)

		local mid = (R_IN + R_OUT) / 2
		local holder = new("Frame", {
			Name = "Label",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, math.sin(angle) * mid, 0.5, -math.cos(angle) * mid),
			Size = UDim2.fromOffset(92, 66),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = hub,
		})
		local icon = entry.Icon and iconImage(holder, entry.Icon, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.fromOffset(30, 30),
		})
		local text = label(holder, plain(entry.Name), {
			Position = UDim2.fromOffset(0, icon and 33 or 6),
			Size = UDim2.new(1, 0, 0, icon and 18 or 36),
			Font = FONT_BOLD,
			TextSize = icon and 12 or 15,
			TextWrapped = not icon,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		local flag = label(holder, "", {
			Position = UDim2.fromOffset(0, icon and 51 or 46),
			Size = UDim2.new(1, 0, 0, 14),
			Font = FONT_BOLD,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		wheel.Slots[i] = { Body = body, Grow = grow, Fill = fill, Rim = rim, Icon = icon, Text = text, Flag = flag }
	end

	local function disc(size, color, x, y, z)
		local f = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, x, 0.5, y),
			Size = UDim2.fromOffset(size, size),
			BorderSizePixel = 0,
			ZIndex = z,
			Parent = hub,
		}, { BackgroundColor3 = color })
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
		return f
	end

	local center = disc((R_IN - 14) * 2, "Background", 0, 0, 2)
	center.BackgroundTransparency = 0.08
	stroke(center, "Stroke")
	local function line(y, height, size, font, theme)
		return label(center, "", {
			Position = UDim2.new(0, 8, 0.5, y),
			Size = UDim2.new(1, -16, 0, height),
			Font = font,
			TextSize = size,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
		}, theme)
	end
	local title = line(-30, 36, 15, FONT_BOLD)
	local state = line(10, 16, 12, FONT_BOLD)
	local hint = line(30, 14, 10, FONT_BOLD, "SubText")
	-- small dot riding between the center and the ring, toward the aim
	local dot = disc(8, "Accent", 0, 0, 3)

	local function paint()
		local t = TH()
		for i, slot in ipairs(wheel.Slots) do
			local on = items[i].Obj:Get()
			local aimed = wheel.Aim == i
			local color = aimed and t.Accent or (on and t.Surface:Lerp(t.Accent, 0.2) or t.Surface)
			for _, strip in ipairs(slot.Fill) do
				strip.BackgroundColor3 = color
			end
			for _, strip in ipairs(slot.Rim) do
				strip.BackgroundColor3 = t.Accent
				strip.Visible = on or aimed
			end
			local ink = aimed and t.OnAccent or t.Text
			slot.Text.TextColor3 = ink
			slot.Flag.TextColor3 = aimed and t.OnAccent or (on and t.Accent or t.SubText)
			slot.Flag.Text = on and "ON" or "OFF"
			if slot.Icon then
				slot.Icon.ImageColor3 = ink
			end
			tween(slot.Body, 0.1, { GroupTransparency = aimed and 0 or 0.12 })
			tween(slot.Grow, 0.14, { Scale = aimed and 1.045 or 1 }, Enum.EasingStyle.Back)
		end
		local entry = wheel.Aim and items[wheel.Aim]
		title.Text = entry and plain(entry.Name) or "Quick wheel"
		if entry then
			local on = entry.Obj:Get()
			state.Text = on and "ON" or "OFF"
			state.TextColor3 = on and t.Success or t.SubText
			hint.Text = on and "release: off" or "release: on"
		else
			state.Text = ""
			hint.Text = "center cancels"
		end
		dot.Visible = entry ~= nil
		if entry then
			local angle = (wheel.Aim - 1) * slice
			dot.Position = UDim2.new(0.5, math.sin(angle) * (R_IN - 7), 0.5, -math.cos(angle) * (R_IN - 7))
		end
	end

	-- screen position of the pointer against the middle of the screen
	function wheel.Point(x, y)
		local size = gui.AbsoluteSize
		local zoom = math.max(fit, 0.1)
		local aim = sector((x - size.X / 2) / zoom, (y - size.Y / 2) / zoom, count)
		if aim ~= wheel.Aim then
			wheel.Aim = aim
			if aim then
				Lib:PlaySound("Click")
			end
			paint()
		end
	end

	if not self._lite then
		wheel.Blur = new("BlurEffect", { Name = "ZenWareUI_WheelBlur", Size = 0, Parent = game:GetService("Lighting") })
		tween(wheel.Blur, 0.2, { Size = 12 })
	end
	paint()
	return wheel
end

-- apply = true switches the aimed slot
function Window:CloseWheel(apply)
	local wheel = self._wheel
	if not wheel then
		return
	end
	self._wheel = nil
	if wheel.Blur then
		wheel.Blur:Destroy()
	end
	wheel.Gui:Destroy()
	local entry = apply and wheel.Aim and wheel.Items[wheel.Aim]
	if entry then
		entry.Obj:Set(not entry.Obj:Get())
	end
end

-- input positions leave out the top bar; the wheel covers it
local function screenPoint(input)
	local inset = game:GetService("GuiService"):GetGuiInset()
	return input.Position.X, input.Position.Y + inset.Y
end

function Window:SetQuickWheel(on, key)
	self.WheelEnabled = on == true
	self.WheelKey = key or self.WheelKey or Enum.KeyCode.Q
	X.queueKeyCheck(self)
	if not self.WheelEnabled then
		self:CloseWheel(false)
	end
	if self.WheelEnabled and not self._wheelWired then
		self._wheelWired = true
		self:_conn(UserInputService.InputBegan, function(input, processed)
			if not processed and input.KeyCode == self.WheelKey then
				self:OpenWheel()
			end
		end)
		self:_conn(UserInputService.InputEnded, function(input)
			if input.KeyCode == self.WheelKey and self._wheel and not self._wheel.Held then
				self:CloseWheel(true)
			end
		end)
		self:_conn(UserInputService.InputChanged, function(input)
			local wheel = self._wheel
			local kind = input.UserInputType
			if wheel and (kind == Enum.UserInputType.MouseMovement or kind == Enum.UserInputType.Touch) then
				wheel.Point(screenPoint(input))
			end
		end)
	end
	if TOUCH and self.WheelEnabled and not (X.wheelButton and X.wheelButton.Parent) then
		local gui = makeGui("WheelButton", 95)
		local b = new("TextButton", {
			Name = "WheelButton",
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -52, 0.55, 0),
			Size = UDim2.fromOffset(52, 52),
			BorderSizePixel = 0,
			Parent = gui,
		}, { BackgroundColor3 = "Surface" })
		new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = b })
		stroke(b, "Accent")
		local icon = iconImage(b, "zap", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 24),
		})
		bind(icon, "ImageColor3", "Accent")
		X.wheelButton = b
		X.placeWidget("Wheel button", b)
		-- press, slide toward a slot, lift. A plain tap cancels.
		b.InputBegan:Connect(function(input)
			if not isDown(input) then
				return
			end
			local wheel = self:OpenWheel()
			if not wheel then
				return
			end
			wheel.Held = true
			watchPointer(input, function(i)
				if self._wheel == wheel then
					wheel.Point(screenPoint(i))
				end
			end, function()
				if self._wheel == wheel then
					self:CloseWheel(true)
				end
			end)
		end)
	end
	if X.wheelButton then
		X.wheelButton.Visible = self.WheelEnabled
	end
end

---------------------------------------------------------------------------
-- STREAMER MODE: hides names and avatars drawn by the library
--   ZenWare:SetStreamer(true)
--   ZenWare:Alias(player)  -- "Player 2" while on, DisplayName while off
---------------------------------------------------------------------------
X.streamUpdates, X.aliases, X.aliasCount = {}, {}, 0

-- fn(on) runs now if the mode is on, and on every change while inst exists
function X.onStream(inst, fn)
	table.insert(X.streamUpdates, { Inst = inst, Fn = fn })
	if Lib.Streamer then
		fn(true)
	end
end

function Lib:Alias(player)
	if not Lib.Streamer then
		return player.DisplayName
	end
	local n = X.aliases[player.UserId]
	if not n then
		X.aliasCount = X.aliasCount + 1
		n = X.aliasCount
		X.aliases[player.UserId] = n
	end
	return "Player " .. n
end

function Lib:SetStreamer(on)
	on = on == true
	if on == (Lib.Streamer == true) then
		return
	end
	Lib.Streamer = on
	for _, item in ipairs(X.streamUpdates) do
		if item.Inst.Parent then
			safe(item.Fn, on)
		end
	end
end

---------------------------------------------------------------------------
-- FIRST RUN TOUR: three steps, shown once per ConfigFolder
--   CreateWindow({ Tour = false }) turns it off; Window:StartTour() replays
---------------------------------------------------------------------------
function Window:_maybeTour()
	if self._tourChecked or not self.TourEnabled or not self.Open then
		return
	end
	if not (self.Gui and self.Gui.Parent) then
		return
	end
	self._tourChecked = true
	local mark = X.folder(self) .. "/tourseen.txt"
	if Lib._toured or X.read(mark) then
		return
	end
	Lib._toured = true
	X.ensure(X.folder(self))
	X.write(mark, "1")
	self:StartTour()
end

function Window:EndTour()
	local tour = self._tour
	if tour then
		self._tour = nil
		tour.Gui:Destroy()
	end
end

function Window:StartTour()
	self:EndTour()
	if not self.Open then
		return
	end
	local steps = {
		{
			Title = "Search",
			Text = "Type the name of any option. It looks through every tab and takes you there.",
			Target = function()
				return self.Search
			end,
		},
		{
			Title = "Quick wheel",
			Text = TOUCH and "Press the round button, slide to a feature and lift your finger."
				or ("Hold " .. (self.WheelKey and self.WheelKey.Name or "Q") .. ", point and release. Right click a toggle to put it there."),
			Target = function()
				return TOUCH and X.wheelButton or nil
			end,
		},
		{
			Title = "Configs",
			Text = self._settingsTab and "Save your setup here and turn on auto load to keep it."
				or "Save your setup and load it next time.",
			Target = function()
				return self._settingsTab and self._settingsTab.Button
			end,
		},
	}
	if self.WheelEnabled ~= true then
		table.remove(steps, 2)
	end

	local gui = makeGui("Tour", 2300, true)
	local tour = { Gui = gui, Step = 0 }
	self._tour = tour
	local root = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = gui })
	local shades = {}
	for i = 1, 4 do
		shades[i] = new("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Modal = i == 1,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			Parent = root,
		})
	end
	local ring = new("Frame", { BackgroundTransparency = 1, Parent = root })
	corner(ring, 8)
	local edge = stroke(ring, "Accent")
	edge.Thickness = 2
	local card = new("Frame", { Size = UDim2.fromOffset(286, 130), BorderSizePixel = 0, ZIndex = 5, Parent = root }, { BackgroundColor3 = "Background" })
	corner(card, 8)
	stroke(card, "Accent")
	local head = label(card, "", { Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -70, 0, 20), Font = FONT_BOLD, TextSize = 15 }, "Accent")
	local count = label(card, "", { Position = UDim2.new(1, -54, 0, 10), Size = UDim2.fromOffset(40, 20), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right }, "SubText")
	local body = label(card, "", {
		Position = UDim2.fromOffset(14, 34),
		Size = UDim2.new(1, -28, 0, 52),
		TextSize = 13,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	local function button(text, x, width, color, ink)
		local b = new("TextButton", {
			Text = text,
			Font = FONT_BOLD,
			TextSize = 13,
			AutoButtonColor = false,
			Position = UDim2.new(1, x, 1, -38),
			Size = UDim2.fromOffset(width, 28),
			BorderSizePixel = 0,
			Parent = card,
		}, { BackgroundColor3 = color, TextColor3 = ink })
		corner(b, 6)
		return b
	end
	local nextButton = button("Next", -94, 80, "Accent", "OnAccent")
	local skip = button("Skip", -174, 72, "SurfaceAlt", "SubText")

	local function place()
		local step = steps[tour.Step]
		if not step then
			return
		end
		local screen = root.AbsoluteSize
		local sw, sh = screen.X > 0 and screen.X or 1280, screen.Y > 0 and screen.Y or 720
		local target = step.Target()
		local x, y, w, h = sw / 2, sh / 2, 0, 0
		if target and target.Parent and target.AbsoluteSize.X > 0 then
			local at = target.AbsolutePosition - root.AbsolutePosition
			x, y = at.X - 5, at.Y - 5
			w, h = target.AbsoluteSize.X + 10, target.AbsoluteSize.Y + 10
		end
		local function set(f, px, py, pw, ph)
			f.Position = UDim2.fromOffset(px, py)
			f.Size = UDim2.fromOffset(math.max(pw, 0), math.max(ph, 0))
		end
		set(shades[1], 0, 0, sw, y)
		set(shades[2], 0, y + h, sw, sh - y - h)
		set(shades[3], 0, y, x, h)
		set(shades[4], x + w, y, sw - x - w, h)
		set(ring, x, y, w, h)
		ring.Visible = w > 0
		local cw = math.min(286, sw - 16)
		card.Size = UDim2.fromOffset(cw, 130)
		local cx, cy = (sw - cw) / 2, (sh - 130) / 2
		if w > 0 then
			cx = math.clamp(x + w / 2 - cw / 2, 8, math.max(sw - cw - 8, 8))
			cy = y + h + 10
			if cy + 130 > sh - 8 then
				cy = math.max(y - 140, 8)
			end
		end
		card.Position = UDim2.fromOffset(cx, cy)
	end
	tour.Place = place

	function tour.Next()
		tour.Step = tour.Step + 1
		local step = steps[tour.Step]
		if not step then
			return self:EndTour()
		end
		head.Text = step.Title
		body.Text = step.Text
		count.Text = tour.Step .. "/" .. #steps
		nextButton.Text = tour.Step == #steps and "Done" or "Next"
		skip.Visible = tour.Step < #steps
		place()
	end
	nextButton.Activated:Connect(tour.Next)
	skip.Activated:Connect(function()
		self:EndTour()
	end)
	-- follows the window if it is dragged or still animating
	local follow
	follow = RunService.RenderStepped:Connect(function()
		if self._tour ~= tour then
			follow:Disconnect()
			return
		end
		place()
	end)
	tour.Next()
	return tour
end

-- every key shared by two or more shortcuts of this window:
--   { { Key = Enum.KeyCode.Q, Names = { "Quick wheel", "Fly" } }, ... }
function Window:GetKeyConflicts()
	local byKey, order, mine = {}, {}, {}
	local function add(key, name, entry)
		if not key then
			return
		end
		if not byKey[key] then
			byKey[key] = { Key = key, Names = {}, Binds = {} }
			table.insert(order, key)
		end
		table.insert(byKey[key].Names, name)
		if entry then
			table.insert(byKey[key].Binds, entry)
		end
	end
	local hasMenu = false
	for _, entry in ipairs(X.binds) do
		if entry.Window == self then
			table.insert(mine, entry)
			hasMenu = hasMenu or entry.IsMenu
			add(entry.Used(), plain(entry.Name), entry)
		end
	end
	if not hasMenu then
		add(self.ToggleKey, "Menu key")
	end
	if self.WheelEnabled then
		add(self.WheelKey, "Quick wheel")
	end
	local list = {}
	for _, key in ipairs(order) do
		if #byKey[key].Names > 1 then
			table.insert(list, byKey[key])
		end
	end
	return list, mine
end

---------------------------------------------------------------------------
-- THEME WAVE: the new background spreads in a circle from the last click
---------------------------------------------------------------------------
function Window:ThemeWave(name, after)
	local function commit()
		Lib:SetTheme(name)
		safe(after)
	end
	local theme = Lib.Themes[name]
	local clip = self._clip
	if not theme or name == Lib.CurrentTheme or not (self.Open and clip and clip.Parent)
		or self._lite or self.Animations == false then
		return commit()
	end
	if self._waveDisc then
		self._waveDisc:Destroy()
	end
	local zoom = math.max(self.Scale.Scale, 0.1)
	local point = self._lastPoint
	local w, h = clip.AbsoluteSize.X / zoom, clip.AbsoluteSize.Y / zoom
	local x, y = w / 2, h / 2
	if point then
		x = math.clamp((point.X - clip.AbsolutePosition.X) / zoom, 0, w)
		y = math.clamp((point.Y - clip.AbsolutePosition.Y) / zoom, 0, h)
	end
	-- wide enough to reach the farthest corner
	local reach = 2 * math.sqrt(math.max(x, w - x) ^ 2 + math.max(y, h - y) ^ 2) + 8
	local disc = new("Frame", {
		Name = "ThemeWave",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = theme.Background,
		BorderSizePixel = 0,
		ZIndex = 45,
		Parent = clip,
	})
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = disc })
	new("UIStroke", { Color = theme.Accent, Thickness = 4, Parent = disc })
	self._waveDisc = disc
	tween(disc, 0.42, { Size = UDim2.fromOffset(reach, reach) }, Enum.EasingStyle.Sine)
	task.delay(0.42, function()
		if self._waveDisc ~= disc then
			return
		end
		commit()
		tween(disc, 0.35, { BackgroundTransparency = 1 })
		local ring = disc:FindFirstChildOfClass("UIStroke")
		if ring then
			tween(ring, 0.35, { Transparency = 1 })
		end
		task.delay(0.36, function()
			disc:Destroy()
		end)
	end)
end

---------------------------------------------------------------------------
-- FLY TO HUD: the name of a switched on feature lands on the active list
---------------------------------------------------------------------------
function X.flyToHud(win, row, name)
	if not (win.Open and Lib.HUDVisible and X.hudRoot and X.hudRoot.Parent) or win._lite then
		return
	end
	local from = row.AbsolutePosition
	if row.AbsoluteSize.X <= 0 then
		return
	end
	local gui = makeGui("Fly", 1600)
	local width = TextService:GetTextSize(plain(name), 15, FONT_BOLD, Vector2.new(300, 100)).X + 26
	local chip = new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(from.X + width / 2, from.Y + row.AbsoluteSize.Y / 2),
		Size = UDim2.fromOffset(width, 24),
		Text = plain(name),
		Font = FONT_BOLD,
		TextSize = 13,
		BorderSizePixel = 0,
		Parent = gui,
	}, { BackgroundColor3 = "Accent", TextColor3 = "OnAccent" })
	new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = chip })
	local scale = new("UIScale", { Parent = chip })
	-- a small hop first, then the flight
	tween(scale, 0.14, { Scale = 1.25 }, Enum.EasingStyle.Back)
	task.delay(0.14, function()
		if not (chip.Parent and X.hudRoot and X.hudRoot.Parent) then
			gui:Destroy()
			return
		end
		local to = X.hudRoot.AbsolutePosition
		local half = math.max(X.hudRoot.AbsoluteSize.X / 2, 16)
		tween(chip, 0.5, { Position = UDim2.fromOffset(to.X + half, to.Y + 16) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
		tween(scale, 0.5, { Scale = 0.55 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.52, function()
			gui:Destroy()
		end)
	end)
end

---------------------------------------------------------------------------
-- SHATTER: the menu breaks into pieces on close and rebuilds on open
--   Window.Shatter = false  (or CreateWindow({ Shatter = false }))
---------------------------------------------------------------------------
function Window:_canShatter()
	return self.Shatter ~= false and not self._lite and self.Animations ~= false
end

function Window:_clearShards()
	if self._shards then
		self._shards:Destroy()
		self._shards = nil
	end
end

function Window:_shatter(opening)
	self:_clearShards()
	self._anim = (self._anim or 0) + 1
	local mine = self._anim
	local main = self.Main
	local full = self._fullSize()
	main.Size = UDim2.fromOffset(full.X, full.Y)
	self._edge(0)

	local zoom = self._targetScale()
	local screen = self.Gui.AbsoluteSize
	local w, h = full.X * zoom, full.Y * zoom
	local at, anchor = main.Position, main.AnchorPoint
	local left = at.X.Scale * screen.X + at.X.Offset - anchor.X * w
	local top = at.Y.Scale * screen.Y + at.Y.Offset - anchor.Y * h

	local gui = makeGui("Shards", 101)
	self._shards = gui
	local random = Random.new()
	local t = TH()
	local cols, rows = TOUCH and 5 or 7, TOUCH and 4 or 5
	local cw, ch = w / cols, h / rows
	for cx = 0, cols - 1 do
		for cy = 0, rows - 1 do
			local home = UDim2.fromOffset(left + (cx + 0.5) * cw, top + (cy + 0.5) * ch)
			-- pieces fly away from the middle of the window
			local dx, dy = (cx + 0.5) / cols - 0.5, (cy + 0.5) / rows - 0.5
			local away = UDim2.fromOffset(
				left + (cx + 0.5) * cw + dx * random:NextNumber(160, 420),
				top + (cy + 0.5) * ch + dy * random:NextNumber(140, 360) + random:NextNumber(-20, 90)
			)
			local turn = random:NextNumber(-110, 110)
			local piece = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = opening and away or home,
				Size = UDim2.fromOffset(math.ceil(cw) + 1, math.ceil(ch) + 1),
				Rotation = opening and turn or 0,
				BackgroundColor3 = (cx + cy) % 3 == 0 and t.SurfaceAlt or ((cy == 0) and t.Surface or t.Background),
				BackgroundTransparency = opening and 1 or 0,
				BorderSizePixel = 0,
				Parent = gui,
			})
			local edge = new("UIStroke", { Color = t.Accent, Thickness = 1, Transparency = opening and 1 or 0.3, Parent = piece })
			local time = random:NextNumber(0.3, 0.42)
			if opening then
				tween(piece, time, { Position = home, Rotation = 0, BackgroundTransparency = 0 }, Enum.EasingStyle.Quint)
				tween(edge, time, { Transparency = 0.5 })
			else
				tween(piece, time + 0.1, { Position = away, Rotation = turn, BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				tween(edge, time + 0.1, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
		end
	end
	main.Visible = false
	task.delay(opening and 0.43 or 0.54, function()
		if self._anim ~= mine or not main.Parent then
			return
		end
		self:_clearShards()
		if opening then
			main.Visible = true
			self._veil(self._clip, 0.3)
		end
	end)
end

---------------------------------------------------------------------------
-- MASCOT: an original pixel sprout that walks on the top edge of the menu
--   Window:SetMascot(true)
---------------------------------------------------------------------------
local PET = {
	".....LL.....",
	"....LLL.....",
	".....S......",
	"...BBBBBB...",
	"..BBBBBBBB..",
	".BBEBBBBEBB.",
	".BBEBBBBEBB.",
	".BCBBMMBBCB.",
	"..BBBBBBBB..",
}
local PIXEL = 3

function Window:SetMascot(on)
	if not on then
		local pet = self._pet
		if pet then
			self._pet = nil
			pet.Conn:Disconnect()
			pet.Frame:Destroy()
		end
		return
	end
	if self._pet then
		return
	end
	local frame = new("TextButton", {
		Name = "Mascot",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.2, 0, 0, 0),
		Size = UDim2.fromOffset(12 * PIXEL, 11 * PIXEL),
		BackgroundTransparency = 1,
		ZIndex = 46,
		Parent = self.Main,
	})
	local eyes, feet = {}, { {}, {} }
	local function pixel(x, y, token, color)
		local f = new("Frame", {
			Position = UDim2.fromOffset(x * PIXEL, y * PIXEL),
			Size = UDim2.fromOffset(PIXEL, PIXEL),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = 46,
			Parent = frame,
		}, token and { BackgroundColor3 = token } or nil)
		return f
	end
	for y, line in ipairs(PET) do
		for x = 1, #line do
			local c = string.sub(line, x, x)
			if c == "B" then
				pixel(x - 1, y - 1, "Accent")
			elseif c == "L" then
				pixel(x - 1, y - 1, nil, rgb(112, 208, 110))
			elseif c == "S" then
				pixel(x - 1, y - 1, nil, rgb(70, 148, 74))
			elseif c == "C" then
				pixel(x - 1, y - 1, nil, rgb(255, 140, 150))
			elseif c == "E" then
				pixel(x - 1, y - 1, "Accent")
				table.insert(eyes, { f = pixel(x - 1, y - 1, "OnAccent"), top = y == 6 })
			elseif c == "M" then
				pixel(x - 1, y - 1, "OnAccent")
			end
		end
	end
	for step, columns in ipairs({ { 2, 8 }, { 3, 7 } }) do
		for _, x in ipairs(columns) do
			table.insert(feet[step], pixel(x, 9, "AccentDark"))
			table.insert(feet[step], pixel(x + 1, 9, "AccentDark"))
		end
	end
	local zzz = label(frame, "", {
		Position = UDim2.new(1, -4, 0, -10),
		Size = UDim2.fromOffset(24, 14),
		Font = FONT_BOLD,
		TextSize = 12,
		ZIndex = 46,
	}, "SubText")

	local random = Random.new()
	local pet = { Frame = frame, X = 0.2, Target = 0.6, Idle = 0, Clock = 0, Jump = 0, State = "walk" }
	self._pet = pet

	-- on = happy jumps, off = a little one
	function pet.React(on)
		pet.Idle = 0
		pet.Jump = on and 1.1 or 0.45
		pet.High = on and 16 or 6
	end
	frame.Activated:Connect(function()
		pet.React(true)
	end)

	local function step(dt)
		if not self.Main.Visible then
			return
		end
		dt = math.min(dt, 0.05)
		pet.Clock = pet.Clock + dt
		pet.Idle = pet.Idle + dt
		local asleep = pet.Idle > 20 and pet.Jump <= 0
		local moving = false
		if not asleep and pet.Jump <= 0 then
			local way = pet.Target - pet.X
			if math.abs(way) < 0.01 then
				if random:NextNumber(0, 1) < dt * 0.6 then
					pet.Target = random:NextNumber(0.08, 0.92)
				end
			else
				moving = true
				pet.X = pet.X + math.sign(way) * math.min(math.abs(way), dt * 0.07)
			end
		end
		local lift = 0
		if pet.Jump > 0 then
			pet.Jump = math.max(pet.Jump - dt, 0)
			lift = math.abs(math.sin(pet.Jump * math.pi * 2.6)) * (pet.High or 10)
		end
		pet.State = asleep and "sleep" or (pet.Jump > 0 and "jump") or (moving and "walk") or "stand"
		local breathe = asleep and math.floor(pet.Clock) % 2 or 0
		frame.Position = UDim2.new(pet.X, 0, 0, breathe - math.floor(lift + 0.5) + 1)
		local frameNow = moving and math.floor(pet.Clock * 6) % 2 + 1 or 1
		for i, list in ipairs(feet) do
			for _, f in ipairs(list) do
				f.Visible = i == frameNow
			end
		end
		local blink = asleep or pet.Clock % 4 < 0.14
		for _, eye in ipairs(eyes) do
			-- closed eyes keep only the lower pixel
			eye.f.Visible = not (blink and eye.top)
		end
		zzz.Text = asleep and string.rep("z", math.floor(pet.Clock * 1.4) % 3 + 1) or ""
	end
	pet.Step = step
	pet.Conn = RunService.RenderStepped:Connect(step)
	-- any click or key wakes it up
	self:_conn(UserInputService.InputBegan, function()
		pet.Idle = 0
	end)
	step(0)
end

---------------------------------------------------------------------------
-- LOW HEALTH THEME: the UI turns red and pulses below the threshold
--   Window:SetDangerTheme(true, 0.35)
---------------------------------------------------------------------------
local function setDanger(level)
	level = math.floor(level * 10 + 0.5) / 10 -- ten steps, repaint only on change
	if level ~= (Lib.Danger or 0) then
		Lib.Danger = level
		buildActive()
		refresh(false)
	end
end

function Window:SetDangerTheme(on, threshold)
	self.DangerTheme = on == true
	self.DangerAt = threshold or self.DangerAt or 0.35
	if not self.DangerTheme then
		if self._dangerConn then
			self._dangerConn:Disconnect()
			self._dangerConn = nil
		end
		if self._dangerSheet then
			self._dangerSheet:Destroy()
			self._dangerSheet = nil
		end
		setDanger(0)
		return
	end
	if self._dangerConn then
		return
	end
	local sheet = new("Frame", {
		Name = "Danger",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(255, 30, 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 44,
		Parent = self.Main,
	})
	local rim = new("UIStroke", { Color = Color3.fromRGB(255, 50, 50), Thickness = 3, Transparency = 1, Parent = sheet })
	self._dangerSheet = sheet
	local clock, check, level = 0, 1, 0
	self._dangerConn = RunService.Heartbeat:Connect(function(dt)
		clock = clock + dt
		check = check + dt
		if check >= 0.2 then
			check = 0
			local character = LocalPlayer.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			level = 0
			if hum and hum.MaxHealth > 0 then
				local ratio = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
				if ratio < self.DangerAt then
					level = math.clamp(0.4 + 0.6 * (1 - ratio / self.DangerAt), 0, 1)
				end
			end
			setDanger(level)
		end
		-- the lower the health, the faster the beat
		local beat = level > 0 and (0.5 + 0.5 * math.sin(clock * (4 + 6 * level))) or 0
		sheet.BackgroundTransparency = 1 - 0.14 * level * beat
		rim.Transparency = level > 0 and 0.75 - 0.6 * beat or 1
	end)
end

-- colored text for any name, label or notification.
-- color: Color3 or "#RRGGBB".  Lib:Color("ON", Color3.fromRGB(90, 220, 130))
function Lib:Color(text, color)
	local hex = type(color) == "string" and string.gsub(color, "#", "")
		or string.format("%02X%02X%02X", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
	return string.format('<font color="#%s">%s</font>', hex, tostring(text))
end

return Lib
