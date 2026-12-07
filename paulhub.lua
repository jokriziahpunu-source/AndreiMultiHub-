--==============================================================
--   SNIPE FOR ANIMALS  ·  PAUL HUB
--   discord.gg/c3WbTW4Hc
--==============================================================
local Players = game:GetService("Players")
local RS      = game:GetService("ReplicatedStorage")
local UIS     = game:GetService("UserInputService")
local VIM     = game:GetService("VirtualInputManager")
local LP      = Players.LocalPlayer

local HOME = Vector3.new(0, 4, 22)
local DISCORD = "https://discord.gg/c3WbTW4Hc"

local ACCENT = Color3.fromRGB(232, 177, 76)
local TEXT   = Color3.fromRGB(240, 240, 245)
local MUTED  = Color3.fromRGB(140, 140, 152)

local function new(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function corner(o, r)
	new("UICorner", {CornerRadius = UDim.new(0, r or 8)}, o)
end

local function parentGui()
	local ok, hui = pcall(gethui)
	if ok and hui then
		if pcall(function()
			local s = Instance.new("ScreenGui")
			s.Parent = hui
			s:Destroy()
		end) then
			return hui
		end
	end
	return LP:WaitForChild("PlayerGui")
end

----------------------------------------------------------------
-- logic helpers
----------------------------------------------------------------
local recent = {}

local function getRemotes()
	return RS:FindFirstChild("Remotes") or RS:WaitForChild("Remotes")
end

local function getScope()
	local shared = RS:FindFirstChild("Shared")
	local mod = shared and shared:FindFirstChild("ScopeReach")
	if not mod then return nil end
	local ok, m = pcall(require, mod)
	if ok and type(m) == "table" and type(m.canShoot) == "function" then
		return m
	end
end

local function goHome()
	local ch = LP.Character
	if not ch then return end
	local hrp = ch:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.CFrame = CFrame.new(HOME)
	else
		ch:PivotTo(CFrame.new(HOME))
	end
end

local function findHerd(scope)
	local hv = workspace:FindFirstChild("HerdView")
	if not hv then return nil end

	local now = os.clock()
	for id, t in pairs(recent) do
		if now - t > 3 then recent[id] = nil end
	end

	for _, m in ipairs(hv:GetChildren()) do
		if m:IsA("Model") then
			local id = m:GetAttribute("HerdId")
			if id and not recent[id] then
				local z = m:GetPivot().Position.Z
				if not scope or scope.canShoot(LP, z) then
					return id
				end
			end
		end
	end
end

local function waitWhile(sec, cond)
	local t0 = os.clock()
	while os.clock() - t0 < sec do
		if not cond() then return false end
		task.wait(0.05)
	end
	return cond()
end

local function pressButton(b)
	if firesignal then
		pcall(firesignal, b.MouseButton1Click)
		pcall(firesignal, b.Activated)
		return
	end
	if not b.Visible or b.AbsoluteSize.X <= 0 then return end
	local x = b.AbsolutePosition.X + b.AbsoluteSize.X / 2
	local y = b.AbsolutePosition.Y + b.AbsoluteSize.Y / 2
	pcall(function()
		VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
		task.wait(0.02)
		VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
	end)
end

----------------------------------------------------------------
-- shell
----------------------------------------------------------------
local parent = parentGui()

local old = parent:FindFirstChild("PaulHub")
if old then old:Destroy() end

local sg = new("ScreenGui", {Name = "PaulHub", ResetOnSpawn = false, IgnoreGuiInset = true}, parent)

local win = new("Frame", {
	Size = UDim2.fromOffset(620, 470),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Color3.fromRGB(16, 16, 20),
	BackgroundTransparency = 0.06,
	BorderSizePixel = 0,
	Active = true,
}, sg)
corner(win, 12)
new("UIStroke", {Color = Color3.fromRGB(60, 60, 72), Thickness = 1, Transparency = 0.4}, win)

-- dragging
do
	local dragging, start, origin
	win.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
		dragging = true
		start = i.Position
		origin = win.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end)
	UIS.InputChanged:Connect(function(i)
		if not dragging then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = i.Position - start
		win.Position = UDim2.new(
			origin.X.Scale, origin.X.Offset + d.X,
			origin.Y.Scale, origin.Y.Offset + d.Y)
	end)
