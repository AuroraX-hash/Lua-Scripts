--[[
    Amethyst UI  v1.1
    A purple interface library for your own Roblox experiences.
    Put this in a ModuleScript (ReplicatedStorage) and require it from a LocalScript.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Library = { Version = "1.1.0", Icons = {}, Windows = {} }

----------------------------------------------------------------------
-- Theme
----------------------------------------------------------------------
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

Library.Themes = {
    Purple = {
        Background = rgb(14, 9, 24),
        Sidebar    = rgb(20, 13, 34),
        Surface    = rgb(27, 18, 45),
        Raised     = rgb(40, 27, 66),
        Hover      = rgb(52, 36, 84),
        Stroke     = rgb(68, 46, 108),
        Accent     = rgb(168, 85, 247),
        AccentDark = rgb(109, 40, 217),
        Text       = rgb(244, 239, 255),
        Muted      = rgb(161, 146, 189),
    },
}
Library.Themes.Midnight = {}
for k, v in pairs(Library.Themes.Purple) do Library.Themes.Midnight[k] = v end
Library.Themes.Midnight.Background = rgb(8, 6, 16)
Library.Themes.Midnight.Accent = rgb(139, 92, 246)
Library.Themes.Midnight.AccentDark = rgb(76, 29, 149)

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------
local FONT, MEDIUM, BOLD = Enum.Font.Gotham, Enum.Font.GothamMedium, Enum.Font.GothamBold

local function copy(t)
    local c = {}
    for k, v in pairs(t) do c[k] = v end
    return c
end

local function new(class, props, children)
    local inst = Instance.new(class)
    if inst:IsA("GuiObject") then inst.BorderSizePixel = 0 end
    if inst:IsA("GuiButton") then inst.AutoButtonColor = false end
    if class == "TextButton" then inst.Text = "" end
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else inst[k] = v end
    end
    for _, child in ipairs(children or {}) do child.Parent = inst end
    inst.Parent = parent
    return inst
end

local function corner(parent, r)
    return new("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = parent })
end

local function padding(parent, x, y)
    return new("UIPadding", {
        PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x),
        PaddingTop = UDim.new(0, y), PaddingBottom = UDim.new(0, y),
        Parent = parent,
    })
end

local function list(parent, gap)
    return new("UIListLayout", {
        Padding = UDim.new(0, gap or 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = parent,
    })
end

local function tween(inst, time, props, style, direction)
    local t = TweenService:Create(inst, TweenInfo.new(
        time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function safe(fn, ...)
    if type(fn) ~= "function" then return end
    task.spawn(function(...)
        local ok, err = pcall(fn, ...)
        if not ok then warn("[AmethystUI] callback error: " .. tostring(err)) end
    end, ...)
end

-- Accepts a number, "rbxassetid://", "rbxthumb://", "rbxasset://" or a registered icon name.
local function asset(value)
    if type(value) == "number" then return "rbxassetid://" .. value end
    if type(value) ~= "string" or value == "" then return nil end
    if Library.Icons[value] then return asset(Library.Icons[value]) end
    if value:match("^rbx") then return value end
    if value:match("^%d+$") then return "rbxassetid://" .. value end
    if value:match("^https?://") then
        warn("[AmethystUI] Roblox cannot load web image URLs. Upload the image and use its asset ID.")
    end
    return nil
end

function Library:RegisterIcons(map)
    for name, id in pairs(map) do self.Icons[name] = id end
end

local function toHex(c)
    return string.format("#%02X%02X%02X",
        math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function fromHex(s)
    local r, g, b = tostring(s):match("^#?(%x%x)(%x%x)(%x%x)$")
    if not r then return nil end
    return rgb(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function getPlayerGui()
    local player = Players.LocalPlayer
    assert(player, "[AmethystUI] must be required from a LocalScript")
    return player:WaitForChild("PlayerGui")
end

----------------------------------------------------------------------
-- Classes
----------------------------------------------------------------------
local Window, Tab, Section = {}, {}, {}
Window.__index, Tab.__index, Section.__index = Window, Tab, Section

----------------------------------------------------------------------
-- Theme binding: every themed property is re-applied on theme change
----------------------------------------------------------------------
function Window:_value(spec)
    if type(spec) == "function" then return spec(self.Theme) end
    return self.Theme[spec]
end

function Window:_bind(inst, prop, spec)
    local entry = self._bindings[inst]
    if not entry then
        entry = {}
        self._bindings[inst] = entry
        inst.Destroying:Connect(function() self._bindings[inst] = nil end)
    end
    entry[prop] = spec
    inst[prop] = self:_value(spec)
    return inst
end

-- Tween a bound property to its current themed value (used after state changes)
function Window:_sync(inst, prop, time)
    local entry = self._bindings[inst]
    if entry and entry[prop] then
        tween(inst, time or 0.2, { [prop] = self:_value(entry[prop]) })
    end
end

function Window:_stroke(parent, spec, transparency, thickness)
    local s = new("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Transparency = transparency or 0.4,
        Thickness = thickness or 1,
        Parent = parent,
    })
    return self:_bind(s, "Color", spec or "Stroke")
end

function Window:_gradient(parent, rotation)
    local g = new("UIGradient", { Rotation = rotation or 0, Parent = parent })
    return self:_bind(g, "Color", function(t) return ColorSequence.new(t.Accent, t.AccentDark) end)
end

function Window:_text(props, spec)
    local base = {
        BackgroundTransparency = 1, Font = FONT, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }
    for k, v in pairs(props) do base[k] = v end
    local label = new("TextLabel", base)
    return self:_bind(label, "TextColor3", spec or "Text")
end

-- Icon image, or a letter badge when no image is available
function Window:_icon(parent, icon, fallback, size)
    local id = asset(icon)
    local props = {
        Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent,
    }
    if id then
        props.Image = id
        return self:_bind(new("ImageLabel", props), "ImageColor3", "Text")
    end
    props.Text = string.upper(string.sub(fallback or "?", 1, 1))
    props.TextSize = math.floor(size * 0.8)
    props.Font = BOLD
    props.TextXAlignment = Enum.TextXAlignment.Center
    return self:_text(props)
end

----------------------------------------------------------------------
-- Shine effects
----------------------------------------------------------------------
-- Endless tween with no Lua loop; SetEffects can pause it
function Window:_loop(inst, time, goal, reverses, delayTime)
    local t = TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Linear,
        Enum.EasingDirection.InOut, -1, reverses or false, delayTime or 0), goal)
    table.insert(self._loops, t)
    if self._effects then t:Play() end
    return t
end

-- A diagonal band of light; returns its gradient and a function that sweeps it once
function Window:_shine(parent, radius)
    local band = new("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = parent,
    })
    corner(band, radius or 8)
    local g = new("UIGradient", {
        Rotation = 20, Offset = Vector2.new(-1, 0), Parent = band,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 1),
            NumberSequenceKeypoint.new(0.5, 0.78), NumberSequenceKeypoint.new(0.65, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    })
    return g, function()
        if not self._effects then return end
        g.Offset = Vector2.new(-1, 0)
        tween(g, 0.7, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine)
    end
end

-- Ring of light that spreads from the point that was pressed
function Window:_ripple(frame, position)
    if not self._effects then return end
    local scale = self._scale.Scale
    local dot = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset((position.X - frame.AbsolutePosition.X) / scale,
            (position.Y - frame.AbsolutePosition.Y) / scale),
        BackgroundTransparency = 0.6, Parent = frame,
    })
    self:_bind(dot, "BackgroundColor3", "Accent")
    new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
    local reach = frame.AbsoluteSize.X * 2 / scale
    tween(dot, 0.55, { Size = UDim2.fromOffset(reach, reach), BackgroundTransparency = 1 })
    task.delay(0.6, function() dot:Destroy() end)
end

-- Soft coloured light and rising sparks behind the content
function Window:_backdrop(main)
    local layer = new("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        ClipsDescendants = true, Visible = self._effects, Parent = main,
    })
    self._decor = layer
    local aurora = new("Frame", { Size = UDim2.fromScale(1, 1), Parent = layer })
    self:_bind(aurora, "BackgroundColor3", "Accent")
    local g = new("UIGradient", {
        Parent = aurora,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.5, 1),
            NumberSequenceKeypoint.new(1, 0.8),
        }),
    })
    self:_loop(g, 14, { Rotation = 360 })
    local random = Random.new()
    for _ = 1, 16 do
        local x, y = random:NextNumber(0.03, 0.97), random:NextNumber(0.35, 1)
        local size = random:NextInteger(2, 4)
        local spark = new("Frame", {
            Position = UDim2.fromScale(x, y), Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 0.15, Parent = layer,
        })
        self:_bind(spark, "BackgroundColor3", "Accent")
        corner(spark, size)
        self:_loop(spark, random:NextNumber(3, 7),
            { Position = UDim2.fromScale(x, y - 0.35), BackgroundTransparency = 1 },
            false, random:NextNumber(0, 2))
    end
