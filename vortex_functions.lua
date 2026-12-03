[03.12.2026 11:22] MR.PANDA: local M = {}

function M:Init()
    local P,U,R=game:GetService("Players"),game:GetService("UserInputService"),game:GetService("RunService")
    local p=P.LocalPlayer local pg=p:WaitForChild("PlayerGui")
    local f,j,fs,fc,bv=false,false,50,nil,nil
    local flingConn, targetPlayer = nil, nil
    local autoRespawn = false
    
    -- Увеличенное меню (ширина 320, высота 590)
    local g=Instance.new("ScreenGui") g.Name="VortexAI" g.ResetOnSpawn=false g.Parent=pg
    local open=Instance.new("TextButton") open.Size=UDim2.new(0,60,0,40) open.Position=UDim2.new(0,10,0,10) open.BackgroundColor3=Color3.fromRGB(50,50,50) open.TextColor3=Color3.new(1,1,1) open.Text="МЕНЮ" open.TextScaled=true open.Parent=g
    local m=Instance.new("Frame") m.Size=UDim2.new(0,320,0,590) m.Position=UDim2.new(.05,0,.1,0) m.BackgroundColor3=Color3.fromRGB(30,30,30) m.Active=true m.Draggable=true m.Parent=g
    local t=Instance.new("TextLabel") t.Size=UDim2.new(1,0,0,40) t.BackgroundColor3=Color3.fromRGB(50,50,50) t.Text="vortex ai" t.TextColor3=Color3.new(1,1,1) t.TextScaled=true t.Parent=m
    
    local function B(x,y,c,color) local b=Instance.new("TextButton") b.Size=UDim2.new(.9,0,0,35) b.Position=UDim2.new(.05,0,0,y) b.BackgroundColor3=color or Color3.fromRGB(70,70,70) b.TextColor3=Color3.new(1,1,1) b.Text=x b.TextScaled=true b.Parent=m b.MouseButton1Click:Connect(c) return b end
    
    -- Старые функции
    local s=Instance.new("TextBox") s.Size=UDim2.new(.9,0,0,30) s.Position=UDim2.new(.05,0,0,50) s.BackgroundColor3=Color3.fromRGB(50,50,50) s.TextColor3=Color3.new(1,1,1) s.Text="16" s.Parent=m
    B("Скорость",85,function() local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid") local v=tonumber(s.Text) if h and v then h.WalkSpeed=v end end)
    local ib=B("Инф-джамп: выкл",125,function() j=not j ib.Text="Инф-джамп: "..(j and "вкл" or "выкл") end)
    U.JumpRequest:Connect(function() if j and p.Character then local h=p.Character:FindFirstChildOfClass("Humanoid") if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)
    local fb=B("Полёт: выкл",165,function() f=not f fb.Text="Полёт: "..(f and "вкл" or "выкл") local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart") if not r then return end if f then bv=Instance.new("BodyVelocity") bv.MaxForce=Vector3.new(1e5,1e5,1e5) bv.Velocity=Vector3.zero bv.Parent=r fc=R.Heartbeat:Connect(function() if not f or not r or not bv then return end local d=Vector3.zero if U:IsKeyDown(Enum.KeyCode.W) then d+=r.CFrame.LookVector end if U:IsKeyDown(Enum.KeyCode.S) then d-=r.CFrame.LookVector end if U:IsKeyDown(Enum.KeyCode.A) then d-=r.CFrame.RightVector end if U:IsKeyDown(Enum.KeyCode.D) then d+=r.CFrame.RightVector end if U:IsKeyDown(Enum.KeyCode.Space) then d+=Vector3.new(0,1,0) end if U:IsKeyDown(Enum.KeyCode.LeftControl) then d-=Vector3.new(0,1,0) end bv.Velocity=d.Magnitude>0 and d.Unit*fs or Vector3.zero end) else if fc then fc:Disconnect() fc=nil end if bv then bv:Destroy() bv=nil end end end)
    
    -- Телепорт
    local tp={["Спавн"]=Vector3.new(0,5,0),["Центр"]=Vector3.new(100,10,100)} local y=205 for n,v in pairs(tp) do B("ТП: "..n,y,function() local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart") if r then r.CFrame=CFrame.new(v) end end) y+=35 end
    
    -- АВТО-РЕСПАВН (новая функция)
    p.CharacterAdded:Connect(function(char)
        if autoRespawn then
            local hum = char:WaitForChild("Humanoid")
            hum.Died:Wait()
            task.wait(0.5) -- Небольшая задержка
            p:LoadCharacter() -- Мгновенный респавн
        end
    end)
    
    local arBtn = B("Авто-респавн: выкл", y+10, function()
        autoRespawn = not autoRespawn
        arBtn.Text = "Авто-респавн: " .. (autoRespawn and "вкл" or "выкл")
        arBtn.BackgroundColor3 = autoRespawn and Color3.fromRGB(30,150,30) or Color3.fromRGB(70,70,70)
    end)
    y += 45
    -- ФЛИНГ
    local flingBox=Instance.new("TextBox") flingBox.Size=UDim2.new(.9,0,0,30) flingBox.Position=UDim2.new(.05,0,0,y+10) flingBox.BackgroundColor3=Color3.fromRGB(50,50,50) flingBox.TextColor3=Color3.new(1,1,1) flingBox.PlaceholderText="Ник игрока для флинга" flingBox.Parent=m
    local flingBtn=B("Включить флинг (найди цель)", y+50, function()
        if flingConn then flingConn:Disconnect() flingConn=nil flingBtn.Text="Включить флинг (найди цель)" flingBtn.BackgroundColor3=Color3.fromRGB(70,70,70) return end
        targetPlayer = P:FindFirstChild(flingBox.Text)
        if not targetPlayer then flingBtn.Text="Игрок не найден!" return end
        flingBtn.Text="Флинг активен: "..targetPlayer.Name
        flingBtn.BackgroundColor3=Color3.fromRGB(150,30,30)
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
    y += 90
    
    B("Закрыть",y+10,function() g:Destroy() end)
    open.MouseButton1Click:Connect(function() m.Visible=not m.Visible end)
    U.InputBegan:Connect(function(i,t) if not t and i.KeyCode==Enum.KeyCode.K then m.Visible=not m.Visible end end)
end

return M
