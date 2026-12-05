
--[[
    PATOS DASHBOARD | macOS REFINED EDITION
    Roblox LocalScript

    Install:
    StarterPlayer > StarterPlayerScripts

    DESIGN:
    - macOS inspired window
    - Rounded corners and subtle borders
    - Soft layered surfaces
    - Larger, readable typography
    - Red / Yellow / Green window controls

    CONTROLS:
    - Red: Close (reopen button appears)
    - Yellow: Minimize / Restore
    - Green: Decorative only

    LIVE DATA:
    - FPS
    - Ping
    - Memory reported by Roblox
    - Character health
    - Thailand clock UTC+7
    - Player count
    - User profile and Place ID
]]

--==================================================
-- SERVICES
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- SETTINGS
--==================================================

local CONFIG = {
    WIDTH = 720,
    HEIGHT = 560,
    SCALE = 0.5,

    UPDATE_RATE = 0.5,
    ANIMATION = 0.24,

    TIMEZONE = 7,
}

--==================================================
-- COLORS
--==================================================

local COLORS = {
    Background = Color3.fromRGB(24, 25, 30),
    Window = Color3.fromRGB(29, 30, 36),
    Header = Color3.fromRGB(35, 36, 43),

    Card = Color3.fromRGB(39, 41, 49),
    CardInner = Color3.fromRGB(47, 49, 58),

    White = Color3.fromRGB(248, 249, 252),
    Green = Color3.fromRGB(105, 215, 145),
    UserID = Color3.fromRGB(105, 165, 255),

    Muted = Color3.fromRGB(248, 249, 252),
    Border = Color3.fromRGB(255, 255, 255),

    Red = Color3.fromRGB(255, 95, 87),
    Yellow = Color3.fromRGB(255, 189, 46),
    TrafficGreen = Color3.fromRGB(40, 200, 64),
}

--==================================================
-- STATE
--==================================================

local State = {
    Destroyed = false,
    Minimized = false,
    Hidden = false,

    FPS = 0,
    Health = nil,
    MaxHealth = nil,

    Connections = {},
    CharacterConnections = {},
    ActiveTweens = {},
}

local function Track(connection, list)
    table.insert(list or State.Connections, connection)
    return connection
end

local function DisconnectAll(list)
    for _, connection in ipairs(list) do
        if connection.Connected then
            connection:Disconnect()
        end
    end

    table.clear(list)
end

local function Cleanup()
    if State.Destroyed then
        return
    end

    State.Destroyed = true

    DisconnectAll(State.Connections)
    DisconnectAll(State.CharacterConnections)

    for object, tween in pairs(State.ActiveTweens) do
        pcall(function()
            tween:Cancel()
        end)

        State.ActiveTweens[object] = nil
    end
end

--==================================================
-- GUI HELPERS
--==================================================

local function Create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function Corner(parent, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius),
    }, parent)
end

local function Outline(parent, transparency)
    return Create("UIStroke", {
        Color = COLORS.Border,
        Thickness = 1,
        Transparency = transparency or 0.9,
    }, parent)
end

