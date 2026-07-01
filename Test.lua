-- // Skizzy | FPS Flick | MarelHub Fixed v2
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local WS = game:GetService("Workspace")
local RS = game:GetService("RunService")
local Camera = WS.CurrentCamera

local YELLOW = Color3.fromRGB(255, 200, 0)
local DARK = Color3.fromRGB(13, 13, 13)
local MID = Color3.fromRGB(21, 21, 21)
local CARD = Color3.fromRGB(34, 34, 34)
local WHITE = Color3.fromRGB(255, 255, 255)
local RED = Color3.fromRGB(255, 60, 60)

local menuOpen = false
local animating = false

-- Settings
local SilentAim = false
local FOV = 200
local Aim360 = false
local ESP_Enabled = false
local ESP_Objects = {}
local AutoFire = false
local lastShot = 0
local shotDelay = 0.3
local Fly = false
local FlyGyro = nil
local FlyVel = nil
local Speed = false
local SpeedValue = 50
local InfJump = false
local SpinBot = false
local SpinSpeed = 10
local FOVCircle = false

-- Check visibility
local function IsVisible(target)
    if not target or not target.Character or not target.Character:FindFirstChild("Head") then return false end
    local cam = Camera
    local origin = cam.CFrame.Position
    local targetPos = target.Character.Head.Position
    local direction = (targetPos - origin).Unit * 500
    local ray = Ray.new(origin, direction)
    local hit = WS:FindPartOnRay(ray, LP.Character, false, true)
    if hit then
        return hit:IsDescendantOf(target.Character)
    end
    return false
end

-- Get closest
local function GetClosest()
    local nearest = nil
    local nearestDist = FOV
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") then
            if p.Character.Humanoid.Health > 0 then
                local headPos = p.Character.Head.Position
                if Aim360 then
                    local myPos = Camera.CFrame.Position
                    local dist = (Vector2.new(headPos.X, headPos.Z) - Vector2.new(myPos.X, myPos.Z)).Magnitude
                    if dist < nearestDist and IsVisible(p) then
                        nearest = p; nearestDist = dist
                    end
                else
                    local sp, on = Camera:WorldToViewportPoint(headPos)
                    if on then
                        local dist = (Vector2.new(sp.X, sp.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                        if dist < nearestDist and IsVisible(p) then
                            nearest = p; nearestDist = dist
                        end
                    end
                end
            end
        end
    end
    return nearest
end

-- ESP
local function UpdateESP()
    -- Удаляем ESP у мёртвых и у тех кто вышел
    for p, obj in pairs(ESP_Objects) do
        if not p.Character or not p.Character:FindFirstChild("Head") or not p.Character:FindFirstChild("Humanoid") or p.Character.Humanoid.Health <= 0 then
            pcall(function() obj.hl:Destroy() end)
            pcall(function() obj.bb:Destroy() end)
            ESP_Objects[p] = nil
        end
    end
    
    if not ESP_Enabled then
        for p, obj in pairs(ESP_Objects) do
            pcall(function() obj.hl:Destroy() end)
            pcall(function() obj.bb:Destroy() end)
        end
        ESP_Objects = {}
        return
    end
    
    -- Добавляем ESP живым
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") then
            if p.Character.Humanoid.Health > 0 then
                if not ESP_Objects[p] then
                    pcall(function()
                        local hl = Instance.new("Highlight", p.Character)
                        hl.FillTransparency = 0.5
                        hl.OutlineColor = YELLOW
                        hl.FillColor = YELLOW
                        hl.Name = "SkizzyESP"
                        
                        local bb = Instance.new("BillboardGui", p.Character.Head)
                        bb.Size = UDim2.new(0, 200, 0, 25)
                        bb.StudsOffset = Vector3.new(0, 3, 0)
                        bb.AlwaysOnTop = true
                        
                        local lbl = Instance.new("TextLabel", bb)
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.Text = p.Name .. " " .. math.floor(p.Character.Humanoid.Health)
                        lbl.TextColor3 = WHITE
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 11
                        
                        ESP_Objects[p] = {hl = hl, bb = bb}
                    end)
                else
                    -- Обновляем здоровье
                    pcall(function()
                        ESP_Objects[p].bb.TextLabel.Text = p.Name .. " " .. math.floor(p.Character.Humanoid.Health)
                    end)
                end
            end
        end
    end
end

-- ===== GUI v7 =====
local gui = Instance.new("ScreenGui")
gui.Name = "Skizzy"
gui.Parent = game:GetService("CoreGui")
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

-- Icon
local icon = Instance.new("TextButton")
icon.Size = UDim2.new(0, 120, 0, 40)
icon.Position = UDim2.new(0.5, -60, 0, 10)
icon.BackgroundColor3 = DARK
icon.BorderSizePixel = 0
icon.Text = ""
icon.AutoButtonColor = false
icon.Parent = gui
Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 8)
local iconStroke = Instance.new("UIStroke", icon)
iconStroke.Color = YELLOW; iconStroke.Thickness = 1.5

local iconLogo = Instance.new("TextLabel", icon)
iconLogo.Size = UDim2.new(0, 20, 1, 0); iconLogo.Position = UDim2.new(0, 10, 0, 0)
iconLogo.BackgroundTransparency = 1; iconLogo.Text = "⚡"
iconLogo.TextColor3 = YELLOW; iconLogo.Font = Enum.Font.GothamBold; iconLogo.TextSize = 16
iconLogo.TextXAlignment = Enum.TextXAlignment.Left

local iconText = Instance.new("TextLabel", icon)
iconText.Size = UDim2.new(0, 70, 1, 0); iconText.Position = UDim2.new(0, 32, 0, 0)
iconText.BackgroundTransparency = 1; iconText.Text = "SKIZZY"
iconText.TextColor3 = WHITE; iconText.Font = Enum.Font.GothamBold; iconText.TextSize = 12
iconText.TextXAlignment = Enum.TextXAlignment.Left

-- Menu
local menu = Instance.new("Frame")
menu.Size = UDim2.new(0, 0, 0, 0)
menu.Position = UDim2.new(0.5, -150, 0, 10)
menu.BackgroundColor3 = DARK
menu.BorderSizePixel = 0
menu.ClipsDescendants = true
menu.Visible = false
menu.Parent = gui
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 8)
local menuStroke = Instance.new("UIStroke", menu)
menuStroke.Color = YELLOW; menuStroke.Thickness = 1.5

