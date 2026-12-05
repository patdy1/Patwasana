
--==================================================
-- SMALL REOPEN ICON
--==================================================

local ReopenButton = Create("TextButton", {
    Name = "PATOS_Reopen",

    AnchorPoint = Vector2.new(0, 0),
    Position = UDim2.new(1, -58, 1, -58),

    Size = UDim2.fromOffset(40, 40),

    BackgroundColor3 = COLORS.Card,

    Text = "P",
    TextColor3 = COLORS.White,
    TextSize = 19,
    Font = Enum.Font.GothamBold,

    AutoButtonColor = false,
    Visible = false,

    ZIndex = 100,
}, ScreenGui)

Corner(ReopenButton, 13)
Outline(ReopenButton, 0.8)

local reopenDragging = false
local reopenMoved = false
local reopenStart
local reopenStartPosition
local reopenInput
local reopenMoveConnection
local reopenEndConnection

local DRAG_THRESHOLD = 6
local ICON_SIZE = 40
local EDGE_PADDING = 8

local function ClampIconPosition(position)
    local camera = Workspace.CurrentCamera

    if not camera then
        return position
    end

    local viewport = camera.ViewportSize

    local maxX = math.max(
        EDGE_PADDING,
        viewport.X - ICON_SIZE - EDGE_PADDING
    )

    local maxY = math.max(
        EDGE_PADDING,
        viewport.Y - ICON_SIZE - EDGE_PADDING
    )

    return Vector2.new(
        math.clamp(position.X, EDGE_PADDING, maxX),
        math.clamp(position.Y, EDGE_PADDING, maxY)
    )
end

local function MoveReopenIcon(input)
    if not reopenDragging or not reopenStart then
        return
    end

    local delta = input.Position - reopenStart

    if delta.Magnitude > DRAG_THRESHOLD then
        reopenMoved = true
    end

    if not reopenMoved then
        return
    end

    local newPosition = Vector2.new(
        reopenStartPosition.X + delta.X,
        reopenStartPosition.Y + delta.Y
    )

    newPosition = ClampIconPosition(newPosition)

    ReopenButton.Position = UDim2.fromOffset(
        newPosition.X,
        newPosition.Y
    )
end

Track(ReopenButton.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    reopenDragging = true
    reopenMoved = false

    reopenStart = input.Position

    reopenStartPosition = Vector2.new(
        ReopenButton.AbsolutePosition.X,
        ReopenButton.AbsolutePosition.Y
    )

    reopenInput = input
end))

Track(UserInputService.InputChanged:Connect(function(input)
    if not reopenDragging then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input == reopenInput then

        MoveReopenIcon(input)
    end
end))

Track(UserInputService.InputEnded:Connect(function(input)
    if not reopenDragging then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        reopenDragging = false
        reopenInput = nil
    end
end))

Track(ReopenButton.Activated:Connect(function()
    if reopenMoved then
        reopenMoved = false
        return
    end

    if State.Destroyed then
        return
    end

    ReopenButton.Visible = false
    SetVisible(true)
end))

--==================================================
-- CLOSE BUTTON
--==================================================

Track(CloseButton.Activated:Connect(function()
    if busy then
        return
    end

    ReopenButton.Visible = true
    SetVisible(false)
end))
