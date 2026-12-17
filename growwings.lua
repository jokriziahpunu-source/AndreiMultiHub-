-- Paul Hub | Grow Wings
-- Discord: https://discord.gg/tqCbjr6Gs
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/jokriziahpunu-source/AndreiMultiHub-/main/growwings.lua"))()

print("[Paul Hub] Grow Wings boot")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local player = Players.LocalPlayer

local CONFIG = {
	Title = "Grow Wings",
	EquipBestDelay = 1.5,
	GrowWingsDelay = 1.0,
	ToggleKey = Enum.KeyCode.RightControl,
	Discord = "https://discord.gg/tqCbjr6Gs",
}

local State = {
	Alive = true,
	AutoCatch = false,
	EquipBest = false,
	AutoGrow = false,
	SelectedRarities = {},
	Status = "Idle",
}

if _G.__PAULHUB_GW_UNLOAD then
	pcall(_G.__PAULHUB_GW_UNLOAD)
end

local M = {
	conns = {},
	gui = nil,
	main = nil,
	mini = nil,
	building = false,
	rows = {},
	rarityButtons = {},
	rarityGrid = nil,
	rarityCount = nil,
	statusLbl = nil,
	rebuildGrid = nil,
	runningEquip = false,
	runningGrow = false,
}

local conns = M.conns
local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end

local function dropConns()
	for i = 1, #conns do
		pcall(function() conns[i]:Disconnect() end)
	end
	M.conns = {}
	conns = M.conns
end

-- ===== Helpers =====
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

