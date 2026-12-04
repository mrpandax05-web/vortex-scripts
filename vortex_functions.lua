local P = game:GetService("Players")
local U = game:GetService("UserInputService")
local R = game:GetService("RunService")
local p = P.LocalPlayer
local pg = p:WaitForChild("PlayerGui")

local j, f, fs, fc, lv = false, false, 50, nil, nil
local autoRespawn = false
local flingConn, targetPlayer = nil, nil
local speedEnabled, targetSpeed, speedThread = false, 16, nil
local flyY = 0
local isFlinging = false

-- Переменные для нового Инф-джампа (Eclipse style)
local holdingJump = false
local holdingShift = false
local jumpPower = 50
local sprintSpeed = 40

local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxassetid://12221967" 
clickSound.Volume = 1
clickSound.Parent = pg

local g = Instance.new("ScreenGui")
g.Name = "VortexAI"
g.ResetOnSpawn = false
g.IgnoreGuiInset = true
g.Parent = pg

-- ================= КНОПКИ ПОЛЕТА (ТЕЛЕФОН) =================
local flyUpBtn = Instance.new("TextButton")
flyUpBtn.Size = UDim2.new(0, 50, 0, 50)
flyUpBtn.Position = UDim2.new(1, -120, 1, -150)
flyUpBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
flyUpBtn.BackgroundTransparency = 0.5
flyUpBtn.Text = "↑"
flyUpBtn.TextColor3 = Color3.new(1,1,1)
flyUpBtn.TextScaled = true
flyUpBtn.Visible = false
flyUpBtn.Parent = g
local cUp = Instance.new("UICorner"); cUp.CornerRadius = UDim.new(0, 10); cUp.Parent = flyUpBtn

local flyDownBtn = Instance.new("TextButton")
flyDownBtn.Size = UDim2.new(0, 50, 0, 50)
flyDownBtn.Position = UDim2.new(1, -120, 1, -90)
flyDownBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
flyDownBtn.BackgroundTransparency = 0.5
flyDownBtn.Text = "↓"
flyDownBtn.TextColor3 = Color3.new(1,1,1)
flyDownBtn.TextScaled = true
flyDownBtn.Visible = false
flyDownBtn.Parent = g
local cDown = Instance.new("UICorner"); cDown.CornerRadius = UDim.new(0, 10); cDown.Parent = flyDownBtn

flyUpBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then flyY = 1 end
end)
flyUpBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then flyY = 0 end
end)
flyDownBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then flyY = -1 end
end)
flyDownBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then flyY = 0 end
end)

-- ================= ГЛАВНОЕ МЕНЮ =================
local m = Instance.new("Frame")
m.Size = UDim2.new(0, 550, 0, 350) -- Чуть увеличил высоту для новых кнопок
m.Position = UDim2.new(0.5, 0, 0.5, 0)
m.AnchorPoint = Vector2.new(0.5, 0.5)
m.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
m.BackgroundTransparency = 0.2
m.Active = true
m.Parent = g
local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 15); c2.Parent = m

local uiScale = Instance.new("UIScale")
uiScale.Scale = 0.6
uiScale.Parent = m

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
topBar.BackgroundTransparency = 0.2
topBar.Parent = m
local cTop = Instance.new("UICorner"); cTop.CornerRadius = UDim.new(0, 15); cTop.Parent = topBar

local dragToggle, dragStart, startPos, dragInput = nil, nil, nil, nil
local function updateInput(input)
    local delta = input.Position - dragStart
    m.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

topBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragToggle = true
        dragStart = input.Position
        startPos = m.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragToggle = false end
        end)
    end
end)
topBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
U.InputChanged:Connect(function(input)
    if input == dragInput and dragToggle then updateInput(input) end
end)

