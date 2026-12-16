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
}

local targetSpeed = _G.Speed or 16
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
			pcall(function()
				q = settings().Rendering.QualityLevel
			end)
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
				if fpsSavedPost[d] == nil then
					fpsSavedPost[d] = d.Enabled
				end
				pcall(function() d.Enabled = false end)
			end
		end
		pcall(function()
			if setfpscap then setfpscap(240) end
		end)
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
			if d and d.Parent then
				pcall(function() d.Enabled = en end)
			end
		end
		fpsSavedPost = {}
		pcall(function()
			if setfpscap then setfpscap(60) end
		end)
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
						fire("throw", { t = 99, frame = 1, lucky = true })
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
						if nxt then
							fire("trail", { id = nxt.id })
						end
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

-- ===== colors (dark blue bg, white text, light blue edge) =====
local COL = {
	bg = Color3.fromRGB(10, 18, 36),
	side = Color3.fromRGB(7, 13, 28),
	top = Color3.fromRGB(6, 11, 24),
	row = Color3.fromRGB(16, 28, 54),
	trackOff = Color3.fromRGB(30, 44, 76),
	text = Color3.fromRGB(255, 255, 255),
	dim = Color3.fromRGB(176, 196, 224),
	lightBlue = Color3.fromRGB(125, 211, 252),
	blue = Color3.fromRGB(56, 189, 248),
	deep = Color3.fromRGB(37, 99, 235),
	red = Color3.fromRGB(200, 60, 70),
	green = Color3.fromRGB(74, 222, 128),
	discord = Color3.fromRGB(88, 101, 242),
}

-- ===== ui helpers =====
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
	return c
end

local function lightStroke(o, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = COL.lightBlue
	s.Thickness = thickness or 2
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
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

local function drag(handle, target)
	handle.Active = true
	local on, pos0, in0 = false, nil, nil
	track(handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			on = true
			pos0 = target.Position
			in0 = i.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					on = false
				end
			end)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(i)
		if on and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - in0
			target.Position = UDim2.new(pos0.X.Scale, pos0.X.Offset + d.X, pos0.Y.Scale, pos0.Y.Offset + d.Y)
		end
	end))
end

local function makeLogo(parent, size)
	local b = new("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = COL.blue,
		BorderSizePixel = 0,
	}, parent)
	corner(b, math.floor(size / 2))
	pcall(function()
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
			ColorSequenceKeypoint.new(1, COL.deep),
		})
		g.Rotation = 135
		g.Parent = b
	end)
	new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "P",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBlack,
		TextSize = math.floor(size * 0.6),
	}, b)
	return b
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

local build

