local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local W, H = 660, 400
local RING_VALUE, RING_MAX, RING_UNIT = 12, 24, "HOURS"

-- Violet / Purple UI Palette
local C = {
	Bg1 = Color3.fromRGB(44, 18, 86),
	Bg2 = Color3.fromRGB(16, 8, 30),
	Panel = Color3.fromRGB(22, 11, 40),
	Card = Color3.fromRGB(32, 16, 58),
	CardHover = Color3.fromRGB(45, 23, 80),
	Stroke = Color3.fromRGB(88, 48, 148),
	StrokeHi = Color3.fromRGB(168, 108, 255),
	Text = Color3.fromRGB(244, 236, 255),
	Sub = Color3.fromRGB(190, 166, 232),
	Dim = Color3.fromRGB(152, 126, 198),
	Accent = Color3.fromRGB(204, 156, 255),
	Accent2 = Color3.fromRGB(138, 43, 226),
	Select = Color3.fromRGB(92, 42, 166),
	TrackOff = Color3.fromRGB(64, 38, 106),
	TrackOn = Color3.fromRGB(146, 72, 245),
	RingTrack = Color3.fromRGB(56, 30, 96),
	Danger = Color3.fromRGB(255, 110, 175),
}

local conns = {}
local function bind(signal, fn)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end

local function new(class, props)
	local o = Instance.new(class)
	local parent = props.Parent
	props.Parent = nil
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function tween(o, t, p, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), p)
	tw:Play()
	return tw
end

local function corner(p, r)
	return new("UICorner", {Parent = p, CornerRadius = r == "full" and UDim.new(1, 0) or UDim.new(0, r)})
end

