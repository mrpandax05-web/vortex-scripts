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

-- Переменные для Инф-джампа (Eclipse style)
local holdingJump = false
local jumpPower = 50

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
m.Size = UDim2.new(0, 550, 0, 350) 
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
                if h then h.WalkSpeed = targetSpeed end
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

-- ================= ИНФ-ДЖАМП (ECLIPSE STYLE) =================
B("Инф-джамп (Eclipse): OFF", y, function(btn)
    j = not j
    btn.Text = j and "Инф-джамп (Eclipse): ON" or "Инф-джамп (Eclipse): OFF"
    btn.BackgroundColor3 = j and Color3.fromRGB(30,150,30) or Color3.fromRGB(60,60,60)
end)
y += 35

-- Обработка зажатия Пробела (ПК)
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
    end
end)

U.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Space then
        holdingJump = false
    end
end)

-- Поддержка мобилок (каждый тап дает импульс вверх)
U.JumpRequest:Connect(function()
    if j and p.Character then
        local root = p.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local currentVel = root.Velocity
            root.Velocity = Vector3.new(currentVel.X, jumpPower, currentVel.Z)
        end
    end
end)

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
    
    local scrollList = Instance.new("ScrollingFrame")
    scrollList.Size = UDim2.new(1, 0, 0.85, -40)
    scrollList.Position = UDim2.new(0, 0, 0, 40)
    scrollList.BackgroundTransparency = 1
    scrollList.ScrollBarThickness = 5
    scrollList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollList.Parent = listGui
    
    local yPos = 5
    for _, plr in ipairs(P:GetPlayers()) do
        if plr ~= p then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0.9, 0, 0, 30)
            btn.Position = UDim2.new(0.05, 0, 0, yPos)
            btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
            btn.BackgroundTransparency = 0.4
            btn.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
            btn.TextColor3 = Color3.new(1,1,1)
            btn.TextScaled = true
            btn.Parent = scrollList
            local cBtn = Instance.new("UICorner"); cBtn.CornerRadius = UDim.new(0, 8); cBtn.Parent = btn
            
            btn.MouseButton1Click:Connect(function()
                targetPlayer = plr
                targetLabel.Text = "Цель: " .. plr.DisplayName
                listGui:Destroy()
            end)
            yPos += 35
        end
    end
    
    local closeBtnList = Instance.new("TextButton")
    closeBtnList.Size = UDim2.new(0.3, 0, 0, 30)
    closeBtnList.Position = UDim2.new(0.35, 0, 1, -35)
    closeBtnList.BackgroundColor3 = Color3.fromRGB(150,40,40)
    closeBtnList.Text = "Закрыть"
    closeBtnList.TextColor3 = Color3.new(1,1,1)
    closeBtnList.Parent = listGui
    local cCloseList = Instance.new("UICorner"); cCloseList.CornerRadius = UDim.new(0, 8); cCloseList.Parent = closeBtnList
    closeBtnList.MouseButton1Click:Connect(function() listGui:Destroy() end)
end)
y += 35

