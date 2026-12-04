local function toggleInfJump(state)
    infJumpEnabled = state
    if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
    
    if infJumpEnabled then
        infJumpConn = U.JumpRequest:Connect(function()
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            
            if hum and hrp and hum:GetState() ~= Enum.HumanoidStateType.Dead then
                -- 1. Пытаемся штатно (для игр без блокировки)
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
                
                -- 2. ПРИНУДИТЕЛЬНО подбрасываем физикой (сработает даже в воздухе)
                -- Ждём долю секунды, чтобы ChangeState не конфликтовал
                task.delay(0.03, function()
                    if hrp and hrp.Parent then
                        -- Устанавливаем скорость вверх, игнорируя проверку земли
                        hrp.Velocity = Vector3.new(
                            hrp.Velocity.X, 
                            jumpPower,  -- сила прыжка (50 по умолчанию)
                            hrp.Velocity.Z
                        )
                    end
                end)
            end
        end)
        notify("Inf Jump: ВКЛ (работает в воздухе)")
    else
        notify("Inf Jump: ВЫКЛ")
    end
end