end

-- sidebar
local side = new("Frame", {
	Size = UDim2.fromOffset(166, 470),
	BackgroundColor3 = Color3.fromRGB(22, 22, 27),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
}, win)
corner(side, 12)
new("Frame", {
	Size = UDim2.fromOffset(14, 470),
	Position = UDim2.new(1, -14, 0, 0),
	BackgroundColor3 = Color3.fromRGB(22, 22, 27),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
}, side)

local logo = new("Frame", {
	Size = UDim2.fromOffset(34, 34),
	Position = UDim2.new(0, 16, 0, 18),
	BackgroundColor3 = ACCENT,
	BorderSizePixel = 0,
}, side)
corner(logo, 10)
new("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "P",
	Font = Enum.Font.GothamBlack,
	TextSize = 17,
	TextColor3 = Color3.fromRGB(28, 22, 8),
}, logo)

new("TextLabel", {
	Size = UDim2.new(1, -58, 0, 18),
	Position = UDim2.new(0, 58, 0, 18),
	BackgroundTransparency = 1,
	Text = "Paul Hub",
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
}, side)
new("TextLabel", {
	Size = UDim2.new(1, -58, 0, 14),
	Position = UDim2.new(0, 58, 0, 36),
	BackgroundTransparency = 1,
	Text = "Snipe for Animals",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = MUTED,
	TextXAlignment = Enum.TextXAlignment.Left,
}, side)

local closeBtn = new("TextButton", {
	Size = UDim2.fromOffset(24, 24),
	Position = UDim2.new(1, -32, 0, 16),
	BackgroundTransparency = 1,
	Text = "✕",
	Font = Enum.Font.Gotham,
	TextSize = 15,
	TextColor3 = MUTED,
}, win)

local pages = {}
local tabButtons = {}

