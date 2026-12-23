local G = getgenv()
if G.NobulemAwesomeLoaded then return end
G.NobulemAwesomeLoaded = true

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

local Config = {
    speed = false,
    walkSpeed = 32,
    jump = false,
    jumpPower = 80,
    noclip = false,
    infiniteJump = false,
    fullbright = false,
}

local OriginalLighting = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd,
}

local Character
local Humanoid
local Root
local CollisionStates = {}
local Connections = {}

local function Track(connection)
    table.insert(Connections, connection)
    return connection
end

local function RefreshCharacter()
    Character = LocalPlayer.Character
    Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    Root = Character and Character:FindFirstChild("HumanoidRootPart")
    if Humanoid then
        if Config.speed then Humanoid.WalkSpeed = Config.walkSpeed end
        if Config.jump then
            Humanoid.UseJumpPower = true
            Humanoid.JumpPower = Config.jumpPower
        end
    end
end

local function ApplyStats()
    if not Humanoid then return end
    Humanoid.WalkSpeed = Config.speed and Config.walkSpeed or 16
    if Config.jump then
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = Config.jumpPower
    else
        Humanoid.JumpPower = 50
    end
end

local function ApplyFullbright(enabled)
    if enabled then
        Lighting.ClockTime = 14
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.FogEnd = 100000
    else
        Lighting.ClockTime = OriginalLighting.ClockTime
        Lighting.Brightness = OriginalLighting.Brightness
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
        Lighting.FogEnd = OriginalLighting.FogEnd
    end
end

local function RestoreCollision()
    for part, value in pairs(CollisionStates) do
        if part.Parent then part.CanCollide = value end
    end
    table.clear(CollisionStates)
end

Track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait()
    RefreshCharacter()
    ApplyStats()
end))

Track(UserInputService.JumpRequest:Connect(function()
    if Config.infiniteJump and Humanoid then
        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end))

Track(RunService.Stepped:Connect(function()
    if Config.noclip and Character then
        for _, part in ipairs(Character:GetDescendants()) do
            if part:IsA("BasePart") then
                if CollisionStates[part] == nil then
                    CollisionStates[part] = part.CanCollide
                end
                part.CanCollide = false
            end
        end
    else
        RestoreCollision()
    end
end))

RefreshCharacter()

local GuiParent
if type(gethui) == "function" then
    local ok, parent = pcall(gethui)
    if ok and parent then GuiParent = parent end
end
GuiParent = GuiParent or CoreGui

local Gui = Instance.new("ScreenGui")
Gui.Name = "NobulemAwesome"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = GuiParent

pcall(function()
    if protectgui then protectgui(Gui) end
end)

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.Size = UDim2.fromOffset(390, 420)
Main.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
Main.BorderSizePixel = 0
Main.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 18)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(70, 78, 108)
Stroke.Transparency = 0.25
Stroke.Thickness = 1.5
Stroke.Parent = Main

local Gradient = Instance.new("UIGradient")
Gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 35, 48)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 14, 21)),
})
Gradient.Rotation = 35
Gradient.Parent = Main

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 78)
Header.BackgroundTransparency = 1
Header.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -90, 0, 35)
Title.Position = UDim2.fromOffset(24, 14)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.Text = "NOBULEM"
Title.TextColor3 = Color3.fromRGB(245, 247, 255)
Title.TextSize = 23
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(1, -90, 0, 22)
Subtitle.Position = UDim2.fromOffset(24, 48)
Subtitle.BackgroundTransparency = 1
Subtitle.Font = Enum.Font.Gotham
Subtitle.Text = "AWESOME  |  KEYLESS"
Subtitle.TextColor3 = Color3.fromRGB(139, 149, 185)
Subtitle.TextSize = 11
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Parent = Header

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(34, 34)
Close.Position = UDim2.new(1, -52, 0, 20)
Close.BackgroundColor3 = Color3.fromRGB(44, 47, 64)
Close.BorderSizePixel = 0
Close.Font = Enum.Font.GothamBold
Close.Text = "X"
Close.TextColor3 = Color3.fromRGB(236, 238, 248)
Close.TextSize = 15
Close.Parent = Header
local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 10)
CloseCorner.Parent = Close

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -48, 0, 28)
Status.Position = UDim2.fromOffset(24, 82)
Status.BackgroundColor3 = Color3.fromRGB(26, 29, 40)
Status.BorderSizePixel = 0
Status.Font = Enum.Font.GothamMedium
Status.Text = "READY"
Status.TextColor3 = Color3.fromRGB(120, 235, 170)
Status.TextSize = 12
Status.Parent = Main
local StatusCorner = Instance.new("UICorner")
StatusCorner.CornerRadius = UDim.new(0, 8)
StatusCorner.Parent = Status