-- ================= НОВЫЙ РАБОЧИЙ ФЛИНГ (SkidFling) =================
B("Флинг: OFF", y, function(btn)
    if isFlinging then
        isFlinging = false
        btn.Text = "Флинг: OFF"
        btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
        return
    end
    
    if not targetPlayer or not targetPlayer.Character then
        btn.Text = "Цель мертва!"
        task.wait(1.5)
        btn.Text = "Флинг: OFF"
        return
    end
    
    btn.Text = "Флинг: ON (" .. targetPlayer.DisplayName .. ")"
    btn.BackgroundColor3 = Color3.fromRGB(150,30,30)
    isFlinging = true
    
    -- Запускаем логику SkidFling в отдельном потоке
    task.spawn(function()
        local Character = p.Character
        local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
        local RootPart = Humanoid and Humanoid.RootPart
        local TCharacter = targetPlayer.Character
        if not TCharacter then isFlinging = false return end
        
        local THumanoid = TCharacter:FindFirstChildOfClass("Humanoid")
        local TRootPart = THumanoid and THumanoid.RootPart
        local THead = TCharacter:FindFirstChild("Head")
        local Accessory = TCharacter:FindFirstChildOfClass("Accessory")
        local Handle = Accessory and Accessory:FindFirstChild("Handle")
        
        if Character and Humanoid and RootPart then
            if RootPart.Velocity.Magnitude < 50 then
                getgenv().OldPos = RootPart.CFrame
            end
            
            if not TCharacter:FindFirstChildWhichIsA("BasePart") then 
                isFlinging = false 
                return 
            end
            
            local FPos = function(BasePart, Pos, Ang)
                RootPart.CFrame = CFrame.new(BasePart.Position) * Pos * Ang
                Character:SetPrimaryPartCFrame(CFrame.new(BasePart.Position) * Pos * Ang)
                RootPart.Velocity = Vector3.new(9e7, 9e7 * 10, 9e7)
                RootPart.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
            end
            
            local SFBasePart = function(BasePart)
                local TimeToWait = 1.5
                local Time = tick()
                local Angle = 0
                repeat
                    if RootPart and THumanoid then
                        Angle = Angle + 100
                        FPos(BasePart, CFrame.new(0, 1.5, 0), CFrame.Angles(math.rad(Angle), 0, 0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(Angle), 0, 0))
                        task.wait()
                    end
                until Time + TimeToWait < tick() or not isFlinging
            end
            
            -- Отключаем смерть от падения
            local oldDestroyHeight = workspace.FallenPartsDestroyHeight
            workspace.FallenPartsDestroyHeight = 0/0
            
            local BV = Instance.new("BodyVelocity")
            BV.Parent = RootPart
            BV.Velocity = Vector3.new(0, 0, 0)
            BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            
            if TRootPart then
                SFBasePart(TRootPart)
            elseif THead then
                SFBasePart(THead)
            elseif Handle then
                SFBasePart(Handle)
            end
            
            BV:Destroy()
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
            
            -- Возвращаем на место, чтобы ты не умер
            if getgenv().OldPos then
                for i = 1, 10 do
                    RootPart.CFrame = getgenv().OldPos * CFrame.new(0, .5, 0)
                    Character:SetPrimaryPartCFrame(getgenv().OldPos * CFrame.new(0, .5, 0))
                    Humanoid:ChangeState("GettingUp")
                    for _, part in pairs(Character:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.Velocity, part.RotVelocity = Vector3.new(), Vector3.new()
                        end
                    end
                    task.wait()
                end
            end
            
            workspace.FallenPartsDestroyHeight = oldDestroyHeight
        end
        
        isFlinging = false
        btn.Text = "Флинг: OFF"
        btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
    end)
end, Color3.fromRGB(120,40,40))
y += 45

-- ================= ПОЛЗУНКИ РАЗМЕРА =================
local plusBtn = B("Размер: +", y, function() end)
plusBtn.MouseButton1Down:Connect(function()
    uiScale.Scale = math.clamp(uiScale.Scale + 0.1, 0.3, 1.2)
end)
y += 35

local minusBtn = B("Размер: -", y, function() end)
minusBtn.MouseButton1Down:Connect(function()
    uiScale.Scale = math.clamp(uiScale.Scale - 0.1, 0.3, 1.2)
end)
y += 45

-- ================= КНОПКА "V" =================
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 50, 0, 50)
openBtn.Position = UDim2.new(0, 20, 0, 20)
openBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
openBtn.BackgroundTransparency = 0.2
openBtn.Text = "V"
openBtn.TextColor3 = Color3.fromRGB(150, 200, 255)
openBtn.TextScaled = true
openBtn.Font = Enum.Font.GothamBold
openBtn.Visible = false
openBtn.Parent = g
local cOpen = Instance.new("UICorner"); cOpen.CornerRadius = UDim.new(1, 0); cOpen.Parent = openBtn

local dragStartBtn, startPosBtn, draggingBtn = nil, nil, false
openBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingBtn = true; dragStartBtn = input.Position; startPosBtn = openBtn.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then draggingBtn = false end end)
    end
end)
U.InputChanged:Connect(function(input)
    if draggingBtn and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStartBtn
        local screenSize = workspace.CurrentCamera.ViewportSize
        local newX = math.clamp(startPosBtn.X.Offset + delta.X, 0, screenSize.X - 50)
        local newY = math.clamp(startPosBtn.Y.Offset + delta.Y, 0, screenSize.Y - 50)
        openBtn.Position = UDim2.new(0, newX, 0, newY)
    end
end)

minBtn.MouseButton1Click:Connect(function()
    clickSound:Play()
    m.Visible = false
    openBtn.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    clickSound:Play()
    g:Destroy()
end)

openBtn.MouseButton1Click:Connect(function()
    clickSound:Play()
    m.Visible = true
    openBtn.Visible = false
end)
