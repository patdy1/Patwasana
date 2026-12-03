
--// APPLE STYLE PLAYER HUD
--// iOS + macOS Inspired Design

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- CONFIGURATION
local CONFIG = {
    Position = UDim2.fromOffset(20, 20),
    Size = UDim2.fromOffset(285, 108),

    Background = Color3.fromRGB(28, 29, 32),
    Text = Color3.fromRGB(248, 248, 250),
    Secondary = Color3.fromRGB(160, 163, 170),
    Accent = Color3.fromRGB(110, 190, 255),

    CornerRadius = 24,
}

-- REMOVE OLD GUI
local old = playerGui:FindFirstChild("PlayerProfileHUD")
if old then
    old:Destroy()
end

-- SCREEN GUI
local gui = Instance.new("ScreenGui")
gui.Name = "PlayerProfileHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- SHADOW
local shadow = Instance.new("Frame")
shadow.Name = "Shadow"
shadow.Size = CONFIG.Size
shadow.Position = CONFIG.Position + UDim2.fromOffset(0, 5)
shadow.BackgroundColor3 = Color3.new(0, 0, 0)
shadow.BackgroundTransparency = 0.55
shadow.BorderSizePixel = 0
shadow.ZIndex = 1
shadow.Parent = gui

local shadowCorner = Instance.new("UICorner")
shadowCorner.CornerRadius = UDim.new(0, CONFIG.CornerRadius)
shadowCorner.Parent = shadow

-- MAIN WINDOW
local main = Instance.new("Frame")
main.Name = "Window"
main.Size = CONFIG.Size
main.Position = CONFIG.Position
main.BackgroundColor3 = CONFIG.Background
main.BackgroundTransparency = 0.08
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.ZIndex = 2
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, CONFIG.CornerRadius)
mainCorner.Parent = main

-- GLASS GRADIENT
local gradient = Instance.new("UIGradient")
gradient.Rotation = 135
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(
        0,
        Color3.fromRGB(55, 57, 63)
    ),
    ColorSequenceKeypoint.new(
        1,
        Color3.fromRGB(23, 24, 27)
    )
})
gradient.Parent = main

-- BORDER
local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(255, 255, 255)
border.Transparency = 0.83
border.Thickness = 1
border.Parent = main

-- TOP HIGHLIGHT
local highlight = Instance.new("Frame")
highlight.Size = UDim2.new(0.65, 0, 0, 1)
highlight.Position = UDim2.new(0.175, 0, 0, 1)
highlight.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
highlight.BackgroundTransparency = 0.65
highlight.BorderSizePixel = 0
highlight.ZIndex = 3
highlight.Parent = main

-- AVATAR CONTAINER
local avatarContainer = Instance.new("Frame")
avatarContainer.Size = UDim2.fromOffset(72, 72)
avatarContainer.Position = UDim2.fromOffset(17, 18)
avatarContainer.BackgroundColor3 = Color3.fromRGB(65, 67, 73)
avatarContainer.BorderSizePixel = 0
avatarContainer.ZIndex = 4
avatarContainer.Parent = main

local avatarCorner = Instance.new("UICorner")
avatarCorner.CornerRadius = UDim.new(0, 21)
avatarCorner.Parent = avatarContainer

-- AVATAR IMAGE
local avatar = Instance.new("ImageLabel")
avatar.Name = "Avatar"
avatar.Size = UDim2.new(1, -4, 1, -4)
avatar.Position = UDim2.fromOffset(2, 2)
avatar.BackgroundTransparency = 1
avatar.ScaleType = Enum.ScaleType.Crop
avatar.ZIndex = 5
avatar.Parent = avatarContainer

local avatarImageCorner = Instance.new("UICorner")
avatarImageCorner.CornerRadius = UDim.new(0, 19)
avatarImageCorner.Parent = avatar

-- AVATAR BORDER
local avatarBorder = Instance.new("UIStroke")
avatarBorder.Color = Color3.fromRGB(255, 255, 255)
avatarBorder.Transparency = 0.78
avatarBorder.Thickness = 1
avatarBorder.Parent = avatarContainer

-- INFORMATION CONTAINER
local info = Instance.new("Frame")
info.Size = UDim2.fromOffset(174, 75)
info.Position = UDim2.fromOffset(101, 16)
info.BackgroundTransparency = 1
info.ZIndex = 4
info.Parent = main

