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
local LOGO_ID = "86899147266689"
local SHADER_URL = "https://rawscripts.net/raw/Total-Roblox-Drama-TRD-Halloween-Shaders-58604"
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
_G.ClaimIndex = _G.ClaimIndex or false

local M = {
	alive = true,
	conns = {},
	busy = {},
	gui = nil,
	main = nil,
	mini = nil,
	building = false,
	rows = {},
	closeDropdown = nil,
	pinnedSet = {},
	pinnedOrder = {},
	toggleFns = {},
	pinPanel = nil,
	pinList = nil,
	refreshPins = nil,
	statusLbl = nil,
	statusText = "Idle",
}

local targetSpeed = _G.Speed or 16
local throwMode = "Perfect"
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

local function setStatus(text)
	M.statusText = tostring(text)
	if M.statusLbl and M.statusLbl.Parent then
		M.statusLbl.Text = "Status: " .. M.statusText
	end
	if M.refreshPins then pcall(M.refreshPins) end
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
	_G.FpsBoost = on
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
						elseif throwMode == "Lucky" then
							fire("throw", { t = 99, frame = 1, lucky = true })
						else
							fire("throw", { t = 99, frame = 1, lucky = true })
						end
					end
				end
			end)
			setStatus(_G.Throw and ("Auto Throw · " .. throwMode) or "Idle")
			task.wait(1)
		end
		M.busy.throw = false
		setStatus("Idle")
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

-- ===== Auto Claim Index =====
local function getGuiContainers()
	local out = {}
	local pg = LP:FindFirstChild("PlayerGui")
	if pg then table.insert(out, pg) end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then table.insert(out, cg) end
	return out
end

