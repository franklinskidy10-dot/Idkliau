-- // Speed + Fly Menu para Delta Executor (Mobile Friendly)
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local flying = false
local flySpeed = 60
local currentSpeed = 16

-- Crear GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DeltaSpeedFly"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 320, 0, 420)
frame.Position = UDim2.new(0.5, -160, 0.5, -210)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Visible = true
frame.Parent = screenGui

-- Hacerlo arrastrable (importante en móvil)
local dragging = false
local dragInput
local dragStart
local startPos

local function update(input)
    local delta = input.Position - dragStart
    frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        update(input)
    end
end)

-- Título
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
title.Text = "Delta Menu - Speed & Fly"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Velocidad
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, 0, 0, 40)
speedLabel.Position = UDim2.new(0, 0, 0, 60)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Velocidad actual: " .. currentSpeed
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.TextScaled = true
speedLabel.Font = Enum.Font.Gotham
speedLabel.Parent = frame

local speeds = {16, 50, 100, 200, 350, 500}

for i, spd in ipairs(speeds) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 45)
    btn.Position = UDim2.new(0.05, 0, 0, 110 + (i-1)*55)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.Text = spd .. " WalkSpeed"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamSemibold
    btn.Parent = frame
    
    btn.MouseButton1Click:Connect(function()
        currentSpeed = spd
        humanoid.WalkSpeed = spd
        speedLabel.Text = "Velocidad actual: " .. spd
    end)
end

-- Botón Volar
local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0.9, 0, 0, 60)
flyButton.Position = UDim2.new(0.05, 0, 1, -80)
flyButton.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
flyButton.Text = "🚀 ACTIVAR VUELO"
flyButton.TextColor3 = Color3.new(1,1,1)
flyButton.TextScaled = true
flyButton.Font = Enum.Font.GothamBold
flyButton.Parent = frame

-- Cerrar
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 40, 0, 40)
closeBtn.Position = UDim2.new(1, -45, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.TextScaled = true
closeBtn.Parent = frame

-- Función de Vuelo
local bodyVelocity, bodyGyro

local function toggleFly()
    flying = not flying
    
    if flying then
        humanoid.PlatformStand = true
        flyButton.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
        flyButton.Text = "🛑 DESACTIVAR VUELO"
        
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
        bodyVelocity.Parent = character.HumanoidRootPart
        
        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(4000, 4000, 4000)
        bodyGyro.P = 3000
        bodyGyro.Parent = character.HumanoidRootPart
        
        spawn(function()
            while flying and character and character:FindFirstChild("HumanoidRootPart") do
                local cam = workspace.CurrentCamera
                local move = Vector3.new(0,0,0)
                
                if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
                if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0,1,0) end
                
                if move.Magnitude > 0 then
                    bodyVelocity.Velocity = move.Unit * flySpeed
                else
                    bodyVelocity.Velocity = Vector3.new(0,0,0)
                end
                
                bodyGyro.CFrame = cam.CFrame
                wait()
            end
        end)
    else
        flyButton.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
        flyButton.Text = "🚀
ACTIVAR VUELO"
        humanoid.PlatformStand = false
        if bodyVelocity then bodyVelocity:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
    end
end

flyButton.MouseButton1Click:Connect(toggleFly)
closeBtn.MouseButton1Click:Connect(function() screenGui:Destroy() end)

print("✅ Delta Menu cargado - Toca y arrastra el menú")
