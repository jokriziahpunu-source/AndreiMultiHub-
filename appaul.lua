-- ============================================================
-- APPAUL HUB | Steal Anime Pack
-- Low Player Server Finder (Complete & Fixed)
-- ============================================================

if getgenv().AppaulHubRunning then
    getgenv().AppaulHubRunning = false
    task.wait(0.2) 
end
getgenv().AppaulHubRunning = true

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HS = game:GetService("HttpService")
local TS = game:GetService("TeleportService")
local LP = Players.LocalPlayer

local CFG = {
    Name    = "APPAUL HUB",
    Accent  = Color3.fromRGB(0, 200, 255),
    BG      = Color3.fromRGB(15, 15, 20),
    Panel   = Color3.fromRGB(20, 20, 28),
    Button  = Color3.fromRGB(35, 35, 45),
    Text    = Color3.fromRGB(255, 255, 255),
    SubText = Color3.fromRGB(150, 150, 160),
}

local function getParent() 
    if gethui then return gethui() end 
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LP:WaitForChild("PlayerGui") 
end

local function create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props) do if k ~= "Parent" then inst[k] = v end end
    if props.Parent then inst.Parent = props.Parent end
    return inst
end

local parent = getParent()
for _, name in ipairs({"AppaulHub_UI"}) do
    local old = parent:FindFirstChild(name)
    if old then old:Destroy() end
end

local gui = create("ScreenGui", { Name = "AppaulHub_UI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = parent })
if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end

local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
local winWidth = math.min(350, viewport.X - 40)
local winHeight = math.min(400, viewport.Y - 80)

-- ============================================================
-- FLOATING ICON
-- ============================================================
local icon = create("TextButton", {
    Parent = gui, Size = UDim2.new(0, 55, 0, 55), Position = UDim2.new(0, 20, 0.5, -27),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0), Text = "AP", TextColor3 = CFG.Accent,
    Font = Enum.Font.GothamBlack, TextSize = 18, BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 100
})
create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = icon })
create("UIStroke", { Color = CFG.Accent, Thickness = 2.5, Parent = icon })

-- ============================================================
-- MAIN UI
-- ============================================================
local main = create("Frame", {
    Name = "Main", Parent = gui, Size = UDim2.new(0, winWidth, 0, winHeight),
    Position = UDim2.new(0.5, -winWidth/2, 0.5, -winHeight/2),
    BackgroundColor3 = CFG.BG, BorderSizePixel = 0, Active = true, Visible = false
})
create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = main })
create("UIStroke", { Color = CFG.Accent, Thickness = 1.5, Parent = main })

-- Header
local header = create("Frame", { Parent = main, Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = CFG.Panel, BorderSizePixel = 0 })
create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = header })
create("Frame", { Parent = header, Size = UDim2.new(1, 0, 0, 10), Position = UDim2.new(0, 0, 1, -10), BackgroundColor3 = CFG.Panel, BorderSizePixel = 0 })

create("TextLabel", {
    Parent = header, Position = UDim2.new(0, 15, 0, 0), Size = UDim2.new(1, -60, 1, 0),
    BackgroundTransparency = 1, Text = CFG.Name, TextColor3 = CFG.Text, Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left
})

local closeBtn = create("TextButton", { 
    Parent = header, Position = UDim2.new(1, -35, 0, 10), Size = UDim2.new(0, 25, 0, 20), 
    BackgroundTransparency = 1, Text = "X", TextColor3 = CFG.SubText, Font = Enum.Font.GothamBold, TextSize = 16 
})
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)

-- Refresh Button
local refreshBtn = create("TextButton", {
    Parent = main, Position = UDim2.new(0, 10, 0, 50), Size = UDim2.new(1, -20, 0, 30),
    BackgroundColor3 = CFG.Accent, Text = "Refresh Servers", TextColor3 = Color3.new(0, 0, 0),
    Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0
})
create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = refreshBtn })

-- Content Area
local content = create("ScrollingFrame", {
    Parent = main, Position = UDim2.new(0, 10, 0, 90), Size = UDim2.new(1, -20, 1, -100),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = CFG.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y
})
create("UIListLayout", { Parent = content, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })

-- ============================================================
-- LOGIC
-- ============================================================
local function clearList()
    for _, c in ipairs(content:GetChildren()) do
        if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
    end
end

local function fetchServers()
    clearList()
    local loading = create("TextLabel", { Parent = content, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "Fetching servers...", TextColor3 = CFG.SubText, Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left })
    
    task.spawn(function()
        local success, response = pcall(function()
            return HS:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        end)
        
        if loading then loading:Destroy() end
        
        if success and response and response.data then
            local servers = response.data
            table.sort(servers, function(a, b) return a.playing < b.playing end)
            
            local found = 0
            for _, server in ipairs(servers) do
                if server.playing < server.maxPlayers and server.id ~= game.JobId then
                    found = found + 1
                    local btn = create("TextButton", {
                        Parent = content, Size = UDim2.new(1, 0, 0, 45), BackgroundColor3 = CFG.Button,
                        Text = "", BorderSizePixel = 0, AutoButtonColor = false
                    })
                    create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = btn })
                    
                    create("TextLabel", { Parent = btn, Position = UDim2.new(0, 10, 0, 5), Size = UDim2.new(1, -20, 0, 15), BackgroundTransparency = 1, Text = "Low Player Server", TextColor3 = CFG.Text, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left })
                    create("TextLabel", { Parent = btn, Position = UDim2.new(0, 10, 0, 22), Size = UDim2.new(1, -20, 0, 15), BackgroundTransparency = 1, Text = server.playing .. " / " .. server.maxPlayers .. " Players", TextColor3 = CFG.Accent, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left })
                    
                    btn.MouseButton1Click:Connect(function()
                        btn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
                        pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, server.id, LP) end)
                    end)
                end
            end
            
            if found == 0 then
                create("TextLabel", { Parent = content, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "No available servers found.", TextColor3 = Color3.fromRGB(255, 100, 100), Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left })
            end
        else
            create("TextLabel", { Parent = content, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "Failed to fetch servers.", TextColor3 = Color3.fromRGB(255, 100, 100), Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left })
        end
    end)
end

refreshBtn.MouseButton1Click:Connect(function()
    refreshBtn.Text = "Refreshing..."
    fetchServers()
    task.wait(1)
    refreshBtn.Text = "Refresh Servers"
end)

-- ============================================================
-- DRAG LOGIC (CLEAN & FIXED)
-- ============================================================
local dragMain, startMain, posMain
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragMain, startMain, posMain = true, input.Position, main.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragMain and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - startMain
        main.Position = UDim2.new(posMain.X.Scale, posMain.X.Offset + d.X, posMain.Y.Scale, posMain.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragMain = false
    end
end)

local dragIcon, startIcon, posIcon, iconMoved
icon.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragIcon, iconMoved, startIcon, posIcon = true, false, input.Position, icon.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragIcon and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - startIcon
        if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then iconMoved = true end
        icon.Position = UDim2.new(posIcon.X.Scale, posIcon.X.Offset + d.X, posIcon.Y.Scale, posIcon.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragIcon then
            dragIcon = false
            if not iconMoved then
                main.Visible = not main.Visible
                icon.Text = main.Visible and "X" or "AP"
            end
        end
    end
end)

fetchServers()