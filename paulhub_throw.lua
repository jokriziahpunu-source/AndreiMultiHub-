-- Paul Hub | Throw Egg Into Space
-- Discord: https://discord.gg/tqCbjr6Gs
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/jokriziahpunu-source/AndreiMultiHub-/main/paulhub_throw.lua"))()

print("[Paul Hub] boot")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")

local DISCORD = "https://discord.gg/tqCbjr6Gs"
local LP = Players.LocalPlayer

if _G.__PAULHUB_UNLOAD then
	pcall(_G.__PAULHUB_UNLOAD)
end

_G.AntiAfk = true
_G.Throw = _G.Throw or false
_G.Equip = _G.Equip or false
_G.Train = _G.Train or false
_G.Upgrade = _G.Upgrade or false
_G.FpsBoost = _G.FpsBoost or false

local M = {
	alive = true,
	conns = {},
	busy = {},
	gui = nil,
	main = nil,
	mini = nil,
	building = false,
	rows = {},
}

local targetSpeed = _G.Speed or 16
local throwMode = "Lucky"
local fpsSaved = nil
local fpsSavedPost = {}

local unload

local function track(c)
	table.insert(M.conns, c)
	return c
end

local function dropConns()
	for i = 1, #M.conns do
		pcall(function() M.conns[i]:Disconnect() end)
	end
	M.conns = {}
	M.rows = {}
end

local function getAct()
	local r = ReplicatedStorage:FindFirstChild("Remotes")
	return r and r:FindFirstChild("Act")
end

local function fire(...)
	local a = getAct()
	if not a then return end
	local args = table.pack(...)
	pcall(function()
		a:FireServer(table.unpack(args, 1, args.n))
	end)
end

-- ===== Speed =====
local function applySpeed()
	local ch = LP.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if hum and hum.WalkSpeed ~= targetSpeed then
		hum.WalkSpeed = targetSpeed
	end
end

-- ===== FPS Boost =====
local function setFpsBoost(on)
	if on then
		if not fpsSaved then
			local q
			pcall(function() q = settings().Rendering.QualityLevel end)
			fpsSaved = {
				GlobalShadows = Lighting.GlobalShadows,
				FogEnd = Lighting.FogEnd,
				Brightness = Lighting.Brightness,
				Quality = q,
			}
		end
		pcall(function() Lighting.GlobalShadows = false end)
		pcall(function() Lighting.FogEnd = 9e9 end)
		pcall(function() Lighting.Brightness = 1 end)
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		for _, d in ipairs(Lighting:GetChildren()) do
			if d:IsA("PostEffect") or d:IsA("Atmosphere") then
				if fpsSavedPost[d] == nil then fpsSavedPost[d] = d.Enabled end
				pcall(function() d.Enabled = false end)
			end
		end
		pcall(function() if setfpscap then setfpscap(240) end end)
	else
		if fpsSaved then
			pcall(function() Lighting.GlobalShadows = fpsSaved.GlobalShadows end)
			pcall(function() Lighting.FogEnd = fpsSaved.FogEnd end)
			pcall(function() Lighting.Brightness = fpsSaved.Brightness end)
			if fpsSaved.Quality then
				pcall(function() settings().Rendering.QualityLevel = fpsSaved.Quality end)
			end
		end
		for d, en in pairs(fpsSavedPost) do
			if d and d.Parent then pcall(function() d.Enabled = en end) end
		end
		fpsSavedPost = {}
		pcall(function() if setfpscap then setfpscap(60) end end)
	end
end

-- ===== game loops =====
local function throwLoop()
	if M.busy.throw then return end
	M.busy.throw = true
	task.spawn(function()
		while _G.Throw and M.alive do
			pcall(function()
				local ch = LP.Character
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				if hrp then
					local cf = hrp.CFrame * CFrame.Angles(math.pi, -1.4288990497589, -3.141592653589793)
					fire("start", cf)
					task.wait(0.1)
					if _G.Throw then
						if throwMode == "Fast" then
							fire("throw", { t = 99, frame = 1, lucky = false })
						elseif throwMode == "Normal" then
							fire("throw", { t = 50, frame = 1, lucky = false })
						else
							fire("throw", { t = 99, frame = 1, lucky = true })
						end
					end
				end
			end)
			task.wait(1)
		end
		M.busy.throw = false
	end)