end

function Window:SetEffects(enabled)
    self._effects = enabled and true or false
    if self._decor then self._decor.Visible = self._effects end
    for _, t in ipairs(self._loops) do
        if self._effects then t:Play() else t:Pause() end
    end
end

----------------------------------------------------------------------
-- Single shared drag handler (window, resize, sliders, color picker)
----------------------------------------------------------------------
function Window:_drag(input, onMove, onEnd)
    if self._active then return end
    self._active = { input = input, move = onMove, finish = onEnd }
end

function Window:_connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(self._connections, c)
    return c
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
function Library:CreateWindow(options)
    options = options or {}
    local self = setmetatable({}, Window)
    self.Theme = copy(Library.Themes[options.Theme or "Purple"] or Library.Themes.Purple)
    if options.Accent then
        self.Theme.Accent = options.Accent
        self.Theme.AccentDark = options.Accent:Lerp(Color3.new(0, 0, 0), 0.35)
    end
    self.Options = options
    self.Flags = {}
    self.Tabs = {}
    self._bindings, self._connections, self._keybinds = {}, {}, {}
    self._loops, self._effects = {}, options.Effects ~= false
    self._userScale = options.Scale or 1
    self._toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
    self._slide = options.OpenAnimation ~= "Fade"
    self._open = false

    local size = options.Size or UDim2.fromOffset(600, 450)
    self._minSize = options.MinSize or Vector2.new(420, 300)

    local gui = new("ScreenGui", {
        Name = "AmethystUI", ResetOnSpawn = false, DisplayOrder = 50,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = getPlayerGui(),
    })
    self.Gui = gui

    local holder = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = size, BackgroundTransparency = 1, Visible = false, Parent = gui,
    })
    self.Holder = holder
    self._scale = new("UIScale", { Parent = holder })
    self._position = holder.Position

    -- Layered strokes create the outer glow without any uploaded shadow asset
    self._glows = {}
    for i, t in ipairs({ 0.55, 0.78, 0.9 }) do
        local glow = new("Frame", {
            BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = holder,
        })
        corner(glow, 14)
        local s = self:_stroke(glow, "Accent", 1, i * 3)
        self._glows[i] = { stroke = s, target = t }
    end

    local edge = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = holder,
    })
    corner(edge, 14)
    local border = new("UIStroke", {
        Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = edge,
    })
    local spin = new("UIGradient", { Parent = border })
    self:_bind(spin, "Color", function(t)
        local light = t.Accent:Lerp(Color3.new(1, 1, 1), 0.7)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.AccentDark), ColorSequenceKeypoint.new(0.25, light),
            ColorSequenceKeypoint.new(0.5, t.AccentDark), ColorSequenceKeypoint.new(0.75, t.Accent),
            ColorSequenceKeypoint.new(1, t.AccentDark),
        })
    end)
    self:_loop(spin, 4, { Rotation = 360 })
    table.insert(self._glows, { stroke = border, target = 0 })

    local main = new("CanvasGroup", {
        Size = UDim2.fromScale(1, 1), GroupTransparency = 1, ZIndex = 2, Parent = holder,
    })
    self:_bind(main, "BackgroundColor3", "Background")
    corner(main, 14)
    self.Main = main

    if asset(options.Background) then
        new("ImageLabel", {
            Image = asset(options.Background), Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
            ImageTransparency = options.BackgroundTransparency or 0.75, Parent = main,
        })
    end

    self:_backdrop(main)

    -- Header
    local header = new("Frame", {
        Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Active = true, Parent = main,
    })
    if asset(options.Banner) then
        local banner = new("ImageLabel", {
            Image = asset(options.Banner), Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Parent = header,
        })
        new("UIGradient", {
            Transparency = NumberSequence.new(0.45, 0.9), Parent = banner,
        })
    end

    local badge = new("Frame", {
        Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = Color3.new(1, 1, 1), Parent = header,
    })
    corner(badge, 10)
    self:_gradient(badge, 45)
    local glint = self:_shine(badge, 10)
    self:_loop(glint, 0.9, { Offset = Vector2.new(1, 0) }, false, 2.5)
    local logo = self:_icon(badge, options.Logo, options.Title or "A", 24)
    logo.AnchorPoint, logo.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)

    self._title = self:_text({
        Text = options.Title or "Amethyst", Font = BOLD, TextSize = 16,
        Position = UDim2.fromOffset(58, 10), Size = UDim2.new(1, -140, 0, 20), Parent = header,
    })
    self._title.TextColor3 = Color3.new(1, 1, 1)
    self._bindings[self._title] = nil
    local shimmer = new("UIGradient", { Offset = Vector2.new(-0.8, 0), Parent = self._title })
    self:_bind(shimmer, "Color", function(t)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.Text), ColorSequenceKeypoint.new(0.5, t.Accent),
            ColorSequenceKeypoint.new(1, t.Text),
        })
    end)
    self:_loop(shimmer, 2.5, { Offset = Vector2.new(0.8, 0) }, true)
    self:_text({
        Text = options.Subtitle or "", TextSize = 12,
        Position = UDim2.fromOffset(58, 30), Size = UDim2.new(1, -140, 0, 16), Parent = header,
    }, "Muted")

    local function headerButton(symbol, offset, fn)
        local b = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, offset, 0.5, 0),
            Size = UDim2.fromOffset(30, 30), Text = symbol, Font = BOLD, TextSize = 16,
            Parent = header,
        })
        self:_bind(b, "BackgroundColor3", "Raised")
        self:_bind(b, "TextColor3", "Text")
        corner(b, 8)
        b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundColor3 = self.Theme.AccentDark }) end)
        b.MouseLeave:Connect(function() self:_sync(b, "BackgroundColor3", 0.15) end)
        b.Activated:Connect(fn)
    end
    headerButton("×", -12, function()
        if options.ConfirmClose == false then
            self:Destroy()
        else
            self:Dialog({
                Title = "Close this window?",
                Content = "It will be removed until the script runs again.",
                Buttons = {
                    { Text = "Keep open" },
                    { Text = "Close window", Primary = true, Callback = function() self:Destroy() end },
                },
            })
        end
    end)
    headerButton("–", -48, function() self:Minimize() end)

    -- Accent line under header, with a slow light sweep
    local line = new("Frame", {
        Position = UDim2.fromOffset(0, 55), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Color3.new(1, 1, 1), Parent = main,
    })
    local sweep = new("UIGradient", { Offset = Vector2.new(-1, 0), Parent = line })
    self:_bind(sweep, "Color", function(t)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, t.Stroke),
            ColorSequenceKeypoint.new(0.5, t.Accent),
            ColorSequenceKeypoint.new(1, t.Stroke),
        })
    end)
    self._sweep = TweenService:Create(sweep,
        TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Offset = Vector2.new(1, 0) })
    self._sweep:Play()

    -- Sidebar
    local sidebar = new("Frame", {
        Position = UDim2.fromOffset(0, 56), Parent = main,
    })
    self:_bind(sidebar, "BackgroundColor3", "Sidebar")
    sidebar.BackgroundTransparency = 0.25
    self._sidebar = sidebar

    local search = new("TextBox", {
        Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 28),
        PlaceholderText = "Search tabs", Text = "", Font = FONT, TextSize = 12,
        ClearTextOnFocus = false, Parent = sidebar,
    })
    self:_bind(search, "BackgroundColor3", "Surface")
    self:_bind(search, "TextColor3", "Text")
    self:_bind(search, "PlaceholderColor3", "Muted")
    corner(search, 8)
    search:GetPropertyChangedSignal("Text"):Connect(function() self:_filterTabs(search.Text) end)

    local tabList = new("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 44), BackgroundTransparency = 1,
        ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(), Parent = sidebar,
    })
    padding(tabList, 8, 0)
    list(tabList, 4)
    self._tabList = tabList

    local showUser = options.ShowUser ~= false
    tabList.Size = UDim2.new(1, 0, 1, showUser and -96 or -48)
    if showUser then
        local player = Players.LocalPlayer
        local card = new("Frame", {
            AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8),
            Size = UDim2.new(1, -16, 0, 40), ClipsDescendants = true, Parent = sidebar,
        })
        self:_bind(card, "BackgroundColor3", "Surface")
        corner(card, 10)
        local avatar = new("ImageLabel", {
            Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(30, 30),
            Image = asset(options.Avatar)
                or ("rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"),
            Parent = card,
        })
        self:_bind(avatar, "BackgroundColor3", "Raised")
        corner(avatar, 15)
        self._userName = self:_text({
            Text = player.DisplayName, Font = MEDIUM, TextSize = 12,
            Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -46, 1, 0), Parent = card,
        })
    end

    local pages = new("Frame", {
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = main,
    })
    self._pages = pages
    local veil = new("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 10, Parent = pages,
    })
    self:_bind(veil, "BackgroundColor3", "Background")
    self._veil = veil

    -- Resize grip
    local grip = new("TextButton", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1),
        Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Text = "◢",
        TextSize = 12, Font = FONT, ZIndex = 20, Visible = options.Resizable ~= false,
        Parent = main,
    })
    self:_bind(grip, "TextColor3", "Accent")
    grip.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        local start, size0, pos0 = input.Position, holder.Size, holder.Position
        self:_drag(input, function(pos)
            local s = self._scale.Scale
            local d = pos - start
            local w = math.max(self._minSize.X, size0.X.Offset + d.X / s)
            local h = math.max(self._minSize.Y, size0.Y.Offset + d.Y / s)
            holder.Size = UDim2.fromOffset(w, h)
            -- keep the top-left corner still (anchor is centred)
            holder.Position = UDim2.new(
                pos0.X.Scale, pos0.X.Offset + (w - size0.X.Offset) * s / 2,
                pos0.Y.Scale, pos0.Y.Offset + (h - size0.Y.Offset) * s / 2)
            self._position = holder.Position
            self:_layout()
        end)
    end)

    header.InputBegan:Connect(function(input)
        if not isPress(input) or options.Draggable == false then return end
        local start, pos0 = input.Position, holder.Position
        self:_drag(input, function(pos)
            local d = pos - start
            holder.Position = UDim2.new(pos0.X.Scale, pos0.X.Offset + d.X,
                pos0.Y.Scale, pos0.Y.Offset + d.Y)
            self._position = holder.Position
        end)
    end)

    -- Floating button shown while minimized (needed on touch devices)
    local launcher = new("TextButton", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(48, 48), BackgroundColor3 = Color3.new(1, 1, 1),
        Visible = false, Parent = gui,
    })
    corner(launcher, 14)
    self:_gradient(launcher, 45)
    self:_stroke(launcher, "Accent", 0.5, 3)
    local mark = self:_icon(launcher, options.Logo, options.Title or "A", 28)
    mark.AnchorPoint, mark.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    launcher.Activated:Connect(function() self:Open() end)
    self._launcher = launcher

    self._notifyHost = self

    self:_connect(UserInputService.InputChanged, function(input)
        local a = self._active
        if not a then return end
        local mouse = a.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        if mouse or input == a.input then a.move(input.Position) end
    end)
    self:_connect(UserInputService.InputEnded, function(input)
        local a = self._active
        if a and (input == a.input or (isPress(input)
            and input.UserInputType == a.input.UserInputType
            and input.UserInputType == Enum.UserInputType.MouseButton1)) then
            self._active = nil
            if a.finish then a.finish() end
        end
    end)
    self:_connect(UserInputService.InputBegan, function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if self._listening then
            self._listening(input.KeyCode)
            return
        end
        if processed then return end
        if input.KeyCode == self._toggleKey then self:Toggle() end
        for bind in pairs(self._keybinds) do
            if bind.Value == input.KeyCode then safe(bind.Callback, input.KeyCode) end
        end
    end)

    local camera = workspace.CurrentCamera
    if camera then
        self:_connect(camera:GetPropertyChangedSignal("ViewportSize"), function() self:_layout() end)
    end

    self:_layout()
    table.insert(Library.Windows, self)
    self:Open()
    if options.Loading ~= false then self:_loading() end
    return self
