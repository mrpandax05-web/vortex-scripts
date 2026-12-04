-- Получаем корень персонажа, учитывая возможный альтернативный объект
local function getRoot(character)
    return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("RootPart")
end

-- Инф‑джамп (Delta‑совместимый)
U.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Space then
        holdingJump = true
        task.spawn(function()
            while holdingJump and j do
                local character = p.Character
                if character then
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    local root = getRoot(character)
                    if humanoid and root then
                        root.Velocity = Vector3.new(
                            root.Velocity.X,
                            humanoid.JumpPower,   -- можно заменить на 50
                            root.Velocity.Z
                        )
                    end
                end
                task.wait()
            end
        end)
    end
end)

-- Телепорт в центр (Delta‑совместимый)
B("Телепорт в ЦЕНТР", y, function()
    local character = p.Character
    local root = getRoot(character)
    if not root then return end

    local mapCenter = nil
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("arena")
            or v.Name:lower():find("baseplate")
            or v.Name:lower():find("spawnlocation")
            or v.Name:lower():find("delta_center")) then
            mapCenter = v.Position + Vector3.new(0,5,0)
            break
        end
    end
    if not mapCenter then mapCenter = Vector3.new(0,100,0) end
    root.CFrame = CFrame.new(mapCenter)
end)