-- TopBar
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = MID
topBar.BorderSizePixel = 0
topBar.Parent = menu
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 8)

local topLogo = Instance.new("TextLabel", topBar)
topLogo.Size = UDim2.new(0, 20, 1, 0); topLogo.Position = UDim2.new(0, 10, 0, 0)
topLogo.BackgroundTransparency = 1; topLogo.Text = "⚡"
topLogo.TextColor3 = YELLOW; topLogo.Font = Enum.Font.GothamBold; topLogo.TextSize = 16
topLogo.TextXAlignment = Enum.TextXAlignment.Left

local topTitle = Instance.new("TextLabel", topBar)
topTitle.Size = UDim2.new(0, 100, 1, 0); topTitle.Position = UDim2.new(0, 32, 0, 0)
topTitle.BackgroundTransparency = 1; topTitle.Text = "SKIZZY | FPS"
topTitle.TextColor3 = WHITE; topTitle.Font = Enum.Font.GothamBold; topTitle.TextSize = 10
topTitle.TextXAlignment = Enum.TextXAlignment.Left

-- Tabs
local tabsScroll = Instance.new("ScrollingFrame")
tabsScroll.Size = UDim2.new(0, 190, 1, 0)
tabsScroll.Position = UDim2.new(0, 100, 0, 0)
tabsScroll.BackgroundColor3 = MID
tabsScroll.BorderSizePixel = 0
tabsScroll.ScrollBarThickness = 0
tabsScroll.ScrollingDirection = Enum.ScrollingDirection.X
tabsScroll.CanvasSize = UDim2.new(0, 250, 0, 0)
tabsScroll.Parent = topBar

local tabs = {}
local tabContents = {}
local tabNames = {"Aim", "ESP", "Move", "More"}
local tabW = 55

-- UI Helpers
local function Toggle(parent, text, posY, default, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -20, 0, 28); frame.Position = UDim2.new(0, 10, 0, posY)
    frame.BackgroundColor3 = default and YELLOW or CARD; frame.BorderSizePixel = 0
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0, 200, 1, 0); label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1; label.Text = text
    label.TextColor3 = default and DARK or WHITE; label.Font = Enum.Font.Gotham; label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    local state = default
    frame.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            state = not state
            frame.BackgroundColor3 = state and YELLOW or CARD
            label.TextColor3 = state and DARK or WHITE
            callback(state)
        end
    end)
end