end

function Window:_layout()
    local camera = workspace.CurrentCamera
    local view = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local size = self.Holder.Size
    local fit = math.min(1, (view.X - 24) / size.X.Offset, (view.Y - 70) / size.Y.Offset)
    self._scale.Scale = math.max(0.4, fit) * self._userScale

    local compact = size.X.Offset < 500
    local w = compact and 112 or 160
    self._sidebar.Size = UDim2.new(0, w, 1, -56)
    self._pages.Position = UDim2.fromOffset(w, 56)
    self._pages.Size = UDim2.new(1, -w, 1, -56)
    if self._userName then self._userName.Visible = not compact end
end

function Window:_loading()
    local cover = new("TextButton", {
        Size = UDim2.fromScale(1, 1), ZIndex = 40, Parent = self.Main,
    })
    self:_bind(cover, "BackgroundColor3", "Background")
    local track = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(180, 4), Parent = cover,
    })
    self:_bind(track, "BackgroundColor3", "Raised")
    corner(track, 2)
    local fill = new("Frame", {
        Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track,
    })
    corner(fill, 2)
    self:_gradient(fill)
    tween(fill, 0.8, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Sine)
    task.delay(0.85, function()
        if not cover.Parent then return end
        track:Destroy()
        tween(cover, 0.25, { BackgroundTransparency = 1 })
        task.wait(0.25)
        cover:Destroy()
    end)
