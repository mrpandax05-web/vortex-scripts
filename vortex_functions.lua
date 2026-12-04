-- ============================================================
-- VORTEX AI — ФУНКЦИИ (модуль для GitHub release)
-- Загрузка: loadstring(game:HttpGet("URL"))()
-- ============================================================

local P = game:GetService("Players")
local U = game:GetService("UserInputService")
local R = game:GetService("RunService")
local p = P.LocalPlayer
local pg = p:WaitForChild("PlayerGui")

-- ================= ПЕРЕМЕННЫЕ =================
local j, f, fs, fc, lv = false, false, 50, nil, nil
local autoRespawn = false
local flingConn, targetPlayer = nil, nil
local speedEnabled, targetSpeed, speedThread = false, 16, nil
local flyY = 0
local isFlinging = false

local holdingJump = false
local jumpPower = 50
local infJumpEnabled = false
local infJumpConn = nil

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
minBtn.Text = " - "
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

-- ================= ФУНКЦИЯ КНОПКИ =================
local function B(text, y, callback, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(.9, 0, 0, 30)
    b.Position = UDim2.new(.05, 0, 0, y)
    b.BackgroundColor3 = color or Color3.fromRGB(45, 45, 45)
    b.BackgroundTransparency = 0.2
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextScaled = true
    b.Font = Enum.Font.Gotham
    b.Parent = scroll
    local cb = Instance.new("UICorner"); cb.CornerRadius = UDim.new(0, 8); cb.Parent = b

    b.MouseButton1Click:Connect(function()
        clickSound:Play()
        if callback then callback() end
    end)
    b.MouseEnter:Connect(function() b.BackgroundColor3 = Color3.fromRGB(70, 70, 70) end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = color or Color3.fromRGB(45, 45, 45) end)
    return b
end

-- ================= УВЕДОМЛЕНИЯ =================
local function notify(text, duration)
    duration = duration or 2
    local n = Instance.new("TextLabel")
    n.Size = UDim2.new(0, 250, 0, 40)
    n.Position = UDim2.new(0.5, -125, 0, 20)
    n.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    n.BackgroundTransparency = 0.2
    n.Text = text
    n.TextColor3 = Color3.fromRGB(150, 200, 255)
    n.TextScaled = true
    n.Font = Enum.Font.GothamBold
    n.Parent = g
    local cn = Instance.new("UICorner"); cn.CornerRadius = UDim.new(0, 10); cn.Parent = n
    task.delay(duration, function()
        for i = 1, 10 do
            n.BackgroundTransparency = i / 10
            n.TextTransparency = i / 10
            task.wait(0.03)
        end
        n:Destroy()
    end)
end

-- ================= ТОГГЛ КНОПКИ =================
local function setToggle(btn, state, baseText)
    btn.BackgroundColor3 = state and Color3.fromRGB(60, 180, 90) or Color3.fromRGB(45, 45, 45)
    btn.Text = (state and "✔ " or "") .. (baseText or btn.Text:gsub("✔ ", ""))
end

-- ================= FLING =================
local function startFling(target)
    local char = p.Character
    if not char or not target or not target.Character then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local thrp = target.Character:FindFirstChild("HumanoidRootPart")
    if not hrp or not thrp then return end
    isFlinging = true
    if flingConn then flingConn:Disconnect() end
    flingConn = R.Heartbeat:Connect(function()
        if not isFlinging or not char.Parent or not target.Character then
            isFlinging = false
            if flingConn then flingConn:Disconnect() end
            return
        end
        hrp.CFrame = thrp.CFrame * CFrame.new(0, 3, 0)
        hrp.Velocity = Vector3.new(0, 0, 0)
        thrp.Velocity = Vector3.new(math.random(-5000, 5000), math.random(-5000, 5000), math.random(-5000, 5000))
    end)
end

local function stopFling()
    isFlinging = false
    if flingConn then flingConn:Disconnect(); flingConn = nil end
end

-- ================= БЛИЖАЙШИЙ ИГРОК =================
local function getNearestPlayer()
    local char = p.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local closest, dist = nil, math.huge
    for _, plr in ipairs(P:GetPlayers()) do
        if plr ~= p and plr.Character then
            local thrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if thrp then
                local d = (thrp.Position - hrp.Position).Magnitude
                if d < dist then dist = d; closest = plr end
            end
        end
    end
    return closest
end

-- ================= СПИДХАК =================
local function setSpeed(speed)
    local char = p.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = speed end
end

local function toggleSpeed()
    speedEnabled = not speedEnabled
    if speedEnabled then
        speedThread = task.spawn(function()
            while speedEnabled do
                setSpeed(targetSpeed)
                task.wait(0.1)
            end
        end)
        notify("Спидхак ВКЛ (" .. targetSpeed .. ")")
    else
        if speedThread then task.cancel(speedThread) end
        setSpeed(16)
        notify("Спидхак ВЫКЛ")
    end
end

-- ================= INF JUMP (БЕЗ ПРОВЕРКИ ЗЕМЛИ) =================
local function toggleInfJump(state)
    infJumpEnabled = state
    if infJumpConn then
        infJumpConn:Disconnect()
        infJumpConn = nil
    end
    if infJumpEnabled then
        infJumpConn = U.JumpRequest:Connect(function()
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum:GetState() ~= Enum.HumanoidStateType.Dead then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
                task.delay(0.05, function()
                    if hrp and hrp.Parent then
                        hrp.Velocity = Vector3.new(hrp.Velocity.X, jumpPower, hrp.Velocity.Z)
                    end
                end)
            end
        end)
        notify("Inf Jump: ВКЛ (без проверки земли)")
    else
        notify("Inf Jump: ВЫКЛ")
    end
end

-- ================= FLY =================
local function toggleFly(state)
    f = state
    local char = p.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if f then
        flyUpBtn.Visible = true
        flyDownBtn.Visible = true
        if hrp then
            local bg = Instance.new("BodyVelocity")
            bg.Name = "FlyBV"
            bg.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bg.Velocity = Vector3.zero
            bg.Parent = hrp
        end
        if hum then hum.PlatformStand = true end
        notify("Fly: ВКЛ")
    else
        flyUpBtn.Visible = false
        flyDownBtn.Visible = false
        if hrp then
            local bv = hrp:FindFirstChild("FlyBV")
            if bv then bv:Destroy() end
        end
        if hum then hum.PlatformStand = false end
        notify("Fly: ВЫКЛ")
    end
end

R.Heartbeat:Connect(function()
    if f then
        local char = p.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local bv = hrp:FindFirstChild("FlyBV")
            if bv then
                bv.Velocity = Vector3.new(0, flyY * fs, 0)
            end
        end
    end
end)

-- ================= АВТО-РЕСПАВН =================
local function toggleAutoRespawn(state)
    autoRespawn = state
    if autoRespawn then
        task.spawn(function()
            while autoRespawn do
                local char = p.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health <= 0 then
                    task.wait(0.5)
                    p:LoadCharacter()
                end
                task.wait(0.5)
            end
        end)
        notify("Auto Respawn: ВКЛ")
    else
        notify("Auto Respawn: ВЫКЛ")
    end
end

-- ================= ЦЕЛЬ (ИГРОК) =================
local function setTarget(name)
    targetPlayer = nil
    for _, plr in ipairs(P:GetPlayers()) do
        if plr.Name:lower():find(name:lower()) then
            targetPlayer = plr
            notify("Цель: " .. plr.Name)
            return
        end
    end
    notify("Игрок не найден: " .. name)
end

-- ================= КНОПКИ МЕНЮ =================
B("🚀 Fly: ВКЛ/ВЫКЛ", 10, function() toggleFly(not f) end)
B("🌀 Fling (ближайший)", 50, function() local tgt = getNearestPlayer(); if tgt then startFling(tgt) end end)
B("🛑 Stop Fling", 90, function() stopFling() end)
B("⚡ Speed Hack: ВКЛ/ВЫКЛ", 130, function() toggleSpeed() end)
B("🦘 Inf Jump: ВКЛ/ВЫКЛ", 170, function() toggleInfJump(not infJumpEnabled) end)
B("💀 Auto Respawn: ВКЛ/ВЫКЛ", 210, function() toggleAutoRespawn(not autoRespawn) end)
B("🎯 Fling ближайшему", 250, function() local tgt = getNearestPlayer(); if tgt then startFling(tgt) end end)
B("🔗 Fling по имени", 290, function()
    -- В реальном скрипте лучше через TextBox, но здесь простой пример
    local name = "Player1" -- замени на ввод
    setTarget(name)
    if targetPlayer then startFling(targetPlayer) end
end)

-- ================= СВОРАЧИВАНИЕ / ЗАКРЫТИЕ =================
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    m.Size = minimized and UDim2.new(0, 550, 0, 40) or UDim2.new(0, 550, 0, 350)
end)
closeBtn.MouseButton1Click:Connect(function()
    g:Destroy()
end)

notify("Vortex AI загружен")
