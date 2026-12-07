--==============================================================
--   SNIPE FOR ANIMALS  ·  PAUL HUB
--==============================================================
local Players = game:GetService("Players")
local RS      = game:GetService("ReplicatedStorage")
local UIS     = game:GetService("UserInputService")
local LP      = Players.LocalPlayer

local HOME = Vector3.new(0, 4, 22)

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

----------------------------------------------------------------
-- main hub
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

local function buildHub()
    local parent = parentGui()

    local old = parent:FindFirstChild("PaulHub")
    if old then old:Destroy() end

    local sg = new("ScreenGui", {
        Name = "PaulHub",
        ResetOnSpawn = false,
    }, parent)

    local frame = new("Frame", {
        Name = "MainFrame",
        Size = UDim2.new(0, 200, 0, 210),
        Position = UDim2.new(0.5, -100, 0.5, -105),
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
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "PAUL HUB",
    }, frame)
    makeDraggable(frame, title)

    local collapse = new("TextButton", {
        Size = UDim2.new(0, 24, 0, 24),
        Position = UDim2.new(1, -28, 0, 7),
        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
        Font = Enum.Font.LuckiestGuy,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 18,
        Text = "-",
    }, frame)
    new("UICorner", {CornerRadius = UDim.new(0, 4)}, collapse)

    local list = new("ScrollingFrame", {
        Size = UDim2.new(1, -12, 1, -44),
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
        frame.Size = collapsed and UDim2.new(0, 200, 0, 42) or UDim2.new(0, 200, 0, 210)
        collapse.Text = collapsed and "+" or "-"
    end)

    local function addToggle(name, runner)
        local row = new("Frame", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1,
        }, list)

        new("TextLabel", {
            Size = UDim2.new(1, -34, 1, 0),
            Position = UDim2.new(0, 2, 0, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.LuckiestGuy,
            TextColor3 = Color3.new(1, 1, 1),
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

        local on, gen = false, 0
        btn.MouseButton1Click:Connect(function()
            on = not on
            gen += 1
            btn.BackgroundColor3 = on and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
            if on then
                local myGen = gen
                runner(function() return on and gen == myGen end)
            end
        end)
    end

    addToggle("DUPE ANIMALS", function(alive)
        local scope = getScope()
        local shoot = getRemotes():WaitForChild("HerdShoot")

        task.spawn(function()
            while alive() do
                pcall(function()
                    local id = findHerd(scope)
                    if id then
                        recent[id] = os.clock()
                        shoot:FireServer(id)
                    end
                end)
                if not waitWhile(0.1, alive) then break end
            end
        end)

        task.spawn(function()
            while alive() do
                pcall(goHome)
                if not waitWhile(1, alive) then break end
            end
        end)
    end)

    addToggle("2X TRAIN", function(alive)
        local boost = getRemotes():WaitForChild("AfkBoost")
        task.spawn(function()
            while alive() do
                pcall(function() boost:FireServer() end)
                if not waitWhile(1, alive) then break end
            end
        end)
    end)

    addToggle("AUTO UPGRADE", function(alive)
        local upgrade = getRemotes():WaitForChild("AfkUpgrade")
        task.spawn(function()
            while alive() do
                pcall(function() upgrade:FireServer() end)
                if not waitWhile(1, alive) then break end
            end
        end)
    end)

    addToggle("AUTO BUY GUN", function(alive)
        local shop = getRemotes():WaitForChild("GunShopBuy")
        task.spawn(function()
            while alive() do
                for i = 1, 25 do
                    if not alive() then break end
                    pcall(function() shop:FireServer(i) end)
                    if not waitWhile(0.1, alive) then break end
                end
            end
        end)
    end)

    addToggle("SELL ALL", function(alive)
        local egg = getRemotes():WaitForChild("EggAction")
        task.spawn(function()
            while alive() do
                pcall(function() egg:FireServer("SellAll", nil) end)
                if not waitWhile(1, alive) then break end
            end
        end)
    end)
end

buildHub()