end

local function equipLoop()
	if M.busy.equip then return end
	M.busy.equip = true
	task.spawn(function()
		while _G.Equip and M.alive do
			fire("equipBest")
			task.wait(2)
		end
		M.busy.equip = false
	end)
end

local function trainLoop()
	if M.busy.train then return end
	M.busy.train = true
	task.spawn(function()
		while _G.Train and M.alive do
			pcall(function()
				local b = LP:GetAttribute("CurlBubble")
				if b and b > 0 then
					fire("curlBoost", b)
				end
			end)
			task.wait(0.2)
		end
		M.busy.train = false
	end)
end

local function upgradeLoop()
	if M.busy.upgrade then return end
	M.busy.upgrade = true
	task.spawn(function()
		while _G.Upgrade and M.alive do
			pcall(function()
				local Shared = ReplicatedStorage:FindFirstChild("Shared")
				local TM = Shared and Shared:FindFirstChild("Trails")
				local PS = LP:FindFirstChild("PlayerScripts")
				local TC = PS and PS:FindFirstChild("TossClient")
				local SM = TC and TC:FindFirstChild("State")
				if TM and SM then
					local okT, Trails = pcall(require, TM)
					local okS, State = pcall(require, SM)
					if okT and okS and State and State.data then
						local nxt = Trails.nextToBuy(State.data)
						if nxt then fire("trail", { id = nxt.id }) end
					end
				end
				pcall(function()
					loadstring(game:HttpGet("https://pastefy.app/W47BUP5h/raw"))()
				end)
			end)
			task.wait(1)
		end
		M.busy.upgrade = false
	end)
end

-- ===== colors =====
local COL = {
	bg = Color3.fromRGB(10, 16, 32),
	side = Color3.fromRGB(8, 12, 26),
	top = Color3.fromRGB(12, 20, 40),
	row = Color3.fromRGB(18, 30, 58),
	trackOff = Color3.fromRGB(32, 48, 84),
	text = Color3.fromRGB(255, 255, 255),
	dim = Color3.fromRGB(160, 185, 220),
	lightBlue = Color3.fromRGB(125, 211, 252),
	blue = Color3.fromRGB(56, 189, 248),
	deep = Color3.fromRGB(37, 99, 235),
	navy = Color3.fromRGB(14, 44, 112),
	red = Color3.fromRGB(200, 60, 70),
	discord = Color3.fromRGB(88, 101, 242),
}

-- ===== helpers =====
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
	return c
end

local function stroke(o, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = th or 1
	s.Transparency = tr or 0
	s.Parent = o
	return s
end

local function lightStroke(o, thickness, transparency)
	local s = stroke(o, COL.lightBlue, thickness or 2, transparency or 0)
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	pcall(function()
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(125, 211, 252)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
		})
		g.Rotation = 135
		g.Parent = s
	end)
	return s
end

local function drag(handle, target, onClick)
	handle.Active = true
	local on, moved, p0, i0 = false, false, nil, nil
	track(handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			on = true
			moved = false
			p0 = target.Position
			i0 = i.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					on = false
					if onClick and not moved then pcall(onClick) end
				end
			end)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(i)
		if on and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - i0
			if math.abs(d.X) > 4 or math.abs(d.Y) > 4 then moved = true end
			target.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y)
		end
	end))
end