local function Slider(parent, text, posY, min, max, default, callback)
    local sf = Instance.new("Frame", parent)
    sf.Size = UDim2.new(1, -20, 0, 45); sf.Position = UDim2.new(0, 10, 0, posY)
    sf.BackgroundColor3 = CARD; sf.BorderSizePixel = 0
    Instance.new("UICorner", sf).CornerRadius = UDim.new(0, 6)
    local label = Instance.new("TextLabel", sf)
    label.Size = UDim2.new(1, 0, 0, 16); label.Position = UDim2.new(0, 8, 0, 3)
    label.BackgroundTransparency = 1; label.Text = text .. ": " .. default
    label.TextColor3 = WHITE; label.Font = Enum.Font.Gotham; label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    local bar = Instance.new("Frame", sf)
    bar.Size = UDim2.new(1, -16, 0, 5); bar.Position = UDim2.new(0, 8, 0, 26)
    bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60); bar.BorderSizePixel = 0
    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
    fill.BackgroundColor3 = YELLOW; fill.BorderSizePixel = 0
    local knob = Instance.new("Frame", bar)
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new((default-min)/(max-min), -7, 0.5, -7)
    knob.BackgroundColor3 = WHITE; knob.BorderSizePixel = 0
    local dragging = false
    knob.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = true end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local pct = math.clamp((inp.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + (max-min) * pct)
            fill.Size = UDim2.new(pct, 0, 1, 0)
            knob.Position = UDim2.new(pct, -7, 0.5, -7)
            label.Text = text .. ": " .. val
            callback(val)
        end
    end)
end

local function Label(parent, text, posY)
    local lbl = Instance.new("TextLabel", parent)
    lbl.Size = UDim2.new(1, -20, 0, 22); lbl.Position = UDim2.new(0, 10, 0, posY)
    lbl.BackgroundTransparency = 1; lbl.Text = text
    lbl.TextColor3 = YELLOW; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Center
end

-- Tab Contents
local function AimTab(scroll)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 280)
    Label(scroll, "🎯 Aim", 5)
    Toggle(scroll, "Silent Aim", 32, false, function(s) SilentAim = s end)
    Slider(scroll, "FOV", 62, 50, 500, 200, function(v) FOV = v end)
    Toggle(scroll, "Aim 360", 110, false, function(s) Aim360 = s end)
    Toggle(scroll, "Auto Fire", 140, false, function(s) AutoFire = s end)
    Toggle(scroll, "FOV Circle", 170, false, function(s) FOVCircle = s end)
end

local function ESPTab(scroll)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 100)
    Label(scroll, "👁 ESP", 5)
    Toggle(scroll, "Player ESP", 32, false, function(s) ESP_Enabled = s end)
end

local function MoveTab(scroll)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 280)
    Label(scroll, "🚀 Move", 5)
    Toggle(scroll, "Fly", 32, false, function(s)
        Fly = s
        local char = LP.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChild("Humanoid")
        if not hrp or not hum then return end
        if s then
            FlyGyro = Instance.new("BodyGyro", hrp)
            FlyGyro.P = 9e4; FlyGyro.MaxTorque = Vector3.new(9e9,9e9,9e9); FlyGyro.CFrame = hrp.CFrame
            FlyVel = Instance.new("BodyVelocity", hrp)
            FlyVel.MaxForce = Vector3.new(9e9,9e9,9e9)
            hum.PlatformStand = true
        else
            if FlyGyro then FlyGyro:Destroy() end
            if FlyVel then FlyVel:Destroy() end
            hum.PlatformStand = false
        end
    end)
    Toggle(scroll, "Speed", 62, false, function(s)
        Speed = s
        if LP.Character and LP.Character:FindFirstChild("Humanoid") then
            LP.Character.Humanoid.WalkSpeed = s and SpeedValue or 16
        end
    end)
    Slider(scroll, "Speed Val", 92, 16, 200, 50, function(v)
        SpeedValue = v
        if Speed and LP.Character and LP.Character:FindFirstChild("Humanoid") then
            LP.Character.Humanoid.WalkSpeed = v
        end
    end)
    Toggle(scroll, "Inf Jump", 140, false, function(s) InfJump = s end)
    Toggle(scroll, "SpinBot", 170, false, function(s) SpinBot = s end)
    Slider(scroll, "Spin Speed", 200, 1, 50, 10, function(v) SpinSpeed = v end)
end

local function MoreTab(scroll)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 80)
    Label(scroll, "🔧 More", 5)
    Toggle(scroll, "Destroy GUI", 32, false, function(s) if s then gui:Destroy() end end)
end

local contentCreators = {AimTab, ESPTab, MoveTab, MoreTab}

