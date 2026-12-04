-- Переменные для Инф-джампа (Eclipse style)
local holdingJump = false
local jumpPower = 50
local infJumpEnabled = false
local infJumpConn = nil

-- Функция включения/выключения Inf Jump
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
            if hum and hum:GetState() ~= Enum.HumanoidStateType.Dead then
                -- ПРИНУДИТЕЛЬНЫЙ прыжок: игнорируем проверку FloorMaterial
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
        notify("Inf Jump: ВКЛ")
    else
        notify("Inf Jump: ВЫКЛ")
    end
end
