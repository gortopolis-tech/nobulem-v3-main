local G = getgenv()
if G.NobulemUniversalLoaded then return end
G.NobulemUniversalLoaded = true

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local OriginalCameraFOV = Camera and Camera.FieldOfView or 70
local OriginalGravity = Workspace.Gravity
local OriginalLighting = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd,
}

local Config = {
    speed = false,
    walkSpeed = 32,
    jump = false,
    jumpPower = 80,
    noclip = false,
    infiniteJump = false,
    fly = false,
    flySpeed = 55,
    esp = true,
    names = true,
    boxes = true,
    tracers = false,
    fullbright = false,
    fov = 70,
    gravity = 196.2,
    antiAfk = false,
    aimAssist = false,
    aimKey = Enum.UserInputType.MouseButton2,
    aimPrediction = true,
    aimProjectileSpeed = 500,
    aimGravity = 196.2,
    aimSmooth = 0.18,
    aimFOV = 120,
    aimVisibility = false,
    aimTeamCheck = false,
    espHealth = true,
    espTeamCheck = false,
    espVisibility = false,
}

local Character
local Humanoid
local Root
local BodyVelocity
local BodyGyro
local CollisionStates = {}
local ESPObjects = {}
local Connections = {}
local Active = true

local function HideESP()
    for _, object in pairs(ESPObjects) do
        for _, drawing in pairs(object) do
            pcall(function() drawing.Visible = false end)
        end
    end
end

local function RemoveESP()
    HideESP()
    for _, object in pairs(ESPObjects) do
        for _, drawing in pairs(object) do
            pcall(function() drawing:Remove() end)
        end
    end
    table.clear(ESPObjects)
end

local function Track(connection)
    table.insert(Connections, connection)
    return connection
end

local function RefreshCharacter()
    Character = LocalPlayer.Character
    Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    Root = Character and Character:FindFirstChild("HumanoidRootPart")
    if Humanoid then
        Humanoid.WalkSpeed = Config.speed and Config.walkSpeed or 16
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = Config.jump and Config.jumpPower or 50
    end
end

local function ApplyStats()
    if not Humanoid then return end
    Humanoid.WalkSpeed = Config.speed and Config.walkSpeed or 16
    Humanoid.UseJumpPower = true
    Humanoid.JumpPower = Config.jump and Config.jumpPower or 50
end

local function RestoreCollision()
    for part, value in pairs(CollisionStates) do
        if part.Parent then
            pcall(function() part.CanCollide = value end)
        end
    end
    table.clear(CollisionStates)
end

local function IsFriendly(player)
    return player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team
end

local function HasLineOfSight(target, targetCharacter)
    if not Camera then return true end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = LocalPlayer.Character and { LocalPlayer.Character } or {}
    params.IgnoreWater = true
    local direction = target.Position - Camera.CFrame.Position
    local result = Workspace:Raycast(Camera.CFrame.Position, direction, params)
    if not result then return true end
    return result.Instance == target or result.Instance:IsDescendantOf(targetCharacter)
end

local function PredictTarget(target, targetRoot)
    if not Config.aimPrediction then return target.Position end
    local origin = Camera.CFrame.Position
    local targetPosition = target.Position
    local velocity = targetRoot and targetRoot.AssemblyLinearVelocity or Vector3.zero
    local speed = math.max(Config.aimProjectileSpeed, 1)
    local gravity = math.max(Config.aimGravity, 0)
    local time = (targetPosition - origin).Magnitude / speed

    for _ = 1, 6 do
        local predicted = targetPosition + velocity * time
        local delta = predicted - origin
        time = math.max(0.05, (delta.Magnitude + 0.5 * gravity * time * time) / speed)
    end

    return targetPosition + velocity * time
end

local function SetFly(enabled)
    if enabled and Root then
        BodyVelocity = Instance.new("BodyVelocity")
        BodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        BodyVelocity.P = 1250
        BodyVelocity.Parent = Root

        BodyGyro = Instance.new("BodyGyro")
        BodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        BodyGyro.P = 1250
        BodyGyro.Parent = Root
    else
        if BodyVelocity then BodyVelocity:Destroy() end
        if BodyGyro then BodyGyro:Destroy() end
        BodyVelocity = nil
        BodyGyro = nil
    end
