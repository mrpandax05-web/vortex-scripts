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
m.Size = UDim2.new(0, 550, 0, 320)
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

-- Верхняя панель (ЗА НЕЁ МОЖНО ТАСКАТЬ)
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
topBar.BackgroundTransparency = 0.2
topBar.Parent = m
local cTop = Instance.new("UICorner"); cTop.CornerRadius = UDim.new(0, 15); cTop.Parent = topBar

-- Логика перетаскивания меню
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

B("Инф-джамп: OFF", y, function(btn)
    j = not j
    btn.Text = j and "Инф-джамп: ON" or "Инф-джамп: OFF"
    btn.BackgroundColor3 = j and Color3.fromRGB(30,150,30) or Color3.fromRGB(60,60,60)
end)
y += 35

U.JumpRequest:Connect(function()
    if j and p.Character then
        local h = p.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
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

-- ================= INFINITE POWER (БЕСКОНЕЧНАЯ СИЛА) =================
B("Infinite Power: OFF", y, function(btn)
    if btn.Text == "Infinite Power: OFF" then
        btn.Text = "Infinite Power: ON"
        btn.BackgroundColor3 = Color3.fromRGB(30,150,30)
        -- Устанавливаем атрибут Power в бесконечность (если он есть в игре)
        local char = p.Character
        if char then
            local powerAttr = char:GetAttribute("Power")
            if powerAttr ~= nil then
                char:SetAttribute("Power", math.huge)
            else
                -- Если атрибута нет, пробуем найти через Humanoid или другие места
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:SetAttribute("Power", math.huge)
                end
            end
        end
    else
        btn.Text = "Infinite Power: OFF"
        btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
        -- Возвращаем нормальное значение (если возможно)
        local char = p.Character
        if char then
            local powerAttr = char:GetAttribute("Power")
            if powerAttr ~= nil then
                char:SetAttribute("Power", 0)
            else
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:SetAttribute("Power", 0)
                end
            end
        end
    end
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

-- ================= ИСПРАВЛЕННЫЙ РАБОЧИЙ ФЛИНГ =================
B("Флинг: OFF", y, function(btn)
    if isFlinging then
        isFlinging = false
        if flingConn then flingConn:Disconnect() flingConn = nil end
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
    
    task.spawn(function()
        local myChar = p.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        local targetChar = targetPlayer.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        
        if not (myChar and myRoot and myHum and targetChar and targetRoot) then
            isFlinging = false
            btn.Text = "Флинг: OFF"
            btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
            return
        end
        
        -- 1. Сохраняем текущее состояние
        local savedCFrame = myRoot.CFrame
        local savedWalkSpeed = myHum.WalkSpeed
        local savedJumpPower = myHum.JumpPower
        
        -- 2. Делаем своего персонажа «невесомым», чтобы физика не мешала
        local massBackup = {}
        for _, v in ipairs(myChar:GetDescendants()) do
            if v:IsA("BasePart") then
                massBackup[v] = v.Massless
                v.Massless = true
                v.CanCollide = false
            end
        end
        
        -- 3. Телепортируемся прямо в цель
        myRoot.CFrame = targetRoot.CFrame + Vector3.new(0, 0.5, 0)
        myHum.WalkSpeed = 0
        myHum.JumpPower = 0
        
        -- 4. Запускаем спам скорости и вращения для СВОЕГО персонажа
        local BIG = 9e8
        local startTime = tick()
        local duration = 0.35
        
        flingConn = R.Heartbeat:Connect(function()
            if not isFlinging or not myRoot or not myRoot.Parent then return end
            if tick() - startTime > duration then
                isFlinging = false
                return
            end
            
            for _, v in ipairs(myChar:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.Velocity = Vector3.new(math.random(-BIG, BIG), BIG, math.random(-BIG, BIG))
                    v.RotVelocity = Vector3.new(math.random(-BIG, BIG), math.random(-BIG, BIG), math.random(-BIG, BIG))
                end
            end
            
            -- Держим себя в цели, чтобы физика передавалась
            if targetRoot and targetRoot.Parent then
                myRoot.CFrame = targetRoot.CFrame + Vector3.new(0, 0.5, 0)
            end
        end)
        
        -- 5. Ждём завершения и возвращаем всё обратно
        task.wait(duration + 0.1)
        
        if flingConn then flingConn:Disconnect() flingConn = nil end
        isFlinging = false
        
        -- Восстанавливаем массы и коллизии
        for part, was in pairs(massBackup) do
            if part.Parent then
                part.Massless = was or false
                part.CanCollide = true
            end
        end
        
        -- Возвращаем скорость, прыжок и позицию
        if myHum and myHum.Parent then
            myHum.WalkSpeed = savedWalkSpeed
            myHum.JumpPower = savedJumpPower
        end
        if myRoot and myRoot.Parent then
            myRoot.CFrame = savedCFrame
            myRoot.Velocity = Vector3.zero
            myRoot.RotVelocity = Vector3.zero
        end
        
        btn.Text = "Флинг: OFF"
        btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
    end)
end, Color3.fromRGB(120,40,40))
y += 45

-- ================= ПОЛЗУНКИ РАЗМЕРА (ВСТРОЕНЫ В КОНЕЦ) =================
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

-- ================= ЛОГИКА КНОПОК =================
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
