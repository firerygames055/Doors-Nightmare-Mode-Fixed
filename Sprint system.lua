---====== DOORS-Themed Sprint System ======---
task.spawn(function()
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local TweenService = game:GetService("TweenService")

    local Plr = Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local SPRINT_KEY = Enum.KeyCode.LeftShift
    local MAX_STAMINA = 100
    local DRAIN_RATE = 26
    local REGEN_RATE = 18
    local EXHAUSTED_REGEN = 11
    local EXHAUST_RECOVER_AT = 30
    local SPRINT_SPEED_BOOST = 7
    local SPRINT_FOV_BOOST = 8

    local stamina = MAX_STAMINA
    local isSprinting = false
    local isExhausted = false
    local shiftHeld = false

    local playerGui = Plr:WaitForChild("PlayerGui")
    local oldGui = playerGui:FindFirstChild("DoorsSprintUI")
    if oldGui then oldGui:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "DoorsSprintUI"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = playerGui

    local container = Instance.new("Frame")
    container.Name = "StaminaContainer"
    container.AnchorPoint = Vector2.new(0.5, 1)
    container.Position = UDim2.new(0.5, 0, 0.94, 0)
    container.Size = UDim2.new(0, 240, 0, 22)
    container.BackgroundColor3 = Color3.fromRGB(22, 18, 15)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = container

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(222, 193, 148)
    stroke.Thickness = 1.5
    stroke.Transparency = 1
    stroke.Parent = container

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.AnchorPoint = Vector2.new(0, 0.5)
    fill.Position = UDim2.new(0, 3, 0.5, 0)
    fill.Size = UDim2.new(1, -6, 1, -6)
    fill.BackgroundColor3 = Color3.fromRGB(255, 226, 179)
    fill.BackgroundTransparency = 1
    fill.BorderSizePixel = 0
    fill.Parent = container

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 3)
    fillCorner.Parent = fill

    local label = Instance.new("TextLabel")
    label.Name = "SprintLabel"
    label.AnchorPoint = Vector2.new(0.5, 1)
    label.Position = UDim2.new(0.5, 0, 0, -2)
    label.Size = UDim2.new(1, 0, 0, 16)
    label.BackgroundTransparency = 1
    label.Text = "SPRINT [SHIFT]"
    label.TextColor3 = Color3.fromRGB(255, 235, 200)
    label.TextStrokeTransparency = 0.4
    label.TextTransparency = 1
    label.Font = Enum.Font.Oswald
    label.TextSize = 14
    label.Parent = container

    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        local mobileBtn = Instance.new("TextButton")
        mobileBtn.Name = "MobileSprintBtn"
        mobileBtn.AnchorPoint = Vector2.new(1, 1)
        mobileBtn.Position = UDim2.new(0.92, 0, 0.78, 0)
        mobileBtn.Size = UDim2.new(0, 68, 0, 68)
        mobileBtn.BackgroundColor3 = Color3.fromRGB(22, 18, 15)
        mobileBtn.BackgroundTransparency = 0.35
        mobileBtn.Text = "SPRINT"
        mobileBtn.TextColor3 = Color3.fromRGB(255, 235, 200)
        mobileBtn.Font = Enum.Font.Oswald
        mobileBtn.TextSize = 16
        mobileBtn.Parent = screenGui

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(1, 0)
        btnCorner.Parent = mobileBtn

        local btnStroke = Instance.new("UIStroke")
        btnStroke.Color = Color3.fromRGB(222, 193, 148)
        btnStroke.Thickness = 2
        btnStroke.Parent = mobileBtn

        mobileBtn.MouseButton1Down:Connect(function() shiftHeld = true end)
        mobileBtn.MouseButton1Up:Connect(function() shiftHeld = false end)
        mobileBtn.TouchEnded:Connect(function() shiftHeld = false end)
    end

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == SPRINT_KEY then
            shiftHeld = true
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.KeyCode == SPRINT_KEY then
            shiftHeld = false
        end
    end)

    local uiVisible = false
    local function setUIVisibility(visible)
        if uiVisible == visible then return end
        uiVisible = visible
        local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        TweenService:Create(container, info, { BackgroundTransparency = visible and 0.35 or 1 }):Play()
        TweenService:Create(stroke, info, { Transparency = visible and 0.15 or 1 }):Play()
        TweenService:Create(fill, info, { BackgroundTransparency = visible and 0.1 or 1 }):Play()
        TweenService:Create(label, info, { TextTransparency = visible and 0.1 or 1 }):Play()
    end

    local okMain, MainGame = pcall(function()
        return require(Plr.PlayerGui.MainUI.Initiator.Main_Game)
    end)

    local lastBoostApplied = 0
    local baseFOV = 70

    RunService.RenderStepped:Connect(function(dt)
        local char = Plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if not hum or not root or hum.Health <= 0 then
            isSprinting = false
            setUIVisibility(false)
            return
        end

        local isHiding = Plr:GetAttribute("Hiding") == true or char:GetAttribute("Hiding") == true
        local isCrouching = char:GetAttribute("Crouching") == true
        local isMoving = hum.MoveDirection.Magnitude > 0.1

        if shiftHeld and isMoving and not isExhausted and not isHiding and not isCrouching and stamina > 0 then
            isSprinting = true
        else
            isSprinting = false
        end

        if isSprinting then
            stamina = math.max(0, stamina - (DRAIN_RATE * dt))
            if stamina <= 0 then
                isExhausted = true
                isSprinting = false
            end
        else
            local rate = isExhausted and EXHAUSTED_REGEN or REGEN_RATE
            stamina = math.min(MAX_STAMINA, stamina + (rate * dt))
            if isExhausted and stamina >= EXHAUST_RECOVER_AT then
                isExhausted = false
            end
        end

        local ratio = math.clamp(stamina / MAX_STAMINA, 0, 1)
        fill.Size = UDim2.new(ratio, -6, 1, -6)

        if isExhausted then
            fill.BackgroundColor3 = Color3.fromRGB(200, 65, 55)
            label.Text = "EXHAUSTED"
        else
            fill.BackgroundColor3 = Color3.fromRGB(255, 226, 179)
            label.Text = "SPRINT [SHIFT]"
        end

        setUIVisibility(stamina < MAX_STAMINA or isSprinting)

        local targetBoost = isSprinting and SPRINT_SPEED_BOOST or 0
        if targetBoost ~= lastBoostApplied then
            hum.WalkSpeed = math.max(0, hum.WalkSpeed - lastBoostApplied + targetBoost)
            lastBoostApplied = targetBoost
        end

        if okMain and MainGame and type(MainGame.fov) == "number" then
            local targetFov = baseFOV + (isSprinting and SPRINT_FOV_BOOST or 0)
            Camera.FieldOfView = Camera.FieldOfView + (targetFov - Camera.FieldOfView) * math.min(1, dt * 10)
        else
            local targetFov = 70 + (isSprinting and SPRINT_FOV_BOOST or 0)
            Camera.FieldOfView = Camera.FieldOfView + (targetFov - Camera.FieldOfView) * math.min(1, dt * 10)
        end
    end)
end)