local function strokeOf(o, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
	return s
end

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
		g.Parent = player:WaitForChild("PlayerGui", 5) or player
	end
	return g
end

local function side(fn, ...)
	local args = table.pack(...)
	local res
	task.spawn(function()
		res = table.pack(pcall(fn, table.unpack(args, 1, args.n)))
	end)
	local t0 = os.clock()
	while not res do
		if os.clock() - t0 > 15 then return nil end
		task.wait()
	end
	if not res[1] then return nil end
	return table.unpack(res, 2, res.n)
end

-- ===== Game data =====
local GW, Remotes, Runtime, Config
local RARITY = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"}
local RANK = {}
for i, r in ipairs(RARITY) do
	RANK[r] = i
	State.SelectedRarities[r] = true
end

local function rebuildRarity(list)
	if type(list) ~= "table" or #list == 0 then return end
	RARITY = list
	RANK = {}
	for i, r in ipairs(RARITY) do RANK[r] = i end
	local newSel = {}
	for _, r in ipairs(RARITY) do
		if State.SelectedRarities[r] == nil then
			newSel[r] = true
		else
			newSel[r] = State.SelectedRarities[r]
		end
	end
	State.SelectedRarities = newSel
	if M.rebuildGrid then pcall(M.rebuildGrid) end
end

task.spawn(function()
	local t0 = os.clock()
	while State.Alive and not GW and os.clock() - t0 < 30 do
		GW = ReplicatedStorage:FindFirstChild("GrowWings")
		if not GW then task.wait(0.3) end
	end
	if not GW then return end

	Remotes = GW:FindFirstChild("Remotes") or GW:WaitForChild("Remotes", 5)
	Runtime = GW:FindFirstChild("Runtime") or GW:WaitForChild("Runtime", 5)
	local Shared = GW:FindFirstChild("Shared") or GW:WaitForChild("Shared", 5)
	if Shared then
		local cfgMod = Shared:FindFirstChild("Config") or Shared:WaitForChild("Config", 5)
		if cfgMod then
			local ok, res = pcall(require, cfgMod)
			if ok and type(res) == "table" then
				Config = res
				if type(Config.RarityOrder) == "table" then
					rebuildRarity(Config.RarityOrder)
				end
			end
		end
	end
end)

local function getChar()
	local c = player.Character
	return c, c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
end
local function attr(k) return player:GetAttribute(k) end
local function flightState() return attr("FlightState") or "Grounded" end
local function isCarrying() return (attr("CarryCount") or 0) > 0 end
local function serverNow() return workspace:GetServerTimeNow() end

local function fireRemote(name, ...)
	local r = Remotes and Remotes:FindFirstChild(name)
	if not r then return end
	local args = table.pack(...)
	pcall(function()
		if r:IsA("RemoteEvent") then
			r:FireServer(table.unpack(args, 1, args.n))
		elseif r:IsA("RemoteFunction") then
			r:InvokeServer(table.unpack(args, 1, args.n))
		end
	end)
end

local function invokeRemote(name, ...)
	local r = Remotes and Remotes:FindFirstChild(name)
	if not r then return nil end
	local args = table.pack(...)
	local ok, ret = pcall(function()
		if r:IsA("RemoteFunction") then
			return r:InvokeServer(table.unpack(args, 1, args.n))
		elseif r:IsA("RemoteEvent") then
			r:FireServer(table.unpack(args, 1, args.n))
		end
	end)
	return ok and ret or nil
end

local function waitWithCancel(shouldContinue, delaySec)
	local elapsed = 0
	while shouldContinue() and elapsed < delaySec do
		local step = math.min(0.15, delaySec - elapsed)
		task.wait(step)
		elapsed += step
	end
end

local function getMoltRemote()
	if Remotes then
		local r = Remotes:FindFirstChild("Molt")
		if r then return r end
	end
	local gw = ReplicatedStorage:FindFirstChild("GrowWings")
	local rem = gw and gw:FindFirstChild("Remotes")
	local r = rem and rem:FindFirstChild("Molt")
	if r then
		Remotes = rem
		return r
	end
	return nil
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function groundY(x, z, fromY)
	local char = getChar()
	rayParams.FilterDescendantsInstances = {char, workspace:FindFirstChild("GWClientPets"), workspace:FindFirstChild("GWFeathers")}
	local hit = workspace:Raycast(Vector3.new(x, (fromY or 0) + 60, z), Vector3.new(0, -400, 0), rayParams)
	return hit and (hit.Position.Y + 3) or ((Config and Config.World and Config.World.GroundY or 0) + 3)
end

local function place(pos)
	local _, root = getChar()
	if root then
		root.CFrame = CFrame.new(pos)
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

local function waitGrounded(t)
	local t0 = os.clock()
	while flightState() ~= "Grounded" and os.clock() - t0 < (t or 8) do task.wait(0.1) end
	return flightState() == "Grounded"
end

local function hopTo(x, z, close)
	for _ = 1, 200 do
		local _, root = getChar()
		if not root then return false end
		local d = Vector3.new(x - root.Position.X, 0, z - root.Position.Z)
		if d.Magnitude <= (close or 3) then return true end
		local step = d.Magnitude > 40 and d.Unit * 40 or d
		local nx, nz = root.Position.X + step.X, root.Position.Z + step.Z
		place(Vector3.new(nx, groundY(nx, nz, root.Position.Y), nz))
		task.wait(0.07)
	end
	return false
end

local function myPen()
	local w = workspace:FindFirstChild("GrowWingsWorld")
	local pens = w and w:FindFirstChild("MainIsland")
	pens = pens and pens:FindFirstChild("Pens")
	if not pens then return nil end
	for _, p in ipairs(pens:GetChildren()) do
		if p:GetAttribute("PenIndex") == attr("PenIndex") then return p end
	end
end

local function homePoint()
	local pen = myPen()
	local dir = pen and Vector3.new(pen:GetPivot().Position.X, 0, pen:GetPivot().Position.Z) or Vector3.new(-50, 0, -20)
	dir = dir.Magnitude > 1 and dir.Unit or Vector3.xAxis
	return dir * 55
end

local function getPlotPosition()
	local pen = myPen()
	if pen then
		local ok, cf = pcall(function() return pen:GetPivot() end)
		if ok and cf then
			return cf.Position + Vector3.new(0, 5, 0)
		end
	end
	local h = homePoint()
	return h + Vector3.new(0, 5, 0)
end

local function teleportToPlot()
	local pos = getPlotPosition()
	if pos then
		place(pos)
		State.Status = "Teleported to plot"
		return true
	end
	return false
end

local function serverHopLowest()
	task.spawn(function()
		State.Status = "Searching lowest player server..."
		local ok, res = pcall(function()
			local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
			return HttpService:JSONDecode(game:HttpGet(url))
		end)
		if not ok or type(res) ~= "table" or type(res.data) ~= "table" then
			State.Status = "Server hop failed, retrying place..."
			pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
			return
		end
		local best, bestCount = nil, math.huge
		for _, s in ipairs(res.data) do
			if s.id and s.id ~= game.JobId then
				local cnt = tonumber(s.playing) or math.huge
				if cnt < bestCount then
					best, bestCount = s, cnt
				end
			end
		end
		if best then
			State.Status = string.format("Hopping to %d-player server...", bestCount)
			pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, player)
			end)
		else
			State.Status = "No other server found"
		end
	end)