local function buttonText(d)
	local parts = {}
	if d:IsA("TextButton") and d.Text and d.Text ~= "" then
		parts[#parts + 1] = d.Text
	end
	if d.Name and d.Name ~= "" then
		parts[#parts + 1] = d.Name
	end
	for _, c in ipairs(d:GetChildren()) do
		if c:IsA("TextLabel") and c.Text and c.Text ~= "" then
			parts[#parts + 1] = c.Text
		end
	end
	return (table.concat(parts, " "):lower():gsub("%s+", " "))
end

local function isClaimAllText(t)
	if t:find("claim all", 1, true) then return true end
	if t:find("claimall", 1, true) then return true end
	if t:find("sell", 1, true) then return false end
	if t:find("claim", 1, true) then return true end
	return false
end

local function findClaimAllButton()
	for _, container in ipairs(getGuiContainers()) do
		for _, d in ipairs(container:GetDescendants()) do
			if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible then
				if isClaimAllText(buttonText(d)) then
					return d
				end
			end
		end
	end
	return nil
end

local function findIndexOpener()
	for _, container in ipairs(getGuiContainers()) do
		for _, d in ipairs(container:GetDescendants()) do
			if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible then
				local t = buttonText(d)
				if t == "index" or (t:find("index", 1, true) and not t:find("claim", 1, true) and #t <= 28) then
					return d
				end
			end
		end
	end
	return nil
end

local function fireButton(btn)
	pcall(function() btn.MouseButton1Click:Fire() end)
	pcall(function() btn.Activated:Fire() end)
end

local INDEX_ACT_NAMES = {
	"claimIndex", "claimAllIndex", "indexClaim", "claimBook", "claimDex",
	"claimCollection", "claimDiscover", "claimPokedex", "claimCompendium",
}
local INDEX_REMOTE_WORDS = {"claimindex", "claim_index", "indexclaim", "claimbook", "claimdex", "claimcollection"}

local actLastFired = {}
local function tryFireActActions(names, minInterval)
	minInterval = minInterval or 4
	local a = getAct()
	if not a then return false end
	local now = os.clock()
	local fired = false
	for _, act in ipairs(names) do
		if not actLastFired[act] or now - actLastFired[act] >= minInterval then
			actLastFired[act] = now
			pcall(function()
				if a:IsA("RemoteEvent") then
					a:FireServer(act)
				elseif a:IsA("RemoteFunction") then
					a:InvokeServer(act)
				end
			end)
			fired = true
		end
	end
	return fired
end

local function tryFireRemotesByKeyword(words, minInterval)
	minInterval = minInterval or 4
	local rem = ReplicatedStorage:FindFirstChild("Remotes")
	if not rem then return false end
	local now = os.clock()
	local fired = false
	for _, d in ipairs(rem:GetDescendants()) do
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
			local nm = d.Name:lower()
			for _, w in ipairs(words) do
				if nm:find(w, 1, true) then
					if not actLastFired[d] or now - actLastFired[d] >= minInterval then
						actLastFired[d] = now
						pcall(function()
							if d:IsA("RemoteEvent") then
								d:FireServer()
							elseif d:IsA("RemoteFunction") then
								d:InvokeServer()
							end
						end)
						fired = true
					end
					break
				end
			end
		end
	end
	return fired
end

local function runClaimIndexLoop()
	if M.busy.claimIndex then return end
	M.busy.claimIndex = true
	local lastOpen = 0
	while _G.ClaimIndex and M.alive do
		pcall(function()
			local btn = findClaimAllButton()
			if btn then
				local label = btn.Text or btn.Name or "CLAIM ALL"
				fireButton(btn)
				print("[Paul Hub] Claim Index: clicked", label)
			else
				if os.clock() - lastOpen >= 1 then
					lastOpen = os.clock()
					local opener = findIndexOpener()
					if opener then
						fireButton(opener)
						print("[Paul Hub] Claim Index: opened Index panel")
						task.wait(0.35)
						local btn2 = findClaimAllButton()
						if btn2 then
							fireButton(btn2)
							print("[Paul Hub] Claim Index: clicked after open")
						end
					end
				end
			end
			tryFireActActions(INDEX_ACT_NAMES, 4)
			tryFireRemotesByKeyword(INDEX_REMOTE_WORDS, 4)
		end)
		task.wait(1.2)
	end
	M.busy.claimIndex = false
end

-- ===== colors =====
local COL = {
	bg = Color3.fromRGB(255, 255, 255),
	side = Color3.fromRGB(245, 250, 255),
	top = Color3.fromRGB(240, 248, 255),
	row = Color3.fromRGB(241, 247, 255),
	rowStroke = Color3.fromRGB(186, 230, 253),
	trackOff = Color3.fromRGB(203, 224, 245),
	text = Color3.fromRGB(12, 28, 62),
	dim = Color3.fromRGB(71, 96, 136),
	lightBlue = Color3.fromRGB(125, 211, 252),
	blue = Color3.fromRGB(56, 189, 248),
	deep = Color3.fromRGB(37, 99, 235),
	navy = Color3.fromRGB(14, 44, 112),
	red = Color3.fromRGB(220, 60, 75),
	discord = Color3.fromRGB(88, 101, 242),
	green = Color3.fromRGB(22, 163, 74),
	white = Color3.fromRGB(255, 255, 255),
}

local XMAS_COLORS = {
	Color3.fromRGB(255, 70, 70),
	Color3.fromRGB(70, 220, 110),
	Color3.fromRGB(255, 215, 80),
	Color3.fromRGB(110, 180, 255),
	Color3.fromRGB(255, 140, 200),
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
	c.CornerRadius = (r == "full") and UDim.new(1, 0) or UDim.new(0, r)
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
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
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

local function makeLogo(parent, size)
	local root = new("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, parent)

	local glow = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size * 1.45, size * 1.45),
		BackgroundColor3 = COL.lightBlue,
		BackgroundTransparency = 0.6,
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

	local b = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = COL.bg,
		BorderSizePixel = 0,
		ZIndex = 2,
		ClipsDescendants = true,
	}, root)
	corner(b, math.floor(size / 2))

	local ring = stroke(b, COL.lightBlue, math.max(1.8, size * 0.12), 0)
	ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local rg = Instance.new("UIGradient")
	rg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(56, 189, 248)),
		ColorSequenceKeypoint.new(0.8, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(186, 230, 253)),
	})
	rg.Rotation = 0
	rg.Parent = ring
	TweenService:Create(rg, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()

	local img = new("ImageLabel", {
		Size = UDim2.fromScale(1.1, 1.1),
		Position = UDim2.fromScale(-0.05, -0.05),
		BackgroundTransparency = 1,
		Image = "rbxthumb://type=Asset&id=" .. LOGO_ID .. "&w=150&h=150",
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 3,
	}, b)
	local imgCorner = Instance.new("UICorner")
	imgCorner.CornerRadius = UDim.new(1, 0)
	imgCorner.Parent = img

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

-- CHRISTMAS LIGHTS (lower + horizontal oval bulbs)
local function addChristmasLights(parent)
	local container = new("Frame", {
		Size = UDim2.new(1, -20, 0, 14),
		Position = UDim2.new(0, 10, 0, -7),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 20,
	}, parent)

	new("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = Color3.fromRGB(25, 80, 45),
		BorderSizePixel = 0,
		ZIndex = 20,
	}, container)

	local bulbs = {}
	local count = 16
	for i = 1, count do
		local col = XMAS_COLORS[((i - 1) % #XMAS_COLORS) + 1]
		local x = (i - 0.5) / count
		local bulb = new("Frame", {
			Size = UDim2.fromOffset(13, 7),
			Position = UDim2.new(x, 0, 0, 1),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = col,
			BorderSizePixel = 0,
			ZIndex = 22,
		}, container)
		corner(bulb, 4)

		local glow = new("Frame", {
			Size = UDim2.fromOffset(22, 14),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = col,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			ZIndex = 21,
		}, bulb)
		corner(glow, 7)

		table.insert(bulbs, { bulb = bulb, glow = glow, col = col })
	end

	task.spawn(function()
		local ti = TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		while M.alive and container and container.Parent do
			for _, b in ipairs(bulbs) do
				if b.bulb and b.bulb.Parent then
					local bright = math.random() > 0.45
					local targetCol = bright and b.col or b.col:Lerp(Color3.new(1, 1, 1), 0.4)
					TweenService:Create(b.bulb, ti, {
						BackgroundColor3 = targetCol,
						BackgroundTransparency = bright and 0 or 0.35,
					}):Play()
					TweenService:Create(b.glow, ti, {
						BackgroundTransparency = bright and 0.35 or 0.85,
					}):Play()
				end
			end
			task.wait(0.55)
		end
	end)
end

local function makeSection(parent, title, order)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = order }, parent)
	local bar = new("Frame", { Size = UDim2.fromOffset(3, 14), Position = UDim2.new(0, 0, 0, 4), BackgroundColor3 = COL.blue, BorderSizePixel = 0 }, f)
	corner(bar, 2)
	new("TextLabel", {
		Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.navy, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
	}, f)
	return f
