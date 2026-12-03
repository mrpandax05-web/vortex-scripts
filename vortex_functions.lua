local M = {}

function M:Init()
    local P = game:GetService("Players")
    local U = game:GetService("UserInputService")
    local R = game:GetService("RunService")
    local p = P.LocalPlayer
    local pg = p:WaitForChild("PlayerGui")
    
    -- Переменные состояния
    local f, j, fs, fc, lv = false, false, 50, nil, nil
    local flingConn, targetPlayer = nil, nil
    local autoRespawn = false
    
    -- Универсальная функция создания UI с закруглением
    local function makeUI(class, props, parent, cornerRadius)
        local obj = Instance.new(class)
        for k, v in pairs(props) do obj[k] = v end
        obj.Parent = parent
        if cornerRadius then
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, cornerRadius)
            c.Parent = obj
        end
        return obj
    end

    -- Создание главного GUI
    local g = makeUI("ScreenGui", {Name="VortexAI", ResetOnSpawn=false}, pg)
    
    -- Кнопка "МЕНЮ" (перетаскиваемая)
    local openBtn = makeUI("TextButton", {Size=UDim2.new(0,70,0,40), Position=UDim2.new(0,10,0,10), BackgroundColor3=Color3.fromRGB(40,40,40), BackgroundTransparency=0.3, TextColor3=Color3.new(1,1,1), Text="МЕНЮ", TextScaled=true, Active=true}, g, 10)
    
    -- Скрипт перетаскивания кнопки
    local dragStart, startPos, dragging = nil, nil, false
    openBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = openBtn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    U.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            openBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Главное окно меню
    local m = makeUI("Frame", {Size=UDim2.new(0,320,0,600), Position=UDim2.new(.05,0,.1,0), BackgroundColor3=Color3.fromRGB(30,30,30), BackgroundTransparency=0.3, Active=true, Draggable=true}, g, 15)
    local title = makeUI("TextLabel", {Size=UDim2.new(1,0,0,40), BackgroundColor3=Color3.fromRGB(50,50,50), BackgroundTransparency=0.3, Text="vortex ai", TextColor3=Color3.new(1,1,1), TextScaled=true}, m, 15)
    
    -- Функция создания кнопок
    local function B(text, y, callback, color) 
        local b = makeUI("TextButton", {Size=UDim2.new(.9,0,0,35), Position=UDim2.new(.05,0,0,y), BackgroundColor3=color or Color3.fromRGB(60,60,60), BackgroundTransparency=0.4, TextColor3=Color3.new(1,1,1), Text=text, TextScaled=true}, m, 10)
        b.MouseButton1Click:Connect(callback) 
        return b 
    end
    
    -- Поле ввода скорости
    local speedBox = makeUI("TextBox", {Size=UDim2.new(.9,0,0,30), Position=UDim2.new(.05,0,0,50), BackgroundColor3=Color3.fromRGB(50,50,50), BackgroundTransparency=0.4, TextColor3=Color3.new(1,1,1), Text="16"}, m, 8)
    B("Применить скорость", 85, function() 
        local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        local v = tonumber(speedBox.Text)
        if h and v then h.WalkSpeed = v end 
    end)
    
    -- ИНФ-ДЖАМП
    local ib = B("Инф-джамп: OFF", 125, function() 
        j = not j 
        if j then
            ib.Text = "Инф-джамп: ON"
            ib.BackgroundColor3 = Color3.fromRGB(30,150,30) -- Зеленый
        else
            ib.Text = "Инф-джамп: OFF"
            ib.BackgroundColor3 = Color3.fromRGB(60,60,60) -- Серый
        end
    end)
    U.JumpRequest:Connect(function() 
        if j and p.Character then 
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end 
        end 
    end)
    
    -- ПОЛЁТ
    local fb = B("Полёт: OFF", 165, function() 
        f = not f 
        if f then
            fb.Text = "Полёт: ON"
            fb.BackgroundColor3 = Color3.fromRGB(30,150,30)
        else
            fb.Text = "Полёт: OFF"
            fb.BackgroundColor3 = Color3.fromRGB(60,60,60)
        end
        
        local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart") 
        local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if not r or not h then return end 
        
        if f then 
            lv = Instance.new("LinearVelocity") 
            lv.MaxForce = math.huge 
            lv.VectorVelocity = Vector3.zero 
            lv.Parent = r 
            local att = Instance.new("Attachment", r)
            lv.Attachment0 = att
            h.PlatformStand = true 
            
            fc = R.Heartbeat:Connect(function() 
                if not f or not lv or not r.Parent then return end 
                local d = h.MoveDirection 
                if U:IsKeyDown(Enum.KeyCode.Space) then d += Vector3.new(0,1,0) end 
                if U:IsKeyDown(Enum.KeyCode.LeftControl) then d -= Vector3.new(0,1,0) end 
                
                if d.Magnitude > 0 then
                    lv.VectorVelocity = d.Unit * fs 
                else
                    lv.VectorVelocity = Vector3.zero 
                end
            end) 
        else 
            if fc then fc:Disconnect() fc = nil end 
            if lv then lv:Destroy() lv = nil end 
            if h then h.PlatformStand = false end 
        end 
    end)
    
    -- Телепорты
    local y = 205 
    B("Телепорт в VOID", y, function() 
        local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart") 
        if r then r.CFrame = CFrame.new(Vector3.new(0,-500,0)) end 
    end) 
    y += 45
    B("Телепорт в ЦЕНТР", y, function() 
        local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart") 
        if r then r.CFrame = CFrame.new(Vector3.new(0,10,0)) end 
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
    
    local arBtn = B("Авто-респавн: OFF", y, function()
        autoRespawn = not autoRespawn
        if autoRespawn then
            arBtn.Text = "Авто-респавн: ON"
            arBtn.BackgroundColor3 = Color3.fromRGB(30,150,30)
        else
            arBtn.Text = "Авто-респавн: OFF"
            arBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
        end
    end)
    y += 45

    -- Выбор цели (Флинг)
    local targetLabel = makeUI("TextLabel", {Size=UDim2.new(.9,0,0,30), Position=UDim2.new(.05,0,0,y), BackgroundColor3=Color3.fromRGB(40,40,40), BackgroundTransparency=0.4, TextColor3=Color3.new(1,1,1), Text="Цель: не выбрана", TextScaled=true}, m, 8)
    y += 40

    B("Выбрать игрока", y, function()
        local listGui = makeUI("Frame", {Size=UDim2.new(0,250,0,350), Position=UDim2.new(0.5,-125,0.5,-175), BackgroundColor3=Color3.fromRGB(30,30,30), BackgroundTransparency=0.2}, g, 15)
        makeUI("TextLabel", {Size=UDim2.new(1,0,0,40), BackgroundColor3=Color3.fromRGB(50,50,50), Text="Игроки", TextColor3=Color3.new(1,1,1), TextScaled=true}, listGui, 15)
        
        local scroll = makeUI("ScrollingFrame", {Size=UDim2.new(1,0,0.85,-40), Position=UDim2.new(0,0,0,40), BackgroundTransparency=1, ScrollBarThickness=5}, listGui)
        local yPos = 5
        
        for _, plr in ipairs(P:GetPlayers()) do
            if plr ~= p then
                local btn = makeUI("TextButton", {Size=UDim2.new(0.9,0,0,35), Position=UDim2.new(0.05,0,0,yPos), BackgroundColor3=Color3.fromRGB(60,60,60), BackgroundTransparency=0.4, Text=plr.DisplayName.." (@"..plr.Name..")", TextColor3=Color3.new(1,1,1), TextScaled=true}, scroll, 8)
                btn.MouseButton1Click:Connect(function()
                    targetPlayer = plr 
                    targetLabel.Text = "Цель: " .. plr.DisplayName 
                    listGui:Destroy() 
                end)
                yPos += 40
            end
        end
        
        local closeBtn = makeUI("TextButton", {Size=UDim2.new(0.3,0,0,30), Position=UDim2.new(0.35,0,1,-35), BackgroundColor3=Color3.fromRGB(150,40,40), Text="Закрыть", TextColor3=Color3.new(1,1,1)}, listGui, 8)
        closeBtn.MouseButton1Click:Connect(function() listGui:Destroy() end)
    end)
    y += 45

    -- ФЛИНГ
    local flingBtn = B("Флинг: OFF", y, function()
        if flingConn then 
            flingConn:Disconnect() 
            flingConn = nil 
            flingBtn.Text = "Флинг: OFF" 
            flingBtn.BackgroundColor3 = Color3.fromRGB(60,60,60) 
            return 
        end
        
        if not targetPlayer or not targetPlayer.Character then 
            flingBtn.Text = "Цель мертва/не выбрана!" 
            task.wait(1.5) 
            flingBtn.Text = "Флинг: OFF" 
            return 
        end
        
        flingBtn.Text = "Флинг: ON (" .. targetPlayer.DisplayName .. ")" 
        flingBtn.BackgroundColor3 = Color3.fromRGB(150,30,30)
        
        flingConn = R.Heartbeat:Connect(function()
            local myRoot = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myRoot and targetRoot then
                if (myRoot.Position - targetRoot.Position).Magnitude < 5 then
                    targetRoot.CFrame = myRoot.CFrame * CFrame.new(0, -3, 0)
                    targetRoot.Velocity = Vector3.new(0, -1000, 0)
                end
            end
        end)
    end, Color3.fromRGB(120, 40, 40))
    y += 45
    
    B("Закрыть меню", y, function() g:Destroy() end)
    
    -- Переключение меню
    openBtn.MouseButton1Click:Connect(function() m.Visible = not m.Visible end)
    U.InputBegan:Connect(function(i, t) 
        if not t and i.KeyCode == Enum.KeyCode.K then 
            m.Visible = not m.Visible 
        end 
    end)
end

return M
