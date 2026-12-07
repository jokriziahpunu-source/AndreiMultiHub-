--==============================================================
--   SHOOT ARROWS FOR ANIMALS  ·  PAUL HUB
--   discord.gg/c3WbTW4Hc
--==============================================================
local Players = game:GetService("Players")
local RS      = game:GetService("ReplicatedStorage")
local VIM     = game:GetService("VirtualInputManager")
local UIS     = game:GetService("UserInputService")
local LP      = Players.LocalPlayer

local function new(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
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

local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging, startPos, origin

    handle.InputBegan:Connect(function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
        and i.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging = true
        startPos = i.Position
        origin = frame.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end)

    UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement
        and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = i.Position - startPos
        frame.Position = UDim2.new(
            origin.X.Scale, origin.X.Offset + d.X,
            origin.Y.Scale, origin.Y.Offset + d.Y)
    end)
end

local function invoke(remote, ...)
    if remote:IsA("RemoteFunction") then
        return remote:InvokeServer(...)
    end
    remote:FireServer(...)
end

----------------------------------------------------------------
-- gui
----------------------------------------------------------------
local parent = parentGui()

local old = parent:FindFirstChild("PaulHub")
if old then old:Destroy() end

local sg = new("ScreenGui", {
    Name = "PaulHub",
    ResetOnSpawn = false,
}, parent)

local frame = new("Frame", {
    Name = "MainFrame",
    Size = UDim2.new(0, 200, 0, 240),
    Position = UDim2.new(0.5, -100, 0.5, -120),
    BackgroundColor3 = Color3.fromRGB(20, 20, 20),
    BorderSizePixel = 0,
    Active = true,
}, sg)
new("UICorner", {CornerRadius = UDim.new(0, 6)}, frame)

local title = new("TextLabel", {
    Size = UDim2.new(0, 160, 0, 30),
    Position = UDim2.new(0, 8, 0, 5),
    BackgroundTransparency = 1,
    Font = Enum.Font.LuckiestGuy,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextScaled = true,
    Text = "PAUL HUB",
}, frame)
makeDraggable(frame, title)

local collapse = new("TextButton", {
    Size = UDim2.new(0, 24, 0, 24),
    Position = UDim2.new(1, -28, 0, 7),
    BackgroundColor3 = Color3.fromRGB(40, 40, 40),
    Font = Enum.Font.LuckiestGuy,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 18,
    Text = "-",
}, frame)
new("UICorner", {CornerRadius = UDim.new(0, 4)}, collapse)

local footer = new("TextLabel", {
    Size = UDim2.new(1, -16, 0, 22),
    Position = UDim2.new(0, 8, 1, -26),
    BackgroundTransparency = 1,
    Font = Enum.Font.LuckiestGuy,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 13,
    Text = "Discord: discord.gg/c3WbTW4Hc",
}, frame)

local list = new("ScrollingFrame", {
    Size = UDim2.new(1, -12, 1, -64),
    Position = UDim2.new(0, 6, 0, 35),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
}, frame)
new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
}, list)

local collapsed = false
collapse.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    list.Visible = not collapsed
    footer.Visible = not collapsed
    frame.Size = collapsed and UDim2.new(0, 200, 0, 42) or UDim2.new(0, 200, 0, 240)
    collapse.Text = collapsed and "+" or "-"
end)

local function createFrame(name, onToggle)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
    }, list)

    new("TextLabel", {
        Size = UDim2.new(1, -34, 1, 0),
        Position = UDim2.new(0, 2, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.LuckiestGuy,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = name,
    }, row)

    local btn = new("TextButton", {
        Size = UDim2.new(0, 22, 0, 22),
        Position = UDim2.new(1, -24, 0.5, -11),
        BackgroundColor3 = Color3.fromRGB(200, 50, 50),
        Text = "",
    }, row)
    new("UICorner", {CornerRadius = UDim.new(0, 4)}, btn)

    local on = false
    btn.MouseButton1Click:Connect(function()
        on = not on
        btn.BackgroundColor3 = on and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
        onToggle(on)
    end)

    return row
end

local function addLinkButton()
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundColor3 = Color3.fromRGB(88, 101, 242),
        BorderSizePixel = 0,
        Font = Enum.Font.LuckiestGuy,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 13,
        Text = "COPY DISCORD LINK",
    }, list)
    new("UICorner", {CornerRadius = UDim.new(0, 4)}, b)

    b.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard("https://discord.gg/c3WbTW4Hc")
            b.Text = "COPIED!"
        else
            b.Text = "NO CLIPBOARD"
        end
        task.wait(1)
        b.Text = "COPY DISCORD LINK"
    end)
end