end

function Window:Open()
    if self._destroyed or self._open then return end
    self._open = true
    self._launcher.Visible = false
    local p = self._position
    self.Holder.Visible = true
    self.Holder.Position = self._slide and (p + UDim2.fromOffset(0, 140)) or p
    tween(self.Holder, 0.5, { Position = p })
    tween(self.Main, 0.4, { GroupTransparency = 0 })
    for _, g in ipairs(self._glows) do tween(g.stroke, 0.6, { Transparency = g.target }) end
end

function Window:_hide(after)
    self._open = false
    self._active = nil
    local p = self._position
    tween(self.Main, 0.3, { GroupTransparency = 1 })
    for _, g in ipairs(self._glows) do tween(g.stroke, 0.2, { Transparency = 1 }) end
    local t = tween(self.Holder, 0.35,
        { Position = self._slide and (p + UDim2.fromOffset(0, 140)) or p },
        Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    t.Completed:Connect(function(state)
        if state == Enum.PlaybackState.Completed and not self._open then
            self.Holder.Visible = false
            self.Holder.Position = p
            if after then after() end
        end
    end)
end

function Window:Minimize()
    if self._destroyed or not self._open then return end
    self:_hide(function() self._launcher.Visible = true end)
end

function Window:Toggle()
    if self._open then self:Minimize() else self:Open() end
end

function Window:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    for _, c in ipairs(self._connections) do c:Disconnect() end
    self._connections, self._keybinds, self._listening = {}, {}, nil
    local function finish()
        if self._sweep then self._sweep:Cancel() end
        for _, t in ipairs(self._loops) do t:Cancel() end
        self._loops = {}
        self.Gui:Destroy()
        self._bindings, self.Flags, self.Tabs = {}, {}, {}
        for i = #Library.Windows, 1, -1 do
            if Library.Windows[i] == self then table.remove(Library.Windows, i) end
        end
        safe(self.Options.OnClose)
    end
    if self._open then self:_hide(finish) else finish() end
end

-- Re-applies theme and layout
function Window:Refresh()
    for inst, props in pairs(self._bindings) do
        for prop, spec in pairs(props) do inst[prop] = self:_value(spec) end
    end
    self:_layout()
end

function Window:SetTheme(theme)
    local source = type(theme) == "string" and Library.Themes[theme] or theme
    if type(source) ~= "table" then return warn("[AmethystUI] unknown theme") end
    for k, v in pairs(source) do self.Theme[k] = v end
    self:Refresh()
end

function Window:SetAccent(color)
    self:SetTheme({ Accent = color, AccentDark = color:Lerp(Color3.new(0, 0, 0), 0.35) })
end

function Window:SetScale(scale)
    self._userScale = math.clamp(scale, 0.5, 1.5)
    self:_layout()
end

function Window:SetToggleKey(key) self._toggleKey = key end
function Window:SetTitle(text) self._title.Text = text end

----------------------------------------------------------------------
-- Dialog and notifications
----------------------------------------------------------------------
function Window:Dialog(options)
    if self._dialog then self._dialog:Destroy() end
    local cover = new("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1, ZIndex = 30, Parent = self.Main,
    })
    self._dialog = cover
    tween(cover, 0.2, { BackgroundTransparency = 0.4 })
    local card = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 24),
        Size = UDim2.new(0, 310, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = cover,
    })
    self:_bind(card, "BackgroundColor3", "Surface")
    corner(card, 12)
    self:_stroke(card, "Accent", 0.5)
    padding(card, 16, 16)
    list(card, 10)
    self:_text({ Text = options.Title or "Confirm", Font = BOLD, TextSize = 16,
        Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1, Parent = card })
    self:_text({ Text = options.Content or "", TextWrapped = true,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 2, Parent = card }, "Muted")
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 3, Parent = card,
    })
    list(row, 8).FillDirection = Enum.FillDirection.Horizontal
    local buttons = options.Buttons or { { Text = "OK", Primary = true } }
    local n = #buttons
    for i, info in ipairs(buttons) do
        local b = new("TextButton", {
            Size = UDim2.new(1 / n, -8 * (n - 1) / n, 1, 0), LayoutOrder = i,
            Text = info.Text or "OK", Font = MEDIUM, TextSize = 13, Parent = row,
        })
        self:_bind(b, "BackgroundColor3", info.Primary and "AccentDark" or "Raised")
        self:_bind(b, "TextColor3", "Text")
        corner(b, 8)
        b.Activated:Connect(function()
            self._dialog = nil
            cover:Destroy()
            safe(info.Callback)
        end)
    end
    tween(card, 0.3, { Position = UDim2.fromScale(0.5, 0.5) })
end

function Window:Notify(options)
    if self._destroyed then return end
    if not self._notes then
        self._notes = new("Frame", {
            AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12),
            Size = UDim2.new(0, 280, 1, -24), BackgroundTransparency = 1, Parent = self.Gui,
        })
        list(self._notes, 8).VerticalAlignment = Enum.VerticalAlignment.Bottom
        self._noteCount = 0
    end
    self._noteCount = self._noteCount + 1
    local duration = math.max(1, options.Duration or 4)

    local slot = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = self._noteCount, Parent = self._notes,
    })
    local card = new("TextButton", {
        Position = UDim2.new(1, 40, 0, 0), Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Parent = slot,
    })
    self:_bind(card, "BackgroundColor3", "Surface")
    corner(card, 10)
    self:_stroke(card, "Accent", 0.5)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 44), PaddingRight = UDim.new(0, 12), Parent = card,
    })
    list(card, 3)
    -- icon sits outside the list flow
    local icon = self:_icon(card, options.Icon, options.Title or "!", 22)
    icon.Parent = slot
    icon.ZIndex = 3
    icon.Position = UDim2.new(1, 52, 0, 12)
    self:_text({ Text = options.Title or "Notice", Font = BOLD, LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 18), Parent = card })
    self:_text({ Text = options.Content or "", TextSize = 12, TextWrapped = true, LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = card }, "Muted")
    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 3, Parent = card,
    })
    self:_bind(bar, "BackgroundColor3", "Accent")

    tween(card, 0.4, { Position = UDim2.new(0, 0, 0, 0) })
    tween(icon, 0.4, { Position = UDim2.fromOffset(12, 12) })
    tween(bar, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

    local closed = false
    local function close()
        if closed or not slot.Parent then return end
        closed = true
        tween(icon, 0.3, { Position = UDim2.new(1, 52, 0, 12) })
        tween(card, 0.3, { Position = UDim2.new(1, 40, 0, 0) })
        task.delay(0.32, function() slot:Destroy() end)
    end
    card.Activated:Connect(close)
    task.delay(duration, close)
    return { Close = close }
end

function Library:Notify(options)
    local window = self.Windows[#self.Windows]
    if not window then return warn("[AmethystUI] create a window before calling Notify") end
    return window:Notify(options)
end

----------------------------------------------------------------------
-- Tabs and sections
----------------------------------------------------------------------
function Window:CreateTab(options)
    if type(options) == "string" then options = { Name = options } end
    local tab = setmetatable({ Window = self, Name = options.Name or "Tab", Elements = {} }, Tab)
    local order = #self.Tabs + 1

    local button = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), LayoutOrder = order, Parent = self._tabList,
    })
    corner(button, 8)
    self:_bind(button, "BackgroundColor3", "Accent")
    button.BackgroundTransparency = 1
    new("UIGradient", { Transparency = NumberSequence.new(0.35, 0.92), Parent = button })
    local marker = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(3, 0), Parent = button,
    })
    self:_bind(marker, "BackgroundColor3", "Accent")
    corner(marker, 2)
    local icon = self:_icon(button, options.Icon, tab.Name, 16)
    icon.Position = UDim2.fromOffset(10, 9)
    local label = self:_text({
        Text = tab.Name, Font = MEDIUM, Position = UDim2.fromOffset(34, 0),
        Size = UDim2.new(1, -36, 1, 0), Parent = button,
    }, function(t) return self.Current == tab and t.Text or t.Muted end)

    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
        ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = self._pages,
    })
    self:_bind(page, "ScrollBarImageColor3", "Accent")
    padding(page, 12, 12)
    list(page, 12)

    tab.Button, tab.Page, tab._label, tab._marker = button, page, label, marker
    button.Activated:Connect(function() tab:Select() end)
    button.MouseEnter:Connect(function()
        if self.Current ~= tab then tween(button, 0.15, { BackgroundTransparency = 0.7 }) end
    end)
    button.MouseLeave:Connect(function()
        if self.Current ~= tab then tween(button, 0.15, { BackgroundTransparency = 1 }) end
    end)
    table.insert(self.Tabs, tab)
    if not self.Current then tab:Select() end
    return tab