end

local function registerRow(row, lbl)
	table.insert(M.rows, { row = row, label = lbl:lower() })
end

local function addPin(row, key)
	local pin = new("TextButton", {
		Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -78, 0.5, -10),
		BackgroundTransparency = 1, Text = "☆", TextColor3 = COL.dim,
		Font = Enum.Font.GothamBold, TextSize = 15, AutoButtonColor = false,
	}, row)
	local function renderPin()
		local pinned = M.pinnedSet[key] == true
		pin.Text = pinned and "★" or "☆"
		pin.TextColor3 = pinned and COL.deep or COL.dim
	end
	renderPin()
	pin.MouseButton1Click:Connect(function()
		if M.pinnedSet[key] then
			M.pinnedSet[key] = nil
			for i, k in ipairs(M.pinnedOrder) do
				if k == key then table.remove(M.pinnedOrder, i) break end
			end
		else
			M.pinnedSet[key] = true
			table.insert(M.pinnedOrder, key)
		end
		renderPin()
		if M.refreshPins then pcall(M.refreshPins) end
	end)
	return pin
end

local function rowToggle(parent, title, desc, key, order, onToggle, getState)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = COL.row,
		BorderSizePixel = 0, LayoutOrder = order,
	}, parent)
	corner(row, 7)
	stroke(row, COL.rowStroke, 1, 0.2)

	new("TextLabel", {
		Size = UDim2.new(1, -86, 0, 16), Position = UDim2.new(0, 10, 0, 4), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)

	if desc and desc ~= "" then
		new("TextLabel", {
			Size = UDim2.new(1, -86, 0, 12), Position = UDim2.new(0, 10, 0, 20), BackgroundTransparency = 1,
			Text = desc, TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
	end

	addPin(row, key)

	local trackBtn = new("TextButton", {
		Size = UDim2.fromOffset(34, 18), Position = UDim2.new(1, -44, 0.5, -9),
		BackgroundColor3 = COL.trackOff, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
	}, row)
	corner(trackBtn, 9)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, 3, 0.5, -6),
		BackgroundColor3 = COL.white, BorderSizePixel = 0,
	}, trackBtn)
	corner(knob, 6)

	local on = getState and getState() or (_G[key] == true)
	local function render()
		TweenService:Create(trackBtn, TweenInfo.new(0.15), { BackgroundColor3 = on and COL.blue or COL.trackOff }):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), { Position = on and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6) }):Play()
	end

	local function setState(v)
		on = v == true
		_G[key] = on
		render()
		print("[Paul Hub] " .. title .. ": " .. tostring(on))
		if onToggle then pcall(onToggle, on) end
		task.defer(function()
			if M.refreshPins then pcall(M.refreshPins) end
		end)
	end

	M.toggleFns[key] = {
		toggle = function() setState(not on) end,
		set = setState,
		get = function() return on end,
		title = title,
	}

	trackBtn.MouseButton1Click:Connect(function()
		setState(not on)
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
	stroke(row, COL.rowStroke, 1, 0.2)

	new("TextLabel", {
		Size = UDim2.new(1, -140, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)

	local btn = new("TextButton", {
		Size = UDim2.fromOffset(118, 26), Position = UDim2.new(1, -124, 0.5, -13),
		BackgroundColor3 = COL.side, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
	}, row)
	corner(btn, 6)
	stroke(btn, COL.rowStroke, 1, 0.2)

	local txt = new("TextLabel", {
		Size = UDim2.new(1, -22, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1,
		Text = default or "Select...", TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
	}, btn)
	local arrow = new("TextLabel", {
		Size = UDim2.fromOffset(16, 26), Position = UDim2.new(1, -18, 0, 0), BackgroundTransparency = 1,
		Text = "v", TextColor3 = COL.dim, Font = Enum.Font.GothamBold, TextSize = 10,
	}, btn)

	local popup = nil
	local backdrop = nil
	local function closePopup()
		if popup and popup.Parent then popup:Destroy() end
		if backdrop and backdrop.Parent then backdrop:Destroy() end
		popup = nil
		backdrop = nil
		arrow.Text = "v"
		if M.closeDropdown == closePopup then M.closeDropdown = nil end
	end

	local function openPopup()
		if popup and popup.Parent then closePopup() return end
		if M.closeDropdown then pcall(M.closeDropdown) end

		local gui = M.gui
		if not gui then return end

		local absPos = btn.AbsolutePosition
		local absSize = btn.AbsoluteSize
		local itemH = 26
		local listH = #options * itemH + 8

		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 420)
		local yPos = absPos.Y + absSize.Y + 4
		if yPos + listH > vp.Y - 8 then
			yPos = absPos.Y - listH - 4
		end
		if yPos < 8 then yPos = 8 end

		backdrop = new("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 199,
		}, gui)
		backdrop.MouseButton1Click:Connect(closePopup)

		local p = new("Frame", {
			Size = UDim2.fromOffset(118, listH),
			Position = UDim2.fromOffset(absPos.X, yPos),
			BackgroundColor3 = COL.bg,
			BorderSizePixel = 0,
			ZIndex = 200,
		}, gui)
		corner(p, 8)
		lightStroke(p, 1.5, 0.05)

		local list = new("ScrollingFrame", {
			Size = UDim2.new(1, -8, 1, -8),
			Position = UDim2.new(0, 4, 0, 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 201,
		}, p)
		new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, list)

		local current = txt.Text
		for i, opt in ipairs(options) do
			local isSel = (opt == current)
			local item = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundColor3 = isSel and COL.blue or COL.row,
				BorderSizePixel = 0,
				Text = opt,
				TextColor3 = isSel and Color3.new(1, 1, 1) or COL.text,
				Font = Enum.Font.GothamMedium,
				TextSize = 10,
				AutoButtonColor = false,
				LayoutOrder = i,
				ZIndex = 202,
			}, list)
			corner(item, 5)
			item.MouseButton1Click:Connect(function()
				txt.Text = opt
				txt.TextColor3 = COL.text
				closePopup()
				if onChange then pcall(onChange, opt) end
			end)
		end

		popup = p
		arrow.Text = "^"
		M.closeDropdown = closePopup
	end

	btn.MouseButton1Click:Connect(openPopup)
	registerRow(row, title)
	return row