-- Create Tabs
for i, name in ipairs(tabNames) do
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(0, tabW, 1, 0)
    tab.Position = UDim2.new(0, (i-1)*tabW, 0, 0)
    tab.BackgroundColor3 = MID; tab.BorderSizePixel = 0; tab.Text = name
    tab.TextColor3 = i == 1 and YELLOW or Color3.fromRGB(150, 150, 150)
    tab.Font = Enum.Font.GothamBold; tab.TextSize = 10; tab.AutoButtonColor = false
    tab.Parent = tabsScroll
    
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 0, 200); scroll.Position = UDim2.new(0, 0, 0, 40)
    scroll.BackgroundColor3 = Color3.fromRGB(22, 22, 22); scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3; scroll.ScrollBarImageColor3 = YELLOW
    scroll.CanvasSize = UDim2.new(0, 0, 0, 500); scroll.Visible = (i == 1)
    scroll.Parent = menu
    
    contentCreators[i](scroll)
    table.insert(tabContents, scroll)
    
    tab.MouseButton1Click:Connect(function()
        for _, t in ipairs(tabs) do t.TextColor3 = Color3.fromRGB(150, 150, 150) end
        for _, c in ipairs(tabContents) do c.Visible = false end
        tab.TextColor3 = YELLOW; scroll.Visible = true
    end)
    table.insert(tabs, tab)
end

-- Minimize
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 22, 0, 22); minBtn.Position = UDim2.new(1, -30, 0, 9)
minBtn.BackgroundColor3 = CARD; minBtn.BorderSizePixel = 0; minBtn.Text = "–"
minBtn.TextColor3 = WHITE; minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 14
minBtn.AutoButtonColor = false; minBtn.Parent = topBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 4)
minBtn.MouseButton1Click:Connect(function() closeMenu() end)

-- FOV Circle
local fovFrame = Instance.new("Frame")
fovFrame.Size = UDim2.new(0, 10, 0, 10); fovFrame.Position = UDim2.new(0.5, -5, 0.5, -5)
fovFrame.BackgroundTransparency = 1; fovFrame.ZIndex = 50; fovFrame.Parent = gui
Instance.new("UIStroke", fovFrame).Color = YELLOW
Instance.new("UIStroke", fovFrame).Thickness = 1

-- Animations
function openMenu()
    if animating or menuOpen then return end
    animating = true; menuOpen = true
    icon.Visible = false; menu.Visible = true
    menu.Size = UDim2.new(0, 300, 0, 0)
    TS:Create(menu, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 300, 0, 240)}):Play()
    task.wait(0.4); animating = false
end
function closeMenu()
    if animating or not menuOpen then return end
    animating = true; menuOpen = false
    TS:Create(menu, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 300, 0, 0)}):Play()
    task.wait(0.3); menu.Visible = false; icon.Visible = true
    animating = false
end
icon.MouseButton1Click:Connect(openMenu)

-- ===== LOOPS =====
RS.RenderStepped:Connect(function()
    UpdateESP()
    
    if SilentAim then
        local target = GetClosest()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end
    
    if SpinBot and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        LP.Character.HumanoidRootPart.CFrame = LP.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(SpinSpeed), 0)
    end
    
    fovFrame.Visible = FOVCircle and SilentAim
    fovFrame.Size = UDim2.new(0, FOV*2, 0, FOV*2)
    fovFrame.Position = UDim2.new(0.5, -FOV, 0.5, -FOV)
end)

RS.Heartbeat:Connect(function()
    if AutoFire then
        local now = tick()
        if now - lastShot > shotDelay then
            local target = GetClosest()
            if target then
                lastShot = now
                pcall(function() mouse1click() end)
            end
        end
    end
    
    if InfJump and LP.Character and LP.Character:FindFirstChild("Humanoid") then
        LP.Character.Humanoid.JumpPower = 100
        LP.Character.Humanoid.Jump = true
    end
end)

-- Fly Input
UIS.InputBegan:Connect(function(inp, gpe)
    if gpe or not Fly or not LP.Character then return end
    local vel = Vector3.new(0,0,0)
    local look = LP.Character.HumanoidRootPart.CFrame.LookVector
    if inp.KeyCode == Enum.KeyCode.W then vel = look * 50
    elseif inp.KeyCode == Enum.KeyCode.S then vel = -look * 50
    elseif inp.KeyCode == Enum.KeyCode.Space then vel = Vector3.new(0, 50, 0)
    elseif inp.KeyCode == Enum.KeyCode.LeftShift then vel = Vector3.new(0, -50, 0) end
    if FlyVel then FlyVel.Velocity = vel end
end)

-- Pulsation
coroutine.wrap(function()
    while iconStroke do
        for i = 1.5, 2.5, 0.1 do iconStroke.Thickness = i; task.wait(0.03) end
        for i = 2.5, 1.5, -0.1 do iconStroke.Thickness = i; task.wait(0.03) end
    end
end)()