local function Label(parent, text, size, position, fontSize, color, weight)
    return Create("TextLabel", {
        BackgroundTransparency = 1,

        Text = text,
        TextColor3 = color or COLORS.White,
        TextSize = fontSize or 20,

        Font = weight or Enum.Font.GothamMedium,

        Size = size,
        Position = position,

        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,

        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
end

local function Animate(object, duration, properties, easing)
    if State.Destroyed or not object then
        return nil
    end

    local previous = State.ActiveTweens[object]

    if previous then
        previous:Cancel()
    end

    local tween = TweenService:Create(
        object,
        TweenInfo.new(
            duration or CONFIG.ANIMATION,
            easing or Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out
        ),
        properties
    )

    State.ActiveTweens[object] = tween

    tween.Completed:Once(function()
        if State.ActiveTweens[object] == tween then
            State.ActiveTweens[object] = nil
        end
    end)

    tween:Play()
    return tween
end

local function SafeGet(callback)
    local success, result = pcall(callback)

    if success then
        return result
    end

    return nil
end

--==================================================
-- REMOVE OLD GUI
--==================================================

local old = PlayerGui:FindFirstChild("PATOS_Dashboard")

if old then
    old:Destroy()
end

--==================================================
-- SCREEN GUI
--==================================================

local ScreenGui = Create("ScreenGui", {
    Name = "PATOS_Dashboard",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

--==================================================
-- MAIN WINDOW
--==================================================

local Main = Create("CanvasGroup", {
    Name = "MainWindow",

    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),

    Size = UDim2.fromOffset(
        CONFIG.WIDTH,
        CONFIG.HEIGHT
    ),

    BackgroundColor3 = COLORS.Window,
    BackgroundTransparency = 0,

    GroupTransparency = 1,
    ClipsDescendants = true,
}, ScreenGui)

Corner(Main, 22)
Outline(Main, 0.86)

local MainScale = Create("UIScale", {
    Scale = CONFIG.SCALE,
}, Main)

--==================================================
-- RESPONSIVE SCALE
--==================================================

local CameraConnection

local function UpdateResponsive()
    local camera = Workspace.CurrentCamera

    if not camera then
        return
    end

    local viewport = camera.ViewportSize

    local widthScale = (viewport.X - 28) / CONFIG.WIDTH
    local heightScale = (viewport.Y - 28) / CONFIG.HEIGHT

    local scale = math.min(
        CONFIG.SCALE,
        widthScale,
        heightScale
    )

    MainScale.Scale = math.max(0.1, scale)
end

local function BindCamera()
    if CameraConnection then
        CameraConnection:Disconnect()
        CameraConnection = nil
    end

    local camera = Workspace.CurrentCamera

    if not camera then
        return
    end

    UpdateResponsive()

    CameraConnection = camera:GetPropertyChangedSignal(
        "ViewportSize"
    ):Connect(UpdateResponsive)

    Track(CameraConnection)
end

Track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(BindCamera))
BindCamera()

--==================================================
-- HEADER
--==================================================

local Header = Create("Frame", {
    Name = "Header",

    Size = UDim2.new(1, 0, 0, 66),

    BackgroundColor3 = COLORS.Header,
    BorderSizePixel = 0,
}, Main)

local HeaderDivider = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),

    BackgroundColor3 = COLORS.Border,
    BackgroundTransparency = 0.92,

    BorderSizePixel = 0,
}, Header)

--==================================================
-- TRAFFIC LIGHTS
--==================================================

local Traffic = Create("Frame", {
    BackgroundTransparency = 1,

    Position = UDim2.fromOffset(20, 22),
    Size = UDim2.fromOffset(78, 22),
}, Header)

local function TrafficLight(name, color, x)
    local button = Create("TextButton", {
        Name = name,

        Position = UDim2.fromOffset(x, 2),
        Size = UDim2.fromOffset(18, 18),

        BackgroundColor3 = color,

        Text = "",
        AutoButtonColor = false,
    }, Traffic)

    Corner(button, 50)

    return button
end

local CloseButton = TrafficLight(
    "Close",
    COLORS.Red,
    0
)

local MinimizeButton = TrafficLight(
    "Minimize",
    COLORS.Yellow,
    29
)

local DecorativeButton = TrafficLight(
    "Decorative",
    COLORS.TrafficGreen,
    58
)

-- Green is intentionally decorative.
-- No click action is connected to it.

--==================================================
-- HEADER TEXT
--==================================================

Label(
    Header,
    "PATOS DASHBOARD",
    UDim2.new(0, 300, 0, 29),
    UDim2.fromOffset(118, 8),
    23,
    COLORS.White,
    Enum.Font.GothamBold
)

Label(
    Header,
    "PERFORMANCE MONITOR",
    UDim2.new(0, 300, 0, 19),
    UDim2.fromOffset(119, 37),
    12,
    COLORS.White,
    Enum.Font.GothamMedium
)

--==================================================
-- CONTENT SCROLLER
--==================================================

local Content = Create("ScrollingFrame", {
    Name = "Content",

    Position = UDim2.fromOffset(0, 66),
    Size = UDim2.new(1, 0, 1, -66),

    BackgroundTransparency = 1,
    BorderSizePixel = 0,

    ScrollBarThickness = 4,
    ScrollBarImageColor3 = COLORS.Green,

    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Main)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 18),
    PaddingBottom = UDim.new(0, 18),
    PaddingLeft = UDim.new(0, 20),
    PaddingRight = UDim.new(0, 20),
}, Content)