end

function Tab:Select()
    local w = self.Window
    if w.Current == self then return end
    local old = w.Current
    w.Current = self
    if old then
        old.Page.Visible = false
        tween(old.Button, 0.2, { BackgroundTransparency = 1 })
        tween(old._marker, 0.2, { Size = UDim2.fromOffset(3, 0) })
        w:_sync(old._label, "TextColor3")
    end
    self.Page.Visible = true
    self.Page.Position = UDim2.fromOffset(0, 18)
    tween(self.Page, 0.35, { Position = UDim2.new() })
    if not w.Options.Background then
        w._veil.BackgroundTransparency = 0.1
        tween(w._veil, 0.3, { BackgroundTransparency = 1 })
    end
    tween(self.Button, 0.2, { BackgroundTransparency = 0 })
    tween(self._marker, 0.3, { Size = UDim2.fromOffset(3, 18) }, Enum.EasingStyle.Back)
    w:_sync(self._label, "TextColor3")
end

-- Matches tab names and the names of components inside each tab
function Window:_filterTabs(query)
    query = string.lower(query)
    for _, tab in ipairs(self.Tabs) do
        local hit = string.find(string.lower(tab.Name), query, 1, true) ~= nil
        for _, el in ipairs(tab.Elements) do
            if hit then break end
            hit = string.find(string.lower(el.Name), query, 1, true) ~= nil
        end
        tab.Button.Visible = hit
    end
end

function Tab:CreateSection(options)
    if type(options) == "string" then options = { Name = options } end
    options = options or {}
    local w = self.Window
    local frame = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = #self.Page:GetChildren(), Parent = self.Page,
    })
    list(frame, 6)
    local title
    if options.Name then
        title = w:_text({ Text = options.Name, Font = BOLD, TextSize = 14,
            Size = UDim2.new(1, 0, 0, 20), Parent = frame })
    end
    return setmetatable({ Window = w, Tab = self, Frame = frame, _title = title, _order = 0 }, Section)
end

function Section:SetVisible(v) self.Frame.Visible = v end
function Section:SetTitle(t) if self._title then self._title.Text = t end end
function Section:Destroy()
    for i = #self.Tab.Elements, 1, -1 do
        local el = self.Tab.Elements[i]
        if el.Section == self then el:Destroy() end
    end
    self.Frame:Destroy()
end

----------------------------------------------------------------------
-- Element base
----------------------------------------------------------------------
-- Creates the card shared by all components and returns (element, frame)
function Section:_element(options, height, bare)
    local w = self.Window
    self._order = self._order + 1
    local frame = new("Frame", {
        Size = UDim2.new(1, 0, 0, height), LayoutOrder = self._order,
        ClipsDescendants = true, Parent = self.Frame,
    })
    if bare then
        frame.BackgroundTransparency = 1
    else
        w:_bind(frame, "BackgroundColor3", "Surface")
        corner(frame, 8)
        w:_stroke(frame, "Stroke", 0.45)
        new("UIGradient", { Rotation = 90, Parent = frame,
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 180, 210)) })
    end

    local el = {
        Name = options.Name or options.Title or "", Section = self, Frame = frame,
        _shown = true, _match = true, Flag = options.Flag,
    }
    function el:_apply() frame.Visible = self._shown and self._match end
    function el:SetVisible(v) self._shown = v and true or false; self:_apply() end
    function el:SetTitle(text)
        self.Name = text
        if self._label then self._label.Text = text end
    end
    function el:Destroy()
        if self._cleanup then self._cleanup() end
        if self.Flag and w.Flags[self.Flag] == self then w.Flags[self.Flag] = nil end
        local all = self.Section.Tab.Elements
        for i = #all, 1, -1 do
            if all[i] == self then table.remove(all, i) end
        end
        frame:Destroy()
    end
    table.insert(self.Tab.Elements, el)
    if el.Flag then w.Flags[el.Flag] = el end
    return el, frame
end

-- Title on the left of a standard row
function Section:_label(el, frame, reserve)
    el._label = self.Window:_text({
        Text = el.Name, Font = MEDIUM, Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -(reserve + 20), 0, 38), Parent = frame,
    })
end

local function hover(w, frame, hit)
    local _, sweep = w:_shine(frame)
    local stroke = frame:FindFirstChildOfClass("UIStroke")
    hit.MouseEnter:Connect(function()
        sweep()
        tween(frame, 0.15, { BackgroundColor3 = w.Theme.Hover })
        if stroke then tween(stroke, 0.2, { Color = w.Theme.Accent, Transparency = 0 }) end
    end)
    hit.MouseLeave:Connect(function()
        w:_sync(frame, "BackgroundColor3", 0.15)
        if stroke then
            w:_sync(stroke, "Color")
            tween(stroke, 0.2, { Transparency = 0.45 })
        end
    end)
    hit.InputBegan:Connect(function(input)
        if isPress(input) then w:_ripple(frame, input.Position) end
    end)
end

local function hitbox(frame, height)
    return new("TextButton", {
        Size = UDim2.new(1, 0, 0, height or 38), BackgroundTransparency = 1,
        ZIndex = 2, Parent = frame,
    })
end