local function makeTab(name, glyph, index)
	local page = new("Frame", {
		Size = UDim2.new(1, -24, 1, -24),
		Position = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Visible = index == 1,
	}, content)
	pages[index] = page

	local btn = new("TextButton", {
		Size = UDim2.new(1, -24, 0, 34),
		Position = UDim2.new(0, 12, 0, 74 + (index - 1) * 38),
		BackgroundColor3 = Color3.fromRGB(30, 30, 37),
		BackgroundTransparency = index == 1 and 0 or 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
	}, side)
	corner(btn, 8)
	tabButtons[index] = btn

	new("TextLabel", {
		Size = UDim2.new(0, 18, 0, 18),
		Position = UDim2.new(0, 12, 0.5, -9),
		BackgroundTransparency = 1,
		Text = glyph,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = index == 1 and ACCENT or MUTED,
	}, btn)
	new("TextLabel", {
		Size = UDim2.new(1, -40, 1, 0),
		Position = UDim2.new(0, 36, 0, 0),
		BackgroundTransparency = 1,
		Text = name,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = index == 1 and TEXT or MUTED,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, btn)

	btn.MouseButton1Click:Connect(function()
		for i, p in ipairs(pages) do
			p.Visible = i == index
			tabButtons[i].BackgroundTransparency = i == index and 0 or 1
		end
	end)

	return page
end

-- content
local content = new("Frame", {
	Size = UDim2.new(1, -166, 1, 0),
	Position = UDim2.fromOffset(166, 0),
	BackgroundTransparency = 1,
}, win)

local mainPage = makeTab("Main", "▤", 1)
local settingsPage = makeTab("Settings", "⚙", 2)

new("TextLabel", {
	Size = UDim2.new(1, -30, 0, 14),
	Position = UDim2.fromOffset(0, 470 - 26),
	BackgroundTransparency = 1,
	Text = "RShift to hide",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = MUTED,
	TextXAlignment = Enum.TextXAlignment.Left,
}, side)

----------------------------------------------------------------
-- builders
----------------------------------------------------------------
local function pageTitle(page, title, sub)
	new("TextLabel", {
		Size = UDim2.new(1, -60, 0, 32),
		Position = UDim2.fromOffset(24, 14),
		BackgroundTransparency = 1,
		Text = title,
		Font = Enum.Font.GothamBold,
		TextSize = 26,
		TextColor3 = TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, page)
	new("TextLabel", {
		Size = UDim2.new(1, -60, 0, 16),
		Position = UDim2.fromOffset(24, 46),
		BackgroundTransparency = 1,
		Text = sub,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = MUTED,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, page)
end

local function section(page, y, title, desc)
	new("TextLabel", {
		Size = UDim2.new(1, -48, 0, 14),
		Position = UDim2.fromOffset(24, y),
		BackgroundTransparency = 1,
		Text = title:upper(),
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = ACCENT,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, page)
	new("TextLabel", {
		Size = UDim2.new(1, -48, 0, 14),
		Position = UDim2.fromOffset(24, y + 14),
		BackgroundTransparency = 1,
		Text = desc,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextColor3 = MUTED,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, page)
end

local function row(page, y, title, desc, withToggle)
	local r = new("Frame", {
		Size = UDim2.new(1, -48, 0, 48),
		Position = UDim2.fromOffset(24, y),
		BackgroundColor3 = Color3.fromRGB(28, 28, 34),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
	}, page)
	corner(r, 8)

	new("TextLabel", {
		Size = UDim2.new(1, -90, 0, 16),
		Position = UDim2.fromOffset(14, 9),
		BackgroundTransparency = 1,
		Text = title,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, r)
	new("TextLabel", {
		Size = UDim2.new(1, -90, 0, 14),
		Position = UDim2.fromOffset(14, 27),
		BackgroundTransparency = 1,
		Text = desc,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextColor3 = MUTED,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, r)

	if not withToggle then
		return r, nil
	end

	local pill = new("Frame", {
		Size = UDim2.fromOffset(38, 20),
		Position = UDim2.new(1, -52, 0.5, -10),
		BackgroundColor3 = Color3.fromRGB(52, 52, 62),
		BorderSizePixel = 0,
	}, r)
	corner(pill, 99)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(0, 2, 0.5, -8),
		BackgroundColor3 = Color3.fromRGB(235, 235, 240),
		BorderSizePixel = 0,
	}, pill)
	corner(knob, 99)

	return r, {pill = pill, knob = knob}
end

local function setToggle(t, on)
	t.pill.BackgroundColor3 = on and ACCENT or Color3.fromRGB(52, 52, 62)
	t.knob.Position = on and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
end

local function toggleRow(page, y, title, desc, cb)
	local r, t = row(page, y, title, desc, true)
	local on = false
	r.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
		on = not on
		setToggle(t, on)
		cb(on)
	end)
	return r
end

local statusLbl = new("TextLabel", {
	Size = UDim2.new(1, -48, 0, 16),
	Position = UDim2.fromOffset(24, 428),
	BackgroundTransparency = 1,
	Text = "ready",
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = MUTED,
	TextXAlignment = Enum.TextXAlignment.Left,
}, mainPage)

local function setStatus(t) statusLbl.Text = t end

----------------------------------------------------------------
-- main page
----------------------------------------------------------------
pageTitle(mainPage, "Main", "Snipe for Animals")

section(mainPage, 72, "Stage", "Which zone to farm")

local zoneBtn = new("TextButton", {
	Size = UDim2.fromOffset(120, 28),
	Position = UDim2.new(1, -144, 0, 96),
	BackgroundColor3 = Color3.fromRGB(38, 38, 46),
	BorderSizePixel = 0,
	Text = "Select",
	Font = Enum.Font.GothamMedium,
	TextSize = 11,
	TextColor3 = TEXT,
	AutoButtonColor = false,
}, mainPage)
corner(zoneBtn, 6)

local stageRow = row(mainPage, 96, "Stage List", "Zone to steal from", false)
new("TextLabel", {
	Size = UDim2.new(1, -150, 0, 18),
	Position = UDim2.fromOffset(14, 8),
	BackgroundTransparency = 1,
	Text = "Stage List",
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
}, stageRow)
new("TextLabel", {
	Size = UDim2.new(1, -150, 0, 14),
	Position = UDim2.fromOffset(14, 26),
	BackgroundTransparency = 1,
	Text = "Zone to steal from",
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = MUTED,
	TextXAlignment = Enum.TextXAlignment.Left,
}, stageRow)

local refreshBtn = new("TextButton", {
	Size = UDim2.fromOffset(90, 28),
	Position = UDim2.new(1, -104, 0, 96),
	BackgroundColor3 = Color3.fromRGB(38, 38, 46),
	BorderSizePixel = 0,
	Text = "Refresh",
	Font = Enum.Font.GothamMedium,
	TextSize = 11,
	TextColor3 = TEXT,
	AutoButtonColor = false,
	Visible = false,
}, mainPage)
corner(refreshBtn, 6)

local stage = nil
local zoneList = new("ScrollingFrame", {
	Size = UDim2.new(1, -48, 0, 0),
	Position = UDim2.fromOffset(24, 150),
	BackgroundColor3 = Color3.fromRGB(24, 24, 29),
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ScrollBarThickness = 3,
	Visible = false,
}, mainPage)
corner(zoneList, 8)
new("UIListLayout", {Padding = UDim.new(0, 2)}, zoneList)

local function buildZones()
	for _, c in ipairs(zoneList:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end

	local map = workspace:FindFirstChild("SAPMap")
	local zones = map and map:FindFirstChild("Zones")
	if not zones then
		setStatus("SAPMap not loaded")
		return
	end

	local names = {}
	for _, z in ipairs(zones:GetChildren()) do
		if z.Name:lower() ~= "end" then table.insert(names, z.Name) end
	end
	table.sort(names, function(a, b)
		local na, nb = tonumber(a:match("%d+")), tonumber(b:match("%d+"))
		if na and nb then return na < nb end
		return a < b
	end)

	for _, n in ipairs(names) do
		local b = new("TextButton", {
			Size = UDim2.new(1, -8, 0, 24),
			BackgroundColor3 = Color3.fromRGB(32, 32, 38),
			BorderSizePixel = 0,
			Text = n,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = TEXT,
			AutoButtonColor = false,
		}, zoneList)
		corner(b, 4)
		b.MouseButton1Click:Connect(function()
			stage = n
			zoneBtn.Text = n
			zoneList.Visible = false
			zoneList.Size = UDim2.new(1, -48, 0, 0)
			setStatus("stage: " .. n)
		end)
	end

	zoneList.CanvasSize = UDim2.new(0, 0, 0, #names * 26 + 8)
end

zoneBtn.MouseButton1Click:Connect(function()
	local open = not zoneList.Visible
	zoneList.Visible = open
	if open then
		buildZones()
		zoneList.Size = UDim2.new(1, -48, 0, 130)
	else
		zoneList.Size = UDim2.new(1, -48, 0, 0)
	end
end)

section(mainPage, 156, "Automation", "Steal and place packs")

toggleRow(mainPage, 180, "Dupe Animals", "Auto steal the nearest herd", function(on)
	if on then
		local scope = getScope()
		local remotes = getRemotes()
		local shoot = remotes:WaitForChild("HerdShoot")

		task.spawn(function()
			while true do
				local ok = pcall(function()
					local id = findHerd(scope)
					if id then
						recent[id] = os.clock()
						shoot:FireServer(id)
					end
				end)
				if not waitWhile(0.1, function() return true end) then break end
			end
		end)
	end
end)

toggleRow(mainPage, 232, "2X Train", "Auto taps the afk boost", function(on)
	if on then
		local boost = getRemotes():WaitForChild("AfkBoost")
		task.spawn(function()
			while true do
				pcall(function() boost:FireServer() end)
				waitWhile(1, function() return true end)
			end
		end)
	end
end)

toggleRow(mainPage, 284, "Auto Upgrade", "Upgrades the treadmill", function(on)
	if on then
		local up = getRemotes():WaitForChild("AfkUpgrade")
		task.spawn(function()
			while true do
				pcall(function() up:FireServer() end)
				waitWhile(1, function() return true end)
			end
		end)
	end
end)

toggleRow(mainPage, 336, "Auto Buy Gun", "Cycles the gun shop", function(on)
	if on then
		local shop = getRemotes():WaitForChild("GunShopBuy")
		task.spawn(function()
			while true do
				for i = 1, 25 do
					pcall(function() shop:FireServer(i) end)
					waitWhile(0.1, function() return true end)
				end
			end
		end)
	end
end)

section(mainPage, 388, "Extras", "Quality of life")

local equipRow = row(mainPage, 412, "Equip Best", "Equips your best gear", false)
equipRow.InputBegan:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseButton1
	and i.UserInputType ~= Enum.UserInputType.Touch then return end

	local remotes = getRemotes()
	for _, n in ipairs({"EquipBest", "EquipBestPet", "AutoEquip", "Equip"}) do
		local r = remotes:FindFirstChild(n)
		if r then
			local ok = pcall(function()
				if r:IsA("RemoteFunction") then
					r:InvokeServer()
				else
					r:FireServer()
				end
			end)
			setStatus(ok and ("equipped via " .. n) or "equip failed")
			return
		end
	end

	local pg = LP:FindFirstChild("PlayerGui")
	if pg then
		for _, d in ipairs(pg:GetDescendants()) do
			if d:IsA("TextButton") and d.Visible then
				local t = d.Text:lower()
				if t:find("equip") and t:find("best") then
					pressButton(d)
					setStatus("equipped via button")
					return
				end
			end
		end
	end

	setStatus("no equip remote found")
end)

----------------------------------------------------------------
-- settings page
----------------------------------------------------------------
pageTitle(settingsPage, "Settings", "Links and utility")

section(settingsPage, 72, "Community", "Join the discord")

local dcRow = row(settingsPage, 96, "Discord Server", "discord.gg/c3WbTW4Hc", false)
new("TextButton", {
	Size = UDim2.fromOffset(74, 26),
	Position = UDim2.new(1, -88, 0.5, -13),
	BackgroundColor3 = ACCENT,
	BorderSizePixel = 0,
	Text = "Copy",
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = Color3.fromRGB(28, 22, 8),
	AutoButtonColor = false,
}, dcRow).MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard(DISCORD)
	end
end)

section(settingsPage, 156, "Utility", "Menu controls")

local unloadRow = row(settingsPage, 180, "Unload Hub", "Removes the menu", false)
unloadRow.InputBegan:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseButton1
	and i.UserInputType ~= Enum.UserInputType.Touch then return end
	sg:Destroy()
end)

new("TextLabel", {
	Size = UDim2.new(1, -48, 0, 16),
	Position = UDim2.fromOffset(24, 428),
	BackgroundTransparency = 1,
	Text = "Paul Hub made by paul",
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = MUTED,
	TextXAlignment = Enum.TextXAlignment.Left,
}, settingsPage)

----------------------------------------------------------------
closeBtn.MouseButton1Click:Connect(function() sg:Destroy() end)

UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then
		win.Visible = not win.Visible
	end
end)

setStatus("ready")