local t = Instance.new("TextLabel")
t.Size = UDim2.new(1, -100, 1, 0)
t.Position = UDim2.new(0, 20, 0, 0)
t.BackgroundTransparency = 1
t.Text = "VORTEX AI"
t.TextColor3 = Color3.fromRGB(150, 200, 255)
t.TextScaled = true
t.TextXAlignment = Enum.TextXAlignment.Left
t.Font = Enum.Font.GothamBold
t.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 30, 0, 30)
minBtn.Position = UDim2.new(1, -75, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 50)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.TextScaled = true
minBtn.Parent = topBar
local cMin = Instance.new("UICorner"); cMin.CornerRadius = UDim.new(0, 8); cMin.Parent = minBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -40, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.TextScaled = true
closeBtn.Parent = topBar
local cClose = Instance.new("UICorner"); cClose.CornerRadius = UDim.new(0, 8); cClose.Parent = closeBtn

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, 0, 1, -40)
scroll.Position = UDim2.new(0, 0, 0, 40)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = Color3.fromRGB(150, 200, 255)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = m

local function B(text, y, callback, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(.9, 0, 0, 30)
    b.Position = UDim2.new(.05, 0, 0, y)
    b.BackgroundColor3 = color or Color3.fromRGB(60,60,60)
    b.BackgroundTransparency = 0.4
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = text
    b.TextScaled = true
    b.Parent = scroll
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = b
    
    b.MouseButton1Click:Connect(function()
        clickSound:Play()
        local success, err = pcall(function() callback(b) end)
        if not success then warn("Ошибка: " .. tostring(err)) end
    end)
    return b
end

local y = 10

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(.9, 0, 0, 30)
speedBox.Position = UDim2.new(.05, 0, 0, y)
speedBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
speedBox.BackgroundTransparency = 0.4
speedBox.TextColor3 = Color3.new(1,1,1)
speedBox.Text = "16"
speedBox.Parent = scroll
local c4 = Instance.new("UICorner"); c4.CornerRadius = UDim.new(0, 8); c4.Parent = speedBox
y += 35

B("Скорость: OFF", y, function(btn)
    speedEnabled = not speedEnabled
    if speedEnabled then
        targetSpeed = tonumber(speedBox.Text) or 16
        btn.Text = "Скорость: ON (" .. targetSpeed .. ")"
        btn.BackgroundColor3 = Color3.fromRGB(30,150,30)
        speedThread = task.spawn(function()
            while speedEnabled do
                local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                if h and not holdingShift then h.WalkSpeed = targetSpeed end
                task.wait()
            end
        end)
    else
        btn.Text = "Скорость: OFF"
        btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
        if speedThread then task.cancel(speedThread) speedThread = nil end
        local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = 16 end
    end
end)
y += 35

-- ================= НОВЫЙ ИНФ-ДЖАМП (ECLIPSE STYLE) =================
B("Инф-джамп (Eclipse): OFF", y, function(btn)
    j = not j
    btn.Text = j and "Инф-джамп (Eclipse): ON" or "Инф-джамп (Eclipse): OFF"
    btn.BackgroundColor3 = j and Color3.fromRGB(30,150,30) or Color3.fromRGB(60,60,60)
end)
y += 35

U.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Space then
        holdingJump = true
        task.spawn(function()
            while holdingJump and j do
                local char = p.Character
                if char then
                    local humanoid = char:FindFirstChildOfClass("Humanoid")
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if humanoid and root then
                        local state = humanoid:GetState()
                        if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall then
                            local currentVel = root.Velocity
                            root.Velocity = Vector3.new(currentVel.X, jumpPower, currentVel.Z)
                        end
                    end
                end
                task.wait()
            end
        end)
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
        holdingShift = true
        local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = sprintSpeed end
    end
end)

U.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Space then
        holdingJump = false
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
        holdingShift = false
        local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = speedEnabled and targetSpeed or 16 end
    end
end)

-- Поддержка мобилок для Инф-джампа
U.JumpRequest:Connect(function()
    if j and p.Character then
        local root = p.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local currentVel = root.Velocity
            root.Velocity = Vector3.new(currentVel.X, jumpPower, currentVel.Z)
        end
    end
end)

y += 5