-- LOGO: dark blue inside, light blue rotating edge + glow, white PH
local function makeLogo(parent, size)
	local root = new("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, parent)

	-- rotating light blue glow behind
	local glow = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size * 1.45, size * 1.45),
		BackgroundColor3 = COL.lightBlue,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, root)
	corner(glow, math.floor(size * 1.45 / 2))

	local gg = Instance.new("UIGradient")
	gg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(56, 189, 248)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(37, 99, 235)),
	})
	gg.Parent = glow
	TweenService:Create(gg, TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()

	-- dark blue circle
	local b = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = COL.navy,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, root)
	corner(b, math.floor(size / 2))

	-- light blue rotating edge
	local ring = Instance.new("UIStroke")
	ring.Color = COL.lightBlue
	ring.Thickness = math.max(1.5, size * 0.12)
	ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ring.Parent = b

	local rg = Instance.new("UIGradient")
	rg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(56, 189, 248)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(186, 230, 253)),
	})
	rg.Rotation = 0
	rg.Parent = ring
	TweenService:Create(rg, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()

	-- PH text
	new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "PH",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBlack,
		TextSize = math.floor(size * 0.48),
		ZIndex = 3,
	}, b)

	-- scale pulse
	local sc = Instance.new("UIScale")
	sc.Parent = root
	task.spawn(function()
		local ti = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		while M.alive and root and root.Parent do
			TweenService:Create(sc, ti, { Scale = 1.06 }):Play()
			task.wait(1)
			if not (root and root.Parent) then break end
			TweenService:Create(sc, ti, { Scale = 1 }):Play()
			task.wait(1)
		end
	end)

	return root
end

local function mount(g)
	if syn and syn.protect_gui then pcall(syn.protect_gui, g) end
	if gethui then
		local ok, h = pcall(gethui)
		if ok and h then
			local ok2 = pcall(function() g.Parent = h end)
			if ok2 and g.Parent then return true end
		end
	end
	local ok3, pg = pcall(function()
		return LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 5)
	end)
	if ok3 and pg then
		local ok4 = pcall(function() g.Parent = pg end)
		if ok4 and g.Parent then return true end
	end
	return false
end

local function makeSection(parent, title, order)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = order }, parent)
	local bar = new("Frame", { Size = UDim2.fromOffset(3, 14), Position = UDim2.new(0, 0, 0, 4), BackgroundColor3 = COL.blue, BorderSizePixel = 0 }, f)
	corner(bar, 2)
	new("TextLabel", {
		Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
	}, f)
	return f
end

local function registerRow(row, lbl)
	table.insert(M.rows, { row = row, label = lbl:lower() })
end

local function addPin(row)
	local pin = new("TextButton", {
		Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -78, 0.5, -10),
		BackgroundTransparency = 1, Text = "☆", TextColor3 = COL.dim,
		Font = Enum.Font.GothamBold, TextSize = 15, AutoButtonColor = false,
	}, row)
	local pinned = false
	pin.MouseButton1Click:Connect(function()
		pinned = not pinned
		pin.Text = pinned and "★" or "☆"
		pin.TextColor3 = pinned and COL.lightBlue or COL.dim
	end)
	return pin
end

local function rowToggle(parent, title, key, order, onToggle, getState)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = COL.row,
		BorderSizePixel = 0, LayoutOrder = order,
	}, parent)
	corner(row, 7)
	stroke(row, Color3.fromRGB(34, 52, 92), 1, 0.3)

	new("TextLabel", {
		Size = UDim2.new(1, -86, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)

	addPin(row)

	local trackBtn = new("TextButton", {
		Size = UDim2.fromOffset(34, 18), Position = UDim2.new(1, -44, 0.5, -9),
		BackgroundColor3 = COL.trackOff, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
	}, row)
	corner(trackBtn, 9)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, 3, 0.5, -6),
		BackgroundColor3 = COL.text, BorderSizePixel = 0,
	}, trackBtn)
	corner(knob, 6)

	local on = getState and getState() or (_G[key] == true)
	local function render()
		TweenService:Create(trackBtn, TweenInfo.new(0.15), { BackgroundColor3 = on and COL.blue or COL.trackOff }):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), { Position = on and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6) }):Play()
	end
	trackBtn.MouseButton1Click:Connect(function()
		on = not on
		render()
		if not getState then _G[key] = on end
		print("[Paul Hub] " .. title .. ": " .. tostring(on))
		if onToggle then pcall(onToggle, on) end
	end)
	render()
	registerRow(row, title)
	return row
end