----------------------------------------------------------------------
-- Static components
----------------------------------------------------------------------
function Section:CreateLabel(options)
    if type(options) == "string" then options = { Name = options } end
    local el, frame = self:_element(options, 24, true)
    el._label = self.Window:_text({ Text = el.Name, Size = UDim2.fromScale(1, 1), Parent = frame }, "Muted")
    function el:Set(text) self:SetTitle(text) end
    return el
end

function Section:CreateParagraph(options)
    local el, frame = self:_element(options, 0)
    local w = self.Window
    frame.AutomaticSize = Enum.AutomaticSize.Y
    padding(frame, 12, 10)
    list(frame, 4)
    el._label = w:_text({ Text = options.Title or "", Font = BOLD, LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 18), Parent = frame })
    local body = w:_text({ Text = options.Content or "", TextWrapped = true, LayoutOrder = 2,
        TextTruncate = Enum.TextTruncate.None, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Parent = frame }, "Muted")
    function el:Set(content) body.Text = content end
    return el
end

function Section:CreateDivider()
    local el, frame = self:_element({}, 9, true)
    local line = new("Frame", {
        Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 1), Parent = frame,
    })
    self.Window:_bind(line, "BackgroundColor3", "Stroke")
    return el
end

function Section:CreateImage(options)
    local el, frame = self:_element(options, options.Height or 120)
    local image = new("ImageLabel", {
        Image = asset(options.Image) or "", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, ScaleType = options.ScaleType or Enum.ScaleType.Crop,
        Parent = frame,
    })
    corner(image, 8)
    function el:Set(id) image.Image = asset(id) or "" end
    return el
end

function Section:CreateButton(options)
    local el, frame = self:_element(options, 38)
    local w = self.Window
    self:_label(el, frame, 36)
    if options.Icon then
        local icon = w:_icon(frame, options.Icon, el.Name, 18)
        icon.Position = UDim2.new(1, -30, 0, 10)
    else
        w:_text({ Text = "›", TextSize = 20, Position = UDim2.new(1, -28, 0, 0),
            Size = UDim2.fromOffset(16, 36), Parent = frame }, "Accent")
    end
    local hit = hitbox(frame)
    local scale = new("UIScale", { Parent = frame })
    hover(w, frame, hit)
    local function fire()
        tween(scale, 0.08, { Scale = 0.97 })
        task.delay(0.08, function() tween(scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back) end)
        safe(options.Callback)
    end
    hit.Activated:Connect(function()
        if options.Confirm then
            w:Dialog({ Title = el.Name, Content = options.Confirm, Buttons = {
                { Text = "Cancel" }, { Text = "Confirm", Primary = true, Callback = fire },
            } })
        else
            fire()
        end
    end)
    el.Fire = fire
    return el
end

----------------------------------------------------------------------
-- Value components
----------------------------------------------------------------------
function Section:CreateToggle(options)
    local el, frame = self:_element(options, 38)
    local w = self.Window
    self:_label(el, frame, 46)
    el.Value = options.Default == true
    local track = new("Frame", {
        Position = UDim2.new(1, -50, 0, 9), Size = UDim2.fromOffset(38, 20), Parent = frame,
    })
    corner(track, 10)
    w:_bind(track, "BackgroundColor3", function(t) return el.Value and t.Accent or t.Raised end)
    local glow = w:_stroke(track, "Accent", el.Value and 0.6 or 1, 2)
    local function knobPosition() return UDim2.fromOffset(el.Value and 21 or 3, 3) end
    local knob = new("Frame", {
        Position = knobPosition(), Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Color3.new(1, 1, 1), Parent = track,
    })
    corner(knob, 7)
    function el:Set(value, silent)
        self.Value = value == true
        tween(knob, 0.25, { Position = knobPosition() }, Enum.EasingStyle.Back)
        tween(glow, 0.2, { Transparency = self.Value and 0.6 or 1 })
        w:_sync(track, "BackgroundColor3")
        if not silent then safe(options.Callback, self.Value) end
    end
    function el:Get() return self.Value end
    local hit = hitbox(frame)
    hover(w, frame, hit)
    hit.Activated:Connect(function() el:Set(not el.Value) end)
    return el
end