Create("UIListLayout", {
    Padding = UDim.new(0, 14),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Content)

--==================================================
-- CARD CREATOR
--==================================================

local function CreateCard(name, height, order)
    local card = Create("Frame", {
        Name = name,

        Size = UDim2.new(1, 0, 0, height),

        BackgroundColor3 = COLORS.Card,
        BorderSizePixel = 0,

        LayoutOrder = order,
    }, Content)

    Corner(card, 17)
    Outline(card, 0.91)

    return card
end

--==================================================
-- PROFILE
--==================================================

local ProfileCard = CreateCard(
    "ProfileCard",
    112,
    1
)

local Avatar = Create("ImageLabel", {
    Name = "Avatar",

    Position = UDim2.fromOffset(18, 18),
    Size = UDim2.fromOffset(76, 76),

    BackgroundColor3 = COLORS.CardInner,

    Image = "",
    ScaleType = Enum.ScaleType.Crop,
}, ProfileCard)

Corner(Avatar, 18)

local DisplayName = Label(
    ProfileCard,
    Player.DisplayName,

    UDim2.new(1, -125, 0, 30),
    UDim2.fromOffset(112, 20),

    24,
    COLORS.White,
    Enum.Font.GothamBold
)

local Username = Label(
    ProfileCard,
    "@" .. Player.Name,

    UDim2.new(1, -125, 0, 24),
    UDim2.fromOffset(113, 52),

    16,
    COLORS.White
)

local UserIDLabel = Label(
    ProfileCard,
    "USER ID  " .. tostring(Player.UserId),

    UDim2.new(1, -125, 0, 20),
    UDim2.fromOffset(113, 78),

    13,
    COLORS.UserID
)

task.spawn(function()
    local success, image = pcall(function()
        return Players:GetUserThumbnailAsync(
            Player.UserId,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size150x150
        )
    end)

    if success and not State.Destroyed and Avatar.Parent then
        Avatar.Image = image
    end
end)

--==================================================
-- METRIC COMPONENT
--==================================================

local function CreateMetric(parent, title, x, y, valueColor)
    local holder = Create("Frame", {
        BackgroundTransparency = 1,

        Position = UDim2.fromOffset(x, y),
        Size = UDim2.new(0.5, -18, 0, 65),
    }, parent)

    Label(
        holder,
        title,

        UDim2.new(1, 0, 0, 22),
        UDim2.fromOffset(0, 0),

        14,
        COLORS.White,
        Enum.Font.GothamMedium
    )

    local value = Label(
        holder,
        "--",

        UDim2.new(1, 0, 0, 35),
        UDim2.fromOffset(0, 25),

        25,
        valueColor or COLORS.White,
        Enum.Font.GothamBold
    )

    return value
end

--==================================================
-- SYSTEM MONITOR
--==================================================

local MonitorCard = CreateCard(
    "MonitorCard",
    196,
    2
)

Label(
    MonitorCard,
    "SYSTEM MONITOR",

    UDim2.new(1, -36, 0, 27),
    UDim2.fromOffset(18, 12),

    16,
    COLORS.White,
    Enum.Font.GothamBold
)

local FPSValue = CreateMetric(
    MonitorCard,
    "FPS",
    18,
    52,
    COLORS.Green
)

local PingValue = CreateMetric(
    MonitorCard,
    "PING",
    365,
    52,
    COLORS.White
)

local MemoryValue = CreateMetric(
    MonitorCard,
    "MEMORY",
    18,
    120,
    COLORS.White
)

local HealthValue = CreateMetric(
    MonitorCard,
    "HEALTH",
    365,
    120,
    COLORS.White
)

--==================================================
-- THAILAND CLOCK
--==================================================

local ClockCard = CreateCard(
    "ClockCard",
    130,
    3
)

Label(
    ClockCard,
    "THAILAND  /  UTC+7",

    UDim2.new(1, -36, 0, 24),
    UDim2.fromOffset(18, 10),

    14,
    COLORS.White,
    Enum.Font.GothamMedium
)

local ClockValue = Label(
    ClockCard,
    "--:--:--",

    UDim2.new(1, -36, 0, 76),
    UDim2.fromOffset(18, 38),

    54,
    COLORS.White,
    Enum.Font.GothamBold
)

ClockValue.TextXAlignment = Enum.TextXAlignment.Center

--==================================================
-- SERVER INFORMATION
--==================================================

local ServerCard = CreateCard(
    "ServerCard",
    88,
    4
)

Label(
    ServerCard,
    "SERVER INFORMATION",

    UDim2.new(1, -36, 0, 23),
    UDim2.fromOffset(18, 9),

    14,
    COLORS.White,
    Enum.Font.GothamBold
)

local PlayerCount = Label(
    ServerCard,
    "PLAYERS  --",

    UDim2.new(0.5, -20, 0, 27),
    UDim2.fromOffset(18, 47),

    16,
    COLORS.White,
    Enum.Font.GothamMedium
)

local PlaceIDLabel = Label(
    ServerCard,
    "PLACE ID  " .. tostring(game.PlaceId),

    UDim2.new(0.5, -20, 0, 27),
    UDim2.new(0.5, 0, 0, 47),

    14,
    COLORS.White,
    Enum.Font.GothamMedium
)

--==================================================
-- FOOTER
--==================================================

local Footer = Label(
    Content,
    "PATOS  •  MACOS REFINED EDITION",

    UDim2.new(1, 0, 0, 24),
    UDim2.new(),

    11,
    COLORS.White,
    Enum.Font.GothamMedium
)

Footer.LayoutOrder = 5
Footer.TextXAlignment = Enum.TextXAlignment.Center

--==================================================
-- CHARACTER HEALTH
--==================================================

local function BindCharacter(character)
    DisconnectAll(State.CharacterConnections)

    State.Health = nil
    State.MaxHealth = nil

    local humanoid = character:WaitForChild("Humanoid", 10)

    if not humanoid or State.Destroyed then
        return
    end

    local function UpdateHealth()
        State.Health = humanoid.Health
        State.MaxHealth = humanoid.MaxHealth
    end

    UpdateHealth()

    Track(
        humanoid.HealthChanged:Connect(UpdateHealth),
        State.CharacterConnections
    )

    Track(
        humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(UpdateHealth),
        State.CharacterConnections
    )
end

Track(Player.CharacterAdded:Connect(BindCharacter))

if Player.Character then
    task.spawn(BindCharacter, Player.Character)
end

--==================================================
-- FPS COUNTER
--==================================================

local frameCount = 0
local frameElapsed = 0

Track(RunService.RenderStepped:Connect(function(deltaTime)
    frameCount += 1
    frameElapsed += deltaTime

    if frameElapsed >= 1 then
        State.FPS = math.floor(
            frameCount / frameElapsed + 0.5
        )

        frameCount = 0
        frameElapsed = 0
    end
end))

--==================================================
-- UPDATE DATA
--==================================================

local function UpdateMetrics()
    if State.Destroyed then
        return
    end

    FPSValue.Text = tostring(State.FPS)

    local ping = SafeGet(function()
        return Player:GetNetworkPing() * 1000
    end)

    if typeof(ping) == "number" then
        PingValue.Text = string.format(
            "%d ms",
            math.max(0, math.floor(ping + 0.5))
        )
    else
        PingValue.Text = "N/A"
    end

    local memory = SafeGet(function()
        return Stats:GetTotalMemoryUsageMb()
    end)

    if typeof(memory) == "number" then
        MemoryValue.Text = string.format(
            "%.1f MB",
            memory
        )
    else
        MemoryValue.Text = "N/A"
    end

    if State.Health ~= nil and State.MaxHealth ~= nil then
        HealthValue.Text = string.format(
            "%d / %d",
            math.floor(State.Health + 0.5),
            math.floor(State.MaxHealth + 0.5)
        )
    else
        HealthValue.Text = "N/A"
    end

    PlayerCount.Text = "PLAYERS  " .. #Players:GetPlayers()
end

local function UpdateClock()
    local timestamp = DateTime.now().UnixTimestamp

    local thailandTime = os.date(
        "!*t",
        timestamp + CONFIG.TIMEZONE * 3600
    )

    ClockValue.Text = string.format(
        "%02d:%02d:%02d",
        thailandTime.hour,
        thailandTime.min,
        thailandTime.sec
    )
end

task.spawn(function()
    local clockElapsed = 0

    while not State.Destroyed do
        UpdateMetrics()

        clockElapsed += CONFIG.UPDATE_RATE

        if clockElapsed >= 1 then
            UpdateClock()
            clockElapsed = 0
        end

        task.wait(CONFIG.UPDATE_RATE)
    end
end)

--==================================================
-- WINDOW ANIMATION
--==================================================

local busy = false
local function SetVisible(visible)
    if State.Destroyed or busy then
        return
    end

    busy = true

    if visible then
        Main.Visible = true
        State.Hidden = false

        Main.GroupTransparency = 1

        local targetScale = MainScale.Scale

        Animate(Main, 0.28, {
            GroupTransparency = 0,
        })

        local tween = Animate(MainScale, 0.28, {
            Scale = targetScale,
        })

        if tween then
            tween.Completed:Once(function()
                busy = false
            end)
        else
            busy = false
        end
    else
        State.Hidden = true

        Animate(Main, 0.22, {
            GroupTransparency = 1,
        })

        local tween = Animate(MainScale, 0.22, {
            Scale = MainScale.Scale * 0.96,
        })

        if tween then
            tween.Completed:Once(function()
                if not State.Destroyed then
                    Main.Visible = false
                    MainScale.Scale = CONFIG.SCALE
                end

                busy = false
            end)
        else
            busy = false
        end
    end
end

--==================================================
-- MINIMIZE / RESTORE
--==================================================

local OriginalPosition = Main.Position
local OriginalSize = Main.Size

local function ToggleMinimize()
    if State.Destroyed or busy then
        return
    end

    State.Minimized = not State.Minimized

    if State.Minimized then
        OriginalSize = Main.Size
        OriginalPosition = Main.Position

        Animate(Content, 0.16, {
            GroupTransparency = 1,
        })

        task.delay(0.17, function()
            if not State.Destroyed and State.Minimized then
                Content.Visible = false
            end
        end)

        Animate(Main, 0.22, {
            Size = UDim2.fromOffset(CONFIG.WIDTH, 66),
        })
    else
        Content.Visible = true
        Content.GroupTransparency = 1

        Animate(Main, 0.22, {
            Size = OriginalSize,
            Position = OriginalPosition,
        })

        Animate(Content, 0.22, {
            GroupTransparency = 0,
        })
    end
end

Track(MinimizeButton.Activated:Connect(ToggleMinimize))

--==================================================
-- CLOSE / REOPEN
--==================================================

local ReopenButton = Create("TextButton", {
    Name = "PATOS_Reopen",

    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -20, 1, -20),

    Size = UDim2.fromOffset(58, 58),

    BackgroundColor3 = COLORS.Card,
    Text = "P",

    TextColor3 = COLORS.White,
    TextSize = 25,
    Font = Enum.Font.GothamBold,

    AutoButtonColor = false,
    Visible = false,
}, ScreenGui)

