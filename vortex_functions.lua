-- ==========================================
-- VORTEX AI (REBUILT FOR MOBILE & TSB)
-- ==========================================

local P = game:GetService("Players")
local U = game:GetService("UserInputService")
local R = game:GetService("RunService")
local p = P.LocalPlayer
local pg = p:WaitForChild("PlayerGui")

-- Настройки
local infJumpEnabled = false
local isFlinging = false
local targetPlayer = nil

-- Создание UI (Простое и надежное)
local g = Instance.new("ScreenGui")
g.Name = "VortexAI"
g.ResetOnSpawn = false
g.IgnoreGuiInset = true
g.Parent = pg

local m = Instance.new("Frame")
m.Size = UDim2.new(0, 300, 0, 400)
m.Position = UDim2.new(0.5, -150, 0.5, -200)
m.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
m.Active = true
m.Draggable = true
m.Parent = g
Instance.new("UICorner", m).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
title.Text = "VORTEX AI (REBUILT)"
title.TextColor3 = Color3.fromRGB(150, 200, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = m
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 10)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, 0, 1, -40)
scroll.Position = UDim2.new(0, 0, 0, 40)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = m

-- Упрощенная функция кнопок
local yPos = 10
local function MakeButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Position = UDim2.new(0.05, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextScaled = true
    btn.Parent = scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    btn.MouseButton1Click:Connect(function()
        callback(btn)
    end)
    yPos = yPos + 40
    return btn
end

-- ================= ИНФИНИТ ДЖАМП (ЖЕСТКИЙ МЕТОД) =================
local ijBtn = MakeButton("Инф-джамп: OFF", function(btn)
    infJumpEnabled = not infJumpEnabled
    btn.Text = infJumpEnabled and "Инф-джамп: ON" or "Инф-джамп: OFF"
    btn.BackgroundColor3 = infJumpEnabled and Color3.fromRGB(30, 150, 30) or Color3.fromRGB(60, 60, 60)
end)

-- Слушаем прыжок (на телефоне срабатывает при нажатии на кнопку прыжка)
U.JumpRequest:Connect(function()
    if infJumpEnabled and p.Character then
        local hrp = p.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            -- Создаем BodyVelocity, который жестко толкает вверх на 0.1 секунды
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(0, 100, 0) -- Сила прыжка
            bv.Parent = hrp
            
            -- Удаляем через 0.1 сек, чтобы не улететь в космос
            game:GetService("Debris"):AddItem(bv, 0.1)
        end
    end
end)

-- ================= ВЫБОР ЦЕЛИ И ФЛИНГ =================
local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(0.9, 0, 0, 30)
targetLabel.Position = UDim2.new(0.05, 0, 0, yPos)
targetLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
targetLabel.Text = "Цель: Не выбрана"
targetLabel.TextColor3 = Color3.new(1, 1, 1)
targetLabel.TextScaled = true
targetLabel.Parent = scroll
Instance.new("UICorner", targetLabel).CornerRadius = UDim.new(0, 6)
yPos = yPos + 40

MakeButton("Выбрать игрока", function()
    local list = Instance.new("Frame")
    list.Size = UDim2.new(0, 250, 0, 300)
    list.Position = UDim2.new(0.5, -125, 0.5, -150)
    list.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    list.Parent = g
    Instance.new("UICorner", list).CornerRadius = UDim.new(0, 10)

    local scrollList = Instance.new("ScrollingFrame")
    scrollList.Size = UDim2.new(1, 0, 0.8, 0)
    scrollList.Position = UDim2.new(0, 0, 0.1, 0)
    scrollList.BackgroundTransparency = 1
    scrollList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollList.Parent = list

    local ly = 5
    for _, plr in ipairs(P:GetPlayers()) do
        if plr ~= p then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0.9, 0, 0, 30)
            btn.Position = UDim2.new(0.05, 0, 0, ly)
            btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            btn.Text = plr.Name
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Parent = scrollList
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
            
            btn.MouseButton1Click:Connect(function()
                targetPlayer = plr
                targetLabel.Text = "Цель: " .. plr.Name
                list:Destroy()
            end)
            ly = ly + 35
        end
    end
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0.4, 0, 0, 30)
    closeBtn.Position = UDim2.new(0.3, 0, 0.9, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
    closeBtn.Text = "Закрыть"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Parent = list
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
    closeBtn.MouseButton1Click:Connect(function() list:Destroy() end)
end)

MakeButton("ФЛИНГ", function(btn)
    if isFlinging then return end
    if not targetPlayer or not targetPlayer.Character then
        btn.Text = "Цель мертва!"
        task.wait(1)
        btn.Text = "ФЛИНГ"
        return
    end
    
    isFlinging = true
    btn.Text = "ФЛИНГ (РАБОТАЕТ)"
    btn.BackgroundColor3 = Color3.fromRGB(150, 30, 30)

    -- Логика SkidFling (Самая мощная)
    task.spawn(function()
        local char = p.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = hum and hum.RootPart
        local tChar = targetPlayer.Character
        local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
        
        if root and tRoot then
            -- Отключаем смерть от падения
            local oldFall = workspace.FallenPartsDestroyHeight
            workspace.FallenPartsDestroyHeight = 0/0
            
            -- Телепорт к цели
            root.CFrame = tRoot.CFrame * CFrame.new(0, 2, 0)
            
            -- Бешеное вращение
            local timePassed = 0
            repeat
                root.Velocity = Vector3.new(9e7, 9e7, 9e7)
                root.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
                root.CFrame = tRoot.CFrame * CFrame.Angles(math.random(1,10), math.random(1,10), math.random(1,10))
                task.wait()
                timePassed += 1
            until timePassed > 40 or not isFlinging
            
            -- Возвращаемся на место
            root.Velocity = Vector3.zero
            root.RotVelocity = Vector3.zero
            workspace.FallenPartsDestroyHeight = oldFall
        end
        
        isFlinging = false
        btn.Text = "ФЛИНГ"
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    end)
end)

MakeButton("Закрыть меню", function()
    g:Destroy()
end)