B("Полёт: OFF", y, function(btn)
    f = not f
    btn.Text = f and "Полёт: ON" or "Полёт: OFF"
    btn.BackgroundColor3 = f and Color3.fromRGB(30,150,30) or Color3.fromRGB(60,60,60)
    
    local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if not r or not h then return end
    
    if f then
        h.WalkSpeed = 0
        h.JumpPower = 0
        flyUpBtn.Visible = true
        flyDownBtn.Visible = true
        
        lv = Instance.new("LinearVelocity")
        lv.MaxForce = math.huge
        lv.VectorVelocity = Vector3.zero
        lv.Parent = r
        local att = Instance.new("Attachment", r)
        lv.Attachment0 = att
        
        fc = R.Heartbeat:Connect(function()
            if not f or not lv or not r.Parent then return end
            local d = h.MoveDirection
            if U:IsKeyDown(Enum.KeyCode.Space) then d += Vector3.new(0,1,0) end
            if U:IsKeyDown(Enum.KeyCode.LeftControl) then d -= Vector3.new(0,1,0) end
            if flyY > 0 then d += Vector3.new(0,1,0) end
            if flyY < 0 then d -= Vector3.new(0,1,0) end
            
            if d.Magnitude > 0 then
                lv.VectorVelocity = d.Unit * fs
            else
                lv.VectorVelocity = Vector3.zero
            end
        end)
    else
        if fc then fc:Disconnect() fc = nil end
        if lv then lv:Destroy() lv = nil end
        h.WalkSpeed = 16
        h.JumpPower = 50
        flyUpBtn.Visible = false
        flyDownBtn.Visible = false
    end
end)
y += 35

B("Телепорт в VOID", y, function()
    local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if r then r.CFrame = CFrame.new(Vector3.new(0,-500,0)) end
end)
y += 35

B("Телепорт в ЦЕНТР", y, function()
    local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if not r then return end
    local mapCenter = Vector3.new(0, 100, 0)
    for _, v in pairs(game.Workspace:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("arena") or v.Name:lower():find("baseplate") or v.Name:lower():find("spawnlocation")) then
            mapCenter = v.Position + Vector3.new(0, 5, 0)
            break
        end
    end
    r.CFrame = CFrame.new(mapCenter)
end)
y += 35

task.spawn(function()
    p.CharacterAdded:Connect(function(char)
        if autoRespawn then
            local hum = char:WaitForChild("Humanoid")
            hum.Died:Wait()
            task.wait(0.5)
            p:LoadCharacter()
        end
    end)
end)
B("Авто-респавн: OFF", y, function(btn)
    autoRespawn = not autoRespawn
    btn.Text = autoRespawn and "Авто-респавн: ON" or "Авто-респавн: OFF"
    btn.BackgroundColor3 = autoRespawn and Color3.fromRGB(30,150,30) or Color3.fromRGB(60,60,60)
end)
y += 35

local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(.9, 0, 0, 30)
targetLabel.Position = UDim2.new(.05, 0, 0, y)
targetLabel.BackgroundColor3 = Color3.fromRGB(40,40,40)
targetLabel.BackgroundTransparency = 0.4
targetLabel.TextColor3 = Color3.new(1,1,1)
targetLabel.Text = "Цель: не выбрана"
targetLabel.TextScaled = true
targetLabel.Parent = scroll
local c5 = Instance.new("UICorner"); c5.CornerRadius = UDim.new(0, 8); c5.Parent = targetLabel
y += 35

B("Выбрать игрока", y, function()
    local listGui = Instance.new("Frame")
    listGui.Size = UDim2.new(0, 300, 0, 350)
    listGui.Position = UDim2.new(0.5, -150, 0.5, -175)
    listGui.BackgroundColor3 = Color3.fromRGB(30,30,30)
    listGui.BackgroundTransparency = 0.2
    listGui.Parent = g
    local cList = Instance.new("UICorner"); cList.CornerRadius = UDim.new(0, 15); cList.Parent = listGui
    
    local listTitle = Instance.new("TextLabel")
    listTitle.Size = UDim2.new(1, 0, 0, 40)
    listTitle.BackgroundColor3 = Color3.fromRGB(50,50,50)
    listTitle.Text = "Игроки"
    listTitle.TextColor3 = Color3.new(1,1,1)
    listTitle.TextScaled = true
    listTitle.Parent = listGui
    local cTitle = Instance.new("UICorner"); cTitle.CornerRadius = UDim.new(0, 15); cTitle.Parent = listTitle
    
    local
