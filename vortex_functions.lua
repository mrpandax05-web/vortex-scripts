-- ============================================================
-- VORTEX AI — ФУНКЦИИ (модуль для GitHub release)
-- Мобильная адаптация + сворачивание в круглую кнопку V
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
local flyY, flyX, flyZ = 0, 0, 0
local isFlinging = false

local holdingJump = false
local jumpPower = 50
local infJumpEnabled = false
local infJumpConn = nil

local isMobile = U.TouchEnabled and not U.KeyboardEnabled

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
flyUpBtn.Size = UDim2.new(0, 60, 0, 60)
flyUpBtn.Position = UDim2.new(1, -140, 1, -220)
flyUpBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
flyUpBtn.BackgroundTransparency = 0.4
flyUpBtn.Text = "↑"
flyUpBtn.TextColor3 = Color3.new(1,1,1)
flyUpBtn.TextScaled = true
flyUpBtn.Visible = false
flyUpBtn.Parent = g
local cUp = Instance.new("UICorner"); cUp.CornerRadius = UDim.new(0, 15); cUp.Parent = flyUpBtn

local flyDownBtn = Instance.new("TextButton")
flyDownBtn.Size = UDim2.new(0, 60, 0, 60)
flyDownBtn.Position = UDim2.new(1, -140, 1, -150)
flyDownBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
flyDownBtn.BackgroundTransparency = 0.4
flyDownBtn.Text = "↓"
flyDownBtn.TextColor3 = Color3.new(1,1,1)
flyDownBtn.TextScaled = true
flyDownBtn.Visible = false
flyDownBtn.Parent = g
local cDown = Instance.new("UICorner"); cDown.CornerRadius = UDim.new(0, 15); cDown.Parent = flyDownBtn

-- Кнопки вверх/вниз (тач + мышь)
local function bindHold(btn, onStart, onEnd)
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            onStart()
        end
    end)
    btn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            onEnd()
        end
    end)
end

bindHold(flyUpBtn, function() flyY = 1 end, function() flyY = 0 end)
bindHold(flyDownBtn, function() flyY = -1 end, function() flyY = 0 end)

-- ================= ГЛАВНОЕ МЕНЮ =================
local m = Instance.new("Frame")
m.Size = UDim2.new(0, 550, 0, 400)
m.Position = UDim2.new(0.5, 0, 0.5, 0)
m.AnchorPoint = Vector2.new(0.5, 0.5)
m.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
m.BackgroundTransparency = 0.2
m.Active = true
m.Parent = g
local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 15); c2.Parent = m

local uiScale = Instance.new("UIScale")
uiScale.Scale = isMobile and 0.85 or 0.6
uiScale.Parent = m

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
topBar.BackgroundTransparency = 0.2
topBar.Parent = m
local cTop = Instance.new("UICorner"); cTop.CornerRadius = UDim.new(0, 15); cTop.Parent = topBar

-- Драг меню (мышь + тач)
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
t.Size = UDim2.new(1, -110, 1, 0)
t.Position = UDim2.new(0, 20, 0, 0)
t.BackgroundTransparency = 1
t.Text = "VORTEX AI"
t.TextColor3 = Color3.fromRGB(150, 200, 255)
t.TextScaled = true
t.TextXAlignment = Enum.TextXAlignment.Left
t.Font = Enum.Font.GothamBold
t.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 34, 0, 34)
minBtn.Position = UDim2.new(1, -85, 0, 3)
minBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 50)
minBtn.Text = " - "
minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.TextScaled = true
minBtn.Parent = topBar
local cMin = Instance.new("UICorner"); cMin.CornerRadius = UDim.new(0, 8); cMin.Parent = minBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 34, 0, 34)
closeBtn.Position = UDim2.new(1, -45, 0, 3)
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
scroll.ScrollBarThickness = 6
scroll.ScrollBarImageColor3 = Color3.fromRGB(150, 200, 255)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Parent = m

-- ================= КНОПКА-СВЁРТОК "V" =================
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 60, 0, 60)
miniBtn.Position = UDim2.new(0, 20, 0, 100)
miniBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
miniBtn.BackgroundTransparency = 0.15
miniBtn.Text = "V"
miniBtn.TextColor3 = Color3.fromRGB(60, 140, 255)
miniBtn.TextScaled = true
miniBtn.Font = Enum.Font.GothamBold
miniBtn.Visible = false
miniBtn.Active = true
miniBtn.Parent = g
local cMini = Instance.new("UICorner"); cMini.CornerRadius = UDim.new(1, 0); cMini.Parent = miniBtn