end

-- ===== Equip Best Pet loop =====
local function runEquipBestPetLoop()
	if M.runningEquip then return end
	M.runningEquip = true
	while State.EquipBest and State.Alive do
		pcall(function()
			invokeRemote("PetAction", "PenBest")
		end)
		waitWithCancel(function() return State.EquipBest and State.Alive end, CONFIG.EquipBestDelay)
	end
	M.runningEquip = false
end

-- ===== Auto Grow Wings loop: teleport to plot -> Molt =====
local function runAutoGrowWingsLoop()
	if M.runningGrow then return end
	M.runningGrow = true
	while State.AutoGrow and State.Alive do
		pcall(function()
			teleportToPlot()
		end)
		waitWithCancel(function() return State.AutoGrow and State.Alive end, 0.15)
		pcall(function()
			local molt = getMoltRemote()
			if not molt then return end
			if molt:IsA("RemoteEvent") then
				molt:FireServer()
			elseif molt:IsA("RemoteFunction") then
				molt:InvokeServer()
			end
		end)
		waitWithCancel(function() return State.AutoGrow and State.Alive end, CONFIG.GrowWingsDelay)
	end
	M.runningGrow = false
end

local function rarityOf(species)
	local s = Config and Config.Species and Config.Species[species]
	return (s and s.Rarity) or "Common"
end
local function isMutated(m) return m ~= nil and m ~= "" and m ~= "None" end
local function petIncome(p)
	if not Config or not Config.PetIncome then return 0 end
	return side(Config.PetIncome, p.S, p.Z, p.M) or 0
end

local function climbCost(y)
	local fl = Config and Config.Stamina or {}
	local h = math.max(0, y - (Config and Config.World and Config.World.GroundY or 0))
	local thin = (Config and Config.ThinAirAt and side(Config.ThinAirAt, y)) or 1
	return h * (fl.ClimbCostPerStud or 1.67) * thin
end

local function petPos(cfg)
	local cp = workspace:FindFirstChild("GWClientPets")
	local m = cp and cp:FindFirstChild(cfg.Name)
	if m then
		local ok, cf = pcall(m.GetPivot, m)
		if ok then return cf.Position end
	end
	local x, y, z = cfg:GetAttribute("CX"), cfg:GetAttribute("CY"), cfg:GetAttribute("CZ")
	return x and Vector3.new(x, y, z) or nil
end

local function catchable(cfg)
	local st = cfg:GetAttribute("State")
	local me, t = player.UserId, serverNow()
	if st == "Dropped" then
		if cfg:GetAttribute("DroppedBy") == me and t - (cfg:GetAttribute("DT0") or 0) < 1.5 then return false end
	elseif st ~= "Wild" then
		return false
	end
	local rf = cfg:GetAttribute("ReservedFor")
	if rf and rf ~= me and (cfg:GetAttribute("ReservedUntil") or math.huge) > t then return false end
	local to = cfg:GetAttribute("TutorialOwner")
	if to and to ~= me then return false end
	if cfg:GetAttribute("Roost") and cfg:GetAttribute("OwnerUserId") ~= me then return false end
	return true
end

local skipList = {}