function Section:CreateSlider(options)
    local el, frame = self:_element(options, 52)
    local w = self.Window
    local min, max = options.Min or 0, options.Max or 100
    if max <= min then warn("[AmethystUI] slider Max must exceed Min"); max = min + 1 end
    local step = options.Step or 1
    self:_label(el, frame, 80)
    el._label.Size = UDim2.new(1, -100, 0, 32)
    local readout = w:_text({
        Position = UDim2.new(1, -92, 0, 0), Size = UDim2.fromOffset(80, 32),
        TextXAlignment = Enum.TextXAlignment.Right, Parent = frame,
    }, "Muted")
    local track = new("Frame", {
        Position = UDim2.fromOffset(14, 36), Size = UDim2.new(1, -28, 0, 6), Parent = frame,
    })
    w:_bind(track, "BackgroundColor3", "Raised")
    corner(track, 3)
    local fill = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Parent = track })
    corner(fill, 3)
    w:_gradient(fill)
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = Color3.new(1, 1, 1), Parent = track,
    })
    corner(knob, 6)
    w:_stroke(knob, "Accent", 0.4, 3)

    local function draw()
        local a = (el.Value - min) / (max - min)
        tween(fill, 0.1, { Size = UDim2.fromScale(a, 1) })
        tween(knob, 0.1, { Position = UDim2.fromScale(a, 0.5) })
        readout.Text = tostring(el.Value) .. (options.Suffix or "")
    end
    local function snap(v)
        v = min + math.floor((v - min) / step + 0.5) * step
        v = math.floor(v * 10000 + 0.5) / 10000
        return math.clamp(v, min, max)
    end
    el.Value = snap(tonumber(options.Default) or min)
    draw()
    function el:Set(value, silent)
        value = snap(tonumber(value) or self.Value)
        if value == self.Value then return end
        self.Value = value
        draw()
        if not silent then safe(options.Callback, value) end
    end
    function el:Get() return self.Value end

    local hit = hitbox(frame, 26)
    hit.Position = UDim2.fromOffset(0, 26)
    hit.InputBegan:Connect(function(input)
        if not isPress(input) or w._active then return end
        local page = self.Tab.Page
        page.ScrollingEnabled = false
        local function move(pos)
            local a = math.clamp((pos.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
            el:Set(min + a * (max - min))
        end
        move(input.Position)
        tween(knob, 0.2, { Size = UDim2.fromOffset(18, 18) }, Enum.EasingStyle.Back)
        w:_drag(input, move, function()
            page.ScrollingEnabled = true
            tween(knob, 0.2, { Size = UDim2.fromOffset(12, 12) })
        end)
    end)
    return el
end

-- Shared by Dropdown and MultiDropdown
function Section:_dropdown(options, multi)
    local el, frame = self:_element(options, 38)
    local w = self.Window
    local items = copy(options.Options or {})
    local selected = {}
    local open = false
    self:_label(el, frame, 140)
    el._label.Size = UDim2.new(0.5, -12, 0, 38)
    local current = w:_text({
        Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, -30, 0, 38),
        TextXAlignment = Enum.TextXAlignment.Right, Parent = frame,
    }, "Muted")
    local arrow = w:_text({
        Text = "▾", Position = UDim2.new(1, -24, 0, 11), Size = UDim2.fromOffset(16, 16),
        TextXAlignment = Enum.TextXAlignment.Center, Parent = frame,
    }, "Accent")
    local filter = new("TextBox", {
        Position = UDim2.fromOffset(8, 40), Size = UDim2.new(1, -16, 0, 28),
        PlaceholderText = "Search options", Text = "", Font = FONT, TextSize = 12,
        ClearTextOnFocus = false, Parent = frame,
    })
    w:_bind(filter, "BackgroundColor3", "Raised")
    w:_bind(filter, "TextColor3", "Text")
    w:_bind(filter, "PlaceholderColor3", "Muted")
    corner(filter, 6)
    local scroll = new("ScrollingFrame", {
        Position = UDim2.fromOffset(8, 72), BackgroundTransparency = 1,
        ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(), Parent = frame,
    })
    w:_bind(scroll, "ScrollBarImageColor3", "Accent")
    list(scroll, 3)
    local buttons = {}

    local function chosen()
        local out = {}
        for _, v in ipairs(items) do
            if selected[v] then table.insert(out, v) end
        end
        return out
    end
    local function value()
        if multi then return chosen() end
        return chosen()[1]
    end
    local function resize()
        local shown = 0
        for _, b in ipairs(buttons) do
            if b.button.Visible then shown = shown + 1 end
        end
        local h = math.min(150, shown * 31)
        scroll.Size = UDim2.new(1, -16, 0, h)
        tween(frame, 0.25, { Size = UDim2.new(1, 0, 0, open and (80 + h) or 38) })
        tween(arrow, 0.25, { Rotation = open and 180 or 0 })
    end
    local function draw()
        local names = {}
        for _, v in ipairs(chosen()) do table.insert(names, tostring(v)) end
        current.Text = #names > 0 and table.concat(names, ", ") or "None"
        for _, b in ipairs(buttons) do w:_sync(b.button, "BackgroundColor3", 0.15) end
        el.Value = value()
    end

    function el:Set(v, silent)
        selected = {}
        local wanted = type(v) == "table" and v or { v }
        for _, item in ipairs(wanted) do
            if table.find(items, item) then
                selected[item] = true
                if not multi then break end
            end
        end
        draw()
        if not silent then safe(options.Callback, self.Value) end
    end
    function el:Get() return self.Value end

    local function build()
        for _, b in ipairs(buttons) do b.button:Destroy() end
        buttons = {}
        for i, item in ipairs(items) do
            local b = new("TextButton", {
                Size = UDim2.new(1, -6, 0, 28), LayoutOrder = i, Text = tostring(item),
                Font = FONT, TextSize = 12, Parent = scroll,
            })
            w:_bind(b, "BackgroundColor3", function(t) return selected[item] and t.AccentDark or t.Raised end)
            w:_bind(b, "TextColor3", "Text")
            corner(b, 6)
            b.Activated:Connect(function()
                if multi then
                    selected[item] = not selected[item] or nil
                else
                    selected = { [item] = true }
                    open = false
                    resize()
                end
                draw()
                safe(options.Callback, el.Value)
            end)
            table.insert(buttons, { button = b, text = string.lower(tostring(item)) })
        end
    end

    function el:Refresh(newItems)
        items = copy(newItems or {})
        for v in pairs(selected) do
            if not table.find(items, v) then selected[v] = nil end
        end
        filter.Text = ""
        build()
        draw()
        resize()
    end

    filter:GetPropertyChangedSignal("Text"):Connect(function()
        local q = string.lower(filter.Text)
        for _, b in ipairs(buttons) do
            b.button.Visible = string.find(b.text, q, 1, true) ~= nil
        end
        resize()
    end)
    local hit = hitbox(frame)
    hit.Activated:Connect(function() open = not open; resize() end)

    build()
    el:Set(options.Default, true)
    return el
end

function Section:CreateDropdown(options) return self:_dropdown(options, false) end
function Section:CreateMultiDropdown(options) return self:_dropdown(options, true) end

function Section:CreateKeybind(options)
    local el, frame = self:_element(options, 38)
    local w = self.Window
    self:_label(el, frame, 100)
    el.Value = options.Default
    el.Callback = options.Callback
    local button = new("TextButton", {
        Position = UDim2.new(1, -102, 0, 7), Size = UDim2.fromOffset(90, 24),
        Font = MEDIUM, TextSize = 12, Parent = frame,
    })
    w:_bind(button, "BackgroundColor3", "Raised")
    w:_bind(button, "TextColor3", "Text")
    corner(button, 6)
    local function draw() button.Text = el.Value and el.Value.Name or "None" end
    draw()
    w._keybinds[el] = true
    local listener
    el._cleanup = function()
        w._keybinds[el] = nil
        if w._listening == listener then w._listening = nil end
    end
    function el:Set(key, silent)
        self.Value = key
        draw()
        if not silent then safe(options.Changed, key) end
    end
    function el:Get() return self.Value end
    button.Activated:Connect(function()
        if w._listening then return end
        button.Text = "Press a key"
        listener = function(key)
            w._listening = nil
            if key == Enum.KeyCode.Escape then
                draw()
            elseif key == Enum.KeyCode.Backspace then
                el:Set(nil)
            else
                el:Set(key)
            end
        end
        w._listening = listener
    end)
    return el
end

function Section:CreateTextbox(options)
    local el, frame = self:_element(options, 38)
    local w = self.Window
    self:_label(el, frame, 160)
    el._label.Size = UDim2.new(0.45, -12, 0, 38)
    local box = new("TextBox", {
        Position = UDim2.new(0.45, 0, 0, 6), Size = UDim2.new(0.55, -10, 0, 26),
        PlaceholderText = options.Placeholder or "Type here", Text = options.Default or "",
        Font = FONT, TextSize = 12, ClearTextOnFocus = false, ClipsDescendants = true, Parent = frame,
    })
    w:_bind(box, "BackgroundColor3", "Raised")
    w:_bind(box, "TextColor3", "Text")
    w:_bind(box, "PlaceholderColor3", "Muted")
    corner(box, 6)
    local stroke = w:_stroke(box, "Accent", 1)
    el.Value = box.Text
    box.Focused:Connect(function() tween(stroke, 0.2, { Transparency = 0.1 }) end)
    local function clean(text)
        if options.Numeric then text = tostring(tonumber(text) or "") end
        if options.MaxLength then text = string.sub(text, 1, options.MaxLength) end
        return text
    end
    function el:Set(text, silent)
        self.Value = clean(tostring(text))
        box.Text = self.Value
        if not silent then safe(options.Callback, self.Value) end
    end
    function el:Get() return self.Value end
    box.FocusLost:Connect(function(enter)
        tween(stroke, 0.2, { Transparency = 1 })
        el:Set(box.Text, true)
        safe(options.Callback, el.Value, enter)
    end)
    return el
end
Section.CreateInput = Section.CreateTextbox

-- Without a callback, filters every component in the same tab by name
function Section:CreateSearchBar(options)
    options = options or {}
    local el, frame = self:_element({ Name = options.Name or "" }, 34)
    local w = self.Window
    local box = new("TextBox", {
        Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0),
        BackgroundTransparency = 1, PlaceholderText = options.Placeholder or "Search this tab",
        Text = "", Font = FONT, TextSize = 13, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = frame,
    })
    w:_bind(box, "TextColor3", "Text")
    w:_bind(box, "PlaceholderColor3", "Muted")
    local tab = self.Tab
    local function apply(query)
        for _, other in ipairs(tab.Elements) do
            if other ~= el then
                other._match = string.find(string.lower(other.Name), query, 1, true) ~= nil
                other:_apply()
            end
        end
    end
    box:GetPropertyChangedSignal("Text"):Connect(function()
        if options.Callback then
            safe(options.Callback, box.Text)
        else
            apply(string.lower(box.Text))
        end
    end)
    el._cleanup = function()
        if not options.Callback then apply("") end
    end
    function el:Set(text) box.Text = text end
    function el:Get() return box.Text end
    return el