----------------------------------------------------------------
-- farm helpers
----------------------------------------------------------------
local FARM_CFRAME = CFrame.new(0, 6, -45)
local WAIT_BEFORE = 1
local WAIT_AFTER = 1.4
local FX_FOLDER = "ShotFXRutime"

local function canShoot()
    local fx = workspace:FindFirstChild(FX_FOLDER)
    return not fx or #fx:GetChildren() == 0
end

local function clickCenter()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
    local x = math.floor(vp.X / 2)
    local y = math.floor(vp.Y / 2)

    VIM:SendTouchEvent(1, Enum.UserInputState.Begin.Value, x, y)
    task.wait(0.05)
    VIM:SendTouchEvent(1, Enum.UserInputState.End.Value, x, y)
    VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
    task.wait(0.05)
    VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
end

local function getRoot()
    local ch = LP.Character
    if ch then
        return ch:WaitForChild("HumanoidRootPart", 10)
    end
    local ok, newChar = pcall(function()
        return LP.CharacterAdded:Wait()
    end)
    if ok and newChar then
        return newChar:WaitForChild("HumanoidRootPart", 10)
    end
end

local function pressButton(btn)
    if firesignal then
        pcall(firesignal, btn.MouseButton1Click)
        pcall(firesignal, btn.Activated)
    end

    if not btn.Visible or btn.AbsoluteSize.X <= 0 or btn.AbsoluteSize.Y <= 0 then
        return
    end

    local x = btn.AbsolutePosition.X + btn.AbsoluteSize.X / 2
    local y = btn.AbsolutePosition.Y + btn.AbsoluteSize.Y / 2

    pcall(function()
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.02)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
end

local function clickBonuses()
    local tg = LP:FindFirstChild("PlayerGui")
    tg = tg and tg:FindFirstChild("TrainingGui")
    if not tg or not tg.Enabled then return end

    local bonus = tg:FindFirstChild("Bonus")
    if not bonus then return end

    for _, d in ipairs(bonus:GetDescendants()) do
        local isBtn = d:IsA("TextButton") or d:IsA("ImageButton")
        if isBtn and d.Visible and d.Active then
            pressButton(d)
        end
    end
end

----------------------------------------------------------------
-- features
----------------------------------------------------------------
createFrame("AUTO FARM", function(on)
    _G.AutoFarmEnabled = on
    if on then
        on = not _G.AutoFarmRunning
    end
    if not on then return end

    _G.AutoFarmRunning = true
    task.spawn(function()
        while _G.AutoFarmEnabled do
            if not canShoot() then
                task.wait(0.1)
                continue
            end

            task.wait(WAIT_BEFORE)
            if not _G.AutoFarmEnabled then break end

            local root = getRoot()
            if root then
                root.CFrame = FARM_CFRAME
            end

            task.wait(WAIT_AFTER)
            if not _G.AutoFarmEnabled then break end

            clickCenter()
            task.wait(0.1)
        end
        _G.AutoFarmRunning = false
    end)
end)

createFrame("2X TRAIN", function(on)
    _G.AutoBonusEnabled = on
    if on then
        on = not _G.AutoBonusRunning
    end
    if not on then return end

    _G.AutoBonusRunning = true
    task.spawn(function()
        while _G.AutoBonusEnabled do
            local ok, err = pcall(clickBonuses)
            if not ok then
                warn("2X Train error:", err)
            end
            task.wait(0.15)
        end
        _G.AutoBonusRunning = false
    end)
end)

local trainingRemote = RS:WaitForChild("Remotes"):WaitForChild("Training"):WaitForChild("Upgrade")

createFrame("UPGRADE BENCH", function(on)
    _G.AutoUpgradeEnabled = on
    if on then
        on = not _G.AutoUpgradeRunning
    end
    if not on then return end

    _G.AutoUpgradeRunning = true
    task.spawn(function()
        while _G.AutoUpgradeEnabled do
            local ok, err = pcall(invoke, trainingRemote)
            if not ok then
                warn("Upgrade error:", err)
            end
            task.wait(1)
        end
        _G.AutoUpgradeRunning = false
    end)
end)

local bowRemote = RS:WaitForChild("Remotes"):WaitForChild("Shop"):WaitForChild("BuyBow")

createFrame("AUTO BUY BOW", function(on)
    _G.AutoBuyEnabled = on
    if on then
        on = not _G.AutoBuyRunning
    end
    if not on then return end

    _G.AutoBuyRunning = true
    task.spawn(function()
        while _G.AutoBuyEnabled do
            local ok, err = pcall(invoke, bowRemote)
            if not ok then
                warn("BuyBow error:", err)
            end
            task.wait(1)
        end
        _G.AutoBuyRunning = false
    end)
end)

addLinkButton()