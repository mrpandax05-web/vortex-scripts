local P = game:GetService("Players")
local U = game:GetService("UserInputService")
local R = game:GetService("RunService")
local p = P.LocalPlayer
local pg = p:WaitForChild("PlayerGui")
local j, f, fs, fc, lv = false, false, 50, nil, nil
local autoRespawn = false
local flingConn, targetPlayer = nil, nil
local speedEnabled, targetSpeed, speedThread = false, 16, nil

-- Звук
local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxassetid://12221967" 
clickSound.Volume = 1
clickSound.Parent = pg

-- Главный экран
local g = Instance.new("ScreenGui")
g.Name = "VortexAI"
g.ResetOnSpawn = false
g.IgnoreGuiInset = true
g.Parent = pg

-- Кнопка открытия меню
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 80, 0, 40)
openBtn.Position = UDim2.new(0, 10, 0, 40)
openBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
openBtn.TextColor3 = Color3.new(1,1,1)
openBtn.Text = "MENU"
openBtn.TextScaled = true
openBtn.Parent = g
local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(0, 10); c1.Parent = openBtn

-- Само меню
local m = Instance.new("Frame")
m.Size = UDim2.new(0, 320, 0, 600)
m.Position = UDim2.new(.05, 0, .1, 0)
m.BackgroundColor3 = Color3.fromRGB(30,30,30)
m.BackgroundTransparency = 0.3
m.Active = true
m.Draggable = true
m.Parent = g
local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 15); c2.Parent = m

-- Заголовок
local t = Instance.new("TextLabel")
t.Size = UDim2.new(1, 0, 0, 40)
t.BackgroundColor3 = Color3.fromRGB(50,50,50)
t.BackgroundTransparency = 0.3
t.Text = "vortex ai"
t.TextColor3 = Color3.new(1,1,1)
t.TextScaled = true
t.Parent = m
local c3 = Instance.new("UICorner"); c3.CornerRadius = UDim.new(0, 15); c3.Parent = t