end

local function SetFullbright(enabled)
    if enabled then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.FogEnd = 100000
    else
        Lighting.Brightness = OriginalLighting.Brightness
        Lighting.ClockTime = OriginalLighting.ClockTime
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
        Lighting.FogEnd = OriginalLighting.FogEnd
    end
end

Track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait()
    pcall(RefreshCharacter)
    if Config.fly then SetFly(true) end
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

Track(RunService.RenderStepped:Connect(function()
    Camera = Workspace.CurrentCamera
    if not Camera then return end
    if Config.fly and Root and BodyVelocity and BodyGyro then
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.yAxis end
        BodyVelocity.Velocity = move.Magnitude > 0 and move.Unit * Config.flySpeed or Vector3.zero
        BodyGyro.CFrame = Camera.CFrame
    end

    if Config.aimAssist and UserInputService:IsMouseButtonPressed(Config.aimKey) then
        local bestPosition, bestDistance = nil, math.huge
        local center = Camera.ViewportSize * 0.5
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer
                and (not Config.aimTeamCheck or not IsFriendly(player)) then
                local target = player.Character and player.Character:FindFirstChild("Head")
                local targetRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                if target and targetRoot then
                    local aimPosition = PredictTarget(target, targetRoot)
                    local point, visible = Camera:WorldToViewportPoint(aimPosition)
                    local distance = (Vector2.new(point.X, point.Y) - center).Magnitude
                    local lineOfSight = not Config.aimVisibility or HasLineOfSight(target, player.Character)
                    if visible and point.Z > 0 and distance <= Config.aimFOV and lineOfSight and distance < bestDistance then
                        bestPosition, bestDistance = aimPosition, distance
                    end
                end
            end
        end
        if bestPosition then
            local desired = CFrame.new(Camera.CFrame.Position, bestPosition)
            Camera.CFrame = Camera.CFrame:Lerp(desired, Config.aimSmooth)
        end
    end
end))

Track(UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.Insert then
        local gui = G.NobulemUniversalGui
        if gui then gui.Enabled = not gui.Enabled end
    end
end))

local function New(class, props, parent)
    local item = Instance.new(class)
    for key, value in pairs(props or {}) do item[key] = value end
    item.Parent = parent
    return item
end

local GuiParent
pcall(function()
    GuiParent = gethui and gethui() or CoreGui
end)
GuiParent = GuiParent or CoreGui

local Gui = New("ScreenGui", {
    Name = "NobulemUniversal",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, GuiParent)
G.NobulemUniversalGui = Gui

local function DisableScript()
    if not Active then return end
    Active = false

    Config.speed = false
    Config.jump = false
    Config.noclip = false
    Config.infiniteJump = false
    Config.fly = false
    Config.esp = false
    Config.fullbright = false
    Config.aimAssist = false
    Config.antiAfk = false

    SetFly(false)
    RestoreCollision()
    SetFullbright(false)

    if Humanoid then
        Humanoid.WalkSpeed = 16
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = 50
    end

    if Camera then Camera.FieldOfView = OriginalCameraFOV end
    Workspace.Gravity = OriginalGravity

    RemoveESP()

    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(Connections)

    G.NobulemUniversalGui = nil
    G.NobulemUniversalLoaded = false
    Gui:Destroy()
end

pcall(function()
    if protectgui then protectgui(Gui) end
end)

local Main = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(520, 470),
    BackgroundColor3 = Color3.fromRGB(17, 19, 27),
    BorderSizePixel = 0,
}, Gui)
New("UICorner", { CornerRadius = UDim.new(0, 18) }, Main)
New("UIStroke", { Color = Color3.fromRGB(76, 84, 116), Thickness = 1.5, Transparency = 0.25 }, Main)

local Nav = New("Frame", {
    Size = UDim2.new(0, 126, 1, 0),
    BackgroundColor3 = Color3.fromRGB(12, 14, 20),
    BorderSizePixel = 0,
}, Main)
New("UICorner", { CornerRadius = UDim.new(0, 18) }, Nav)