local function wildList()
	local out = {}
	local petsFolder = Runtime and Runtime:FindFirstChild("Pets")
	if not petsFolder then return out end
	for _, cfg in ipairs(petsFolder:GetChildren()) do
		if catchable(cfg) and not (skipList[cfg.Name] and skipList[cfg.Name] > os.clock()) then
			local sp = cfg:GetAttribute("Species")
			local p = {
				id = cfg.Name, cfg = cfg, S = sp,
				Z = cfg:GetAttribute("Size") or 1,
				M = cfg:GetAttribute("Mutation") or "None",
				r = rarityOf(sp),
				mine = cfg:GetAttribute("Roost") == true,
			}
			local meetsRarity = p.mine or (State.SelectedRarities[p.r] == true)
			if meetsRarity then
				p.pos = petPos(cfg)
				if p.pos and climbCost(p.pos.Y) < (attr("Stamina") or 0) * 0.8 then
					out[#out + 1] = p
				end
			end
		end
	end
	return out
end

local function pickTarget()
	local list = wildList()
	local _, root = getChar()
	if not root or #list == 0 then return nil end
	local best, bestScore
	for _, p in ipairs(list) do
		local dist = (p.pos - root.Position).Magnitude
		local score = p.mine and 1e18
			or (RANK[p.r] or 1) * 1e9 + (isMutated(p.M) and 1e8 or 0) + petIncome(p) - dist
		if not bestScore or score > bestScore then best, bestScore = p, score end
	end
	return best
end

local function catchOne(t)
	local before = attr("CarryCount") or 0
	State.Status = string.format("Catching %s %s", t.r, t.S)

	if flightState() == "Grounded" then
		local pos = petPos(t.cfg) or t.pos
		hopTo(pos.X, pos.Z, 6)
		task.wait(0.2)
	end
	for _ = 1, 4 do
		local pos = petPos(t.cfg) or t.pos
		if pos then
			place(pos + Vector3.new(0, 2.5, 0))
			fireRemote("Catch", t.id)
		end
		task.wait(0.25)
		if (attr("CarryCount") or 0) > before then return true end
		if not catchable(t.cfg) or flightState() == "Exhausted" then break end
	end
	skipList[t.id] = os.clock() + 20
	return false
end

local function bankHome()
	State.Status = "Taking the pet home..."
	if flightState() ~= "Grounded" then
		local _, root = getChar()
		if root and flightState() == "Flying" then
			place(Vector3.new(root.Position.X, groundY(root.Position.X, root.Position.Z, root.Position.Y), root.Position.Z))
		end
		if not waitGrounded(8) then return end
	end
	local h = homePoint()
	hopTo(h.X, h.Z, 4)
	local t0 = os.clock()
	while isCarrying() and os.clock() - t0 < 4 do task.wait(0.1) end
end

local wasOn = false
task.spawn(function()
	while State.Alive do
		task.wait(0.15)
		local ok, err = pcall(function()
			if not State.AutoCatch then
				if wasOn and isCarrying() then bankHome() end
				wasOn = false
				if not State.AutoGrow then State.Status = "Idle" end
				return
			end
			wasOn = true

			if not Remotes then
				State.Status = "Waiting for game data..."
				return
			end

			local full = (attr("CarryCount") or 0) >= (attr("CarryCap") or 1)
			if isCarrying() and full then
				bankHome()
				return
			end
			if flightState() == "Exhausted" then
				State.Status = "Exhausted, resting..."
				return
			end
			if flightState() ~= "Grounded" and (attr("Stamina") or 0) < (attr("MaxStamina") or 1) * 0.25 then
				State.Status = "Low stamina, landing..."
				waitGrounded(6)
				return
			end

			local t = pickTarget()
			if t then
				if catchOne(t) and ((attr("CarryCount") or 0) >= (attr("CarryCap") or 1) or not pickTarget()) then
					bankHome()
				end
			elseif isCarrying() then
				bankHome()
			else
				local count = 0
				for _, v in pairs(State.SelectedRarities) do if v then count += 1 end end
				if count == 0 then
					State.Status = "No rarities selected"
				else
					State.Status = "No matching pets (" .. count .. "/" .. #RARITY .. " rarities)"
				end
			end
		end)
		if not ok then warn("[Paul Hub] Auto Catch error: " .. tostring(err)) end
	end
end)

-- ===== Colors: WHITE inside, LIGHT BLUE edge =====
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
}

local function lightStroke(o, thickness, transparency)
	local s = strokeOf(o, COL.lightBlue, thickness or 2, transparency or 0)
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
	connect(handle.InputBegan, function(i)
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
	end)
	connect(UserInputService.InputChanged, function(i)
		if on and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - i0
			if math.abs(d.X) > 4 or math.abs(d.Y) > 4 then moved = true end
			target.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y)
		end
	end)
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
	corner(glow, math.floor((size * 1.45) / 2))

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
	}, root)
	corner(b, math.floor(size / 2))

	local ring = strokeOf(b, COL.lightBlue, math.max(1.5, size * 0.12), 0)
	local rg = Instance.new("UIGradient")
	rg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 230, 253)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(56, 189, 248)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(186, 230, 253)),
	})
	rg.Rotation = 0
	rg.Parent = ring
	TweenService:Create(rg, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()

	new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "PH",
		TextColor3 = COL.navy,
		Font = Enum.Font.GothamBlack,
		TextSize = math.floor(size * 0.48),
		ZIndex = 3,
	}, b)

	local sc = Instance.new("UIScale")
	sc.Parent = root
	task.spawn(function()
		local ti = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		while State.Alive and root and root.Parent do
			TweenService:Create(sc, ti, { Scale = 1.06 }):Play()
			task.wait(1)
			if not (root and root.Parent) then break end
			TweenService:Create(sc, ti, { Scale = 1 }):Play()
			task.wait(1)
		end
	end)

	return root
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
		pin.TextColor3 = pinned and COL.deep or COL.dim
	end)
	return pin
