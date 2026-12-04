-- Город: Аксаи
-- 1 скрипт
-- Версия: 2

local P = game:GetService("Players")
local U = game:GetService("UserInputService")
local R = game:GetService("RunService")
local p = P.LocalPlayer
local pg = p:WaitForChild("PlayerGui")

local j, f, fs, fc, lv = false, false, 50, nil, nil
local autoRespawn = false
local flingConn, targetPlayer = nil, nil
local speedEnabled, targetSpeed, speedThread = false, 16, nil
local flyY = 0
local isFlinging = false

-- Переменные для Инф‑джампа (Eclipse style)
local holdingJump = false
local jumpPower = 50  -- можно задать фиксированное значение или использовать humanoid.JumpPower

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

local function B(text, y, callback, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(.9, 0, 0, 30)
	b.Position = UDim2.new(.05, 0, 0, y)
	b.BackgroundColor3 = color or Color3.fromRGB(60,60,60)
	b.BackgroundTransparency = 0.4
	b.TextColor3 = Color3.new(1,1,1)
	b.Text = text
	b.TextScaled = true
	b.Parent = scroll
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = b
	
	b.MouseButton1Click:Connect(function()
		clickSound:Play()
		local success, err = pcall(function() callback(b) end)
		if not success then warn("Ошибка: " .. tostring(err)) end
	end)
	return b
end

local y = 10

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(.9, 0, 0, 30)
speedBox.Position = UDim2.new(.05, 0, 0, y)
speedBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
speedBox.BackgroundTransparency = 0.4
speedBox.TextColor3 = Color3.new(1,1,1)
speedBox.Text = "16"
speedBox.Parent = scroll
local c4 = Instance.new("UICorner"); c4.CornerRadius = UDim.new(0, 8); c4.Parent = speedBox
y += 35

B("Скорость: OFF", y, function(btn)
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
y += 35

-- ================= ИНФ‑ДЖАМП (ECLIPSE STYLE) =================
B("Инф‑джамп (Eclipse): OFF", y, function(btn)
	j = not j
	btn.Text = j and "Инф‑джамп (Eclipse): ON" or "Инф‑джамп (Eclipse): OFF"
	btn.BackgroundColor3 = j and Color3.fromRGB(30,150,30) or Color3.fromRGB(60,60,60)
end)
y += 35

-- Обработка зажатия пробела (ПК) – новая реализация Infinite Jump
U.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.Space then
		holdingJump = true
		task.spawn(function()
			while holdingJump and j do
				local character = p.Character
				if character then
					local humanoid = character:FindFirstChildOfClass("Humanoid")
					local humanoidRoot = character:FindFirstChild("HumanoidRootPart")
					if humanoid and humanoidRoot then
						-- Новая реализация бесконечного прыжка
						humanoidRoot.AssemblyLinearVelocity = Vector3.new(
							humanoidRoot.AssemblyLinearVelocity.X,
							humanoid.JumpPower,          -- можно заменить на фиксированное число, например 50
							humanoidRoot.AssemblyLinearVelocity.Z
						)
					end
				end
				task.wait()
			end
		end)
	end
end)

U.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Space then
		holdingJump = false
	end
end)

-- Поддержка мобильных
