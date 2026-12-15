-- Paul Hub | Grow Wings
-- by RUSS
-- Discord: https://discord.gg/tqCbjr6Gs

-- loadstring(game:HttpGet("https://raw.githubusercontent.com/<USER>/<REPO>/main/growwings.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local CONFIG = {
    Title = "Grow Wings",
    Key = "PAUL HUB",
    RememberKey = true,
    KeyFile = "PaulHub_GrowWings.key",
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
    MinRarity = nil,
    Status = "Idle",
}

local THEME = {
    bg = Color3.fromRGB(12, 12, 18),
    card = Color3.fromRGB(23, 24, 34),
    card2 = Color3.fromRGB(36, 37, 52),
    accent = Color3.fromRGB(150, 60, 255),
    green = Color3.fromRGB(0, 255, 140),
    text = Color3.fromRGB(235, 235, 245),
    sub = Color3.fromRGB(145, 145, 170),
    red = Color3.fromRGB(255, 90, 100),
    discord = Color3.fromRGB(88, 101, 242),
}

-- kill previous instance if loaded twice
if getgenv and getgenv().PaulHub_GrowWings_Unload then
    pcall(getgenv().PaulHub_GrowWings_Unload)
end

local conns = {}
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(conns, c)
    return c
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

local function strokeOf(o, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Parent = o
    return s
end

local function hostGui(name)
    local g = Instance.new("ScreenGui")
    g.Name = name
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = 999
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then g.Parent = h end
    end
    if not g.Parent then
        pcall(function() g.Parent = game:GetService("CoreGui") end)
    end
    if not g.Parent then g.Parent = player:WaitForChild("PlayerGui") end
    if syn and syn.protect_gui then pcall(syn.protect_gui, g) end
    return g
end

-- Runs fn on its own thread so a stuck game call does not freeze the whole script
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
local GW = ReplicatedStorage:WaitForChild("GrowWings", 30)
local Remotes = GW and GW:WaitForChild("Remotes", 10)
local Runtime = GW and GW:WaitForChild("Runtime", 10)
local Shared = GW and GW:FindFirstChild("Shared")
local Config = Shared and side(require, Shared:WaitForChild("Config"))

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

-- ===== Equip Best Pet (immortal loop) =====
task.spawn(function()
    while State.Alive do
        pcall(function()
            if State.EquipBest then
                invokeRemote("PetAction", "PenBest")
                waitWithCancel(function() return State.EquipBest and State.Alive end, CONFIG.EquipBestDelay)
            else
                task.wait(0.2)
            end
        end)
        task.wait(0.05)
    end
end)

-- ===== Auto Grow Wings (immortal loop) =====
task.spawn(function()
    while State.Alive do
        pcall(function()
            if State.AutoGrow then
                fireRemote("Molt")
                waitWithCancel(function() return State.AutoGrow and State.Alive end, CONFIG.GrowWingsDelay)
            else
                task.wait(0.2)
            end
        end)
        task.wait(0.05)
    end
end)

-- ===== Rarity =====
local RARITY, RANK = {}, {}
if Config and type(Config.RarityOrder) == "table" then
    RARITY = Config.RarityOrder
    for i, r in ipairs(RARITY) do RANK[r] = i end
else
    RARITY = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"}
    for i, r in ipairs(RARITY) do RANK[r] = i end
end
State.MinRarity = RARITY[1]

local function rarityOf(species)
    local s = Config and Config.Species and Config.Species[species]
    return (s and s.Rarity) or "Common"
end
local function isMutated(m) return m ~= nil and m ~= "" and m ~= "None" end
local function petIncome(p)
    if not Config or not Config.PetIncome then return 0 end
    return side(Config.PetIncome, p.S, p.Z, p.M) or 0
end

-- ===== Movement =====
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

-- ===== Target finding =====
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
    for _, cfg in ipairs(petsFolder and petsFolder:GetChildren() or {}) do
        if catchable(cfg) and not (skipList[cfg.Name] and skipList[cfg.Name] > os.clock()) then
            local sp = cfg:GetAttribute("Species")
            local p = {
                id = cfg.Name, cfg = cfg, S = sp,
                Z = cfg:GetAttribute("Size") or 1,
                M = cfg:GetAttribute("Mutation") or "None",
                r = rarityOf(sp),
                mine = cfg:GetAttribute("Roost") == true,
            }
            local meetsRarity = p.mine or (RANK[p.r] or 1) >= (RANK[State.MinRarity] or 1)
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

-- ===== Catch / bank =====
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
        place(pos + Vector3.new(0, 2.5, 0))
        fireRemote("Catch", t.id)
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

-- ===== Main loop (immortal) =====
local wasOn = false
task.spawn(function()
    while State.Alive do
        task.wait(0.15)
        local ok, err = pcall(function()
            if not State.AutoCatch then
                if wasOn and isCarrying() then bankHome() end
                wasOn = false
                State.Status = "Idle"
                return
            end
            wasOn = true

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
                State.Status = "No " .. tostring(State.MinRarity) .. "+ pets to catch"
            end
        end)
        if not ok then warn("[Paul Hub] Auto Catch error: " .. tostring(err)) end
    end
end)

-- ===== Window =====
local gui, main
local manuallyUnloaded = false

local function unload()
    manuallyUnloaded = true
    State.Alive = false
    State.AutoCatch, State.EquipBest, State.AutoGrow = false, false, false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if gui then gui:Destroy() end
    if getgenv then getgenv().PaulHub_GrowWings_Unload = nil end
end

local function buildUI()
    gui = hostGui("PaulHub_GrowWings")

    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
    local W = math.clamp(math.floor(vp.X * 0.42), 300, 400)
    local H = math.clamp(math.floor(vp.Y * 0.58), 190, 250)
    local HEADER = 30

    main = new("Frame", {
        Size = UDim2.fromOffset(W, H), Position = UDim2.new(0.5, -math.floor(W / 2), 0.5, -math.floor(H / 2)),
        BackgroundColor3 = THEME.bg, BorderSizePixel = 0,
    }, gui)
    corner(main, 12)
    strokeOf(main, THEME.accent, 1.5)

    local header = new("Frame", {
        Size = UDim2.new(1, 0, 0, HEADER), BackgroundColor3 = Color3.fromRGB(38, 16, 70), BorderSizePixel = 0,
    }, main)
    corner(header, 12)
    new("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(110, 40, 210), Color3.fromRGB(20, 12, 36))}, header)

    new("TextLabel", {
        Size = UDim2.fromOffset(60, HEADER), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1, Text = "PAUL",
        TextColor3 = THEME.green, Font = Enum.Font.GothamBlack, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
    }, header)
    new("TextLabel", {
        Size = UDim2.new(1, -140, 0, HEADER), Position = UDim2.new(0, 70, 0, 0), BackgroundTransparency = 1, Text = CONFIG.Title,
        TextColor3 = Color3.fromRGB(225, 215, 255), Font = Enum.Font.GothamMedium, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }, header)

    -- Discord button
    local dcBtn = new("TextButton", {
        Size = UDim2.fromOffset(28, 20), Position = UDim2.new(1, -70, 0, 5),
        BackgroundColor3 = THEME.discord, BorderSizePixel = 0, AutoButtonColor = false,
        Text = "DC", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 9,
    }, header)
    corner(dcBtn, 6)
    dcBtn.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(CONFIG.Discord) end)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Paul Hub",
                Text = "Discord link copied: " .. CONFIG.Discord,
                Duration = 4,
            })
        end)
    end)

    local minBtn = new("TextButton", {
        Size = UDim2.fromOffset(28, 20), Position = UDim2.new(1, -36, 0, 5), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.5, Text = "-", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 16,
    }, header)
    corner(minBtn, 6)

    do -- drag
        local dragging, dragStart, startPos
        connect(header.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos = true, input.Position, main.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        connect(UserInputService.InputChanged, function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
    end

    local body = new("ScrollingFrame", {
        Size = UDim2.new(1, -12, 1, -HEADER - 8), Position = UDim2.new(0, 6, 0, HEADER + 4), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, main)
    new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, body)
    new("UIPadding", {PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4)}, body)

    local order = 0
    local function nextOrder() order += 1 return order end

    local function section(text)
        new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Text = string.upper(text), TextColor3 = THEME.sub,
            Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder(),
        }, body)
    end

    local function toggle(label, desc, key)
        local row = new("Frame", {Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = THEME.card, LayoutOrder = nextOrder()}, body)
        corner(row, 8)
        new("TextLabel", {
            Size = UDim2.new(1, -52, 0, 16), Position = UDim2.new(0, 8, 0, 3), BackgroundTransparency = 1, Text = label,
            TextColor3 = THEME.text, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        new("TextLabel", {
            Size = UDim2.new(1, -52, 0, 14), Position = UDim2.new(0, 8, 0, 20), BackgroundTransparency = 1, Text = desc,
            TextColor3 = THEME.sub, Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local track = new("TextButton", {
            Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -44, 0.5, -9), Text = "", AutoButtonColor = false,
            BackgroundColor3 = THEME.card2,
        }, ro