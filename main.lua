
--[[
    HUB GPT
    Roblox Studio
    LocalScript в StarterPlayerScripts
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local Settings = {
    Fly = false,
    ESP = false,
    Noclip = false,
    Invisible = false,
    InfiniteJump = false,
    Speed = 16,
    JumpPower = 50
}

local function getCharacter()
    return player.Character
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

-- SPEED
local function setSpeed(value)
    Settings.Speed = value
    local hum = getHumanoid()
    if hum then hum.WalkSpeed = value end
end

-- SUPER JUMP
local function setJump(value)
    Settings.JumpPower = value
    local hum = getHumanoid()
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = value
    end
end

-- ESP
local function updateESP()
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target.Character then
            local char = target.Character
            local old = char:FindFirstChild("GPT_ESP")
            if old then old:Destroy() end

            if Settings.ESP then
                local highlight = Instance.new("Highlight")
                highlight.Name = "GPT_ESP"
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.Parent = char
            end
        end
    end
end

-- INVISIBLE (LOCAL)
local function setInvisible(enabled)
    Settings.Invisible = enabled
    local char = getCharacter()
    if not char then return end

    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.LocalTransparencyModifier = enabled and 1 or 0
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            obj.Transparency = enabled and 1 or 0
        end
    end
end

-- NOCLIP
RunService.Stepped:Connect(function()
    if not Settings.Noclip then return end

    local char = getCharacter()
    if char then
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.CanCollide = false
            end
        end
    end
end)

-- INFINITE JUMP
UIS.JumpRequest:Connect(function()
    if Settings.InfiniteJump then
        local hum = getHumanoid()
        if hum then hum:ChangeState(
            Enum.HumanoidStateType.Jumping
        ) end
    end
end)

-- FLY
local flyConnection

local function setFly(enabled)
    Settings.Fly = enabled

    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    if not enabled then return end

    local char = getCharacter()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = getHumanoid()
    if not root or not hum then return end

    local velocity = Instance.new("BodyVelocity")
    velocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    velocity.Parent = root

    flyConnection = RunService.RenderStepped:Connect(function()
        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            direction += camera.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.S) then
            direction -= camera.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.A) then
            direction -= camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.D) then
            direction += camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            direction += Vector3.yAxis
        end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            direction -= Vector3.yAxis
        end

        velocity.Velocity = direction.Magnitude > 0
            and direction.Unit * 50 or Vector3.zero
    end)
end

-- RESET
local function resetSettings()
    setFly(false)
    setInvisible(false)
    Settings.ESP = false
    updateESP()
    Settings.Noclip = false
    Settings.InfiniteJump = false
    setSpeed(16)
    setJump(50)
end

-- COMMANDS
_G.HUB_GPT = {
    Fly = setFly,
    ESP = function(v)
        Settings.ESP = v
        updateESP()
    end,
    Invisible = setInvisible,
    Speed = setSpeed,
    Jump = setJump,
    Noclip = function(v) Settings.Noclip = v end,
    InfiniteJump = function(v) Settings.InfiniteJump = v end,
    Reset = resetSettings,
    Settings = Settings
}

print("HUB GPT loaded successfully!")
