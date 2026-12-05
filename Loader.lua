
--==================================================
-- CLOSE / REOPEN
-- SMALL DRAGGABLE ICON
--==================================================

local ICON_SIZE = 40
local ICON_PADDING = 12
local DRAG_THRESHOLD = 6

local ReopenButton = Create("TextButton", {
    Name = "PATOS_Reopen",

    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -16, 1, -16),

    Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE),

    BackgroundColor3 = COLORS.Card,

    Text = "P",
    TextColor3 = COLORS.White,
    TextSize = 18,
    Font = Enum.Font.GothamBold,

    AutoButtonColor = false,
    Visible = false,

    ZIndex = 100,
}, ScreenGui)

Corner(ReopenButton, 13)
Outline(ReopenButton, 0.8)

--==================================================
-- CLOSE WINDOW
--==================================================

Track(CloseButton.Activated:Connect(function()
    if busy or State.Destroyed then
        return
    end

    ReopenButton.Visible = true
    SetVisible(false)
end))

--==================================================
-- REOPEN WINDOW
--==================================================

local IconDragging = false
local IconMoved = false
local IconStartPosition = nil
local IconStartPointer = nil
local IconDragInput = nil

local function ClampIconPosition(x, y)
    local camera = Workspace.CurrentCamera

    if not camera then
        return x, y
    end

    local viewport = camera.ViewportSize

    local minX = ICON_SIZE + ICON_PADDING
    local minY = ICON_SIZE + ICON_PADDING

    local maxX = viewport.X - ICON_PADDING
    local maxY = viewport.Y - ICON_PADDING

    x = math.clamp(x, minX, math.max(minX, maxX))
    y = math.clamp(y, minY, math.max(minY, maxY))

    return x, y
end

local function BeginIconDrag(input)
    if State.Destroyed then
        return
    end

    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    IconDragging = true
    IconMoved = false
    IconDragInput = input

    IconStartPointer = input.Position

    IconStartPosition = Vector2.new(
        ReopenButton.AbsolutePosition.X
            + ReopenButton.AbsoluteSize.X,

        ReopenButton.AbsolutePosition.Y
            + ReopenButton.AbsoluteSize.Y
    )
end

local function UpdateIconDrag(input)
    if not IconDragging or not IconStartPointer then
        return
    end

    local delta = input.Position - IconStartPointer

    if delta.Magnitude > DRAG_THRESHOLD then
        IconMoved = true
    end

    if not IconMoved then
        return
    end

    local x = IconStartPosition.X + delta.X
    local y = IconStartPosition.Y + delta.Y

    x, y = ClampIconPosition(x, y)

    ReopenButton.Position = UDim2.fromOffset(x, y)
end

local function EndIconDrag(input)
    if not IconDragging then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        IconDragging = false
        IconDragInput = nil
        IconStartPointer = nil
        IconStartPosition = nil
    end
end

Track(ReopenButton.InputBegan:Connect(BeginIconDrag))

Track(UserInputService.InputChanged:Connect(function(input)
    if not IconDragging then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input == IconDragInput then

        UpdateIconDrag(input)
    end
end))

Track(UserInputService.InputEnded:Connect(EndIconDrag))

--==================================================
-- CLICK TO REOPEN
--==================================================

Track(ReopenButton.Activated:Connect(function()
    if State.Destroyed then
        return
    end

    -- Do not reopen if the user dragged the icon.
    if IconMoved then
        IconMoved = false
        return
    end

    if busy then
        return
    end

    ReopenButton.Visible = false
    SetVisible(true)
end))

--==================================================
-- ICON HOVER
--==================================================

local IconOriginalSize = ReopenButton.Size

Track(ReopenButton.MouseEnter:Connect(function()
    if IconDragging then
        return
    end

    Animate(ReopenButton, 0.12, {
        BackgroundColor3 = COLORS.CardInner,
    })
end))

Track(ReopenButton.MouseLeave:Connect(function()
    Animate(ReopenButton, 0.12, {
        BackgroundColor3 = COLORS.Card,
    })
end))