local miniStroke = Instance.new("UIStroke")
miniStroke.Color = Color3.fromRGB(60, 140, 255)
miniStroke.Thickness = 2
miniStroke.Transparency = 0.3
miniStroke.Parent = miniBtn

-- Драг мини-кнопки (мышь + тач)
local miniDrag, miniStart, miniStartPos = false, nil, nil
miniBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        miniDrag = true
        miniStart = input.Position
        miniStartPos = miniBtn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                miniDrag = false
            end
        end)
    end
end)
U.InputChanged:Connect(function(input)
    if miniDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - miniStart
        miniBtn.Position = UDim2.new(miniStartPos.X.Scale, miniStartPos.X.Offset + delta.X, miniStartPos.Y.Scale, miniStartPos.Y.Offset + delta.Y)
    end
end)

-- Клик по мини-кнопке — развернуть меню
miniBtn.MouseButton1Click:Connect(function()
    miniBtn.Visible = false
    m.Visible = true
    clickSound:Play()
end)

-- ================= ФУНКЦИЯ КНОПКИ =================
local function B(text, y, callback, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(.9, 0, 0, isMobile and 40 or 30)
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
    n.Size = UDim2.new(0, 260, 0, 40)
    n.Position = UDim2.new(0.5, -130, 0, 20)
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

-- ================= ТОГГЛ =================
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

-- ================= INF JUMP =================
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

-- ================= FLY (С ДЖОЙСТИКОМ) =================
local flyBV, flyConn = nil, nil

local function toggleFly(state)
    f = state
    local char = p.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if f then
        flyUpBtn.Visible = true
        flyDownBtn.Visible = true
        if hrp then
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            flyBV.Velocity = Vector3.zero
            flyBV.Parent = hrp
        end
        if hum then hum.PlatformStand = true end
        notify("Fly: ВКЛ (джойстик для движения)")

        if flyConn then flyConn:Disconnect() end
        flyConn = R.Heartbeat:Connect(function()
            if not f then return end
            local c = p.Character
            local h = c and c:FindFirstChild("HumanoidRootPart")
            if not h or not flyBV then return end

            -- Направление от джойстика (MoveDirection)
            local hum2 = c:FindFirstChildOfClass("Humanoid")
            local dir = hum2 and hum2.MoveDirection or Vector3.zero
            local cam = workspace.CurrentCamera
            local camCF = cam and cam.CFrame or CFrame.new()

            -- Движение по камере: вперёд/назад/в стороны + вверх/вниз
            local move = camCF.LookVector * dir.Z + camCF.RightVector * dir.X
            move = Vector3.new(move.X, 0, move.Z).Unit * (dir.Magnitude > 0 and fs or 0)
            flyBV.Velocity = Vector3.new(move.X, flyY * fs, move.Z)
        end)
    else
        flyUpBtn.Visible = false
        flyDownBtn.Visible = false
        if flyConn then flyConn:Disconnect(); flyConn = nil end
        if flyBV then flyBV:Destroy(); flyBV = nil end
        if hrp then
            local bv = hrp:FindFirstChildOfClass("BodyVelocity")
            if bv then bv:Destroy() end
        end
        if hum then hum.PlatformStand = false end
        notify("Fly: ВЫКЛ")
    end
end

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

-- ================= КНОПКИ =================
local btnFly = B("🚀 Fly: ВКЛ/ВЫКЛ", 10, function() toggleFly(not f) end)
local btnFling = B("🌀 Fling (ближайший)", 50, function() local tgt = getNearestPlayer(); if tgt then startFling(tgt) end end)
local btnStop = B("🛑 Stop Fling", 90, function() stopFling() end)
local btnSpeed = B("⚡ Speed Hack: ВКЛ/ВЫКЛ", 130, function() toggleSpeed() end)
local btnJump = B("🦘 Inf Jump: ВКЛ/ВЫКЛ", 170, function() toggleInfJump(not infJumpEnabled) end)
local btnRespawn = B("💀 Auto Respawn: ВКЛ/ВЫКЛ", 210, function() toggleAutoRespawn(not autoRespawn) end)
local btnTarget = B("🎯 Fling ближайшему", 250, function() local tgt = getNearestPlayer(); if tgt then startFling(tgt) end end)

-- ================= СВОРАЧИВАНИЕ =================
minBtn.MouseButton1Click:Connect(function()
    clickSound:Play()
    m.Visible = false
    miniBtn.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    clickSound:Play()
    g:Destroy()
end)

notify("Vortex AI загружен" .. (isMobile and " (Mobile)" or ""))