local function rowSelect(parent, title, options, default, order, onChange)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = COL.row,
		BorderSizePixel = 0, LayoutOrder = order,
	}, parent)
	corner(row, 7)
	stroke(row, Color3.fromRGB(34, 52, 92), 1, 0.3)

	new("TextLabel", {
		Size = UDim2.new(1, -140, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)

	local btn = new("TextButton", {
		Size = UDim2.fromOffset(118, 26), Position = UDim2.new(1, -124, 0.5, -13),
		BackgroundColor3 = COL.side, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
	}, row)
	corner(btn, 6)
	stroke(btn, Color3.fromRGB(34, 52, 92), 1, 0.3)

	local txt = new("TextLabel", {
		Size = UDim2.new(1, -22, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1,
		Text = default or "Select...", TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
	}, btn)
	new("TextLabel", {
		Size = UDim2.fromOffset(16, 26), Position = UDim2.new(1, -18, 0, 0), BackgroundTransparency = 1,
		Text = "v", TextColor3 = COL.dim, Font = Enum.Font.GothamBold, TextSize = 10,
	}, btn)

	local idx = 0
	btn.MouseButton1Click:Connect(function()
		idx = idx % #options + 1
		local v = options[idx]
		txt.Text = v
		txt.TextColor3 = COL.text
		if onChange then pcall(onChange, v) end
	end)
	registerRow(row, title)
	return row
end

local function rowSlider(parent, title, minV, maxV, defV, unit, order, onChanged)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = COL.row,
		BorderSizePixel = 0, LayoutOrder = order,
	}, parent)
	corner(row, 7)
	stroke(row, Color3.fromRGB(34, 52, 92), 1, 0.3)

	new("TextLabel", {
		Size = UDim2.new(1, -110, 0, 20), Position = UDim2.new(0, 10, 0, 4), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	local valLbl = new("TextLabel", {
		Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -136, 0, 4), BackgroundTransparency = 1,
		Text = tostring(defV) .. " " .. (unit or ""), TextColor3 = COL.text, Font = Enum.Font.GothamMedium,
		TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right,
	}, row)

	local minus = new("TextButton", {
		Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -62, 0, 5),
		BackgroundColor3 = COL.side, BorderSizePixel = 0, Text = "-",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false,
	}, row)
	corner(minus, 4)
	local plus = new("TextButton", {
		Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -40, 0, 5),
		BackgroundColor3 = COL.side, BorderSizePixel = 0, Text = "+",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false,
	}, row)
	corner(plus, 4)

	local barTrack = new("Frame", {
		Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 0, 36),
		BackgroundColor3 = COL.trackOff, BorderSizePixel = 0,
	}, row)
	corner(barTrack, 2)
	local fill = new("Frame", {
		Size = UDim2.new((defV - minV) / math.max(maxV - minV, 1), 0, 1, 0),
		BackgroundColor3 = COL.blue, BorderSizePixel = 0,
	}, barTrack)
	corner(fill, 2)
	local thumb = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		Position = UDim2.new((defV - minV) / math.max(maxV - minV, 1), 0, 0.5, 0),
		BackgroundColor3 = COL.text, BorderSizePixel = 0,
	}, barTrack)
	corner(thumb, 5)

	local value = defV
	local function apply()
		local rel = (value - minV) / math.max(maxV - minV, 1)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		thumb.Position = UDim2.new(rel, 0, 0.5, 0)
		valLbl.Text = tostring(value) .. " " .. (unit or "")
		if onChanged then pcall(onChanged, value) end
	end
	local function setRel(x)
		local rel = math.clamp((x - barTrack.AbsolutePosition.X) / math.max(barTrack.AbsoluteSize.X, 1), 0, 1)
		value = math.floor(minV + (maxV - minV) * rel + 0.5)
		apply()
	end

	local dragging = false
	local hit = new("TextButton", {
		Size = UDim2.new(1, -10, 0, 22), Position = UDim2.new(0, 5, 0, 26),
		BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
	}, row)
	track(hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setRel(i.Position.X)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			setRel(i.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	minus.MouseButton1Click:Connect(function() value = math.clamp(value - 1, minV, maxV); apply() end)
	plus.MouseButton1Click:Connect(function() value = math.clamp(value + 1, minV, maxV); apply() end)

	apply()
	registerRow(row, title)
	return row
end

local build

build = function()
	if M.building then return end
	M.building = true

	dropConns()
	if M.gui and M.gui.Parent then pcall(function() M.gui:Destroy() end) end

	track(LP.CharacterAdded:Connect(function()
		task.wait(0.3)
		applySpeed()
	end))
	track(LP.Idled:Connect(function()
		if _G.AntiAfk then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end))

	local gui = new("ScreenGui", {
		Name = "PaulHub_Throw",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
	})
	if not mount(gui) then
		M.building = false
		error("cannot mount gui")
	end
	M.gui = gui

	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 420)
	local W = math.clamp(math.floor(vp.X * 0.86), 540, 680)
	local H = math.clamp(math.floor(vp.Y * 0.72), 320, 390)

	-- confirm close
	local confirmGui = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45, BorderSizePixel = 0, Visible = false, ZIndex = 100,
	}, gui)
	local confirmBox = new("Frame", {
		Size = UDim2.fromOffset(310, 136), Position = UDim2.new(0.5, -155, 0.5, -68),
		BackgroundColor3 = COL.bg, BorderSizePixel = 0, ZIndex = 101,
	}, confirmGui)
	corner(confirmBox, 10)
	lightStroke(confirmBox, 2, 0.05)

	new("TextLabel", {
		Size = UDim2.new(1, -24, 0, 52), Position = UDim2.new(0, 12, 0, 16),
		BackgroundTransparency = 1, Text = "Are you sure you want to close the script?",
		TextColor3 = COL.text, Font = Enum.Font.GothamMedium, TextSize = 13,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 102,
	}, confirmBox)

	local yesBtn = new("TextButton", {
		Size = UDim2.fromOffset(115, 32), Position = UDim2.new(0, 28, 1, -46),
		BackgroundColor3 = COL.red, BorderSizePixel = 0, Text = "Yes",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 102,
	}, confirmBox)
	corner(yesBtn, 6)
	local noBtn = new("TextButton", {
		Size = UDim2.fromOffset(115, 32), Position = UDim2.new(1, -143, 1, -46),
		BackgroundColor3 = COL.trackOff, BorderSizePixel = 0, Text = "No",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 102,
	}, confirmBox)
	corner(noBtn, 6)

	local function showConfirm() confirmGui.Visible = true end
	track(noBtn.MouseButton1Click:Connect(function() confirmGui.Visible = false end))
	track(yesBtn.MouseButton1Click:Connect(function() confirmGui.Visible = false; unload() end))

	-- mini pill
	local mini = new("Frame", {
		Size = UDim2.fromOffset(190, 32), Position = UDim2.new(0, 16, 0, 70),
		BackgroundColor3 = COL.bg, BorderSizePixel = 0, Visible = false,
	}, gui)
	corner(mini, 8)
	lightStroke(mini, 1.5, 0.1)
	M.mini = mini

	local miniDrag = new("Frame", {
		Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1,
	}, mini)

	local miniLogo = makeLogo(mini, 20)
	miniLogo.Position = UDim2.new(0, 6, 0.5, -10)

	new("TextLabel", {
		Size = UDim2.new(1, -34, 1, 0), Position = UDim2.new(0, 30, 0, 0), BackgroundTransparency = 1,
		Text = "Paul Hub", TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, miniDrag)

	local miniRestore = new("TextButton", {
		Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -52, 0.5, -11),
		BackgroundColor3 = COL.trackOff, BorderSizePixel = 0, Text = "+",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false,
	}, mini)
	corner(miniRestore, 5)
	local miniClose = new("TextButton", {
		Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -26, 0.5, -11),
		BackgroundColor3 = COL.red, BorderSizePixel = 0, Text = "x",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
	}, mini)
	corner(miniClose, 5)

	local function restoreMain()
		if M.main then M.main.Visible = true end
		mini.Visible = false
	end

	drag(miniDrag, mini, restoreMain)
	track(miniRestore.MouseButton1Click:Connect(restoreMain))
	track(miniClose.MouseButton1Click:Connect(showConfirm))

	-- main frame
	local main = new("Frame", {
		Size = UDim2.fromOffset(W, H),
		Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2),
		BackgroundColor3 = COL.bg, BorderSizePixel = 0,
	}, gui)
	corner(main, 12)
	lightStroke(main, 1.5, 0.2)
	M.main = main

	-- sidebar
	local side = new("Frame", {
		Size = UDim2.new(0, 136, 1, 0), BackgroundColor3 = COL.side, BorderSizePixel = 0,
	}, main)
	corner(side, 12)
	local sDiv = new("Frame", {
		Size = UDim2.new(0, 1.5, 1, -16), Position = UDim2.new(1, -1, 0, 8),
		BackgroundColor3 = COL.blue, BorderSizePixel = 0,
	}, side)
	pcall(function()
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
		})
		g.Rotation = 90
		g.Parent = sDiv
	end)

	local sideHead = new("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1 }, side)
	local headLogo = makeLogo(sideHead, 24)
	headLogo.Position = UDim2.new(0, 8, 0.5, -12)
	new("TextLabel", {
		Size = UDim2.new(1, -38, 0, 16), Position = UDim2.new(0, 36, 0, 7), BackgroundTransparency = 1,
		Text = "THROW EGG", TextColor3 = COL.lightBlue, Font = Enum.Font.GothamBlack, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, sideHead)
	new("TextLabel", {
		Size = UDim2.new(1, -38, 0, 12), Position = UDim2.new(0, 36, 0, 23), BackgroundTransparency = 1,
		Text = "INTO SPACE", TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 8,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, sideHead)

	local pages, tabBtns = {}, {}
	local searchBox
	local function selectTab(key)
		for k, p in pairs(pages) do p.Visible = (k == key) end
		for k, b in pairs(tabBtns) do
			local on = (k == key)
			b.BackgroundColor3 = on and COL.blue or COL.row
			for _, c in ipairs(b:GetChildren()) do
				if c:IsA("TextLabel") then
					c.TextColor3 = on and COL.text or COL.dim
				end
			end
		end
	end

	local function makeTab(key, icon, label, order)
		local btn = new("TextButton", {
			Size = UDim2.new(1, -16, 0, 32),
			Position = UDim2.new(0, 8, 0, 46 + (order - 1) * 38),
			BackgroundColor3 = COL.row, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
		}, side)
		corner(btn, 6)
		new("TextLabel", {
			Size = UDim2.fromOffset(22, 32), Position = UDim2.new(0, 6, 0, 0),
			BackgroundTransparency = 1, Text = icon, TextColor3 = COL.dim,
			Font = Enum.Font.Gotham, TextSize = 12,
		}, btn)
		new("TextLabel", {
			Size = UDim2.new(1, -32, 1, 0), Position = UDim2.new(0, 30, 0, 0),
			BackgroundTransparency = 1, Text = label, TextColor3 = COL.dim,
			Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		}, btn)

		local page = new("Frame", {
			Size = UDim2.new(1, -148, 1, -44), Position = UDim2.new(0, 144, 0, 40),
			BackgroundTransparency = 1, Visible = false,
		}, main)

		pages[key] = page
		tabBtns[key] = btn
		btn.MouseButton1Click:Connect(function() selectTab(key) end)
		return page
	end

	local mainPage = makeTab("main", "⌂", "MAIN", 1)
	local farmPage = makeTab("farm", "🎮", "FARM", 2)
	local discordPage = makeTab("discord", "★", "DISCORD", 3)

	-- topbar
	local topbar = new("Frame", {
		Size = UDim2.new(1, -136, 0, 36), Position = UDim2.new(0, 136, 0, 0),
		BackgroundColor3 = COL.top, BorderSizePixel = 0,
	}, main)
	corner(topbar, 10)

	local dragArea = new("Frame", {
		Size = UDim2.new(1, -170, 1, 0), BackgroundTransparency = 1,
	}, topbar)
	drag(dragArea, main)

	new("TextLabel", {
		Size = UDim2.fromOffset(22, 24), Position = UDim2.new(0, 8, 0, 6),
		BackgroundTransparency = 1, Text = "🌐", TextSize = 13,
	}, topbar)

	searchBox = new("TextBox", {
		Size = UDim2.new(0, 170, 0, 24), Position = UDim2.new(0, 34, 0, 6),
		BackgroundColor3 = COL.row, BorderSizePixel = 0, PlaceholderText = "Search...",
		PlaceholderColor3 = COL.dim, Text = "", TextColor3 = COL.text,
		Font = Enum.Font.Gotham, TextSize = 10, ClearTextOnFocus = false,
	}, topbar)
	corner(searchBox, 6)

	local freeBadge = new("Frame", {
		Size = UDim2.fromOffset(64, 24), Position = UDim2.new(1, -150, 0, 6),
		BackgroundColor3 = COL.side, BorderSizePixel = 0,
	}, topbar)
	corner(freeBadge, 6)
	stroke(freeBadge, COL.lightBlue, 1, 0.3)
	new("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Text = "★ FREE", TextColor3 = COL.lightBlue, Font = Enum.Font.GothamBold, TextSize = 10,
	}, freeBadge)

	local minBtn = new("TextButton", {
		Size = UDim2.fromOffset(24, 22), Position = UDim2.new(1, -80, 0, 7),
		BackgroundColor3 = COL.row, BorderSizePixel = 0, Text = "-",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false,
	}, topbar)
	corner(minBtn, 5)
	local closeBtn = new("TextButton", {
		Size = UDim2.fromOffset(24, 22), Position = UDim2.new(1, -50, 0, 7),
		BackgroundColor3 = COL.row, BorderSizePixel = 0, Text = "x",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
	}, topbar)
	corner(closeBtn, 5)

	track(minBtn.MouseButton1Click:Connect(function()
		main.Visible = false
		mini.Visible = true
	end))
	track(closeBtn.MouseButton1Click:Connect(showConfirm))

	-- MAIN PAGE
	local mainCols = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, mainPage)
	local left = new("Frame", {
		Size = UDim2.new(0.5, -5, 0, 0), Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y,
	}, mainCols)
	local right = new("Frame", {
		Size = UDim2.new(0.5, -5, 0, 0), Position = UDim2.new(0.5, 5, 0, 0),
		BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y,
	}, mainCols)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, left)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, right)

	local lo = 0
	local function lorder() lo = lo + 1; return lo end
	local ro = 0
	local function rorder() ro = ro + 1; return ro end

	makeSection(left, "Daily / Throw", lorder())
	rowToggle(left, "Auto Throw", "Throw", lorder(), throwLoop)
	rowSelect(left, "Throw Mode", { "Lucky", "Normal", "Fast" }, "Lucky", lorder(), function(v)
		throwMode = v
		print("[Paul Hub] Throw Mode:", v)
	end)

	makeSection(left, "Equip", lorder())
	rowToggle(left, "Equip Best", "Equip", lorder(), equipLoop)

	makeSection(right, "Training", rorder())
	rowToggle(right, "x2 Train", "Train", rorder(), trainLoop)
	rowToggle(right, "Upgrade All", "Upgrade", rorder(), upgradeLoop)

	makeSection(right, "Misc", rorder())
	rowToggle(right, "FPS Boost", "FpsBoost", rorder(), function(v) setFpsBoost(v) end, function()
		return _G.FpsBoost == true
	end)
	rowToggle(right, "Anti AFK", "AntiAfk", rorder(), nil, function()
		return _G.AntiAfk == true
	end)
	rowSlider(right, "Speed (16-100)", 16, 100, targetSpeed, "", rorder(), function(v)
		targetSpeed = v
		_G.Speed = v
		applySpeed()
	end)

	-- FARM PAGE
	local farmList = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, farmPage)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, farmList)
	local fo = 0
	local function forder() fo = fo + 1; return fo end

	makeSection(farmList, "Farm", forder())
	rowToggle(farmList, "x2 Train", "Train", forder(), trainLoop)
	rowToggle(farmList, "Upgrade All", "Upgrade", forder(), upgradeLoop)
	makeSection(farmList, "Utility", forder())
	rowToggle(farmList, "FPS Boost", "FpsBoost", forder(), function(v) setFpsBoost(v) end, function()
		return _G.FpsBoost == true
	end)
	rowToggle(farmList, "Anti AFK", "AntiAfk", forder(), nil, function()
		return _G.AntiAfk == true
	end)
	rowSlider(farmList, "Speed (16-100)", 16, 100, targetSpeed, "", forder(), function(v)
		targetSpeed = v
		_G.Speed = v
		applySpeed()
	end)

	-- DISCORD PAGE
	local dcList = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, discordPage)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, dcList)

	local dcCard = new("Frame", { Size = UDim2.new(1, 0, 0, 88), BackgroundColor3 = COL.row, BorderSizePixel = 0, LayoutOrder = 1 }, dcList)
	corner(dcCard, 7)
	stroke(dcCard, Color3.fromRGB(34, 52, 92), 1, 0.3)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 8), BackgroundTransparency = 1,
		Text = "Join our Discord", TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, dcCard)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 28), BackgroundTransparency = 1,
		Text = DISCORD, TextColor3 = COL.lightBlue, Font = Enum.Font.GothamMedium, TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, dcCard)
	local copyBtn = new("TextButton", {
		Size = UDim2.fromOffset(140, 26), Position = UDim2.new(0, 10, 0, 52),
		BackgroundColor3 = COL.discord, BorderSizePixel = 0, Text = "Copy Discord Link",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false,
	}, dcCard)
	corner(copyBtn, 6)
	copyBtn.MouseButton1Click:Connect(function()
		if setclipboard then
			pcall(setclipboard, DISCORD)
			copyBtn.Text = "Copied!"
			task.delay(1.2, function()
				if copyBtn and copyBtn.Parent then copyBtn.Text = "Copy Discord Link" end
			end)
		end
	end)

	local profCard = new("Frame", { Size = UDim2.new(1, 0, 0, 84), BackgroundColor3 = COL.row, BorderSizePixel = 0, LayoutOrder = 2 }, dcList)
	corner(profCard, 7)
	stroke(profCard, Color3.fromRGB(34, 52, 92), 1, 0.3)
	local avatar = new("ImageLabel", {
		Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0, 12, 0.5, -29),
		BackgroundColor3 = COL.trackOff, BorderSizePixel = 0, Image = "",
	}, profCard)
	corner(avatar, 8)
	new("TextLabel", {
		Size = UDim2.new(1, -84, 0, 18), Position = UDim2.new(0, 78, 0, 14), BackgroundTransparency = 1,
		Text = LP.DisplayName or LP.Name, TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, profCard)
	new("TextLabel", {
		Size = UDim2.new(1, -84, 0, 16), Position = UDim2.new(0, 78, 0, 33), BackgroundTransparency = 1,
		Text = "@" .. LP.Name, TextColor3 = COL.lightBlue, Font = Enum.Font.GothamMedium, TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, profCard)
	new("TextLabel", {
		Size = UDim2.new(1, -84, 0, 14), Position = UDim2.new(0, 78, 0, 50), BackgroundTransparency = 1,
		Text = "User ID: " .. tostring(LP.UserId), TextColor3 = COL.dim, Font = Enum.Font.Gotham,
		TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
	}, profCard)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.AvatarThumb, Enum.ThumbnailSize.Size150x150)
		end)
		if ok and img and avatar and avatar.Parent then avatar.Image = img end
	end)

	track(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local q = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
		for _, item in ipairs(M.rows) do
			if item.row and item.row.Parent then
				item.row.Visible = (q == "" or item.label:find(q, 1, true) ~= nil)
			end
		end
	end))

	selectTab("main")
	M.building = false
	print("[Paul Hub] ui ready")
end

unload = function()
	M.alive = false
	dropConns()
	if _G.FpsBoost then pcall(setFpsBoost, false) end
	if M.gui then pcall(function() M.gui:Destroy() end) end
	M.gui, M.main, M.mini = nil, nil, nil
	_G.Throw, _G.Equip, _G.Train, _G.Upgrade = false, false, false, false
	_G.FpsBoost, _G.AntiAfk = false, false
	_G.__PAULHUB_UNLOAD = nil
end

_G.__PAULHUB_UNLOAD = unload

local ok, err = pcall(build)
if not ok then
	print("[Paul Hub] build error: " .. tostring(err))
else
	task.spawn(function()
		while M.alive do
			task.wait(2)
			if M.alive and not M.building and (not M.gui or not M.gui.Parent) then
				local ok2, err2 = pcall(build)
				if not ok2 then warn("[Paul Hub] rebuild: " .. tostring(err2)) end
			end
		end
	end)
	task.spawn(function()
		while M.alive do
			task.wait(0.5)
			if _G.Speed or targetSpeed ~= 16 then pcall(applySpeed) end
		end
	end)
	print("[Paul Hub] ready")
end

return { unload = unload }