local M = {}

function M:Init()
    local P,U,R=game:GetService("Players"),game:GetService("UserInputService"),game:GetService("RunService")
    local p=P.LocalPlayer local pg=p:WaitForChild("PlayerGui")
    local f,j,fs,fc,lv=false,false,50,nil,nil
    local flingConn, targetPlayer = nil, nil
    local autoRespawn = false
    
    -- Создание интерфейса
    local g=Instance.new("ScreenGui") g.Name="VortexAI" g.ResetOnSpawn=false g.Parent=pg
    local open=Instance.new("TextButton") open.Size=UDim2.new(0,70,0,40) open.Position=UDim2.new(0,10,0,10) open.BackgroundColor3=Color3.fromRGB(40,40,40) open.BackgroundTransparency=0.3 open.TextColor3=Color3.new(1,1,1) open.Text="МЕНЮ" open.TextScaled=true open.Parent=g
    local corner1 = Instance.new("UICorner"); corner1.CornerRadius = UDim.new(0, 10); corner1.Parent = open
    
    -- Главное окно
    local m=Instance.new("Frame") m.Size=UDim2.new(0,320,0,600) m.Position=UDim2.new(.05,0,.1,0) m.BackgroundColor3=Color3.fromRGB(30,30,30) m.BackgroundTransparency=0.3 m.Active=true m.Draggable=true m.Parent=g
    local corner2 = Instance.new("UICorner"); corner2.CornerRadius = UDim.new(0, 15); corner2.Parent = m
    
    -- Заголовок
    local t=Instance.new("TextLabel") t.Size=UDim2.new(1,0,0,40) t.BackgroundColor3=Color3.fromRGB(50,50,50) t.BackgroundTransparency=0.3 t.Text="vortex ai" t.TextColor3=Color3.new(1,1,1) t.TextScaled=true t.Parent=m
    local corner3 = Instance.new("UICorner"); corner3.CornerRadius = UDim.new(0, 15); corner3.Parent = t
    
    -- Стилизованная функция кнопок
    local function B(x,y,c,color) 
        local b=Instance.new("TextButton") 
        b.Size=UDim2.new(.9,0,0,35) b.Position=UDim2.new(.05,0,0,y) 
        b.BackgroundColor3=color or Color3.fromRGB(60,60,60) 
        b.BackgroundTransparency=0.4
        b.TextColor3=Color3.new(1,1,1) b.Text=x b.TextScaled=true b.Parent=m 
        local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 10); corner.Parent = b
        b.MouseButton1Click:Connect(c) 
        return b 
    end
    
    -- Скорость, джамп и т.д.
    local s=Instance.new("TextBox") s.Size=UDim2.new(.9,0,0,30) s.Position=UDim2.new(.05,0,0,50) s.BackgroundColor3=Color3.fromRGB(50,50,50) s.BackgroundTransparency=0.4 s.TextColor3=Color3.new(1,1,1) s.Text="16" s.Parent=m
    local corner4 = Instance.new("UICorner"); corner4.CornerRadius = UDim.new(0, 8); corner4.Parent = s
    B("Скорость",85,function() local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid") local v=tonumber(s.Text) if h and v then h.WalkSpeed=v end end)
    
    local ib=B("Инф-джамп: выкл",125,function() j=not j ib.Text="Инф-джамп: "..(j and "вкл" or "выкл") end)
    U.JumpRequest:Connect(function() if j and p.Character then local h=p.Character:FindFirstChildOfClass("Humanoid") if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)
    
    -- ПОЛЁТ (LinearVelocity)
    local fb=B("Полёт: выкл",165,function() 
        f=not f 
        fb.Text="Полёт: "..(f and "вкл" or "выкл") 
        local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart") 
        if not r then return end 
        
        if f then 
            lv=Instance.new("LinearVelocity") 
            lv.MaxForce=math.huge 
            lv.VectorVelocity=Vector3.zero 
            lv.Parent=r 
            local att = Instance.new("Attachment", r)
            lv.Attachment0 = att
            fc=R.Heartbeat:Connect(function() 
                if not f or not r or not lv then return end 
                local d=Vector3.zero 
                if U:IsKeyDown(Enum.KeyCode.W) then d+=r.CFrame.LookVector end 
                if U:IsKeyDown(Enum.KeyCode.S) then d-=r.CFrame.LookVector end 
                if U:IsKeyDown(Enum.KeyCode.A) then d-=r.CFrame.RightVector end 
                if U:IsKeyDown(Enum.KeyCode.D) then d+=r.CFrame.RightVector end 
                if U:IsKeyDown(Enum.KeyCode.Space) then d+=Vector3.new(0,1,0) end 
                if U:IsKeyDown(Enum.KeyCode.LeftControl) then d-=Vector3.new(0,1,0) end 
                lv.VectorVelocity=d.Magnitude>0 and d.Unit*fs or Vector3.zero 
            end) 
        else 
            if fc then fc:Disconnect() fc=nil end 
            if lv then lv:Destroy() lv=nil end 
        end 
    end)
    
    -- ТЕЛЕПОРТЫ
    local y=205 
    B("Телепорт в VOID (под карту)",y,function() 
        local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart") 
        if r then r.CFrame=CFrame.new(Vector3.new(0,-500,0)) end 
    end) 
    y+=45
    
    B("Телепорт в ЦЕНТР карты",y,function() 
        local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart") 
        if r then r.CFrame=CFrame.new(Vector3.new(0,10,0)) end 
    end) 
    y+=45

    -- АВТО-РЕСПАВН
    p.CharacterAdded:Connect(function(char)
        if autoRespawn then
            local hum = char:WaitForChild("Humanoid")
            hum.Died:Wait()
            task.wait(0.5)
            p:LoadCharacter()
        end
    end)
    local arBtn = B("Авто-респавн: выкл", y, function()
        autoRespawn = not autoRespawn
        arBtn.Text = "Авто-респавн: " .. (autoRespawn and "вкл" or "выкл")
        arBtn.BackgroundColor3 = autoRespawn and Color3.fromRGB(30,150,30) or Color3.fromRGB(70,70,70)
    end)
    y += 45

    -- СИСТЕМА ВЫБОРА ИГРОКА (ФЛИНГ)
    local selectedPlayerLabel = Instance.new("TextLabel")
    selectedPlayerLabel.Size = UDim2.new(.9, 0, 0, 30)
    selectedPlayerLabel.Position = UDim2.new(.05, 0, 0, y)
    selectedPlayerLabel.BackgroundColor3 = Color3.fromRGB(40,40,40)
    selectedPlayerLabel.BackgroundTransparency = 0.4
    selectedPlayerLabel.TextColor3 = Color3.new(1,1,1)
    selectedPlayerLabel.Text = "Цель: не выбрана"
    selectedPlayerLabel.TextScaled = true
    selectedPlayerLabel.Parent = m
    local corner6 = Instance.new("UICorner"); corner6.CornerRadius = UDim.new(0, 8); corner6.Parent = selectedPlayerLabel
    y += 40

    -- Кнопка открытия списка
    B("Выбрать игрока (по DisplayName)", y, function()
        -- Создаем окошко со списком поверх всего
        local listGui = Instance.new("Frame")
        listGui.Size = UDim2.new(0, 250, 0, 350)
        listGui.Position = UDim2.new(0.5, -125, 0.5, -175)
        listGui.BackgroundColor3 = Color3.fromRGB(30,30,30)
        listGui.BackgroundTransparency = 0.2
        listGui.Parent = g
        local cList = Instance.new("UICorner"); cList.CornerRadius = UDim.new(0, 15); cList.Parent = listGui
        
        local listTitle = Instance.new("TextLabel")
        listTitle.Size = UDim2.new(1,0,0,40) listTitle.BackgroundColor3 = Color3.fromRGB(50,50,50)
        listTitle.Text = "Игроки на сервере" listTitle.TextColor3 = Color3.new(1,1,1) listTitle.TextScaled = true
        listTitle.Parent = listGui
        local cTitle = Instance.new("UICorner"); cTitle.CornerRadius = UDim.new(0, 15); cTitle.Parent = listTitle

        -- Прокручиваемый список
        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.new(1, 0, 0.85, -40)
        scroll.Position = UDim2.new(0, 0, 0, 40)
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness = 5
        scroll.Parent = listGui

        -- Заполняем список игроками
        local yPos = 5
        for _, plr in ipairs(P:GetPlayers()) do
            if plr ~= p then -- не показываем себя
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(0.9, 0, 0, 35)
                btn.Position = UDim2.new(0.05, 0, 0, yPos)
                btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
                btn.BackgroundTransparency = 0.4
                btn.Text = plr.DisplayName .. " (@" .. plr.Name .. ")" -- Выводим DisplayName и настоящий ник
                btn.TextColor3 = Color3.new(1,1,1)
                btn.TextScaled = true
                btn.Parent = scroll
                local cBtn = Instance.new("UICorner"); cBtn.CornerRadius = UDim.new(0, 8); cBtn.Parent = btn
                
                btn.MouseButton1Click:Connect(function()
                    targetPlayer = plr
                    selectedPlayerLabel.Text = "Цель: " .. plr.DisplayName
                    listGui:Destroy() -- Закрываем список
                end)
                
                yPos = yPos + 40
            end
        end
        
        -- Кнопка закрытия списка
        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.new(0.3, 0, 0, 30)
        closeBtn.Position = UDim2.new(0.35, 0, 1, -35)
        closeBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
        closeBtn.Text = "Закрыть"
        closeBtn.TextColor3 = Color3.new(1,1,1)
        closeBtn.Parent = listGui
        local cClose = Instance.new("UICorner"); cClose.CornerRadius = UDim.new(0, 8); cClose.Parent = closeBtn
        closeBtn.MouseButton1Click:Connect(function() listGui:Destroy() end)
    end)
    y += 45

    -- Кнопка активации флинга
    local flingBtn = B("Включить флинг", y, function()
        if flingConn then 
            flingConn:Disconnect() 
            flingConn = nil 
            flingBtn.Text = "Включить флинг"
            flingBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
            return 
        end
        
        if not targetPlayer or not targetPlayer.Character then 
            flingBtn.Text = "Цель не выбрана или мертва!" 
            task.wait(1.5)
            flingBtn.Text = "Включить флинг"
            return 
        end
        
        flingBtn.Text = "Флинг активен: " .. targetPlayer.DisplayName
        flingBtn.BackgroundColor3 = Color3.fromRGB(150,30,30)
        
        flingConn = R.Heartbeat:Connect(function()
            local myRoot = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myRoot and targetRoot and flingConn then
                local dist = (myRoot.Position - targetRoot.Position).Magnitude
                if dist < 5 then
                    targetRoot.CFrame = myRoot.CFrame * CFrame.new(0, -3, 0)
                    targetRoot.Velocity = Vector3.new(0, -1000, 0)
                end
            end
        end)
    end, Color3.fromRGB(120, 40, 40))
    y += 45
    
    B("Закрыть",y,function() g:Destroy() end)
    
    open.MouseButton1Click:Connect(function() m.Visible=not m.Visible end)
    U.InputBegan:Connect(function(i,t) if not t and i.KeyCode==Enum.KeyCode.K then m.Visible=not m.Visible end end)
end

return M