-- DISPLAY NAME
local displayName = Instance.new("TextLabel")
displayName.Size = UDim2.new(1, 0, 0, 23)
displayName.Position = UDim2.fromOffset(0, 0)
displayName.BackgroundTransparency = 1
displayName.Text = player.DisplayName
displayName.TextColor3 = CONFIG.Text
displayName.Font = Enum.Font.GothamSemibold
displayName.TextSize = 15
displayName.TextXAlignment = Enum.TextXAlignment.Left
displayName.TextTruncate = Enum.TextTruncate.AtEnd
displayName.ZIndex = 5
displayName.Parent = info

-- USERNAME
local username = Instance.new("TextLabel")
username.Size = UDim2.new(1, 0, 0, 18)
username.Position = UDim2.fromOffset(0, 23)
username.BackgroundTransparency = 1
username.Text = "@" .. player.Name
username.TextColor3 = CONFIG.Secondary
username.Font = Enum.Font.Gotham
username.TextSize = 11
username.TextXAlignment = Enum.TextXAlignment.Left
username.TextTruncate = Enum.TextTruncate.AtEnd
username.ZIndex = 5
username.Parent = info

-- ONLINE STATUS
local status = Instance.new("Frame")
status.Size = UDim2.fromOffset(7, 7)
status.Position = UDim2.fromOffset(1, 48)
status.BackgroundColor3 = Color3.fromRGB(91, 211, 132)
status.BorderSizePixel = 0
status.ZIndex = 5
status.Parent = info

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(1, 0)
statusCorner.Parent = status

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.fromOffset(80, 15)
statusText.Position = UDim2.fromOffset(13, 44)
statusText.BackgroundTransparency = 1
statusText.Text = "ONLINE"
statusText.TextColor3 = Color3.fromRGB(155, 210, 171)
statusText.Font = Enum.Font.GothamMedium
statusText.TextSize = 9
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.ZIndex = 5
statusText.Parent = info

-- DIVIDER
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -32, 0, 1)
divider.Position = UDim2.fromOffset(16, 94)
divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
divider.BackgroundTransparency = 0.9
divider.BorderSizePixel = 0
divider.ZIndex = 4
divider.Parent = main

-- DATE
local dateLabel = Instance.new("TextLabel")
dateLabel.Size = UDim2.fromOffset(110, 13)
dateLabel.Position = UDim2.fromOffset(17, 95)
dateLabel.BackgroundTransparency = 1
dateLabel.TextColor3 = CONFIG.Secondary
dateLabel.Font = Enum.Font.Gotham
dateLabel.TextSize = 9
dateLabel.TextXAlignment = Enum.TextXAlignment.Left
dateLabel.ZIndex = 5
dateLabel.Parent = main

-- TIME
local timeLabel = Instance.new("TextLabel")
timeLabel.Size = UDim2.fromOffset(110, 13)
timeLabel.Position = UDim2.fromOffset(158, 95)
timeLabel.BackgroundTransparency = 1
timeLabel.TextColor3 = CONFIG.Text
timeLabel.Font = Enum.Font.GothamSemibold
timeLabel.TextSize = 10
timeLabel.TextXAlignment = Enum.TextXAlignment.Right
timeLabel.ZIndex = 5
timeLabel.Parent = main

-- LOAD AVATAR
task.spawn(function()
    local success, image = pcall(function()
        return Players:GetUserThumbnailAsync(
            player.UserId,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size100x100
        )
    end)

    if success then
        avatar.Image = image
    end
end)

-- REAL TIME CLOCK
local previousTime = ""

RunService.Heartbeat:Connect(function()
    local t = os.date("*t")

    local clock = string.format(
        "%02d:%02d:%02d",
        t.hour,
        t.min,
        t.sec
    )

    if clock ~= previousTime then
        previousTime = clock

        dateLabel.Text = string.format(
            "%02d/%02d/%04d",
            t.day,
            t.month,
            t.year
        )

        timeLabel.Text = clock
    end
end)

-- SUBTLE HOVER EFFECT
main.MouseEnter:Connect(function()
    TweenService:Create(
        border,
        TweenInfo.new(0.2),
        {Transparency = 0.55}
    ):Play()
end)

main.MouseLeave:Connect(function()
    TweenService:Create(
        border,
        TweenInfo.new(0.2),
        {Transparency = 0.83}
    ):Play()
end)