end

local function rowToggle(parent, title, desc, stateKey, order, onChanged)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = COL.row,
		BorderSizePixel = 0, LayoutOrder = order,
	}, parent)
	corner(row, 7)
	strokeOf(row, COL.rowStroke, 1, 0.2)

	new("TextLabel", {
		Size = UDim2.new(1, -86, 0, 16), Position = UDim2.new(0, 10, 0, 4), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	if desc and desc ~= "" then
		new("TextLabel", {
			Size = UDim2.new(1, -86, 0, 13), Position = UDim2.new(0, 10, 0, 21), BackgroundTransparency = 1,
			Text = desc, TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
	end

	addPin(row)

	local trackBtn = new("TextButton", {
		Size = UDim2.fromOffset(34, 18), Position = UDim2.new(1, -44, 0.5, -9),
		BackgroundColor3 = COL.trackOff, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
	}, row)
	corner(trackBtn, 9)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, 3, 0.5, -6),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
	}, trackBtn)
	corner(knob, 6)

	local function render()
		local on = State[stateKey] == true
		TweenService:Create(trackBtn, TweenInfo.new(0.15), { BackgroundColor3 = on and COL.blue or COL.trackOff }):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), { Position = on and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6) }):Play()
	end

	trackBtn.MouseButton1Click:Connect(function()
		State[stateKey] = not State[stateKey]
		render()
		print("[Paul Hub] " .. title .. ": " .. tostring(State[stateKey]))
		if onChanged then pcall(onChanged, State[stateKey]) end
	end)
	render()
	registerRow(row, title)
	return row
end