Corner(ReopenButton, 18)
Outline(ReopenButton, 0.8)

Track(CloseButton.Activated:Connect(function()
    if busy then
        return
    end

    ReopenButton.Visible = true
    SetVisible(false)
end))

Track(ReopenButton.Activated:Connect(function()
    if State.Destroyed then
        return
    end

    ReopenButton.Visible = false
    SetVisible(true)
end))

--==================================================
-- DRAG WINDOW
--==================================================

local dragging = false
local dragStart
local startPosition
local dragInput

Track(Header.InputBegan:Connect(function(input)
    if State.Destroyed or State.Minimized or State.Hidden then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
        dragInput = input
    end
end))

Track(UserInputService.InputChanged:Connect(function(input)
    if not dragging or State.Destroyed then
        return
    end

    local mouseMove =
        input.UserInputType == Enum.UserInputType.MouseMovement

    local touchMove = input == dragInput

    if mouseMove or touchMove then
        local delta = input.Position - dragStart
        local scale = math.max(MainScale.Scale, 0.01)

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X / scale,

            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y / scale
        )
    end
end))

Track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = false
        dragInput = nil
    end
end))

--==================================================
-- BUTTON HOVER
--==================================================

local function AddHover(button)
    local original = button.Size

    Track(button.MouseEnter:Connect(function()
        Animate(button, 0.12, {
            Size = original + UDim2.fromOffset(2, 2),
        })
    end))

    Track(button.MouseLeave:Connect(function()
        Animate(button, 0.12, {
            Size = original,
        })
    end))
end

AddHover(CloseButton)
AddHover(MinimizeButton)
AddHover(DecorativeButton)
AddHover(ReopenButton)

--==================================================
-- CLEANUP
--==================================================

Track(ScreenGui.Destroying:Connect(Cleanup))

--==================================================
-- INTRO
--==================================================

Main.Visible = true
Main.GroupTransparency = 1

task.defer(function()
    if State.Destroyed then
        return
    end

    Animate(Main, 0.42, {
        GroupTransparency = 0,
    })
end)

UpdateClock()
UpdateMetrics()

print("[PATOS] macOS Refined Edition loaded.")