-- Безопасная функция создания кнопок (исправляет ошибки клика)
local function B(text, y, callback, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(.9, 0, 0, 35)
    b.Position = UDim2.new(.05, 0, 0, y)
    b.BackgroundColor3 = color or Color3.fromRGB(60,60,60)
    b.BackgroundTransparency = 0.4
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = text
    b.TextScaled = true
    b.Parent = m
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = b
    
    -- Обертка для отлова ошибок (если скрипт упадет, вылезет красный текст)
    b.MouseButton1Click:Connect(function()
        clickSound:Play()
        local success, err = pcall(function()
            callback(b) -- Передаем саму кнопку b внутрь функции
        end)
        if not success then
            warn("Ошибка в кнопке: " .. tostring(err))
        end
    end)
    return b
end

-- СКОРОСТЬ
local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(.9, 0, 0, 30)
speedBox.Position = UDim2.new(.05, 0, 0, 50)
speedBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
speedBox.BackgroundTransparency = 0.4
speedBox.TextColor3 = Color3.new(1,1,1)
speedBox.Text = "16"
speedBox.Parent = m
local c4 = Instance.new("UICorner"); c4.CornerRadius = UDim.new(0, 8); c4.Parent = speedBox

B("Скорость: OFF", 85, function(btn)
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

-- ИНФ-ДЖАМП
B("Инф-джамп: OFF", 125, function(btn)
    j = not j
    btn.Text = j and "Инф-джамп: ON" or "Инф-джамп: OFF"
    btn.BackgroundColor3 = j and Color3.fromRGB(30,150,30) or Color3.fromRGB(60,60,60)
end)

U.JumpRequest:Connect(function()
    if j and p.Character then
        local h = p.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- ПОЛЁТ
B("Полёт: OFF", 165, function(btn)
    f = not f
    btn.Text = f and "Полёт: ON" or "Полёт: OFF"
    btn.BackgroundColor3 = f and Color3.fromRGB(30,150,30) or Color3.fromRGB(60,60,60)
    
    local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if not r or not h then return end
    
    if f then
        h.PlatformStand = true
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
            lv.VectorVelocity = d.Magnitude > 0 and d.Unit * fs or Vector3.zero
        end)
    else
        if fc then fc:Disconnect() fc = nil end
        if lv then lv:Destroy() lv = nil end
        if h then h.PlatformStand = false end
    end
end)

-- ТЕЛЕПОРТЫ
local y = 205
B("Телепорт в VOID", y, function()
    local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if r then r.CFrame = CFrame.new(Vector3.new(0,-500,0)) end
end)
y += 45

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
y += 45

-- АВТО-РЕСПАВН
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
y += 45

-- ФЛИНГ
local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(.9, 0, 0, 30)
targetLabel.Position = UDim2.new(.05, 0, 0, y)
targetLabel.BackgroundColor3 = Color3.fromRGB(40,40,40)
targetLabel.BackgroundTransparency = 0.4
targetLabel.TextColor3 = Color3.new(1,1,1)
targetLabel.Text = "Цель: не выбрана"
targetLabel.TextScaled = true
targetLabel.Parent = m
local c5 = Instance.new("UICorner"); c5.CornerRadius = UDim.new(0, 8); c5.Parent = targetLabel
y += 40

B("Выбрать игрока", y, function()
    local listGui = Instance.new("Frame")
    listGui.Size = UDim2.new(0, 250, 0, 350)
    listGui.Position = UDim2.new(0.5, -125, 0.5, -175)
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
    
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 0.85, -40)
    scroll.Position = UDim2.new(0, 0, 0, 40)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 5
    scroll.Parent = listGui
    
    local yPos = 5
    for _, plr in ipairs(P:GetPlayers()) do
        if plr ~= p then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0.9, 0, 0, 35)
            btn.Position = UDim2.new(0.05, 0, 0, yPos)
            btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
            btn.BackgroundTransparency = 0.4
            btn.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
            btn.TextColor3 = Color3.new(1,1,1)
            btn.TextScaled = true
            btn.Parent = scroll
            local cBtn = Instance.new("UICorner"); cBtn.CornerRadius = UDim.new(0, 8); cBtn.Parent = btn
            
            btn.MouseButton1Click:Connect(function()
                targetPlayer = plr
                targetLabel.Text = "Цель: " .. plr.DisplayName
                listGui:Destroy()
            end)
            yPos += 40
        end
    end
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0.3, 0, 0, 30)
    closeBtn.Position = UDim2.new(0.35, 0, 1, -35)
    closeBtn.BackgroundColor3 = Color3.fromRGB(150,40,40)
    closeBtn.Text = "Закрыть"
    closeBtn.TextColor3 = Color3.new(1,1,1)
    closeBtn.Parent = listGui
    local cClose = Instance.new("UICorner"); cClose.CornerRadius = UDim.new(0, 8); cClose.Parent = closeBtn
    closeBtn.MouseButton1Click:Connect(function() listGui:Destroy() end)
end)
y += 45

B("Флинг: OFF", y, function(btn)
    if flingConn then
        flingConn:Disconnect() flingConn = nil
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
    
    flingConn = R.Heartbeat:Connect(function()
        local myRoot = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if myRoot and targetRoot and (myRoot.Position - targetRoot.Position).Magnitude < 5 then
            targetRoot.CFrame = myRoot.CFrame * CFrame.new(0, -3, 0)
            targetRoot.Velocity = Vector3.new(0, -1000, 0)
        end
    end)
end, Color3.fromRGB(120,40,40))
y += 45

B("Закрыть меню", y, function() g:Destroy() end)

-- Открытие/закрытие меню
openBtn.MouseButton1Click:Connect(function() m.Visible = not m.Visible end)
U.InputBegan:Connect(function(i, t)
    if not t and i.KeyCode == Enum.KeyCode.K then
        m.Visible = not m.Visible
    end
end)