end

function Section:CreateColorPicker(options)
    local el, frame = self:_element(options, 38)
    local w = self.Window
    self:_label(el, frame, 60)
    el.Value = options.Default or w.Theme.Accent
    local h, s, v = el.Value:ToHSV()
    local open = false

    local swatch = new("Frame", {
        Position = UDim2.new(1, -48, 0, 9), Size = UDim2.fromOffset(36, 20), Parent = frame,
    })
    corner(swatch, 6)
    local square = new("TextButton", {
        Position = UDim2.fromOffset(12, 42), Size = UDim2.new(1, -24, 0, 100), Parent = frame,
    })
    corner(square, 6)
    local function layer(color, rotation, from, to)
        local f = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, Parent = square })
        corner(f, 6)
        new("UIGradient", { Rotation = rotation, Transparency = NumberSequence.new(from, to), Parent = f })
    end
    layer(Color3.new(1, 1, 1), 0, 0, 1)
    layer(Color3.new(0, 0, 0), 90, 1, 0)
    local function marker(parent)
        local m = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10),
            BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = parent,
        })
        corner(m, 5)
        new("UIStroke", { Color = Color3.new(0, 0, 0), Parent = m })
        return m
    end
    local point = marker(square)
    local hue = new("TextButton", {
        Position = UDim2.fromOffset(12, 150), Size = UDim2.new(1, -24, 0, 12),
        BackgroundColor3 = Color3.new(1, 1, 1), Parent = frame,
    })
    corner(hue, 6)
    local keys = {}
    for i = 0, 6 do
        table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
    end
    new("UIGradient", { Color = ColorSequence.new(keys), Parent = hue })
    local huePoint = marker(hue)
    local hex = new("TextBox", {
        Position = UDim2.fromOffset(12, 170), Size = UDim2.new(1, -24, 0, 26),
        Font = MEDIUM, TextSize = 12, ClearTextOnFocus = false, Parent = frame,
    })
    w:_bind(hex, "BackgroundColor3", "Raised")
    w:_bind(hex, "TextColor3", "Text")
    corner(hex, 6)

    local function draw()
        el.Value = Color3.fromHSV(h, s, v)
        swatch.BackgroundColor3 = el.Value
        square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        point.Position = UDim2.fromScale(s, 1 - v)
        huePoint.Position = UDim2.fromScale(h, 0.5)
        hex.Text = toHex(el.Value)
    end
    function el:Set(color, silent)
        h, s, v = color:ToHSV()
        draw()
        if not silent then safe(options.Callback, self.Value) end
    end
    function el:Get() return self.Value end

    local function draggable(target, update)
        target.InputBegan:Connect(function(input)
            if not isPress(input) or w._active then return end
            local page = self.Tab.Page
            page.ScrollingEnabled = false
            local function move(pos)
                local x = math.clamp((pos.X - target.AbsolutePosition.X) / math.max(1, target.AbsoluteSize.X), 0, 1)
                local y = math.clamp((pos.Y - target.AbsolutePosition.Y) / math.max(1, target.AbsoluteSize.Y), 0, 1)
                update(x, y)
                draw()
                safe(options.Callback, el.Value)
            end
            move(input.Position)
            w:_drag(input, move, function() page.ScrollingEnabled = true end)
        end)
    end
    draggable(square, function(x, y) s, v = x, 1 - y end)
    draggable(hue, function(x) h = x end)
    hex.FocusLost:Connect(function()
        local color = fromHex(hex.Text)
        if color then el:Set(color) else draw() end
    end)
    local hit = hitbox(frame)
    hit.Activated:Connect(function()
        open = not open
        tween(frame, 0.25, { Size = UDim2.new(1, 0, 0, open and 206 or 38) })
    end)
    draw()
    return el
end

function Section:CreateProgressBar(options)
    local el, frame = self:_element(options, 48)
    local w = self.Window
    local max = math.max(options.Max or 100, 0.0001)
    self:_label(el, frame, 60)
    el._label.Size = UDim2.new(1, -80, 0, 30)
    local percent = w:_text({
        Position = UDim2.new(1, -62, 0, 0), Size = UDim2.fromOffset(50, 30),
        TextXAlignment = Enum.TextXAlignment.Right, Parent = frame,
    }, "Muted")
    local track = new("Frame", {
        Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -24, 0, 8), Parent = frame,
    })
    w:_bind(track, "BackgroundColor3", "Raised")
    corner(track, 4)
    local fill = new("Frame", {
        Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track,
    })
    corner(fill, 4)
    w:_gradient(fill)
    function el:Set(value)
        self.Value = math.clamp(tonumber(value) or 0, 0, max)
        local a = self.Value / max
        tween(fill, 0.4, { Size = UDim2.fromScale(a, 1) })
        percent.Text = math.floor(a * 100 + 0.5) .. "%"
    end
    function el:Get() return self.Value end
    el:Set(options.Default or 0)
    return el
end

----------------------------------------------------------------------
-- Configuration
----------------------------------------------------------------------
local memory = {}
-- Replace with your own storage (for example a RemoteFunction backed by DataStore)
Library.Storage = {
    Save = function(name, data) memory[name] = data end,
    Load = function(name) return memory[name] end,
}

function Window:ExportConfig()
    local data = {}
    for flag, el in pairs(self.Flags) do
        local value = el.Value
        local kind = typeof(value)
        if kind == "Color3" then
            data[flag] = { type = "Color3", value = toHex(value) }
        elseif kind == "EnumItem" then
            data[flag] = { type = "KeyCode", value = value.Name }
        elseif value ~= nil then
            data[flag] = { type = "raw", value = value }
        end
    end
    return HttpService:JSONEncode(data)
end

function Window:ImportConfig(json)
    local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
    if not ok or type(data) ~= "table" then return false, "invalid config" end
    for flag, entry in pairs(data) do
        local el = self.Flags[flag]
        if el and el.Set and type(entry) == "table" then
            local good, err = pcall(function()
                local value = entry.value
                if entry.type == "Color3" then value = fromHex(value)
                elseif entry.type == "KeyCode" then value = Enum.KeyCode[value] end
                el:Set(value)
            end)
            if not good then warn("[AmethystUI] could not load " .. flag .. ": " .. tostring(err)) end
        end
    end
    return true
end

function Window:SaveConfig(name)
    local ok, err = pcall(Library.Storage.Save, name or "default", self:ExportConfig())
    return ok, err
end

function Window:LoadConfig(name)
    local ok, json = pcall(Library.Storage.Load, name or "default")
    if not ok then return false, json end
    if not json then return false, "no saved config" end
    return self:ImportConfig(json)
end

return Library