local function stroke(p, color, th, tr)
	return new("UIStroke", {Parent = p, Color = color, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
end

local function ns(...)
	local a, k = {...}, {}
	for i = 1, #a, 2 do
		table.insert(k, NumberSequenceKeypoint.new(a[i], a[i + 1]))
	end
	return NumberSequence.new(k)
end

local function label(parent, txt, size, color, font, pos, sz, extra)
	local l = new("TextLabel", {
		Parent = parent,
		BackgroundTransparency = 1,
		Text = txt,
		TextSize = size,
		TextColor3 = color,
		Font = font or Enum.Font.Gotham,
		Position = pos,
		Size = sz,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	if extra then
		for k, v in pairs(extra) do
			l[k] = v
		end
	end
	return l
end

local function shape(parent, list, x, y, w, h, rot, r, color)
	local f = new("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x / 20, y / 20),
		Size = UDim2.fromScale(w / 20, h / 20),
		Rotation = rot or 0,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	})
	if r then
		corner(f, r)
	end
	table.insert(list, f)
	return f
end

local function box(parent, list, x, y, w, h, th, r, color, rot)
	local f = new("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x / 20, y / 20),
		Size = UDim2.fromScale(w / 20, h / 20),
		Rotation = rot or 0,
		BackgroundTransparency = 1,
	})
	corner(f, r)
	table.insert(list, stroke(f, color, th))
	return f
end

local function ring(parent, list, x, y, d, th, color)
	return box(parent, list, x, y, d, d, th, "full", color)
end

local function line(parent, list, x1, y1, x2, y2, th, color)
	local dx, dy = x2 - x1, y2 - y1
	return shape(parent, list, (x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy) + th, th, math.deg(math.atan2(dy, dx)), "full", color)
end

local function arc(parent, list, cx, cy, d, th, color, y0, y1)
	local clip = new("Frame", {
		Parent = parent,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromScale(-0.2, y0 / 20),
		Size = UDim2.fromScale(1.4, (y1 - y0) / 20),
	})
	local f = new("Frame", {
		Parent = clip,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale((cx + 4) / 28, (cy - y0) / (y1 - y0)),
		Size = UDim2.fromScale(d / 28, d / (y1 - y0)),
	})
	corner(f, "full")
	table.insert(list, stroke(f, color, th))
end

local Icons = {}

Icons.gear = function(p, l, c)
	ring(p, l, 10, 10, 11.5, 1.5, c)
	ring(p, l, 10, 10, 4.5, 1.5, c)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		shape(p, l, 10 + math.cos(a) * 7.4, 10 + math.sin(a) * 7.4, 3.2, 3.2, i * 45, 1, c)
	end
end

Icons.minimize = function(p, l, c)
	line(p, l, 3, 10, 17, 10, 2.2, c)
end

Icons.maximize = function(p, l, c)
	for _, s in ipairs({{3, 3, 1, 1}, {17, 3, -1, 1}, {3, 17, 1, -1}, {17, 17, -1, -1}}) do
		line(p, l, s[1], s[2], s[1] + 4.5 * s[3], s[2], 2, c)
		line(p, l, s[1], s[2], s[1], s[2] + 4.5 * s[4], 2, c)
	end
end

Icons.close = function(p, l, c)
	line(p, l, 3.5, 3.5, 16.5, 16.5, 2.2, c)
	line(p, l, 16.5, 3.5, 3.5, 16.5, 2.2, c)
end

Icons.chevron = function(p, l, c)
	line(p, l, 7, 4, 13, 10, 2.4, c)
	line(p, l, 13, 10, 7, 16, 2.4, c)
end

Icons.logo = function(p, l, c)
	line(p, l, 3, 4, 17, 4, 2.6, c)
	line(p, l, 17, 4, 3.5, 16, 2.6, c)
	line(p, l, 3.5, 16, 17, 16, 2.6, c)
	box(p, l, 10, 10, 19, 6.5, 1.4, "full", c, -28)
	shape(p, l, 16.5, 9.5, 2.6, 2.6, 0, "full", c)
end

local function paint(list, color, t)
	for _, o in ipairs(list) do
		if o:IsA("UIStroke") then
			tween(o, t or 0.25, {Color = color})
		else
			tween(o, t or 0.25, {BackgroundColor3 = color})
		end
	end
end

local function iconBox(parent, name, color, size)
	local b = new("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	})
	local list = {}
	Icons[name](b, list, color)
	return b, list
end

local function pressable(btn, amount)
	local s = new("UIScale", {Parent = btn})
	btn.MouseButton1Down:Connect(function()
		tween(s, 0.12, {Scale = amount or 0.95})
	end)
	btn.MouseButton1Up:Connect(function()
		tween(s, 0.4, {Scale = 1}, Enum.EasingStyle.Back)
	end)
	btn.MouseLeave:Connect(function()
		tween(s, 0.3, {Scale = 1})
	end)
	return s
end

local function ripple(btn)
	local m = UserInputService:GetMouseLocation()
	local a, s = btn.AbsolutePosition, btn.AbsoluteSize
	local rx, ry = (m.X - a.X) / s.X, (m.Y - a.Y) / s.Y
	if rx < 0 or rx > 1 or ry < 0 or ry > 1 then
		rx, ry = 0.5, 0.5
	end
	local r = new("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(rx, ry),
		Size = UDim2.fromScale(0, 0),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		BackgroundColor3 = C.Accent,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 0,
	})
	corner(r, "full")
	tween(r, 0.65, {Size = UDim2.fromScale(1.6, 1.6), BackgroundTransparency = 1}, Enum.EasingStyle.Quad)
	task.delay(0.65, function()
		if r and r.Parent then
			r:Destroy()
		end
	end)
end

local function isMove(input, start)
	if start.UserInputType == Enum.UserInputType.Touch then
		return input == start
	end
	return input.UserInputType == Enum.UserInputType.MouseMovement
end

local function isEnd(input, start)
	if start.UserInputType == Enum.UserInputType.Touch then
		return input == start
	end
	return input.UserInputType == Enum.UserInputType.MouseButton1
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local gui = new("ScreenGui", {
	Name = "VioletUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local placed = pcall(function()
	gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not placed or not gui.Parent then
	gui.Parent = LP:WaitForChild("PlayerGui")
end

local holder = new("Frame", {
	Parent = gui,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(W, H),
	BackgroundTransparency = 1,
})
local fit = new("UIScale", {Parent = holder})

local wrap = new("Frame", {
	Parent = holder,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Visible = false,
})
local anim = new("UIScale", {Parent = wrap, Scale = 0.9})

local main = new("CanvasGroup", {
	Parent = wrap,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.Bg2,
	BorderSizePixel = 0,
	GroupTransparency = 1,
})
corner(main, 16)

local bg = new("Frame", {Parent = main, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0})
corner(bg, 16)
new("UIGradient", {Parent = bg, Color = ColorSequence.new(C.Bg1, C.Bg2), Rotation = 55})

local border = new("Frame", {Parent = wrap, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5})
corner(border, 16)
local borderStroke = stroke(border, C.StrokeHi, 1.4, 1)

local top = new("Frame", {Parent = main, Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1})

local logo = iconBox(top, "logo", C.Accent, 26)
logo.Position = UDim2.fromOffset(42, 32)

local function winButton(offset, iconName, hoverColor)
	local b = new("TextButton", {
		Parent = top,
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -offset, 0, 32),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = C.Accent2,
		BackgroundTransparency = 1,
	})
	corner(b, 8)
	local _, list = iconBox(b, iconName, C.Text, 15)
	b.MouseEnter:Connect(function()
		tween(b, 0.2, {BackgroundTransparency = 0.78})
		paint(list, hoverColor or C.Accent)
	end)
	b.MouseLeave:Connect(function()
		tween(b, 0.2, {BackgroundTransparency = 1})
		paint(list, C.Text)
	end)
	pressable(b, 0.85)
	return b
end

local closeBtn = winButton(18, "close", C.Danger)
local maxBtn = winButton(54, "maximize")
local minBtn = winButton(90, "minimize")

local side = new("Frame", {
	Parent = main,
	Position = UDim2.fromOffset(0, 62),
	Size = UDim2.new(0, 190, 1, -62),
	BackgroundTransparency = 1,
})

local highlight = new("Frame", {
	Parent = side,
	Position = UDim2.fromOffset(14, 22),
	Size = UDim2.fromOffset(162, 34),
	BackgroundColor3 = C.Select,
	BackgroundTransparency = 0.1,
	BorderSizePixel = 0,
})
corner(highlight, 9)
stroke(highlight, C.Accent, 1, 0.78)
new("UIGradient", {Parent = highlight, Transparency = ns(0, 0, 1, 0.35)})

local dot = new("Frame", {
	Parent = side,
	Position = UDim2.fromOffset(4, 35),
	Size = UDim2.fromOffset(7, 7),
	BackgroundColor3 = C.Accent,
	BorderSizePixel = 0,
})
corner(dot, "full")

new("Frame", {
	Parent = side,
	Position = UDim2.new(0, 30, 1, -62),
	Size = UDim2.fromOffset(130, 2),
	BackgroundColor3 = C.Stroke,
	BorderSizePixel = 0,
})

local panel = new("Frame", {
	Parent = main,
	Position = UDim2.fromOffset(190, 62),
	Size = UDim2.new(1, -170, 1, -42),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
})
corner(panel, 16)
stroke(panel, C.Stroke, 1)

local content = new("Frame", {
	Parent = panel,
	Size = UDim2.new(1, -20, 1, -20),
	BackgroundTransparency = 1,
})

local toast = new("Frame", {
	Parent = main,
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 95, 1, 60),
	Size = UDim2.fromOffset(0, 36),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = C.CardHover,
	BorderSizePixel = 0,
	ZIndex = 10,
})
corner(toast, 10)
stroke(toast, C.Accent2, 1, 0.25)
new("UIPadding", {Parent = toast, PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16)})
local toastText = label(toast, "", 13, C.Text, Enum.Font.GothamMedium, UDim2.new(), UDim2.new(0, 0, 1, 0), {
	AutomaticSize = Enum.AutomaticSize.X,
	ZIndex = 11,
	TextTruncate = Enum.TextTruncate.None,
})

local toastId = 0
local function notify(msg)
	toastId += 1
	local id = toastId
	toastText.Text = msg
	tween(toast, 0.5, {Position = UDim2.new(0.5, 95, 1, -16)}, Enum.EasingStyle.Back)
	task.delay(2.2, function()
		if id == toastId then
			tween(toast, 0.35, {Position = UDim2.new(0.5, 95, 1, 60)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
	end)
end

local order = 0
local function nextOrder()
	order += 1
	return order
end

local pages = {}

local function makePage()
	local cg = new("CanvasGroup", {
		Parent = content,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		GroupTransparency = 1,
	})
	local sc = new("ScrollingFrame", {
		Parent = cg,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.Accent,
		ScrollBarImageTransparency = 0.45,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	new("UIPadding", {
		Parent = sc,
		PaddingTop = UDim.new(0, 16),
		PaddingLeft = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 18),
		PaddingBottom = UDim.new(0, 18),
	})
	new("UIListLayout", {Parent = sc, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder})
	table.insert(pages, cg)
	return sc
end

local function section(parent, text)
	return label(parent, text, 14, C.Sub, Enum.Font.GothamMedium, UDim2.new(), UDim2.new(1, 0, 0, 20), {
		LayoutOrder = nextOrder(),
	})
end

local function divider(parent)
	local d = new("Frame", {
		Parent = parent,
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = C.Stroke,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	})
	corner(d, "full")
	return d
end

local function cardBase(parent, h)
	local f = new("TextButton", {
		Parent = parent,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, h),
		BackgroundColor3 = C.Card,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(),
	})
	corner(f, 10)
	local st = stroke(f, C.Stroke, 1)
	f.MouseEnter:Connect(function()
		tween(f, 0.25, {BackgroundColor3 = C.CardHover})
		tween(st, 0.25, {Color = C.StrokeHi})
	end)
	f.MouseLeave:Connect(function()
		tween(f, 0.25, {BackgroundColor3 = C.Card})
		tween(st, 0.25, {Color = C.Stroke})
	end)
	return f, st
end

local function rowText(f, title, desc, rightPad)
	if desc then
		label(f, title, 15, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(20, 12), UDim2.new(1, -(rightPad + 20), 0, 20))
		label(f, desc, 13, C.Sub, Enum.Font.Gotham, UDim2.fromOffset(20, 32), UDim2.new(1, -(rightPad + 20), 0, 18))
	else
		label(f, title, 15, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(20, 0), UDim2.new(1, -(rightPad + 20), 1, 0))
	end
end

local function toggleRow(parent, title, desc, default, cb)
	local f = cardBase(parent, desc and 62 or 48)
	rowText(f, title, desc, 90)
	local track = new("Frame", {
		Parent = f,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0.5, 0),
		Size = UDim2.fromOffset(50, 28),
		BackgroundColor3 = C.TrackOff,
		BorderSizePixel = 0,
	})
	corner(track, "full")
	stroke(track, C.Accent, 1, 0.85)
	local knob = new("Frame", {
		Parent = track,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.Accent,
		BorderSizePixel = 0,
	})
	corner(knob, "full")
	local state = false
	local function set(v, silent)
		state = v
		tween(track, 0.3, {BackgroundColor3 = v and C.TrackOn or C.TrackOff})
		tween(knob, 0.45, {Position = UDim2.new(0, v and 36 or 14, 0.5, 0)}, Enum.EasingStyle.Back)
		tween(knob, 0.3, {BackgroundColor3 = v and Color3.fromRGB(248, 240, 255) or C.Accent})
		tween(knob, 0.14, {Size = UDim2.fromOffset(26, 20)}).Completed:Connect(function()
			tween(knob, 0.3, {Size = UDim2.fromOffset(20, 20)}, Enum.EasingStyle.Back)
		end)
		if not silent and cb then
			task.spawn(cb, v)
		end
	end
	set(default and true or false, true)
	f.MouseButton1Click:Connect(function()
		ripple(f)
		set(not state)
	end)
	return set
end

local function buttonRow(parent, title, desc, cb)
	local f = cardBase(parent, desc and 62 or 48)
	rowText(f, title, desc, 50)
	local ic, list = iconBox(f, "chevron", C.Sub, 14)
	ic.Position = UDim2.new(1, -28, 0.5, 0)
	pressable(f, 0.98)
	f.MouseEnter:Connect(function()
		tween(ic, 0.3, {Position = UDim2.new(1, -24, 0.5, 0)})
		paint(list, C.Accent)
	end)
	f.MouseLeave:Connect(function()
		tween(ic, 0.3, {Position = UDim2.new(1, -28, 0.5, 0)})
		paint(list, C.Sub)
	end)
	f.MouseButton1Click:Connect(function()
		ripple(f)
		if cb then
			task.spawn(cb)
		end
	end)
	return f
end

local function sliderRow(parent, scroll, title, min, max, default, suffix, cb)
	local f = cardBase(parent, 66)
	label(f, title, 15, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(20, 12), UDim2.new(1, -140, 0, 20))
	local val = label(f, "", 14, C.Accent, Enum.Font.GothamBold, UDim2.new(1, -120, 0, 12), UDim2.fromOffset(100, 20), {
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local bar = new("Frame", {
		Parent = f,
		Position = UDim2.fromOffset(20, 44),
		Size = UDim2.new(1, -40, 0, 6),
		BackgroundColor3 = C.TrackOff,
		BorderSizePixel = 0,
	})
	corner(bar, "full")
	local fill = new("Frame", {
		Parent = bar,
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	})
	corner(fill, "full")
	new("UIGradient", {Parent = fill, Color = ColorSequence.new(C.Accent2, C.Accent)})
	local knob = new("Frame", {
		Parent = bar,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(246, 238, 255),
		BorderSizePixel = 0,
	})
	corner(knob, "full")
	stroke(knob, C.Accent2, 2)
	local ks = new("UIScale", {Parent = knob})
	local value
	local function set(v, silent)
		v = math.clamp(math.floor(v + 0.5), min, max)
		if v == value then
			return
		end
		value = v
		local a = (v - min) / (max - min)
		tween(fill, 0.18, {Size = UDim2.fromScale(a, 1)})
		tween(knob, 0.18, {Position = UDim2.fromScale(a, 0.5)})
		val.Text = v .. (suffix or "")
		if not silent and cb then
			task.spawn(cb, v)
		end
	end
	local dragging
	local function update(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		set(min + a * (max - min))
	end
	f.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = input
			scroll.ScrollingEnabled = false
			tween(ks, 0.3, {Scale = 1.35}, Enum.EasingStyle.Back)
			update(input.Position.X)
		end
	end)
	bind(UserInputService.InputChanged, function(input)
		if dragging and isMove(input, dragging) then
			update(input.Position.X)
		end
	end)
	bind(UserInputService.InputEnded, function(input)
		if dragging and isEnd(input, dragging) then
			dragging = nil
			scroll.ScrollingEnabled = true
			tween(ks, 0.3, {Scale = 1})
		end
	end)
	set(default, true)
	return set
end

-- Base UI only (all feature menus removed)
local tabs = {
	{"gear", "UI"},
}

local scrolls = {}
for i = 1, #tabs do
	scrolls[i] = makePage()
end

local userScale = 1
local function updateFit()
	local vp = Camera.ViewportSize
	fit.Scale = math.clamp(math.min((vp.X - 110) / W, (vp.Y - 30) / H), 0.45, 1) * userScale
end

local toggle

local st = scrolls[1]
section(st, "UI Controls")

local dash = new("Frame", {
	Parent = st,
	Size = UDim2.new(1, 0, 0, 118),
	BackgroundTransparency = 1,
	LayoutOrder = nextOrder(),
})

local banner = new("CanvasGroup", {
	Parent = dash,
	Size = UDim2.new(0.5, -7, 1, 0),
	BackgroundColor3 = C.Accent2,
	BorderSizePixel = 0,
})
corner(banner, 10)
stroke(banner, C.StrokeHi, 1, 0.35)

local bannerBg = new("Frame", {Parent = banner, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0})
local bannerGrad = new("UIGradient", {
	Parent = bannerBg,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(54, 14, 128)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(155, 68, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(76, 22, 166)),
	}),
	Rotation = 30,
})

local swirlHolder = new("Frame", {
	Parent = banner,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
})
local swirlScale = new("UIScale", {Parent = swirlHolder}