local Title = New("TextLabel", {
    Size = UDim2.new(1, -24, 0, 52),
    Position = UDim2.fromOffset(12, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "NOBULEM",
    TextColor3 = Color3.fromRGB(246, 248, 255),
    TextSize = 16,
}, Nav)

local DisableButton = New("TextButton", {
    Position = UDim2.new(0, 12, 1, -54),
    Size = UDim2.new(1, -24, 0, 38),
    BackgroundColor3 = Color3.fromRGB(185, 54, 70),
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "DISABLE SCRIPT",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 11,
}, Nav)
New("UICorner", { CornerRadius = UDim.new(0, 10) }, DisableButton)
DisableButton.Activated:Connect(DisableScript)

local Pages = {}
local TabButtons = {}

local function CreateTab(name, order)
    local button = New("TextButton", {
        Size = UDim2.new(1, -24, 0, 40),
        Position = UDim2.fromOffset(12, 78 + (order - 1) * 48),
        BackgroundColor3 = Color3.fromRGB(27, 30, 40),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        Text = name,
        TextColor3 = Color3.fromRGB(145, 152, 176),
        TextSize = 12,
    }, Nav)
    New("UICorner", { CornerRadius = UDim.new(0, 10) }, button)

    local page = New("ScrollingFrame", {
        Position = UDim2.fromOffset(142, 18),
        Size = UDim2.new(1, -160, 1, -36),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, Main)
    New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, page)

    button.Activated:Connect(function()
        for _, tab in pairs(TabButtons) do
            tab.Button.BackgroundColor3 = Color3.fromRGB(27, 30, 40)
            tab.Button.TextColor3 = Color3.fromRGB(145, 152, 176)
            tab.Page.Visible = false
        end
        button.BackgroundColor3 = Color3.fromRGB(112, 84, 255)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        page.Visible = true
    end)

    TabButtons[name] = { Button = button, Page = page }
    Pages[name] = page
    return page
end

local PlayerPage = CreateTab("PLAYER", 1)
local VisualPage = CreateTab("VISUAL", 2)
local WorldPage = CreateTab("WORLD", 3)
local MiscPage = CreateTab("MISC", 4)

TabButtons.PLAYER.Button.BackgroundColor3 = Color3.fromRGB(112, 84, 255)
TabButtons.PLAYER.Button.TextColor3 = Color3.fromRGB(255, 255, 255)
PlayerPage.Visible = true

local function Row(page, title, description, order)
    local frame = New("Frame", {
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = Color3.fromRGB(29, 32, 43),
        BorderSizePixel = 0,
    }, page)
    New("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
    New("TextLabel", {
        Position = UDim2.fromOffset(14, 7),
        Size = UDim2.new(1, -90, 0, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = Color3.fromRGB(239, 241, 249),
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, frame)
    New("TextLabel", {
        Position = UDim2.fromOffset(14, 31),
        Size = UDim2.new(1, -90, 0, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = description,
        TextColor3 = Color3.fromRGB(126, 133, 155),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, frame)
    return frame
end

local function Toggle(page, title, description, order, callback)
    local frame = Row(page, title, description, order)
    local button = New("TextButton", {
        Position = UDim2.new(1, -62, 0.5, -13),
        Size = UDim2.fromOffset(48, 26),
        BackgroundColor3 = Color3.fromRGB(49, 53, 70),
        BorderSizePixel = 0,
        Text = "",
    }, frame)
    New("UICorner", { CornerRadius = UDim.new(1, 0) }, button)
    local knob = New("Frame", {
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = Color3.fromRGB(205, 210, 225),
        BorderSizePixel = 0,
    }, button)
    New("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

    local toggleKeys = {
        ["SPEED"] = "speed",
        ["JUMP"] = "jump",
        ["NOCLIP"] = "noclip",
        ["INFINITE JUMP"] = "infiniteJump",
        ["FLY"] = "fly",
        ["ESP"] = "esp",
        ["NAMES"] = "names",
        ["BOXES"] = "boxes",
        ["TRACERS"] = "tracers",
        ["FULLBRIGHT"] = "fullbright",
        ["AIM ASSIST"] = "aimAssist",
        ["AIM PREDICT"] = "aimPrediction",
        ["AIM VISIBILITY"] = "aimVisibility",
        ["AIM TEAM CHECK"] = "aimTeamCheck",
        ["ESP HEALTH"] = "espHealth",
        ["ESP TEAM CHECK"] = "espTeamCheck",
        ["ESP VISIBILITY"] = "espVisibility",
        ["ANTI-AFK"] = "antiAfk",
    }
    local enabled = Config[toggleKeys[title]] == true
    button.BackgroundColor3 = enabled and Color3.fromRGB(112, 84, 255) or Color3.fromRGB(49, 53, 70)
    knob.Position = enabled and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
    button.Activated:Connect(function()
        enabled = not enabled
        callback(enabled)
        TweenService:Create(button, TweenInfo.new(0.16), {
            BackgroundColor3 = enabled and Color3.fromRGB(112, 84, 255) or Color3.fromRGB(49, 53, 70)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.16), {
            Position = enabled and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
        }):Play()
    end)
end

local function Slider(page, title, description, order, min, max, value, callback)
    local frame = Row(page, title, description, order)
    local input = New("TextBox", {
        Position = UDim2.new(1, -78, 0.5, -13),
        Size = UDim2.fromOffset(64, 26),
        BackgroundColor3 = Color3.fromRGB(39, 42, 56),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        Text = tostring(value),
        TextColor3 = Color3.fromRGB(232, 234, 245),
        TextSize = 12,
    }, frame)
    New("UICorner", { CornerRadius = UDim.new(0, 8) }, input)
    input.FocusLost:Connect(function()
        local number = tonumber(input.Text)
        if number then
            number = math.clamp(number, min, max)
            input.Text = tostring(number)
            callback(number)
        else
            input.Text = tostring(value)
        end
    end)
end

local function Action(page, title, description, order, callback)
    local frame = Row(page, title, description, order)
    local button = New("TextButton", {
        Position = UDim2.new(1, -82, 0.5, -14),
        Size = UDim2.fromOffset(68, 28),
        BackgroundColor3 = Color3.fromRGB(112, 84, 255),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        Text = "RUN",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 11,
    }, frame)
    New("UICorner", { CornerRadius = UDim.new(0, 8) }, button)
    button.Activated:Connect(callback)
end

Toggle(PlayerPage, "SPEED", "Adjust walk speed", 1, function(value)
    Config.speed = value
    ApplyStats()
end)
Slider(PlayerPage, "WALK SPEED", "16 - 120", 2, 16, 120, Config.walkSpeed, function(value)
    Config.walkSpeed = value
    ApplyStats()
end)
Toggle(PlayerPage, "JUMP", "Adjust jump power", 3, function(value)
    Config.jump = value
    ApplyStats()
end)
Slider(PlayerPage, "JUMP POWER", "50 - 220", 4, 50, 220, Config.jumpPower, function(value)
    Config.jumpPower = value
    ApplyStats()
end)
Toggle(PlayerPage, "NOCLIP", "Pass through walls", 5, function(value)
    Config.noclip = value
    if not value then RestoreCollision() end
end)
Toggle(PlayerPage, "INFINITE JUMP", "Jump while airborne", 6, function(value)
    Config.infiniteJump = value
end)
Toggle(PlayerPage, "FLY", "Fly with WASD + Space", 7, function(value)
    Config.fly = value
    SetFly(value)
end)
Slider(PlayerPage, "FLY SPEED", "20 - 180", 8, 20, 180, Config.flySpeed, function(value)
    Config.flySpeed = value
end)

Toggle(VisualPage, "ESP", "Show player boxes", 1, function(value)
    Config.esp = value
    if not value then RemoveESP() end
end)
Toggle(VisualPage, "NAMES", "Show player names", 2, function(value)
    Config.names = value
end)
Toggle(VisualPage, "BOXES", "Show player boxes", 3, function(value)
    Config.boxes = value
end)
Toggle(VisualPage, "TRACERS", "Draw tracers", 4, function(value)
    Config.tracers = value
end)
Toggle(VisualPage, "FULLBRIGHT", "Maximum visibility", 5, function(value)
    Config.fullbright = value
    SetFullbright(value)
end)
Toggle(VisualPage, "AIM ASSIST", "Hold RMB to aim", 6, function(value)
    Config.aimAssist = value
end)
Toggle(VisualPage, "AIM PREDICT", "Predict projectile arc", 7, function(value)
    Config.aimPrediction = value
end)
Slider(VisualPage, "PROJECTILE SPEED", "100 - 2000", 8, 100, 2000, Config.aimProjectileSpeed, function(value)
    Config.aimProjectileSpeed = value
end)
Slider(VisualPage, "PROJECTILE GRAVITY", "0 - 400", 9, 0, 400, Config.aimGravity, function(value)
    Config.aimGravity = value
end)
Slider(VisualPage, "AIM SMOOTH", "0.05 - 0.50", 10, 0.05, 0.50, Config.aimSmooth, function(value)
    Config.aimSmooth = value
end)
Slider(VisualPage, "AIM FOV", "20 - 180", 11, 20, 180, Config.aimFOV, function(value)
    Config.aimFOV = value
end)
Toggle(VisualPage, "AIM VISIBILITY", "Ignore targets behind walls", 12, function(value)
    Config.aimVisibility = value
end)
Toggle(VisualPage, "AIM TEAM CHECK", "Ignore teammates", 13, function(value)
    Config.aimTeamCheck = value
end)
Toggle(VisualPage, "ESP HEALTH", "Show health bar", 14, function(value)
    Config.espHealth = value
end)
Toggle(VisualPage, "ESP TEAM CHECK", "Hide teammates", 15, function(value)
    Config.espTeamCheck = value
end)
Toggle(VisualPage, "ESP VISIBILITY", "Hide behind walls", 16, function(value)
    Config.espVisibility = value
end)

Slider(WorldPage, "FOV", "50 - 120", 1, 50, 120, Config.fov, function(value)
    Config.fov = value
    Camera.FieldOfView = value
end)
Slider(WorldPage, "GRAVITY", "0 - 196", 2, 0, 196, Config.gravity, function(value)
    Config.gravity = value
    Workspace.Gravity = value
end)
Action(WorldPage, "TELEPORT NEAREST", "Teleport to nearest player", 3, function()
    local nearest, distance = nil, math.huge
    if Root then
        for _, player in ipairs(Players:GetPlayers()) do
            local target = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if target and player ~= LocalPlayer then
                local d = (target.Position - Root.Position).Magnitude
                if d < distance then nearest, distance = target, d end
            end
        end
    end
    if nearest and Root then Root.CFrame = nearest.CFrame + Vector3.new(0, 4, 0) end
end)

Toggle(MiscPage, "ANTI-AFK", "Prevent idle kick", 1, function(value)
    Config.antiAfk = value
end)
Action(MiscPage, "REJOIN", "Rejoin current server", 2, function()
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)
Action(MiscPage, "SERVER HOP", "Join another server", 3, function()
    local ok, body = pcall(function()
        return game:HttpGet(("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId))
    end)
    if ok then
        local decodedOk, decoded = pcall(function()
            return game:GetService("HttpService"):JSONDecode(body)
        end)
        if decodedOk and type(decoded) == "table" then
            for _, server in ipairs(decoded.data or {}) do
                if server.id ~= game.JobId and server.playing < server.maxPlayers then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
                    return
                end
            end
        end
    end
end)

task.spawn(function()
    while Active do
        if Config.antiAfk then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.zero)
            end)
        end
        task.wait(30)
    end
end)

Track(RunService.RenderStepped:Connect(function()
    if not Config.esp or not Drawing then
        HideESP()
        return
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer
            and (not Config.espTeamCheck or not IsFriendly(player)) then
            local character = player.Character
            local head = character and character:FindFirstChild("Head")
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local object = ESPObjects[player]
            if not object then
                object = {
                    Box = Drawing.new("Square"),
                    Name = Drawing.new("Text"),
                    Distance = Drawing.new("Text"),
                    Tracer = Drawing.new("Line"),
                    HealthBar = Drawing.new("Line"),
                    HealthBarOutline = Drawing.new("Line"),
                    HealthText = Drawing.new("Text"),
                }
                object.Box.Thickness = 1
                object.Box.Filled = false
                object.Name.Size = 13
                object.Name.Center = true
                object.Distance.Size = 12
                object.Distance.Center = true
                object.Tracer.Thickness = 1
                object.HealthBar.Thickness = 2
                object.HealthBarOutline.Thickness = 4
                object.HealthText.Size = 12
                object.HealthText.Center = true
                ESPObjects[player] = object
            end

            if head and root and humanoid then
                local point, visible = Camera:WorldToViewportPoint(head.Position)
                local rootPoint = Camera:WorldToViewportPoint(root.Position)
                local lineOfSight = not Config.espVisibility or HasLineOfSight(head, character)
                if visible and point.Z > 0 and lineOfSight then
                    local scale = math.clamp(100 / math.max(point.Z, 1), 0.35, 2.5)
                    local size = Vector2.new(42 / scale, 68 / scale)
                    local healthRatio = humanoid.Health / math.max(humanoid.MaxHealth, 1)
                    local healthColor = Color3.fromHSV(math.clamp(healthRatio, 0, 1) * 0.34, 1, 1)
                    object.Box.Visible = Config.boxes
                    object.Box.Position = Vector2.new(point.X - size.X * 0.5, point.Y - size.Y * 0.5)
                    object.Box.Size = size
                    object.Box.Color = healthColor

                    object.Name.Visible = Config.names
                    object.Name.Text = player.DisplayName
                    object.Name.Position = Vector2.new(point.X, point.Y - size.Y * 0.5 - 18)
                    object.Name.Color = healthColor

                    object.Distance.Visible = Config.names
                    object.Distance.Text = tostring(math.floor((rootPoint.Z))) .. " studs"
                    object.Distance.Position = Vector2.new(point.X, point.Y + size.Y * 0.5 + 4)
                    object.Distance.Color = healthColor

                    object.Tracer.Visible = Config.tracers
                    object.Tracer.From = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y)
                    object.Tracer.To = Vector2.new(rootPoint.X, rootPoint.Y)
                    object.Tracer.Color = healthColor

                    local left = point.X - size.X * 0.5
                    local top = point.Y - size.Y * 0.5
                    local bottom = point.Y + size.Y * 0.5
                    object.HealthBar.Visible = Config.espHealth
                    object.HealthBar.From = Vector2.new(left - 8, bottom)
                    object.HealthBar.To = Vector2.new(left - 8, bottom - size.Y * healthRatio)
                    object.HealthBar.Color = healthColor

                    object.HealthBarOutline.Visible = Config.espHealth
                    object.HealthBarOutline.From = Vector2.new(left - 8, bottom + 2)
                    object.HealthBarOutline.To = Vector2.new(left - 8, top - 2)
                    object.HealthBarOutline.Color = Color3.new(0, 0, 0)

                    object.HealthText.Visible = Config.espHealth
                    object.HealthText.Text = tostring(math.floor(humanoid.Health))
                    object.HealthText.Position = Vector2.new(left - 21, bottom - size.Y * healthRatio)
                    object.HealthText.Color = healthColor
                else
                    for _, drawing in pairs(object) do drawing.Visible = false end
                end
            else
                for _, drawing in pairs(object) do drawing.Visible = false end
            end
        end
    end
end))

Track(Players.PlayerRemoving:Connect(function(player)
    local object = ESPObjects[player]
    if object then
        for _, drawing in pairs(object) do
            pcall(function()
                drawing.Visible = false
                drawing:Remove()
            end)
        end
        ESPObjects[player] = nil
    end
end))

RefreshCharacter()

pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Nobulem Universal",
        Text = "Loaded  |  Insert",
        Duration = 5,
    })
end)