end

local function addSlider(parent, title, minV, maxV, defV, unit, order, onChanged)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = COL.row,
		BorderSizePixel = 0, LayoutOrder = order,
	}, parent)
	corner(row, 7)
	stroke(row, COL.rowStroke, 1, 0.2)

	new("TextLabel", {
		Size = UDim2.new(1, -110, 0, 20), Position = UDim2.new(0, 10, 0, 4), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	local valLbl = new("TextLabel", {
		Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -136, 0, 4), BackgroundTransparency = 1,
		Text = tostring(defV) .. " " .. (unit or ""), TextColor3 = COL.deep, Font = Enum.Font.GothamBold,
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
		BackgroundColor3 = COL.white, BorderSizePixel = 0,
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

local function rowActionButton(parent, title, desc, order, onClick, btnText)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = COL.row,
		BorderSizePixel = 0, LayoutOrder = order,
	}, parent)
	corner(row, 7)
	stroke(row, COL.rowStroke, 1, 0.2)

	new("TextLabel", {
		Size = UDim2.new(1, -100, 0, 16), Position = UDim2.new(0, 10, 0, 6), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	if desc and desc ~= "" then
		new("TextLabel", {
			Size = UDim2.new(1, -100, 0, 12), Position = UDim2.new(0, 10, 0, 22), BackgroundTransparency = 1,
			Text = desc, TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
	end

	local btn = new("TextButton", {
		Size = UDim2.fromOffset(80, 26), Position = UDim2.new(1, -90, 0.5, -13),
		BackgroundColor3 = COL.blue, BorderSizePixel = 0, Text = btnText or "RUN",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false,
	}, row)
	corner(btn, 6)

	btn.MouseButton1Click:Connect(function()
		if onClick then pcall(onClick, btn) end
	end)
	registerRow(row, title)
	return row, btn
end

local build

build = function()
	if M.building then return end
	M.building = true

	dropConns()
	M.toggleFns = {}
	if M.gui and M.gui.Parent then pcall(function() M.gui:Destroy() end) end

	local function hostGui(name)
		local g = Instance.new("ScreenGui")
		g.Name = name
		g.ResetOnSpawn = false
		g.IgnoreGuiInset = true
		g.DisplayOrder = 999
		if syn and syn.protect_gui then pcall(syn.protect_gui, g) end
		if gethui then
			local ok, h = pcall(gethui)
			if ok and h then
				local ok2 = pcall(function() g.Parent = h end)
				if ok2 and g.Parent then return g end
			end
		end
		pcall(function() g.Parent = game:GetService("CoreGui") end)
		if not g.Parent then
			g.Parent = LP:WaitForChild("PlayerGui", 5) or LP
		end
		return g
	end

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

	local gui = hostGui("PaulHub_Throw")
	M.gui = gui

	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 420)
	local W = math.clamp(math.floor(vp.X * 0.86), 540, 680)
	local H = math.clamp(math.floor(vp.Y * 0.72), 320, 390)

	local confirmGui = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(10, 25, 50),
		BackgroundTransparency = 0.55, BorderSizePixel = 0, Visible = false, ZIndex = 300,
	}, gui)
	local confirmBox = new("Frame", {
		Size = UDim2.fromOffset(310, 136), Position = UDim2.new(0.5, -155, 0.5, -68),
		BackgroundColor3 = COL.bg, BorderSizePixel = 0, ZIndex = 301,
	}, confirmGui)
	corner(confirmBox, 10)
	lightStroke(confirmBox, 2, 0.05)

	new("TextLabel", {
		Size = UDim2.new(1, -24, 0, 52), Position = UDim2.new(0, 12, 0, 16),
		BackgroundTransparency = 1, Text = "Are you sure you want to close the script?",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 13,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 302,
	}, confirmBox)

	local yesBtn = new("TextButton", {
		Size = UDim2.fromOffset(115, 32), Position = UDim2.new(0, 28, 1, -46),
		BackgroundColor3 = COL.red, BorderSizePixel = 0, Text = "Yes",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 302,
	}, confirmBox)
	corner(yesBtn, 6)
	local noBtn = new("TextButton", {
		Size = UDim2.fromOffset(115, 32), Position = UDim2.new(1, -143, 1, -46),
		BackgroundColor3 = COL.trackOff, BorderSizePixel = 0, Text = "No",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 302,
	}, confirmBox)
	corner(noBtn, 6)

	local function showConfirm() confirmGui.Visible = true end
	track(noBtn.MouseButton1Click:Connect(function() confirmGui.Visible = false end))
	track(yesBtn.MouseButton1Click:Connect(function() confirmGui.Visible = false; unload() end))

	local mini = new("Frame", {
		Size = UDim2.fromOffset(190, 32), Position = UDim2.new(0, 16, 0, 70),
		BackgroundColor3 = COL.bg, BorderSizePixel = 0, Visible = false,
	}, gui)
	corner(mini, 8)
	lightStroke(mini, 1.5, 0.1)
	M.mini = mini

	local miniDrag = new("Frame", { Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1 }, mini)

	local miniLogo = makeLogo(mini, 22)
	miniLogo.Position = UDim2.new(0, 6, 0.5, -11)

	new("TextLabel", {
		Size = UDim2.new(1, -36, 1, 0), Position = UDim2.new(0, 32, 0, 0), BackgroundTransparency = 1,
		Text = "Paul Hub", TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, miniDrag)

	local miniRestore = new("TextButton", {
		Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -52, 0.5, -11),
		BackgroundColor3 = COL.row, BorderSizePixel = 0, Text = "+",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false,
	}, mini)
	corner(miniRestore, 5)
	local miniClose = new("TextButton", {
		Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -26, 0.5, -11),
		BackgroundColor3 = COL.red, BorderSizePixel = 0, Text = "x",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
	}, mini)
	corner(miniClose, 5)

	local function restoreMain()
		if M.main then M.main.Visible = true end
		mini.Visible = false
	end

	drag(miniDrag, mini, restoreMain)
	track(miniRestore.MouseButton1Click:Connect(restoreMain))
	track(miniClose.MouseButton1Click:Connect(showConfirm))

	local main = new("Frame", {
		Size = UDim2.fromOffset(W, H),
		Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2),
		BackgroundColor3 = COL.bg, BorderSizePixel = 0,
	}, gui)
	corner(main, 12)
	lightStroke(main, 2, 0.05)
	M.main = main

	addChristmasLights(main)

	-- PINNED SHORTCUT PANEL
	local pinPanel = new("Frame", {
		Size = UDim2.fromOffset(160, 50),
		Position = UDim2.new(1, -170, 0, 120),
		BackgroundColor3 = COL.bg,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 260,
	}, gui)
	corner(pinPanel, 8)
	lightStroke(pinPanel, 1.5, 0.1)
	M.pinPanel = pinPanel

	local pinHeader = new("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundColor3 = COL.top,
		BorderSizePixel = 0,
		ZIndex = 261,
	}, pinPanel)
	corner(pinHeader, 8)
	new("TextLabel", {
		Size = UDim2.new(1, -8, 1, 0),
		Position = UDim2.new(0, 6, 0, 0),
		BackgroundTransparency = 1,
		Text = "PINNED SHORTCUTS",
		TextColor3 = COL.navy,
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 262,
	}, pinHeader)
	drag(pinHeader, pinPanel)

	local pinList = new("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 261,
	}, pinPanel)
	M.pinList = pinList

	M.refreshPins = function()
		if not M.pinPanel or not M.pinPanel.Parent or not M.pinList then return end
		for _, c in ipairs(M.pinList:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		local y = 0
		local any = false
		for _, key in ipairs(M.pinnedOrder) do
			local data = M.toggleFns[key]
			if data then
				any = true
				local on = data.get and data.get() or (_G[key] == true)
				local item = new("TextButton", {
					Size = UDim2.new(1, -8, 0, 40),
					Position = UDim2.new(0, 4, 0, 4 + y),
					BackgroundColor3 = on and COL.blue or COL.row,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 262,
				}, M.pinList)
				corner(item, 6)
				stroke(item, COL.rowStroke, 1, on and 0.1 or 0.2)

				new("TextLabel", {
					Size = UDim2.new(1, -44, 0, 16),
					Position = UDim2.new(0, 6, 0, 4),
					BackgroundTransparency = 1,
					Text = data.title or key,
					TextColor3 = on and Color3.new(1, 1, 1) or COL.text,
					Font = Enum.Font.GothamBold,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 263,
				}, item)

				local subText = on and "ON" or "OFF"
				if key == "Throw" then
					subText = (on and "ON" or "OFF") .. " · " .. throwMode
				end

				new("TextLabel", {
					Size = UDim2.new(1, -44, 0, 12),
					Position = UDim2.new(0, 6, 0, 21),
					BackgroundTransparency = 1,
					Text = subText,
					TextColor3 = on and Color3.fromRGB(224, 242, 254) or COL.dim,
					Font = Enum.Font.Gotham,
					TextSize = 8,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 263,
				}, item)

				local track = new("Frame", {
					Size = UDim2.fromOffset(26, 14),
					Position = UDim2.new(1, -32, 0.5, -7),
					BackgroundColor3 = on and COL.white or COL.trackOff,
					BorderSizePixel = 0,
					ZIndex = 263,
				}, item)
				corner(track, 7)
				new("Frame", {
					Size = UDim2.fromOffset(10, 10),
					Position = on and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5),
					BackgroundColor3 = on and COL.deep or COL.white,
					BorderSizePixel = 0,
					ZIndex = 264,
				}, track)

				item.MouseButton1Click:Connect(function()
					if data.toggle then pcall(data.toggle) end
				end)
				y = y + 44
			end
		end
		M.pinPanel.Visible = any
		M.pinList.Size = UDim2.new(1, 0, 0, math.max(y, 1))
		M.pinPanel.Size = UDim2.fromOffset(160, 22 + math.max(y, 1) + 6)
	end

	-- SHINY EDGE BAR
	local edgeBar = new("Frame", {
		Size = UDim2.new(0, 6, 1, -16), Position = UDim2.new(0, 0, 0, 8),
		BackgroundColor3 = COL.lightBlue, BorderSizePixel = 0, ZIndex = 5,
		ClipsDescendants = true,
	}, main)
	corner(edgeBar, 3)

	local edgeGrad = Instance.new("UIGradient")
	edgeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(224, 242, 254)),
		ColorSequenceKeypoint.new(0.18, Color3.fromRGB(125, 211, 252)),
		ColorSequenceKeypoint.new(0.38, Color3.fromRGB(186, 230, 253)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(56, 189, 248)),
		ColorSequenceKeypoint.new(0.72, Color3.fromRGB(125, 211, 252)),
		ColorSequenceKeypoint.new(0.88, Color3.fromRGB(37, 99, 235)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(224, 242, 254)),
	})
	edgeGrad.Rotation = 90
	edgeGrad.Parent = edgeBar

	new("Frame", {
		Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(0.5, -1, 0, 0),
		BackgroundColor3 = COL.white, BorderSizePixel = 0,
		BackgroundTransparency = 0.25, ZIndex = 5,
	}, edgeBar)

	new("Frame", {
		Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
		BackgroundColor3 = Color3.fromRGB(186, 230, 253), BorderSizePixel = 0,
		BackgroundTransparency = 0.5, ZIndex = 5,
	}, edgeBar)

	local edgeShine = new("Frame", {
		Size = UDim2.new(1, 0, 0, 80),
		Position = UDim2.new(0, 0, 0, -90),
		BackgroundColor3 = COL.white,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, edgeBar)
	local shineGrad = Instance.new("UIGradient")
	shineGrad.Rotation = 90
	shineGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.42, 0.25),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.58, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	shineGrad.Parent = edgeShine

	task.spawn(function()
		while M.alive and edgeBar and edgeBar.Parent do
			edgeShine.Position = UDim2.new(0, 0, 0, -90)
			TweenService:Create(edgeShine, TweenInfo.new(1.15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				Position = UDim2.new(0, 0, 0, 420),
			}):Play()
			task.wait(1.2)
		end
	end)

	local side = new("Frame", {
		Size = UDim2.new(0, 136, 1, 0), BackgroundColor3 = COL.side, BorderSizePixel = 0,
	}, main)
	corner(side, 12)
	local sDiv = new("Frame", {
		Size = UDim2.new(0, 1.5, 1, -16), Position = UDim2.new(1, -1, 0, 8),
		BackgroundColor3 = COL.lightBlue, BorderSizePixel = 0,
	}, side)
	pcall(function()
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
		})
		g.Rotation = 90
		g.Parent = sDiv
	end)

	local sideHead = new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 }, side)
	local headLogo = makeLogo(sideHead, 26)
	headLogo.Position = UDim2.new(0, 8, 0.5, -13)
	new("TextLabel", {
		Size = UDim2.new(1, -40, 0, 16), Position = UDim2.new(0, 38, 0, 8), BackgroundTransparency = 1,
		Text = "THROW EGG", TextColor3 = COL.navy, Font = Enum.Font.GothamBlack, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, sideHead)
	new("TextLabel", {
		Size = UDim2.new(1, -40, 0, 12), Position = UDim2.new(0, 38, 0, 24), BackgroundTransparency = 1,
		Text = "INTO SPACE", TextColor3 = COL.deep, Font = Enum.Font.GothamBold, TextSize = 8,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, sideHead)

	local pages, tabBtns = {}, {}
	local searchBox
	local function selectTab(key)
		if M.closeDropdown then pcall(M.closeDropdown) end
		for k, p in pairs(pages) do p.Visible = (k == key) end
		for k, b in pairs(tabBtns) do
			local on = (k == key)
			b.BackgroundColor3 = on and COL.blue or COL.row
			b.UIStroke.Color = on and COL.deep or COL.rowStroke
			for _, c in ipairs(b:GetChildren()) do
				if c:IsA("TextLabel") then
					c.TextColor3 = on and Color3.new(1, 1, 1) or COL.text
				end
			end
		end
	end

	local function makeTab(key, icon, label, order)
		local btn = new("TextButton", {
			Size = UDim2.new(1, -16, 0, 32),
			Position = UDim2.new(0, 8, 0, 48 + (order - 1) * 38),
			BackgroundColor3 = COL.row, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
		}, side)
		corner(btn, 6)
		stroke(btn, COL.rowStroke, 1, 0)
		new("TextLabel", {
			Size = UDim2.fromOffset(22, 32), Position = UDim2.new(0, 6, 0, 0),
			BackgroundTransparency = 1, Text = icon, TextColor3 = COL.deep,
			Font = Enum.Font.GothamBold, TextSize = 12,
		}, btn)
		new("TextLabel", {
			Size = UDim2.new(1, -32, 1, 0), Position = UDim2.new(0, 30, 0, 0),
			BackgroundTransparency = 1, Text = label, TextColor3 = COL.text,
			Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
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
	local shaderPage = makeTab("shader", "✦", "SHADER", 3)
	local discordPage = makeTab("discord", "★", "DISCORD", 4)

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
	stroke(searchBox, COL.rowStroke, 1, 0.2)

	local freeBadge = new("Frame", {
		Size = UDim2.fromOffset(64, 24), Position = UDim2.new(1, -150, 0, 6),
		BackgroundColor3 = COL.row, BorderSizePixel = 0,
	}, topbar)
	corner(freeBadge, 6)
	stroke(freeBadge, COL.lightBlue, 1, 0.1)
	new("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Text = "★ FREE", TextColor3 = COL.deep, Font = Enum.Font.GothamBlack, TextSize = 10,
	}, freeBadge)

	local minBtn = new("TextButton", {
		Size = UDim2.fromOffset(24, 22), Position = UDim2.new(1, -80, 0, 7),
		BackgroundColor3 = COL.row, BorderSizePixel = 0, Text = "-",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false,
	}, topbar)
	corner(minBtn, 5)
	stroke(minBtn, COL.rowStroke, 1, 0.2)
	local closeBtn = new("TextButton", {
		Size = UDim2.fromOffset(24, 22), Position = UDim2.new(1, -50, 0, 7),
		BackgroundColor3 = COL.red, BorderSizePixel = 0, Text = "x",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
	}, topbar)
	corner(closeBtn, 5)

	track(minBtn.MouseButton1Click:Connect(function()
		if M.closeDropdown then pcall(M.closeDropdown) end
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
	rowToggle(left, "Auto Throw", "Throws the egg into space", "Throw", lorder(), throwLoop)
	rowSelect(left, "Throw Mode", { "Perfect", "Lucky", "Normal", "Fast" }, "Perfect", lorder(), function(v)
		throwMode = v
		setStatus(_G.Throw and ("Auto Throw · " .. v) or "Idle")
		print("[Paul Hub] Throw Mode:", v)
	end)

	makeSection(left, "Status", lorder())
	M.statusLbl = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = COL.row,
		Text = "Status: Idle",
		TextColor3 = COL.navy,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = lorder(),
	}, left)
	corner(M.statusLbl, 6)
	stroke(M.statusLbl, COL.rowStroke, 1, 0.2)
	local sPad = Instance.new("UIPadding")
	sPad.PaddingLeft = UDim.new(0, 10)
	sPad.Parent = M.statusLbl

	makeSection(left, "Equip", lorder())
	rowToggle(left, "Equip Best", "Equips your best pets", "Equip", lorder(), equipLoop)

	makeSection(right, "Training", rorder())
	rowToggle(right, "x2 Train", "Uses curl bubble boosts", "Train", rorder(), trainLoop)
	rowToggle(right, "Upgrade All", "Buys the next trail upgrade", "Upgrade", rorder(), upgradeLoop)

	makeSection(right, "Misc", rorder())
	rowToggle(right, "FPS Boost", "Lower graphics + remove shadows", "FpsBoost", rorder(), function(v) setFpsBoost(v) end, function()
		return _G.FpsBoost == true
	end)
	rowToggle(right, "Anti AFK", "Prevents idle kick", "AntiAfk", rorder(), nil, function()
		return _G.AntiAfk == true
	end)
	addSlider(right, "Speed (16-100)", 16, 100, targetSpeed, "", rorder(), function(v)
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
	rowToggle(farmList, "x2 Train", "Uses curl bubble boosts", "Train", forder(), trainLoop)
	rowToggle(farmList, "Upgrade All", "Buys the next trail upgrade", "Upgrade", forder(), upgradeLoop)

	makeSection(farmList, "Index", forder())
	rowToggle(farmList, "Auto Claim Index", "Opens Index + clicks CLAIM ALL", "ClaimIndex", forder(), function(on)
		if on then task.spawn(runClaimIndexLoop) end
	end)

	makeSection(farmList, "Utility", forder())
	rowToggle(farmList, "FPS Boost", "Lower graphics + remove shadows", "FpsBoost", forder(), function(v) setFpsBoost(v) end, function()
		return _G.FpsBoost == true
	end)
	rowToggle(farmList, "Anti AFK", "Prevents idle kick", "AntiAfk", forder(), nil, function()
		return _G.AntiAfk == true
	end)
	addSlider(farmList, "Speed (16-100)", 16, 100, targetSpeed, "", forder(), function(v)
		targetSpeed = v
		_G.Speed = v
		applySpeed()
	end)

	-- SHADER PAGE
	local shaderList = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, shaderPage)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, shaderList)
	local so = 0
	local function sorder() so = so + 1; return so end

	makeSection(shaderList, "Shaders", sorder())

	rowActionButton(shaderList, "TRD Halloween Shaders", "Loads Total Roblox Drama Halloween shader", sorder(), function(btn)
		btn.Text = "Loading..."
		btn.BackgroundColor3 = COL.deep
		task.spawn(function()
			local ok, err = pcall(function()
				loadstring(game:HttpGet(SHADER_URL))()
			end)
			if btn and btn.Parent then
				if ok then
					btn.Text = "Loaded"
					btn.BackgroundColor3 = COL.green
					print("[Paul Hub] Shader loaded")
				else
					btn.Text = "Failed"
					btn.BackgroundColor3 = COL.red
					print("[Paul Hub] Shader failed:", err)
				end
			end
			task.wait(1.5)
			if btn and btn.Parent then
				btn.Text = "LOAD"
				btn.BackgroundColor3 = COL.blue
			end
		end)
	end, "LOAD")

	local shaderInfo = new("Frame", {
		Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = COL.row,
		BorderSizePixel = 0, LayoutOrder = sorder(),
	}, shaderList)
	corner(shaderInfo, 7)
	stroke(shaderInfo, COL.rowStroke, 1, 0.2)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 6), BackgroundTransparency = 1,
		Text = "Source: rawscripts.net", TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, shaderInfo)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 14), Position = UDim2.new(0, 10, 0, 22), BackgroundTransparency = 1,
		Text = "Note: some shaders overwrite Lighting / post effects; toggle FPS Boost off if they conflict.",
		TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
	}, shaderInfo)

	-- DISCORD PAGE
	local dcList = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, discordPage)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, dcList)

	local dcCard = new("Frame", { Size = UDim2.new(1, 0, 0, 88), BackgroundColor3 = COL.row, BorderSizePixel = 0, LayoutOrder = 1 }, dcList)
	corner(dcCard, 7)
	stroke(dcCard, COL.rowStroke, 1, 0.2)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 8), BackgroundTransparency = 1,
		Text = "Join our Discord", TextColor3 = COL.navy, Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, dcCard)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 28), BackgroundTransparency = 1,
		Text = DISCORD, TextColor3 = COL.deep, Font = Enum.Font.GothamMedium, TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, dcCard)
	local copyBtn = new("TextButton", {
		Size = UDim2.fromOffset(140, 26), Position = UDim2.new(0, 10, 0, 52),
		BackgroundColor3 = COL.discord, BorderSizePixel = 0, Text = "Copy Discord Link",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false,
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
	stroke(profCard, COL.rowStroke, 1, 0.2)
	local avatar = new("ImageLabel", {
		Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0, 12, 0.5, -29),
		BackgroundColor3 = COL.top, BorderSizePixel = 0, Image = "",
	}, profCard)
	corner(avatar, 8)
	new("TextLabel", {
		Size = UDim2.new(1, -84, 0, 18), Position = UDim2.new(0, 78, 0, 14), BackgroundTransparency = 1,
		Text = LP.DisplayName or LP.Name, TextColor3 = COL.navy, Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, profCard)
	new("TextLabel", {
		Size = UDim2.new(1, -84, 0, 16), Position = UDim2.new(0, 78, 0, 33), BackgroundTransparency = 1,
		Text = "@" .. LP.Name, TextColor3 = COL.deep, Font = Enum.Font.GothamMedium, TextSize = 10,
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
	setStatus(_G.Throw and ("Auto Throw · " .. throwMode) or "Idle")
	pcall(M.refreshPins)
	print("[Paul Hub] ui ready")
end

unload = function()
	M.alive = false
	dropConns()
	if _G.FpsBoost then pcall(setFpsBoost, false) end
	if M.gui then pcall(function() M.gui:Destroy() end) end
	M.gui, M.main, M.mini = nil, nil, nil
	M.pinPanel, M.pinList, M.refreshPins, M.statusLbl = nil, nil, nil, nil
	M.toggleFns = {}
	_G.Throw, _G.Equip, _G.Train, _G.Upgrade = false, false, false, false
	_G.FpsBoost, _G.AntiAfk = false, false
	_G.ClaimIndex = false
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