local function rowButton(parent, title, desc, order, onClick)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = COL.row,
		BorderSizePixel = 0, LayoutOrder = order,
	}, parent)
	corner(row, 7)
	strokeOf(row, COL.rowStroke, 1, 0.2)

	new("TextLabel", {
		Size = UDim2.new(1, -86, 0, 16), Position = UDim2.new(0, 10, 0, 4), BackgroundTransparency = 1,
		Text = title, TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	if desc and desc ~= "" then
		new("TextLabel", {
			Size = UDim2.new(1, -86, 0, 13), Position = UDim2.new(0, 10, 0, 21), BackgroundTransparency = 1,
			Text = desc, TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
	end

	local btn = new("TextButton", {
		Size = UDim2.fromOffset(44, 22), Position = UDim2.new(1, -52, 0.5, -11),
		BackgroundColor3 = COL.blue, BorderSizePixel = 0, Text = "GO",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false,
	}, row)
	corner(btn, 6)

	btn.MouseButton1Click:Connect(function()
		if onClick then pcall(onClick) end
	end)
	registerRow(row, title)
	return row
end

local function updateRarityCount()
	if M.rarityCount and M.rarityCount.Parent then
		local c = 0
		for _, r in ipairs(RARITY) do
			if State.SelectedRarities[r] then c += 1 end
		end
		M.rarityCount.Text = string.format("%d / %d selected", c, #RARITY)
	end
end

local unload
local buildUI

buildUI = function()
	if M.building then return end
	M.building = true

	dropConns()
	M.rows = {}
	if M.gui and M.gui.Parent then pcall(function() M.gui:Destroy() end) end

	connect(player.CharacterAdded, function()
		task.wait(0.3)
	end)
	connect(player.Idled, function()
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end)

	local gui = hostGui("PaulHub_GrowWings")
	M.gui = gui

	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 420)
	local W = math.clamp(math.floor(vp.X * 0.86), 540, 680)
	local H = math.clamp(math.floor(vp.Y * 0.72), 320, 390)

	-- confirm close
	local confirmGui = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(10, 25, 50),
		BackgroundTransparency = 0.55, BorderSizePixel = 0, Visible = false, ZIndex = 100,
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
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 13,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 102,
	}, confirmBox)

	local yesBtn = new("TextButton", {
		Size = UDim2.fromOffset(115, 32), Position = UDim2.new(0, 28, 1, -46),
		BackgroundColor3 = COL.red, BorderSizePixel = 0, Text = "Yes",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 102,
	}, confirmBox)
	corner(yesBtn, 6)
	local noBtn = new("TextButton", {
		Size = UDim2.fromOffset(115, 32), Position = UDim2.new(1, -143, 1, -46),
		BackgroundColor3 = COL.trackOff, BorderSizePixel = 0, Text = "No",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 102,
	}, confirmBox)
	corner(noBtn, 6)

	local function showConfirm() confirmGui.Visible = true end
	connect(noBtn.MouseButton1Click, function() confirmGui.Visible = false end)
	connect(yesBtn.MouseButton1Click, function()
		confirmGui.Visible = false
		unload()
	end)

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
	connect(miniRestore.MouseButton1Click, restoreMain)
	connect(miniClose.MouseButton1Click, showConfirm)

	-- main frame
	local main = new("Frame", {
		Size = UDim2.fromOffset(W, H),
		Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2),
		BackgroundColor3 = COL.bg, BorderSizePixel = 0,
	}, gui)
	corner(main, 12)
	lightStroke(main, 2, 0.05)
	M.main = main

	local edgeBar = new("Frame", {
		Size = UDim2.new(0, 3, 1, -16), Position = UDim2.new(0, 0, 0, 8),
		BackgroundColor3 = COL.lightBlue, BorderSizePixel = 0, ZIndex = 5,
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

	-- sidebar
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
		Text = "GROW WINGS", TextColor3 = COL.navy, Font = Enum.Font.GothamBlack, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, sideHead)
	new("TextLabel", {
		Size = UDim2.new(1, -38, 0, 12), Position = UDim2.new(0, 36, 0, 23), BackgroundTransparency = 1,
		Text = "PAUL HUB", TextColor3 = COL.deep, Font = Enum.Font.GothamBold, TextSize = 8,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, sideHead)

	local pages, tabBtns = {}, {}
	local searchBox
	local function selectTab(key)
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
		strokeOf(btn, COL.rowStroke, 1, 0)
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
	local petPage = makeTab("pet", "★", "PETS", 2)
	local discordPage = makeTab("discord", "💬", "DISCORD", 3)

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
	strokeOf(searchBox, COL.rowStroke, 1, 0.2)

	local freeBadge = new("Frame", {
		Size = UDim2.fromOffset(64, 24), Position = UDim2.new(1, -150, 0, 6),
		BackgroundColor3 = COL.row, BorderSizePixel = 0,
	}, topbar)
	corner(freeBadge, 6)
	strokeOf(freeBadge, COL.lightBlue, 1, 0.1)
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
	strokeOf(minBtn, COL.rowStroke, 1, 0.2)

	local closeBtn = new("TextButton", {
		Size = UDim2.fromOffset(24, 22), Position = UDim2.new(1, -50, 0, 7),
		BackgroundColor3 = COL.red, BorderSizePixel = 0, Text = "x",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
	}, topbar)
	corner(closeBtn, 5)

	connect(minBtn.MouseButton1Click, function()
		main.Visible = false
		mini.Visible = true
	end)
	connect(closeBtn.MouseButton1Click, showConfirm)

	-- MAIN PAGE (scrollable)
	local mainCols = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, mainPage)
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
	local function lorder() lo += 1 return lo end
	local ro = 0
	local function rorder() ro += 1 return ro end

	makeSection(left, "Pets", lorder())
	rowToggle(left, "Auto Catch", "Catches wild pets matching checked rarities", "AutoCatch", lorder())

	makeSection(left, "Plot & Server", lorder())
	rowButton(left, "Teleport to Plot", "Teleports to your pen/plot", lorder(), function()
		teleportToPlot()
		print("[Paul Hub] Teleported to plot")
	end)
	rowButton(left, "Server Hop (Lowest)", "Hops to lowest player server", lorder(), function()
		serverHopLowest()
		print("[Paul Hub] Server hop lowest")
	end)

	makeSection(right, "Wings & Equip", rorder())
	rowToggle(right, "Equip Best Pet", "Equips your best pet every few seconds", "EquipBest", rorder(), function(on)
		if on then task.spawn(runEquipBestPetLoop) end
	end)
	rowToggle(right, "Auto Grow Wings", "TP to plot + Remotes.Molt every 1s", "AutoGrow", rorder(), function(on)
		if on then task.spawn(runAutoGrowWingsLoop) end
	end)

	-- PETS / RARITY PAGE
	local petScroll = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, petPage)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, petScroll)
	local po = 0
	local function porder() po += 1 return po end

	makeSection(petScroll, "Rarities to catch (multi-select)", porder())

	local btnRow = new("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = porder(),
	}, petScroll)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, btnRow)

	local selAllBtn = new("TextButton", {
		Size = UDim2.new(0, 96, 1, 0),
		BackgroundColor3 = COL.blue,
		BorderSizePixel = 0,
		Text = "Select All",
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		AutoButtonColor = false,
		LayoutOrder = 1,
	}, btnRow)
	corner(selAllBtn, 6)

	local clearAllBtn = new("TextButton", {
		Size = UDim2.new(0, 96, 1, 0),
		BackgroundColor3 = COL.row,
		BorderSizePixel = 0,
		Text = "Clear All",
		TextColor3 = COL.text,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		AutoButtonColor = false,
		LayoutOrder = 2,
	}, btnRow)
	corner(clearAllBtn, 6)
	strokeOf(clearAllBtn, COL.rowStroke, 1, 0.2)

	M.rarityCount = new("TextLabel", {
		Size = UDim2.new(1, -210, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = COL.dim,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
		LayoutOrder = 3,
	}, btnRow)

	M.rarityGrid = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = porder(),
	}, petScroll)
	new("UIGridLayout", {
		CellSize = UDim2.new(0.5, -4, 0, 32),
		CellPadding = UDim2.new(0, 4, 0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, M.rarityGrid)

	M.rarityButtons = {}

	M.rebuildGrid = function()
		for _, c in ipairs(M.rarityGrid:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		M.rarityButtons = {}

		for i, r in ipairs(RARITY) do
			local b = new("TextButton", {
				BackgroundColor3 = COL.row,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = i,
			}, M.rarityGrid)
			corner(b, 6)
			local s = strokeOf(b, COL.rowStroke, 1, 0.15)

			local lbl = new("TextLabel", {
				Size = UDim2.new(1, -30, 1, 0),
				Position = UDim2.new(0, 10, 0, 0),
				BackgroundTransparency = 1,
				Text = r,
				TextColor3 = COL.text,
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, b)

			local dot = new("Frame", {
				Size = UDim2.fromOffset(12, 12),
				Position = UDim2.new(1, -20, 0.5, -6),
				BackgroundColor3 = COL.trackOff,
				BorderSizePixel = 0,
			}, b)
			corner(dot, 6)

			local function render()
				local on = State.SelectedRarities[r] == true
				TweenService:Create(b, TweenInfo.new(0.15), {
					BackgroundColor3 = on and COL.blue or COL.row,
				}):Play()
				lbl.TextColor3 = on and Color3.new(1, 1, 1) or COL.text
				dot.BackgroundColor3 = on and Color3.new(1, 1, 1) or COL.trackOff
				s.Color = on and COL.deep or COL.rowStroke
			end

			b.MouseButton1Click:Connect(function()
				State.SelectedRarities[r] = not (State.SelectedRarities[r] == true)
				render()
				updateRarityCount()
				print("[Paul Hub] Rarity", r, "->", tostring(State.SelectedRarities[r]))
			end)

			M.rarityButtons[r] = { btn = b, render = render }
			render()
		end
		updateRarityCount()
	end
	M.rebuildGrid()

	connect(selAllBtn.MouseButton1Click, function()
		for _, r in ipairs(RARITY) do State.SelectedRarities[r] = true end
		for _, data in pairs(M.rarityButtons) do
			if data.render then pcall(data.render) end
		end
		updateRarityCount()
	end)
	connect(clearAllBtn.MouseButton1Click, function()
		for _, r in ipairs(RARITY) do State.SelectedRarities[r] = false end
		for _, data in pairs(M.rarityButtons) do
			if data.render then pcall(data.render) end
		end
		updateRarityCount()
	end)

	makeSection(petScroll, "Status", porder())
	M.statusLbl = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = COL.row,
		Text = "Idle",
		TextColor3 = COL.navy,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = porder(),
	}, petScroll)
	corner(M.statusLbl, 6)
	strokeOf(M.statusLbl, COL.rowStroke, 1, 0.2)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.Parent = M.statusLbl

	-- DISCORD PAGE
	local dcList = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, discordPage)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, dcList)

	local dcCard = new("Frame", { Size = UDim2.new(1, 0, 0, 88), BackgroundColor3 = COL.row, BorderSizePixel = 0, LayoutOrder = 1 }, dcList)
	corner(dcCard, 7)
	strokeOf(dcCard, COL.rowStroke, 1, 0.2)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 8), BackgroundTransparency = 1,
		Text = "Join our Discord", TextColor3 = COL.navy, Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, dcCard)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 28), BackgroundTransparency = 1,
		Text = CONFIG.Discord, TextColor3 = COL.deep, Font = Enum.Font.GothamMedium, TextSize = 10,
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
			pcall(setclipboard, CONFIG.Discord)
			copyBtn.Text = "Copied!"
			task.delay(1.2, function()
				if copyBtn and copyBtn.Parent then copyBtn.Text = "Copy Discord Link" end
			end)
		end
	end)

	local profCard = new("Frame", { Size = UDim2.new(1, 0, 0, 84), BackgroundColor3 = COL.row, BorderSizePixel = 0, LayoutOrder = 2 }, dcList)
	corner(profCard, 7)
	strokeOf(profCard, COL.rowStroke, 1, 0.2)
	local avatar = new("ImageLabel", {
		Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0, 12, 0.5, -29),
		BackgroundColor3 = COL.top, BorderSizePixel = 0, Image = "",
	}, profCard)
	corner(avatar, 8)
	new("TextLabel", {
		Size = UDim2.new(1, -84, 0, 18), Position = UDim2.new(0, 78, 0, 14), BackgroundTransparency = 1,
		Text = player.DisplayName or player.Name, TextColor3 = COL.navy, Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, profCard)
	new("TextLabel", {
		Size = UDim2.new(1, -84, 0, 16), Position = UDim2.new(0, 78, 0, 33), BackgroundTransparency = 1,
		Text = "@" .. player.Name, TextColor3 = COL.deep, Font = Enum.Font.GothamMedium, TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, profCard)
	new("TextLabel", {
		Size = UDim2.new(1, -84, 0, 14), Position = UDim2.new(0, 78, 0, 50), BackgroundTransparency = 1,
		Text = "User ID: " .. tostring(player.UserId), TextColor3 = COL.dim, Font = Enum.Font.Gotham,
		TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
	}, profCard)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarThumb, Enum.ThumbnailSize.Size150x150)
		end)
		if ok and img and avatar and avatar.Parent then avatar.Image = img end
	end)

	task.spawn(function()
		while State.Alive and M.gui and M.gui.Parent do
			if M.statusLbl and M.statusLbl.Parent then
				M.statusLbl.Text = "  " .. tostring(State.Status)
			end
			task.wait(0.25)
		end
	end)

	connect(searchBox:GetPropertyChangedSignal("Text"), function()
		local q = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
		for _, item in ipairs(M.rows) do
			if item.row and item.row.Parent then
				item.row.Visible = (q == "" or item.label:find(q, 1, true) ~= nil)
			end
		end
	end)

	connect(UserInputService.InputBegan, function(input, gp)
		if gp then return end
		if input.KeyCode == CONFIG.ToggleKey then
			if main.Visible then
				main.Visible = false
				mini.Visible = true
			else
				main.Visible = true
				mini.Visible = false
			end
		end
	end)

	selectTab("main")
	M.building = false
	print("[Paul Hub] Grow Wings UI ready")
end

unload = function()
	State.Alive = false
	State.AutoCatch, State.EquipBest, State.AutoGrow = false, false, false
	dropConns()
	if M.gui then pcall(function() M.gui:Destroy() end) end
	M.gui, M.main, M.mini = nil, nil, nil
	_G.__PAULHUB_GW_UNLOAD = nil
end

_G.__PAULHUB_GW_UNLOAD = unload

local okBuild, errBuild = pcall(buildUI)
if not okBuild then
	warn("[Paul Hub] buildUI error: " .. tostring(errBuild))
end

task.spawn(function()
	while true do
		task.wait(3)
		if State.Alive then
			if not M.gui or not M.gui.Parent then
				pcall(buildUI)
			end
		else
			break
		end
	end
end)

return { unload = unload }