local List = Instance.new("Frame")
List.Size = UDim2.new(1, -48, 1, -126)
List.Position = UDim2.fromOffset(24, 116)
List.BackgroundTransparency = 1
List.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 8)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = List

local ActiveCount = 0

local function UpdateStatus()
    Status.Text = ActiveCount == 0 and "READY" or ("ACTIVE  |  " .. ActiveCount)
end

local function CreateFeature(name, description, order, callback)
    local Row = Instance.new("Frame")
    Row.LayoutOrder = order
    Row.Size = UDim2.new(1, 0, 0, 48)
    Row.BackgroundColor3 = Color3.fromRGB(29, 32, 44)
    Row.BorderSizePixel = 0
    Row.Parent = List

    local RowCorner = Instance.new("UICorner")
    RowCorner.CornerRadius = UDim.new(0, 11)
    RowCorner.Parent = Row

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -82, 0, 24)
    NameLabel.Position = UDim2.fromOffset(14, 5)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.Text = name
    NameLabel.TextColor3 = Color3.fromRGB(234, 236, 247)
    NameLabel.TextSize = 13
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.Parent = Row

    local DescLabel = Instance.new("TextLabel")
    DescLabel.Size = UDim2.new(1, -82, 0, 17)
    DescLabel.Position = UDim2.fromOffset(14, 27)
    DescLabel.BackgroundTransparency = 1
    DescLabel.Font = Enum.Font.Gotham
    DescLabel.Text = description
    DescLabel.TextColor3 = Color3.fromRGB(128, 135, 157)
    DescLabel.TextSize = 10
    DescLabel.TextXAlignment = Enum.TextXAlignment.Left
    DescLabel.Parent = Row

    local Switch = Instance.new("TextButton")
    Switch.Size = UDim2.fromOffset(46, 24)
    Switch.Position = UDim2.new(1, -58, 0.5, -12)
    Switch.BackgroundColor3 = Color3.fromRGB(48, 52, 70)
    Switch.BorderSizePixel = 0
    Switch.Text = ""
    Switch.Parent = Row

    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = Switch

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.fromOffset(18, 18)
    Knob.Position = UDim2.fromOffset(3, 3)
    Knob.BackgroundColor3 = Color3.fromRGB(210, 214, 229)
    Knob.BorderSizePixel = 0
    Knob.Parent = Switch
    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob

    local enabled = false
    Switch.Activated:Connect(function()
        enabled = not enabled
        ActiveCount += enabled and 1 or -1
        callback(enabled)
        TweenService:Create(Switch, TweenInfo.new(0.16), {
            BackgroundColor3 = enabled and Color3.fromRGB(118, 91, 255) or Color3.fromRGB(48, 52, 70)
        }):Play()
        TweenService:Create(Knob, TweenInfo.new(0.16), {
            Position = enabled and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = enabled and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(210, 214, 229)
        }):Play()
        UpdateStatus()
    end)
end

CreateFeature("SPEED", "Set walk speed to 32", 1, function(enabled)
    Config.speed = enabled
    ApplyStats()
end)

CreateFeature("JUMP", "Set jump power to 80", 2, function(enabled)
    Config.jump = enabled
    ApplyStats()
end)

CreateFeature("NOCLIP", "Pass through walls", 3, function(enabled)
    Config.noclip = enabled
    if not enabled then RestoreCollision() end
end)

CreateFeature("INFINITE JUMP", "Jump while airborne", 4, function(enabled)
    Config.infiniteJump = enabled
end)

CreateFeature("FULLBRIGHT", "Maximum visibility", 5, function(enabled)
    Config.fullbright = enabled
    ApplyFullbright(enabled)
end)

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

Close.Activated:Connect(function()
    Gui.Enabled = not Gui.Enabled
end)

Track(UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightControl then
        Gui.Enabled = not Gui.Enabled
    end
end))

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Nobulem Awesome",
        Text = "Loaded  |  RightControl to open",
        Duration = 5,
    })
end)