build = function()
	if M.building then return end
	M.building = true

	dropConns()
	if M.gui and M.gui.Parent then
		pcall(function() M.gui:Destroy() end)
	end

	-- persistent connections (re-added each build)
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

	local W, H = 500, 300

	-- confirmation dialog
	local confirmGui = new("Frame", {
		Name = "ConfirmClose",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 100,
	}, gui)

	local confirmBox = new("Frame", {
		Size = UDim2.fromOffset(300, 130),
		Position = UDim2.new(0.5, -150, 0.5, -65),
		BackgroundColor3 = COL.bg,
		BorderSizePixel = 0,
		ZIndex = 101,
	}, confirmGui)
	corner(confirmBox, 10)
	lightStroke(confirmBox, 2, 0.05)

	new("TextLabel", {
		Size = UDim2.new(1, -24, 0, 50),
		Position = UDim2.new(0, 12, 0, 14),
		BackgroundTransparency = 1,
		Text = "Are you sure you want to close the script?",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 102,
	}, confirmBox)

	local yesBtn = new("TextButton", {
		Size = UDim2.fromOffset(110, 32),
		Position = UDim2.new(0, 28, 1, -46),
		BackgroundColor3 = COL.red,
		BorderSizePixel = 0,
		Text = "Yes",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
		ZIndex = 102,
	}, confirmBox)
	corner(yesBtn, 6)

	local noBtn = new("TextButton", {
		Size = UDim2.fromOffset(110, 32),
		Position = UDim2.new(1, -138, 1, -46),
		BackgroundColor3 = COL.trackOff,
		BorderSizePixel = 0,
		Text = "No",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
		ZIndex = 102,
	}, confirmBox)
	corner(noBtn, 6)

	local function showConfirm()
		confirmGui.Visible = true
	end

	track(noBtn.MouseButton1Click:Connect(function()
		confirmGui.Visible = false
	end))

	track(yesBtn.MouseButton1Click:Connect(function()
		confirmGui.Visible = false
		unload()
	end))

	-- mini pill
	local mini = new("Frame", {
		Size = UDim2.fromOffset(170, 30),
		Position = UDim2.new(0, 16, 0, 70),
		BackgroundColor3 = COL.bg,
		BorderSizePixel = 0,
		Visible = false,
	}, gui)
	corner(mini, 8)
	lightStroke(mini, 1.5, 0.1)
	M.mini = mini

	local miniLogo = makeLogo(mini, 18)
	miniLogo.Position = UDim2.new(0, 6, 0.5, -9)

	local miniLabel = new("TextLabel", {
		Size = UDim2.new(1, -56, 1, 0),
		Position = UDim2.new(0, 28, 0, 0),
		BackgroundTransparency = 1,
		Text = "Paul Hub",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, mini)

	local miniRestore = new("TextButton", {
		Size = UDim2.fromOffset(22, 20),
		Position = UDim2.new(1, -48, 0.5, -10),
		BackgroundColor3 = COL.trackOff,
		BorderSizePixel = 0,
		Text = "+",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		AutoButtonColor = false,
	}, mini)
	corner(miniRestore, 5)

	local miniClose = new("TextButton", {
		Size = UDim2.fromOffset(22, 20),
		Position = UDim2.new(1, -24, 0.5, -10),
		BackgroundColor3 = COL.red,
		BorderSizePixel = 0,
		Text = "x",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
	}, mini)
	corner(miniClose, 5)

	track(miniRestore.MouseButton1Click:Connect(function()
		M.main.Visible = true
		mini.Visible = false
	end))
	track(miniClose.MouseButton1Click:Connect(function()
		showConfirm()
	end))
	drag(miniLabel, mini)

	-- main window
	local main = new("Frame", {
		Size = UDim2.fromOffset(W, H),
		Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2),
		BackgroundColor3 = COL.bg,
		BorderSizePixel = 0,
	}, gui)
	corner(main, 10)
	lightStroke(main, 2, 0.05)
	M.main = main

	-- left light blue edge bar
	local edgeBar = new("Frame", {
		Size = UDim2.new(0, 3, 1, -16),
		Position = UDim2.new(0, 0, 0, 8),
		BackgroundColor3 = COL.lightBlue,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, main)
	corner(edgeBar, 2)
	pcall(function()
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(125, 211, 252)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
		})
		g.Rotation = 90
		g.Parent = edgeBar
	end)

	local topbar = new("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = COL.top,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, main)
	corner(topbar, 8)

	local dragArea = new("Frame", {
		Size = UDim2.new(1, -62, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, topbar)
	drag(dragArea, main)

	local topLogo = makeLogo(topbar, 18)
	topLogo.Position = UDim2.new(0, 8, 0.5, -9)
	topLogo.ZIndex = 5

	new("TextLabel", {
		Size = UDim2.fromOffset(100, 20),
		Position = UDim2.new(0, 30, 0.5, -10),
		BackgroundTransparency = 1,
		Text = "Paul Hub",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBlack,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, topbar)

	local minBtn = new("TextButton", {
		Size = UDim2.fromOffset(22, 20),
		Position = UDim2.new(1, -52, 0.5, -10),
		BackgroundColor3 = COL.trackOff,
		BorderSizePixel = 0,
		Text = "-",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		AutoButtonColor = false,
		ZIndex = 5,
	}, topbar)
	corner(minBtn, 5)

	local closeBtn = new("TextButton", {
		Size = UDim2.fromOffset(22, 20),
		Position = UDim2.new(1, -26, 0.5, -10),
		BackgroundColor3 = COL.red,
		BorderSizePixel = 0,
		Text = "x",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
		ZIndex = 5,
	}, topbar)
	corner(closeBtn, 5)

	local function showMini()
		main.Visible = false
		mini.Visible = true
	end
	track(minBtn.MouseButton1Click:Connect(showMini))
	track(closeBtn.MouseButton1Click:Connect(function()
		showConfirm()
	end))

	-- sidebar
	local side = new("Frame", {
		Size = UDim2.new(0, 110, 1, -30),
		Position = UDim2.new(0, 0, 0, 30),
		BackgroundColor3 = COL.side,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, main)

	local divider = new("Frame", {
		Size = UDim2.new(0, 2, 1, -8),
		Position = UDim2.new(1, -1, 0, 4),
		BackgroundColor3 = COL.lightBlue,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, side)
	pcall(function()
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
		})
		g.Rotation = 90
		g.Parent = divider
	end)

	local pages, tabBtns = {}, {}

	local function makeTab(key, label, y)
		local btn = new("TextButton", {
			Size = UDim2.new(1, -10, 0, 28),
			Position = UDim2.new(0, 5, 0, y),
			BackgroundColor3 = COL.side,
			BorderSizePixel = 0,
			Text = "  " .. label,
			TextColor3 = COL.dim,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
			ZIndex = 5,
		}, side)
		corner(btn, 5)

		local page = new("Frame", {
			Size = UDim2.new(1, -120, 1, -40),
			Position = UDim2.new(0, 116, 0, 36),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 4,
		}, main)

		pages[key] = page
		tabBtns[key] = btn
		btn.MouseButton1Click:Connect(function()
			for k, p in pairs(pages) do
				p.Visible = (k == key)
			end
			for k, b in pairs(tabBtns) do
				local on = (k == key)
				b.BackgroundColor3 = on and COL.row or COL.side
				b.TextColor3 = on and COL.text or COL.dim
			end
		end)
		return page
	end

	local mainPage = makeTab("main", "MAIN", 8)
	local farmPage = makeTab("farm", "FARM", 40)
	local discordPage = makeTab("discord", "DISCORD", 72)

	local function addToggle(page, y, title, desc, key, onToggle, getState)
		local row = new("Frame", {
			Size = UDim2.new(1, 0, 0, 38),
			Position = UDim2.new(0, 0, 0, y),
			BackgroundColor3 = COL.row,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, page)
		corner(row, 6)

		new("TextLabel", {
			Size = UDim2.new(1, -56, 0, 16),
			Position = UDim2.new(0, 10, 0, 4),
			BackgroundTransparency = 1,
			Text = title,
			TextColor3 = COL.text,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
		}, row)

		new("TextLabel", {
			Size = UDim2.new(1, -56, 0, 12),
			Position = UDim2.new(0, 10, 0, 20),
			BackgroundTransparency = 1,
			Text = desc,
			TextColor3 = COL.dim,
			Font = Enum.Font.Gotham,
			TextSize = 9,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
		}, row)

		local trackBtn = new("TextButton", {
			Size = UDim2.fromOffset(34, 18),
			Position = UDim2.new(1, -44, 0.5, -9),
			BackgroundColor3 = COL.trackOff,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 6,
		}, row)
		corner(trackBtn, 9)

		local knob = new("Frame", {
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.new(0, 3, 0.5, -6),
			BackgroundColor3 = COL.text,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, trackBtn)
		corner(knob, 6)

		local on = getState and getState() or (_G[key] == true)
		local function render()
			TweenService:Create(trackBtn, TweenInfo.new(0.15), {
				BackgroundColor3 = on and COL.blue or COL.trackOff,
			}):Play()
			TweenService:Create(knob, TweenInfo.new(0.15), {
				Position = on and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
			}):Play()
		end

		trackBtn.MouseButton1Click:Connect(function()
			on = not on
			render()
			if not getState then
				_G[key] = on
			end
			print("[Paul Hub] " .. title .. ": " .. tostring(on))
			if onToggle then pcall(onToggle, on) end
		end)

		render()
	end

	local function addSlider(page, y, title, minV, maxV, defaultV, onChanged)
		local row = new("Frame", {
			Size = UDim2.new(1, 0, 0, 44),
			Position = UDim2.new(0, 0, 0, y),
			BackgroundColor3 = COL.row,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, page)
		corner(row, 6)

		new("TextLabel", {
			Size = UDim2.new(1, -60, 0, 16),
			Position = UDim2.new(0, 10, 0, 4),
			BackgroundTransparency = 1,
			Text = title,
			TextColor3 = COL.text,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
		}, row)

		local valLbl = new("TextLabel", {
			Size = UDim2.fromOffset(50, 16),
			Position = UDim2.new(1, -58, 0, 4),
			BackgroundTransparency = 1,
			Text = tostring(defaultV),
			TextColor3 = COL.lightBlue,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 6,
		}, row)

		local bar = new("Frame", {
			Size = UDim2.new(1, -20, 0, 6),
			Position = UDim2.new(0, 10, 0, 28),
			BackgroundColor3 = COL.trackOff,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, row)
		corner(bar, 3)

		local fill = new("Frame", {
			Size = UDim2.new((defaultV - minV) / (maxV - minV), 0, 1, 0),
			BackgroundColor3 = COL.blue,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, bar)
		corner(fill, 3)

		local hit = new("TextButton", {
			Size = UDim2.new(1, -16, 0, 22),
			Position = UDim2.new(0, 8, 0, 20),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 8,
		}, row)

		local dragging = false
		local function setFromX(x)
			local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
			local v = math.floor(minV + (maxV - minV) * rel + 0.5)
			fill.Size = UDim2.new(rel, 0, 1, 0)
			valLbl.Text = tostring(v)
			if onChanged then pcall(onChanged, v) end
		end

		track(hit.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				setFromX(i.Position.X)
			end
		end))
		track(UserInputService.InputChanged:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				setFromX(i.Position.X)
			end
		end))
		track(UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))
	end

	addToggle(mainPage, 0, "Auto Throw", "Throws the egg into space", "Throw", throwLoop)
	addToggle(mainPage, 44, "Equip Best", "Equips your best pets", "Equip", equipLoop)
	addToggle(mainPage, 88, "FPS Boost", "Lower graphics + remove shadows", "FpsBoost", function(v)
		setFpsBoost(v)
	end, function()
		return _G.FpsBoost == true
	end)
	addSlider(mainPage, 132, "Speed (16-100)", 16, 100, targetSpeed, function(v)
		targetSpeed = v
		_G.Speed = v
		applySpeed()
	end)
	addToggle(mainPage, 180, "Anti AFK", "Prevents idle kick", "AntiAfk", nil, function()
		return _G.AntiAfk == true
	end)

	addToggle(farmPage, 0, "x2 Train", "Uses curl bubble boosts", "Train", trainLoop)
	addToggle(farmPage, 44, "Upgrade All", "Buys the next trail upgrade", "Upgrade", upgradeLoop)

	-- discord page
	local dc = new("Frame", {
		Size = UDim2.new(1, 0, 0, 96),
		BackgroundColor3 = COL.row,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, discordPage)
	corner(dc, 6)

	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 10, 0, 8),
		BackgroundTransparency = 1,
		Text = "Join our Discord",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	}, dc)

	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 16),
		Position = UDim2.new(0, 10, 0, 30),
		BackgroundTransparency = 1,
		Text = DISCORD,
		TextColor3 = COL.lightBlue,
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	}, dc)

	local copyBtn = new("TextButton", {
		Size = UDim2.fromOffset(140, 28),
		Position = UDim2.new(0, 10, 0, 56),
		BackgroundColor3 = COL.discord,
		BorderSizePixel = 0,
		Text = "Copy Discord Link",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		AutoButtonColor = false,
		ZIndex = 6,
	}, dc)
	corner(copyBtn, 6)

	copyBtn.MouseButton1Click:Connect(function()
		if setclipboard then
			pcall(setclipboard, DISCORD)
			copyBtn.Text = "Copied!"
			task.delay(1.2, function()
				if copyBtn.Parent then
					copyBtn.Text = "Copy Discord Link"
				end
			end)
		end
	end)

	tabBtns.main.BackgroundColor3 = COL.row
	tabBtns.main.TextColor3 = COL.text
	pages.main.Visible = true

	M.building = false
	print("[Paul Hub] ui ready")
end

unload = function()
	M.alive = false
	dropConns()
	if _G.FpsBoost then
		pcall(setFpsBoost, false)
	end
	if M.gui then
		pcall(function() M.gui:Destroy() end)
	end
	M.gui = nil
	M.main = nil
	M.mini = nil
	_G.Throw = false
	_G.Equip = false
	_G.Train = false
	_G.Upgrade = false
	_G.FpsBoost = false
	_G.AntiAfk = false
	_G.__PAULHUB_UNLOAD = nil
end

_G.__PAULHUB_UNLOAD = unload

local ok, err = pcall(build)
if not ok then
	print("[Paul Hub] build error: " .. tostring(err))
	pcall(function()
		local pg = LP:FindFirstChild("PlayerGui")
		if not pg then return end
		local sg = Instance.new("ScreenGui")
		sg.Name = "PaulHubError"
		sg.ResetOnSpawn = false
		sg.Parent = pg
		local f = Instance.new("TextLabel")
		f.Size = UDim2.fromOffset(340, 120)
		f.Position = UDim2.new(0.5, -170, 0.5, -60)
		f.BackgroundColor3 = Color3.fromRGB(60, 15, 15)
		f.TextColor3 = Color3.fromRGB(255, 160, 160)
		f.TextWrapped = true
		f.Font = Enum.Font.Gotham
		f.TextSize = 11
		f.Text = "Paul Hub error:\n" .. tostring(err)
		f.Parent = sg
	end)
else
	task.spawn(function()
		while M.alive do
			task.wait(2)
			if M.alive and not M.building then
				if not M.gui or not M.gui.Parent then
					local ok2, err2 = pcall(build)
					if not ok2 then
						warn("[Paul Hub] rebuild: " .. tostring(err2))
					end
				end
			end
		end
	end)
	task.spawn(function()
		while M.alive do
			task.wait(0.5)
			if _G.Speed or targetSpeed ~= 16 then
				pcall(applySpeed)
			end
		end
	end)
	print("[Paul Hub] ready")
end

return { unload = unload }