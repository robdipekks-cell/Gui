--[[
    ███╗   ██╗███████╗██╗  ██╗██╗   ██╗███████╗    ██╗     ██╗██████╗
    ████╗  ██║██╔════╝╚██╗██╔╝██║   ██║██╔════╝    ██║     ██║██╔══██╗
    ██╔██╗ ██║█████╗   ╚███╔╝ ██║   ██║███████╗    ██║     ██║██████╔╝
    ██║╚██╗██║██╔══╝   ██╔██╗ ██║   ██║╚════██║    ██║     ██║██╔══██╗
    ██║ ╚████║███████╗██╔╝ ██╗╚██████╔╝███████║    ███████╗██║██████╔╝
    ╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝    ╚══════╝╚═╝╚═════╝
    
    NexusLib  ·  Modern Roblox UI Library  ·  v1.0
    
    ── USAGE ──────────────────────────────────────────────────────────
    
    local NexusLib = loadstring(game:HttpGet("YOUR_RAW_URL"))()
    
    local Window = NexusLib:CreateWindow({
        Title    = "My Script",
        SubTitle = "by me",
        Accent   = Color3.fromRGB(100, 160, 255),   -- optional
        Size     = Vector2.new(520, 400),             -- optional
    })
    
    local Tab = Window:AddTab("Main", "rbxassetid://...")  -- icon optional
    
    Tab:AddSection("General")
    Tab:AddButton({ Text="Click Me", Desc="Does something", Callback=function() end })
    Tab:AddToggle({ Text="Enable", Desc="Turns on/off", Default=false, Callback=function(v) end })
    Tab:AddSlider({ Text="Speed", Desc="Walk speed", Min=0, Max=100, Default=16, Callback=function(v) end })
    Tab:AddTextbox({ Text="Name", Desc="Enter text", Placeholder="Type here...", Callback=function(v) end })
    Tab:AddDropdown({ Text="Mode", Desc="Select one", Options={"A","B","C"}, Default="A", Callback=function(v) end })
    Tab:AddColorPicker({ Text="Color", Default=Color3.new(1,1,0), Callback=function(v) end })
    Tab:AddKeybind({ Text="Hotkey", Default=Enum.KeyCode.F, Callback=function() end })
    Tab:AddLabel("This is a label")
    Tab:AddDivider()
    
    ────────────────────────────────────────────────────────────────────
]]

local NexusLib   = {}
NexusLib.__index = NexusLib

-- ═══════════════════════════════════════════
-- SERVICES
-- ═══════════════════════════════════════════
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Players          = game:GetService("Players")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ═══════════════════════════════════════════
-- THEME
-- ═══════════════════════════════════════════
local Theme = {
    BG          = Color3.fromRGB(8,   8,  13),
    Surface     = Color3.fromRGB(14,  14, 22),
    Card        = Color3.fromRGB(20,  20, 30),
    Element     = Color3.fromRGB(26,  26, 40),
    ElementHov  = Color3.fromRGB(32,  32, 50),
    Stroke      = Color3.fromRGB(42,  42, 62),
    StrokeLight = Color3.fromRGB(55,  55, 80),
    Accent      = Color3.fromRGB(100, 160, 255),
    AccentDark  = Color3.fromRGB(60,  110, 200),
    Text        = Color3.fromRGB(225, 225, 240),
    TextSub     = Color3.fromRGB(130, 130, 165),
    TextMuted   = Color3.fromRGB(65,  65,  95),
    Red         = Color3.fromRGB(220,  70,  70),
    Green       = Color3.fromRGB( 70, 200, 110),
}

-- ═══════════════════════════════════════════
-- UTILITIES
-- ═══════════════════════════════════════════
local function tw(obj, props, t, style)
    TweenService:Create(
        obj,
        TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        props
    ):Play()
end

local function mkCorner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = parent
    return c
end

local function mkStroke(parent, color, thick)
    local s = Instance.new("UIStroke")
    s.Color     = color or Theme.Stroke
    s.Thickness = thick or 1
    s.Parent    = parent
    return s
end

local function mkPad(parent, l, r, t, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft   = UDim.new(0, l or 0)
    p.PaddingRight  = UDim.new(0, r or 0)
    p.PaddingTop    = UDim.new(0, t or 0)
    p.PaddingBottom = UDim.new(0, b or 0)
    p.Parent        = parent
end

local function mkListLayout(parent, padding, axis)
    local l = Instance.new("UIListLayout")
    l.Padding           = UDim.new(0, padding or 0)
    l.SortOrder         = Enum.SortOrder.LayoutOrder
    l.FillDirection     = axis or Enum.FillDirection.Vertical
    l.HorizontalAlignment = Enum.HorizontalAlignment.Left
    l.Parent            = parent
    return l
end

local function newLabel(props)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font       = props.Font       or Enum.Font.Gotham
    l.TextSize   = props.TextSize   or 13
    l.TextColor3 = props.TextColor3 or Theme.Text
    l.Text       = props.Text       or ""
    l.TextXAlignment = props.XAlign or Enum.TextXAlignment.Left
    l.TextYAlignment = props.YAlign or Enum.TextYAlignment.Center
    l.Size       = props.Size       or UDim2.new(1, 0, 0, 20)
    l.Position   = props.Position   or UDim2.new(0, 0, 0, 0)
    l.RichText   = true
    l.Parent     = props.Parent
    return l
end

-- ═══════════════════════════════════════════
-- DRAG UTILITY
-- ═══════════════════════════════════════════
local function makeDraggable(handle, target)
    local dragging, dragStart, startPos = false, nil, nil
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = inp.Position
            startPos  = target.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement
        or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ═══════════════════════════════════════════
-- NOTIFICATION SYSTEM
-- ═══════════════════════════════════════════
local notifHolder = nil

local function setupNotifHolder()
    local h = Instance.new("Frame")
    h.Name             = "NexusNotifs"
    h.Size             = UDim2.new(0, 280, 1, 0)
    h.Position         = UDim2.new(1, -295, 0, 0)
    h.BackgroundTransparency = 1
    h.BorderSizePixel  = 0
    h.Parent           = playerGui:FindFirstChild("NexusLibGui") or playerGui
    mkListLayout(h, 8)
    local lp = Instance.new("UIPadding")
    lp.PaddingTop = UDim.new(0, 16)
    lp.Parent     = h
    notifHolder = h
end

function NexusLib:Notify(opts)
    opts = opts or {}
    if not notifHolder then setupNotifHolder() end

    local n = Instance.new("Frame")
    n.Size             = UDim2.new(1, 0, 0, 68)
    n.BackgroundColor3 = Theme.Card
    n.BorderSizePixel  = 0
    n.Position         = UDim2.new(1, 20, 0, 0)
    n.Parent           = notifHolder
    mkCorner(n, 10)
    mkStroke(n, Theme.Stroke, 1)

    local accent = Instance.new("Frame")
    accent.Size             = UDim2.new(0, 3, 1, -16)
    accent.Position         = UDim2.new(0, 0, 0, 8)
    accent.BackgroundColor3 = opts.Color or Theme.Accent
    accent.BorderSizePixel  = 0
    accent.Parent           = n
    mkCorner(accent, 4)

    newLabel({ Text=opts.Title or "Notification", Font=Enum.Font.GothamBold,
               TextSize=13, TextColor3=Theme.Text,
               Size=UDim2.new(1,-20,0,18), Position=UDim2.new(0,16,0,10), Parent=n })

    newLabel({ Text=opts.Content or "", Font=Enum.Font.Gotham,
               TextSize=11, TextColor3=Theme.TextSub,
               Size=UDim2.new(1,-20,0,32), Position=UDim2.new(0,16,0,28),
               YAlign=Enum.TextYAlignment.Top, Parent=n })

    tw(n, { Position = UDim2.new(0, 0, 0, 0) }, 0.35)
    task.delay(opts.Duration or 3.5, function()
        tw(n, { Position = UDim2.new(1, 20, 0, 0) }, 0.3)
        task.delay(0.35, function() n:Destroy() end)
    end)
end

-- ═══════════════════════════════════════════
-- CREATE WINDOW
-- ═══════════════════════════════════════════
function NexusLib:CreateWindow(opts)
    opts = opts or {}
    local accent   = opts.Accent or Theme.Accent
    Theme.Accent   = accent
    Theme.AccentDark = Color3.new(accent.R * 0.6, accent.G * 0.6, accent.B * 0.6)

    local W = opts.Size and opts.Size.X or 530
    local H = opts.Size and opts.Size.Y or 420

    -- ScreenGui
    local sg = Instance.new("ScreenGui")
    sg.Name           = "NexusLibGui"
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.ResetOnSpawn   = false
    sg.IgnoreGuiInset = true
    sg.Parent         = playerGui
    if notifHolder then notifHolder.Parent = sg end

    -- Window frame
    local win = Instance.new("Frame")
    win.Name             = "Window"
    win.Size             = UDim2.new(0, W, 0, H)
    win.Position         = UDim2.new(0.5, -(W/2), 0.5, -(H/2))
    win.BackgroundColor3 = Theme.BG
    win.BorderSizePixel  = 0
    win.ClipsDescendants = true
    win.Parent           = sg
    mkCorner(win, 14)
    mkStroke(win, Theme.Stroke, 1.2)

    -- slide-in
    win.Position = UDim2.new(0.5, -(W/2), 0.5, -(H/2) + 30)
    win.BackgroundTransparency = 1
    tw(win, { Position = UDim2.new(0.5, -(W/2), 0.5, -(H/2)),
              BackgroundTransparency = 0 }, 0.5)

    -- accent stripe top
    local topStripe = Instance.new("Frame")
    topStripe.Size             = UDim2.new(1, 0, 0, 2)
    topStripe.BackgroundColor3 = accent
    topStripe.BorderSizePixel  = 0
    topStripe.ZIndex           = 5
    topStripe.Parent           = win
    mkCorner(topStripe, 14)

    -- ── TITLEBAR ─────────────────────────────
    local titleBar = Instance.new("Frame")
    titleBar.Size             = UDim2.new(1, 0, 0, 46)
    titleBar.BackgroundColor3 = Theme.Surface
    titleBar.BorderSizePixel  = 0
    titleBar.ZIndex           = 3
    titleBar.Parent           = win
    makeDraggable(titleBar, win)

    local tbIcon = Instance.new("ImageLabel")
    tbIcon.Size             = UDim2.new(0, 22, 0, 22)
    tbIcon.Position         = UDim2.new(0, 12, 0.5, -11)
    tbIcon.BackgroundTransparency = 1
    tbIcon.Image            = opts.Icon or "rbxassetid://7072725342"
    tbIcon.ImageColor3      = accent
    tbIcon.ScaleType        = Enum.ScaleType.Fit
    tbIcon.ZIndex           = 4
    tbIcon.Parent           = titleBar

    newLabel({ Text = opts.Title or "NexusLib", Font = Enum.Font.GothamBold,
               TextSize = 13, TextColor3 = Theme.Text,
               Size = UDim2.new(0, 200, 1, 0), Position = UDim2.new(0, 42, 0, 0),
               Parent = titleBar }):SetAttribute("ZIndex", 4)

    if opts.SubTitle then
        newLabel({ Text = opts.SubTitle, Font = Enum.Font.Gotham,
                   TextSize = 11, TextColor3 = Theme.TextMuted,
                   XAlign = Enum.TextXAlignment.Right,
                   Size = UDim2.new(0, 200, 1, 0),
                   Position = UDim2.new(1, -250, 0, 0), Parent = titleBar })
    end

    -- close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size             = UDim2.new(0, 26, 0, 26)
    closeBtn.Position         = UDim2.new(1, -36, 0.5, -13)
    closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    closeBtn.BorderSizePixel  = 0
    closeBtn.Text             = "×"
    closeBtn.Font             = Enum.Font.GothamBold
    closeBtn.TextSize         = 16
    closeBtn.TextColor3       = Color3.new(1,1,1)
    closeBtn.ZIndex           = 5
    closeBtn.Parent           = titleBar
    mkCorner(closeBtn, 6)
    closeBtn.MouseButton1Click:Connect(function()
        tw(win, { Size = UDim2.new(0, W, 0, 0), BackgroundTransparency = 1 }, 0.25)
        task.delay(0.3, function() sg:Destroy() end)
    end)

    -- minimise button
    local minBtn = Instance.new("TextButton")
    minBtn.Size             = UDim2.new(0, 26, 0, 26)
    minBtn.Position         = UDim2.new(1, -66, 0.5, -13)
    minBtn.BackgroundColor3 = Theme.Element
    minBtn.BorderSizePixel  = 0
    minBtn.Text             = "−"
    minBtn.Font             = Enum.Font.GothamBold
    minBtn.TextSize         = 18
    minBtn.TextColor3       = Theme.TextSub
    minBtn.ZIndex           = 5
    minBtn.Parent           = titleBar
    mkCorner(minBtn, 6)

    local minimised = false
    minBtn.MouseButton1Click:Connect(function()
        minimised = not minimised
        if minimised then
            tw(win, { Size = UDim2.new(0, W, 0, 46) }, 0.3)
            minBtn.Text = "+"
        else
            tw(win, { Size = UDim2.new(0, W, 0, H) }, 0.3)
            minBtn.Text = "−"
        end
    end)

    -- ── LEFT SIDEBAR (tabs) ───────────────────
    local SIDEBAR_W = 130

    local sidebar = Instance.new("Frame")
    sidebar.Size             = UDim2.new(0, SIDEBAR_W, 1, -46)
    sidebar.Position         = UDim2.new(0, 0, 0, 46)
    sidebar.BackgroundColor3 = Theme.Surface
    sidebar.BorderSizePixel  = 0
    sidebar.Parent           = win

    local sideStroke = Instance.new("Frame")
    sideStroke.Size             = UDim2.new(0, 1, 1, 0)
    sideStroke.Position         = UDim2.new(1, 0, 0, 0)
    sideStroke.BackgroundColor3 = Theme.Stroke
    sideStroke.BorderSizePixel  = 0
    sideStroke.Parent           = sidebar

    local tabList = Instance.new("ScrollingFrame")
    tabList.Size                  = UDim2.new(1, 0, 1, -8)
    tabList.Position              = UDim2.new(0, 0, 0, 8)
    tabList.BackgroundTransparency = 1
    tabList.BorderSizePixel       = 0
    tabList.ScrollBarThickness    = 2
    tabList.ScrollBarImageColor3  = Theme.Stroke
    tabList.CanvasSize            = UDim2.new(0, 0, 0, 0)
    tabList.AutomaticCanvasSize   = Enum.AutomaticSize.Y
    tabList.Parent                = sidebar
    mkListLayout(tabList, 2)
    mkPad(tabList, 6, 6, 4, 4)

    -- ── RIGHT CONTENT AREA ────────────────────
    local contentArea = Instance.new("Frame")
    contentArea.Size             = UDim2.new(1, -SIDEBAR_W, 1, -46)
    contentArea.Position         = UDim2.new(0, SIDEBAR_W, 0, 46)
    contentArea.BackgroundTransparency = 1
    contentArea.ClipsDescendants = true
    contentArea.Parent           = win

    -- ═══════════════════════════════════════════
    -- WINDOW OBJECT
    -- ═══════════════════════════════════════════
    local Window = { _tabs = {}, _tabBtns = {}, _activeTab = nil }

    local function switchTab(tab, btn)
        -- hide all
        for _, t in pairs(Window._tabs) do
            t._frame.Visible = false
        end
        for _, b in pairs(Window._tabBtns) do
            tw(b._bar,  { BackgroundTransparency = 1 }, 0.2)
            tw(b._icon, { ImageColor3 = Theme.TextMuted }, 0.2)
            tw(b._lbl,  { TextColor3 = Theme.TextMuted }, 0.2)
            tw(b._bg,   { BackgroundTransparency = 1 }, 0.2)
        end
        -- show selected
        tab._frame.Visible = true
        tw(btn._bar,  { BackgroundTransparency = 0 }, 0.2)
        tw(btn._icon, { ImageColor3 = Theme.Accent }, 0.2)
        tw(btn._lbl,  { TextColor3 = Theme.Text }, 0.2)
        tw(btn._bg,   { BackgroundTransparency = 0.85 }, 0.2)
        Window._activeTab = tab
    end

    -- ── AddTab ────────────────────────────────
    function Window:AddTab(name, iconId)
        -- Tab button in sidebar
        local tabBtn = Instance.new("TextButton")
        tabBtn.Size             = UDim2.new(1, 0, 0, 34)
        tabBtn.BackgroundTransparency = 1
        tabBtn.BorderSizePixel  = 0
        tabBtn.Text             = ""
        tabBtn.Parent           = tabList

        -- hover bg
        local btnBg = Instance.new("Frame")
        btnBg.Size             = UDim2.new(1, 0, 1, 0)
        btnBg.BackgroundColor3 = Theme.Element
        btnBg.BackgroundTransparency = 1
        btnBg.BorderSizePixel  = 0
        btnBg.ZIndex           = 0
        btnBg.Parent           = tabBtn
        mkCorner(btnBg, 7)

        -- left accent bar
        local accentBar = Instance.new("Frame")
        accentBar.Size             = UDim2.new(0, 3, 0.6, 0)
        accentBar.Position         = UDim2.new(0, 0, 0.2, 0)
        accentBar.BackgroundColor3 = Theme.Accent
        accentBar.BackgroundTransparency = 1
        accentBar.BorderSizePixel  = 0
        accentBar.Parent           = tabBtn
        mkCorner(accentBar, 4)

        -- icon
        local ico = Instance.new("ImageLabel")
        ico.Size             = UDim2.new(0, 14, 0, 14)
        ico.Position         = UDim2.new(0, 10, 0.5, -7)
        ico.BackgroundTransparency = 1
        ico.Image            = iconId or "rbxassetid://3926305904"
        ico.ImageColor3      = Theme.TextMuted
        ico.ScaleType        = Enum.ScaleType.Fit
        ico.Parent           = tabBtn

        -- label
        local lbl = Instance.new("TextLabel")
        lbl.Size              = UDim2.new(1, -30, 1, 0)
        lbl.Position          = UDim2.new(0, 28, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text              = name
        lbl.Font              = Enum.Font.Gotham
        lbl.TextSize          = 12
        lbl.TextColor3        = Theme.TextMuted
        lbl.TextXAlignment    = Enum.TextXAlignment.Left
        lbl.Parent            = tabBtn

        -- Content scroll frame
        local contentFrame = Instance.new("ScrollingFrame")
        contentFrame.Name                  = "Tab_" .. name
        contentFrame.Size                  = UDim2.new(1, 0, 1, 0)
        contentFrame.BackgroundTransparency = 1
        contentFrame.BorderSizePixel       = 0
        contentFrame.ScrollBarThickness    = 2
        contentFrame.ScrollBarImageColor3  = Theme.Stroke
        contentFrame.CanvasSize            = UDim2.new(0, 0, 0, 0)
        contentFrame.AutomaticCanvasSize   = Enum.AutomaticSize.Y
        contentFrame.Visible               = false
        contentFrame.Parent                = contentArea
        mkListLayout(contentFrame, 5)
        mkPad(contentFrame, 10, 10, 10, 14)

        local btnRef = { _bar = accentBar, _icon = ico, _lbl = lbl, _bg = btnBg }
        local Tab    = { _frame = contentFrame, _lo = 0 }

        tabBtn.MouseEnter:Connect(function()
            if Window._activeTab ~= Tab then
                tw(btnBg, { BackgroundTransparency = 0.9 }, 0.15)
            end
        end)
        tabBtn.MouseLeave:Connect(function()
            if Window._activeTab ~= Tab then
                tw(btnBg, { BackgroundTransparency = 1 }, 0.15)
            end
        end)
        tabBtn.MouseButton1Click:Connect(function()
            switchTab(Tab, btnRef)
        end)

        table.insert(self._tabs,    Tab)
        table.insert(self._tabBtns, btnRef)

        -- auto-select first tab
        if #self._tabs == 1 then
            switchTab(Tab, btnRef)
        end

        local function nextLO() Tab._lo += 1; return Tab._lo end

        -- ═══════════════════════════
        -- ELEMENT BASE CARD
        -- ═══════════════════════════
        local function mkBase(h)
            local f = Instance.new("Frame")
            f.Size             = UDim2.new(1, 0, 0, h)
            f.BackgroundColor3 = Theme.Card
            f.BorderSizePixel  = 0
            f.LayoutOrder      = nextLO()
            f.Parent           = contentFrame
            mkCorner(f, 8)
            return f
        end

        -- ── SECTION ───────────────────────────
        function Tab:AddSection(text)
            local row = Instance.new("Frame")
            row.Size              = UDim2.new(1, 0, 0, 24)
            row.BackgroundTransparency = 1
            row.LayoutOrder       = nextLO()
            row.Parent            = contentFrame

            local line = Instance.new("Frame")
            line.Size             = UDim2.new(1, 0, 0, 1)
            line.Position         = UDim2.new(0, 0, 0.5, 0)
            line.BackgroundColor3 = Theme.Stroke
            line.BorderSizePixel  = 0
            line.Parent           = row

            local bg = Instance.new("Frame")
            bg.Size             = UDim2.new(0, #text * 7 + 16, 1, 0)
            bg.Position         = UDim2.new(0, 10, 0, 0)
            bg.BackgroundColor3 = Theme.BG
            bg.BorderSizePixel  = 0
            bg.Parent           = row

            newLabel({ Text = text:upper(), Font = Enum.Font.GothamBold,
                       TextSize = 9, TextColor3 = Theme.TextMuted,
                       XAlign = Enum.TextXAlignment.Center,
                       Size = UDim2.new(1, 0, 1, 0), Parent = bg })
        end

        -- ── LABEL ─────────────────────────────
        function Tab:AddLabel(text)
            local f = Instance.new("Frame")
            f.Size             = UDim2.new(1, 0, 0, 32)
            f.BackgroundColor3 = Theme.Card
            f.BorderSizePixel  = 0
            f.LayoutOrder      = nextLO()
            f.Parent           = contentFrame
            mkCorner(f, 8)
            mkPad(f, 12, 12, 0, 0)
            newLabel({ Text = text, Font = Enum.Font.Gotham, TextSize = 12,
                       TextColor3 = Theme.TextSub, Size = UDim2.new(1,0,1,0),
                       Parent = f })
            local ref = { _lbl = f:FindFirstChildWhichIsA("TextLabel") }
            function ref:Set(t) self._lbl.Text = t end
            return ref
        end

        -- ── DIVIDER ───────────────────────────
        function Tab:AddDivider()
            local f = Instance.new("Frame")
            f.Size             = UDim2.new(1, 0, 0, 1)
            f.BackgroundColor3 = Theme.Stroke
            f.BorderSizePixel  = 0
            f.LayoutOrder      = nextLO()
            f.Parent           = contentFrame
        end

        -- ── BUTTON ────────────────────────────
        function Tab:AddButton(opts)
            opts = opts or {}
            local base = mkBase(opts.Desc and 52 or 40)

            local ico = Instance.new("ImageLabel")
            ico.Size             = UDim2.new(0, 16, 0, 16)
            ico.Position         = UDim2.new(0, 12, 0.5, -8)
            ico.BackgroundTransparency = 1
            ico.Image            = opts.Icon or "rbxassetid://3926305904"
            ico.ImageColor3      = Theme.Accent
            ico.ScaleType        = Enum.ScaleType.Fit
            ico.Parent           = base

            newLabel({ Text = opts.Text or "Button", Font = Enum.Font.GothamBold,
                       TextSize = 12, TextColor3 = Theme.Text,
                       Size = UDim2.new(1,-90,0,18), Position = UDim2.new(0,36,0,opts.Desc and 8 or 11),
                       Parent = base })

            if opts.Desc then
                newLabel({ Text = opts.Desc, Font = Enum.Font.Gotham,
                           TextSize = 10, TextColor3 = Theme.TextMuted,
                           Size = UDim2.new(1,-90,0,14), Position = UDim2.new(0,36,0,28),
                           Parent = base })
            end

            local execBtn = Instance.new("TextButton")
            execBtn.Size             = UDim2.new(0, 70, 0, 28)
            execBtn.Position         = UDim2.new(1, -78, 0.5, -14)
            execBtn.BackgroundColor3 = Theme.Accent
            execBtn.BorderSizePixel  = 0
            execBtn.Text             = opts.BtnText or "Run"
            execBtn.Font             = Enum.Font.GothamBold
            execBtn.TextSize         = 11
            execBtn.TextColor3       = Color3.new(1,1,1)
            execBtn.Parent           = base
            mkCorner(execBtn, 7)

            execBtn.MouseEnter:Connect(function() tw(execBtn,{BackgroundColor3=Theme.AccentDark},0.15) end)
            execBtn.MouseLeave:Connect(function() tw(execBtn,{BackgroundColor3=Theme.Accent},0.15) end)
            execBtn.MouseButton1Click:Connect(function()
                tw(execBtn,{BackgroundColor3=Theme.AccentDark},0.08)
                task.delay(0.12,function() tw(execBtn,{BackgroundColor3=Theme.Accent},0.15) end)
                if opts.Callback then task.spawn(opts.Callback) end
            end)

            -- full-card hover
            local hit = Instance.new("TextButton")
            hit.Size              = UDim2.new(1,-86,1,0)
            hit.BackgroundTransparency = 1
            hit.Text              = ""
            hit.Parent            = base
            hit.MouseEnter:Connect(function() tw(base,{BackgroundColor3=Theme.Element},0.15) end)
            hit.MouseLeave:Connect(function() tw(base,{BackgroundColor3=Theme.Card},0.15) end)
            hit.MouseButton1Click:Connect(function()
                if opts.Callback then task.spawn(opts.Callback) end
            end)

            return base
        end

        -- ── TOGGLE ────────────────────────────
        function Tab:AddToggle(opts)
            opts = opts or {}
            local state = opts.Default or false
            local base  = mkBase(opts.Desc and 52 or 40)

            local ico = Instance.new("ImageLabel")
            ico.Size             = UDim2.new(0, 16, 0, 16)
            ico.Position         = UDim2.new(0, 12, 0.5, -8)
            ico.BackgroundTransparency = 1
            ico.Image            = opts.Icon or "rbxassetid://7072725342"
            ico.ImageColor3      = Theme.Accent
            ico.ScaleType        = Enum.ScaleType.Fit
            ico.Parent           = base

            newLabel({ Text = opts.Text or "Toggle", Font = Enum.Font.GothamBold,
                       TextSize = 12, TextColor3 = Theme.Text,
                       Size = UDim2.new(1,-80,0,18), Position = UDim2.new(0,36,0,opts.Desc and 8 or 11),
                       Parent = base })

            if opts.Desc then
                newLabel({ Text = opts.Desc, Font = Enum.Font.Gotham,
                           TextSize = 10, TextColor3 = Theme.TextMuted,
                           Size = UDim2.new(1,-80,0,14), Position = UDim2.new(0,36,0,28),
                           Parent = base })
            end

            local pill = Instance.new("Frame")
            pill.Size             = UDim2.new(0, 42, 0, 24)
            pill.Position         = UDim2.new(1,-52, 0.5,-12)
            pill.BackgroundColor3 = state and Theme.Accent or Theme.Element
            pill.BorderSizePixel  = 0
            pill.Parent           = base
            mkCorner(pill, 999)

            local knob = Instance.new("Frame")
            knob.Size             = UDim2.new(0, 18, 0, 18)
            knob.Position         = state and UDim2.new(0,21,0.5,-9) or UDim2.new(0,3,0.5,-9)
            knob.BackgroundColor3 = state and Color3.new(1,1,1) or Theme.TextMuted
            knob.BorderSizePixel  = 0
            knob.Parent           = pill
            mkCorner(knob, 999)

            local function applyState()
                if state then
                    tw(pill,  {BackgroundColor3 = Theme.Accent}, 0.22)
                    tw(knob,  {Position = UDim2.new(0,21,0.5,-9), BackgroundColor3 = Color3.new(1,1,1)}, 0.22)
                else
                    tw(pill,  {BackgroundColor3 = Theme.Element}, 0.22)
                    tw(knob,  {Position = UDim2.new(0,3,0.5,-9),  BackgroundColor3 = Theme.TextMuted}, 0.22)
                end
            end

            local hit = Instance.new("TextButton")
            hit.Size              = UDim2.new(1,0,1,0)
            hit.BackgroundTransparency = 1
            hit.Text              = ""
            hit.Parent            = base
            hit.MouseEnter:Connect(function() tw(base,{BackgroundColor3=Theme.Element},0.15) end)
            hit.MouseLeave:Connect(function() tw(base,{BackgroundColor3=Theme.Card},0.15) end)
            hit.MouseButton1Click:Connect(function()
                state = not state
                applyState()
                if opts.Callback then task.spawn(opts.Callback, state) end
            end)

            local ref = { _state = state }
            function ref:Set(v)
                state = v
                self._state = v
                applyState()
                if opts.Callback then task.spawn(opts.Callback, state) end
            end
            function ref:Get() return state end
            return ref
        end

        -- ── SLIDER ────────────────────────────
        function Tab:AddSlider(opts)
            opts = opts or {}
            local min  = opts.Min     or 0
            local max  = opts.Max     or 100
            local val  = opts.Default or min
            local step = opts.Step    or 1

            local base = mkBase(opts.Desc and 62 or 54)

            local ico = Instance.new("ImageLabel")
            ico.Size             = UDim2.new(0, 16, 0, 16)
            ico.Position         = UDim2.new(0, 12, 0, 10)
            ico.BackgroundTransparency = 1
            ico.Image            = opts.Icon or "rbxassetid://4483345998"
            ico.ImageColor3      = Theme.Accent
            ico.ScaleType        = Enum.ScaleType.Fit
            ico.Parent           = base

            newLabel({ Text = opts.Text or "Slider", Font = Enum.Font.GothamBold,
                       TextSize = 12, TextColor3 = Theme.Text,
                       Size = UDim2.new(1,-90,0,16), Position = UDim2.new(0,36,0,opts.Desc and 6 or 4),
                       Parent = base })

            if opts.Desc then
                newLabel({ Text = opts.Desc, Font = Enum.Font.Gotham,
                           TextSize = 10, TextColor3 = Theme.TextMuted,
                           Size = UDim2.new(1,-90,0,12), Position = UDim2.new(0,36,0,22),
                           Parent = base })
            end

            local valLbl = newLabel({ Text = tostring(val), Font = Enum.Font.GothamBold,
                                      TextSize = 11, TextColor3 = Theme.Accent,
                                      XAlign = Enum.TextXAlignment.Right,
                                      Size = UDim2.new(0,52,0,16), Position = UDim2.new(1,-60,0,opts.Desc and 6 or 4),
                                      Parent = base })

            local trackBg = Instance.new("Frame")
            trackBg.Size             = UDim2.new(1,-24,0,5)
            trackBg.Position         = UDim2.new(0,12,1,-14)
            trackBg.BackgroundColor3 = Theme.Element
            trackBg.BorderSizePixel  = 0
            trackBg.Parent           = base
            mkCorner(trackBg, 999)

            local trackFill = Instance.new("Frame")
            local pct = (val - min)/(max - min)
            trackFill.Size             = UDim2.new(pct, 0, 1, 0)
            trackFill.BackgroundColor3 = Theme.Accent
            trackFill.BorderSizePixel  = 0
            trackFill.Parent           = trackBg
            mkCorner(trackFill, 999)

            local thumb = Instance.new("Frame")
            thumb.Size             = UDim2.new(0, 14, 0, 14)
            thumb.Position         = UDim2.new(pct, -7, 0.5, -7)
            thumb.BackgroundColor3 = Color3.new(1,1,1)
            thumb.BorderSizePixel  = 0
            thumb.Parent           = trackBg
            mkCorner(thumb, 999)
            mkStroke(thumb, Theme.Accent, 2)

            local draggingSlider = false
            local function updateSlider(x)
                local abs   = trackBg.AbsolutePosition.X
                local width = trackBg.AbsoluteSize.X
                local t     = math.clamp((x - abs) / width, 0, 1)
                local raw   = min + t * (max - min)
                -- snap to step
                local snapped = math.round(raw / step) * step
                snapped = math.clamp(snapped, min, max)
                val = snapped
                local fp = (snapped - min) / (max - min)
                trackFill.Size     = UDim2.new(fp, 0, 1, 0)
                thumb.Position     = UDim2.new(fp, -7, 0.5, -7)
                valLbl.Text        = tostring(snapped)
                if opts.Callback then task.spawn(opts.Callback, snapped) end
            end

            local hitSlider = Instance.new("TextButton")
            hitSlider.Size              = UDim2.new(1,0,1,0)
            hitSlider.BackgroundTransparency = 1
            hitSlider.Text              = ""
            hitSlider.Parent            = trackBg
            hitSlider.ZIndex            = 5

            hitSlider.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    draggingSlider = true
                    updateSlider(inp.Position.X)
                end
            end)
            UserInputService.InputChanged:Connect(function(inp)
                if draggingSlider and inp.UserInputType == Enum.UserInputType.MouseMovement then
                    updateSlider(inp.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    draggingSlider = false
                end
            end)

            local hit2 = Instance.new("TextButton")
            hit2.Size              = UDim2.new(1,0,1,-16)
            hit2.BackgroundTransparency = 1
            hit2.Text              = ""
            hit2.Parent            = base
            hit2.MouseEnter:Connect(function() tw(base,{BackgroundColor3=Theme.Element},0.15) end)
            hit2.MouseLeave:Connect(function() tw(base,{BackgroundColor3=Theme.Card},0.15) end)

            local ref = {}
            function ref:Set(v)
                val = math.clamp(v, min, max)
                local fp = (val-min)/(max-min)
                trackFill.Size = UDim2.new(fp,0,1,0)
                thumb.Position = UDim2.new(fp,-7,0.5,-7)
                valLbl.Text    = tostring(val)
                if opts.Callback then task.spawn(opts.Callback, val) end
            end
            function ref:Get() return val end
            return ref
        end

        -- ── TEXTBOX ───────────────────────────
        function Tab:AddTextbox(opts)
            opts = opts or {}
            local base = mkBase(opts.Desc and 60 or 48)

            local ico = Instance.new("ImageLabel")
            ico.Size             = UDim2.new(0, 16, 0, 16)
            ico.Position         = UDim2.new(0, 12, 0, 10)
            ico.BackgroundTransparency = 1
            ico.Image            = opts.Icon or "rbxassetid://3926305904"
            ico.ImageColor3      = Theme.Accent
            ico.ScaleType        = Enum.ScaleType.Fit
            ico.Parent           = base

            newLabel({ Text = opts.Text or "Textbox", Font = Enum.Font.GothamBold,
                       TextSize = 12, TextColor3 = Theme.Text,
                       Size = UDim2.new(1,-140,0,16), Position = UDim2.new(0,36,0,opts.Desc and 6 or 4),
                       Parent = base })

            if opts.Desc then
                newLabel({ Text = opts.Desc, Font = Enum.Font.Gotham,
                           TextSize = 10, TextColor3 = Theme.TextMuted,
                           Size = UDim2.new(1,-140,0,12), Position = UDim2.new(0,36,0,22),
                           Parent = base })
            end

            local inputBox = Instance.new("Frame")
            inputBox.Size             = UDim2.new(0, 110, 0, 26)
            inputBox.Position         = UDim2.new(1,-118, 0.5,-13)
            inputBox.BackgroundColor3 = Theme.Element
            inputBox.BorderSizePixel  = 0
            inputBox.Parent           = base
            mkCorner(inputBox, 7)
            mkStroke(inputBox, Theme.Stroke, 1)

            local tb = Instance.new("TextBox")
            tb.Size              = UDim2.new(1,-12,1,0)
            tb.Position          = UDim2.new(0,8,0,0)
            tb.BackgroundTransparency = 1
            tb.Text              = opts.Default or ""
            tb.PlaceholderText   = opts.Placeholder or "Type here..."
            tb.PlaceholderColor3 = Theme.TextMuted
            tb.Font              = Enum.Font.Gotham
            tb.TextSize          = 11
            tb.TextColor3        = Theme.Text
            tb.TextXAlignment    = Enum.TextXAlignment.Left
            tb.ClearTextOnFocus  = opts.ClearOnFocus ~= false
            tb.Parent            = inputBox

            tb.Focused:Connect(function()
                tw(inputBox, {BackgroundColor3 = Theme.ElementHov}, 0.15)
                mkStroke(inputBox, Theme.Accent, 1.5)
            end)
            tb.FocusLost:Connect(function(enter)
                tw(inputBox, {BackgroundColor3 = Theme.Element}, 0.15)
                if enter or opts.FireOnChange == false then
                    if opts.Callback then task.spawn(opts.Callback, tb.Text) end
                end
            end)
            if opts.FireOnChange then
                tb:GetPropertyChangedSignal("Text"):Connect(function()
                    if opts.Callback then task.spawn(opts.Callback, tb.Text) end
                end)
            end

            local hit = Instance.new("TextButton")
            hit.Size              = UDim2.new(1,-126,1,0)
            hit.BackgroundTransparency = 1
            hit.Text              = ""
            hit.Parent            = base
            hit.MouseEnter:Connect(function() tw(base,{BackgroundColor3=Theme.Element},0.15) end)
            hit.MouseLeave:Connect(function() tw(base,{BackgroundColor3=Theme.Card},0.15) end)

            local ref = {}
            function ref:Set(v) tb.Text = v end
            function ref:Get() return tb.Text end
            return ref
        end

        -- ── DROPDOWN ──────────────────────────
        function Tab:AddDropdown(opts)
            opts = opts or {}
            local options = opts.Options or {}
            local selected = opts.Default or options[1] or "Select"
            local isOpen = false
            local base = mkBase(opts.Desc and 60 or 48)

            local ico = Instance.new("ImageLabel")
            ico.Size             = UDim2.new(0, 16, 0, 16)
            ico.Position         = UDim2.new(0, 12, 0, 10)
            ico.BackgroundTransparency = 1
            ico.Image            = opts.Icon or "rbxassetid://7072725342"
            ico.ImageColor3      = Theme.Accent
            ico.ScaleType        = Enum.ScaleType.Fit
            ico.Parent           = base

            newLabel({ Text = opts.Text or "Dropdown", Font = Enum.Font.GothamBold,
                       TextSize = 12, TextColor3 = Theme.Text,
                       Size = UDim2.new(1,-140,0,16), Position = UDim2.new(0,36,0,opts.Desc and 6 or 4),
                       Parent = base })

            if opts.Desc then
                newLabel({ Text = opts.Desc, Font = Enum.Font.Gotham,
                           TextSize = 10, TextColor3 = Theme.TextMuted,
                           Size = UDim2.new(1,-140,0,12), Position = UDim2.new(0,36,0,22),
                           Parent = base })
            end

            local dropBtn = Instance.new("TextButton")
            dropBtn.Size             = UDim2.new(0, 110, 0, 26)
            dropBtn.Position         = UDim2.new(1,-118, 0.5,-13)
            dropBtn.BackgroundColor3 = Theme.Element
            dropBtn.BorderSizePixel  = 0
            dropBtn.Text             = selected
            dropBtn.Font             = Enum.Font.Gotham
            dropBtn.TextSize         = 11
            dropBtn.TextColor3       = Theme.Text
            dropBtn.TextTruncate     = Enum.TextTruncate.AtEnd
            dropBtn.ClipsDescendants = true
            dropBtn.Parent           = base
            mkCorner(dropBtn, 7)
            mkStroke(dropBtn, Theme.Stroke, 1)
            mkPad(dropBtn, 8, 20, 0, 0)

            local arrow = newLabel({ Text = "▾", Font = Enum.Font.GothamBold,
                                     TextSize = 12, TextColor3 = Theme.TextSub,
                                     XAlign = Enum.TextXAlignment.Right,
                                     Size = UDim2.new(0,18,1,0), Position = UDim2.new(1,-20,0,0),
                                     Parent = dropBtn })

            -- dropdown list (rendered in the ScreenGui so it overlays)
            local dropList = Instance.new("Frame")
            dropList.Size             = UDim2.new(0, 110, 0, math.min(#options,5)*28 + 6)
            dropList.BackgroundColor3 = Theme.Card
            dropList.BorderSizePixel  = 0
            dropList.ZIndex           = 20
            dropList.Visible          = false
            dropList.Parent           = sg
            mkCorner(dropList, 8)
            mkStroke(dropList, Theme.Stroke, 1)
            mkListLayout(dropList, 2)
            mkPad(dropList, 4, 4, 4, 4)

            local function openDrop()
                local abs = dropBtn.AbsolutePosition
                local sz  = dropBtn.AbsoluteSize
                dropList.Position = UDim2.new(0, abs.X, 0, abs.Y + sz.Y + 4)
                dropList.Visible  = true
                isOpen = true
                tw(arrow, {Rotation = 180}, 0.15)
                tw(dropBtn, {BackgroundColor3 = Theme.ElementHov}, 0.15)
            end
            local function closeDrop()
                dropList.Visible = false
                isOpen = false
                tw(arrow, {Rotation = 0}, 0.15)
                tw(dropBtn, {BackgroundColor3 = Theme.Element}, 0.15)
            end

            for _, opt in ipairs(options) do
                local item = Instance.new("TextButton")
                item.Size             = UDim2.new(1,0,0,26)
                item.BackgroundColor3 = Theme.Card
                item.BackgroundTransparency = 0
                item.BorderSizePixel  = 0
                item.Text             = opt
                item.Font             = Enum.Font.Gotham
                item.TextSize         = 11
                item.TextColor3       = opt == selected and Theme.Accent or Theme.TextSub
                item.TextXAlignment   = Enum.TextXAlignment.Left
                item.ZIndex           = 21
                item.Parent           = dropList
                mkCorner(item, 6)
                mkPad(item, 10, 0, 0, 0)

                item.MouseEnter:Connect(function() tw(item,{BackgroundColor3=Theme.ElementHov},0.12) end)
                item.MouseLeave:Connect(function() tw(item,{BackgroundColor3=Theme.Card},0.12) end)
                item.MouseButton1Click:Connect(function()
                    selected       = opt
                    dropBtn.Text   = opt
                    closeDrop()
                    if opts.Callback then task.spawn(opts.Callback, opt) end
                    -- recolor items
                    for _, ch in ipairs(dropList:GetChildren()) do
                        if ch:IsA("TextButton") then
                            ch.TextColor3 = ch.Text == opt and Theme.Accent or Theme.TextSub
                        end
                    end
                end)
            end

            dropBtn.MouseButton1Click:Connect(function()
                if isOpen then closeDrop() else openDrop() end
            end)

            -- close on click elsewhere
            UserInputService.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 and isOpen then
                    task.defer(function()
                        if not dropBtn:IsDescendantOf(sg) then return end
                        closeDrop()
                    end)
                end
            end)

            local hit = Instance.new("TextButton")
            hit.Size              = UDim2.new(1,-126,1,0)
            hit.BackgroundTransparency = 1
            hit.Text              = ""
            hit.Parent            = base
            hit.MouseEnter:Connect(function() tw(base,{BackgroundColor3=Theme.Element},0.15) end)
            hit.MouseLeave:Connect(function() tw(base,{BackgroundColor3=Theme.Card},0.15) end)

            local ref = {}
            function ref:Set(v)
                selected = v
                dropBtn.Text = v
                if opts.Callback then task.spawn(opts.Callback, v) end
            end
            function ref:Get() return selected end
            function ref:Refresh(newOpts)
                for _, ch in ipairs(dropList:GetChildren()) do
                    if ch:IsA("TextButton") then ch:Destroy() end
                end
                for _, opt in ipairs(newOpts) do
                    -- same item creation as above
                    local item = Instance.new("TextButton")
                    item.Size             = UDim2.new(1,0,0,26)
                    item.BackgroundColor3 = Theme.Card
                    item.BorderSizePixel  = 0
                    item.Text             = opt
                    item.Font             = Enum.Font.Gotham
                    item.TextSize         = 11
                    item.TextColor3       = Theme.TextSub
                    item.TextXAlignment   = Enum.TextXAlignment.Left
                    item.ZIndex           = 21
                    item.Parent           = dropList
                    mkCorner(item, 6)
                    mkPad(item, 10, 0, 0, 0)
                    item.MouseButton1Click:Connect(function()
                        selected = opt; dropBtn.Text = opt; closeDrop()
                        if opts.Callback then task.spawn(opts.Callback, opt) end
                    end)
                end
            end
            return ref
        end

        -- ── KEYBIND ───────────────────────────
        function Tab:AddKeybind(opts)
            opts = opts or {}
            local bound   = opts.Default or Enum.KeyCode.Unknown
            local waiting = false
            local base    = mkBase(opts.Desc and 52 or 40)

            local ico = Instance.new("ImageLabel")
            ico.Size             = UDim2.new(0, 16, 0, 16)
            ico.Position         = UDim2.new(0, 12, 0.5, -8)
            ico.BackgroundTransparency = 1
            ico.Image            = opts.Icon or "rbxassetid://3926305904"
            ico.ImageColor3      = Theme.Accent
            ico.ScaleType        = Enum.ScaleType.Fit
            ico.Parent           = base

            newLabel({ Text = opts.Text or "Keybind", Font = Enum.Font.GothamBold,
                       TextSize = 12, TextColor3 = Theme.Text,
                       Size = UDim2.new(1,-110,0,18), Position = UDim2.new(0,36,0,opts.Desc and 8 or 11),
                       Parent = base })

            if opts.Desc then
                newLabel({ Text = opts.Desc, Font = Enum.Font.Gotham,
                           TextSize = 10, TextColor3 = Theme.TextMuted,
                           Size = UDim2.new(1,-110,0,14), Position = UDim2.new(0,36,0,28),
                           Parent = base })
            end

            local keyBtn = Instance.new("TextButton")
            keyBtn.Size             = UDim2.new(0, 80, 0, 26)
            keyBtn.Position         = UDim2.new(1,-88, 0.5,-13)
            keyBtn.BackgroundColor3 = Theme.Element
            keyBtn.BorderSizePixel  = 0
            keyBtn.Text             = bound.Name
            keyBtn.Font             = Enum.Font.GothamBold
            keyBtn.TextSize         = 11
            keyBtn.TextColor3       = Theme.Accent
            keyBtn.Parent           = base
            mkCorner(keyBtn, 7)
            mkStroke(keyBtn, Theme.Stroke, 1)

            keyBtn.MouseButton1Click:Connect(function()
                waiting = true
                keyBtn.Text      = "..."
                keyBtn.TextColor3 = Theme.TextSub
                tw(keyBtn, {BackgroundColor3 = Theme.ElementHov}, 0.15)
            end)

            UserInputService.InputBegan:Connect(function(inp)
                if waiting and inp.UserInputType == Enum.UserInputType.Keyboard then
                    bound             = inp.KeyCode
                    waiting           = false
                    keyBtn.Text       = inp.KeyCode.Name
                    keyBtn.TextColor3 = Theme.Accent
                    tw(keyBtn, {BackgroundColor3 = Theme.Element}, 0.15)
                    if opts.Changed then task.spawn(opts.Changed, bound) end
                elseif inp.UserInputType == Enum.UserInputType.Keyboard
                    and inp.KeyCode == bound and not waiting then
                    if opts.Callback then task.spawn(opts.Callback) end
                end
            end)

            local hit = Instance.new("TextButton")
            hit.Size              = UDim2.new(1,-96,1,0)
            hit.BackgroundTransparency = 1
            hit.Text              = ""
            hit.Parent            = base
            hit.MouseEnter:Connect(function() tw(base,{BackgroundColor3=Theme.Element},0.15) end)
            hit.MouseLeave:Connect(function() tw(base,{BackgroundColor3=Theme.Card},0.15) end)

            local ref = {}
            function ref:Get() return bound end
            return ref
        end

        -- ── COLOR PICKER ──────────────────────
        function Tab:AddColorPicker(opts)
            opts = opts or {}
            local color  = opts.Default or Color3.new(1,1,0)
            local R,G,B  = math.round(color.R*255), math.round(color.G*255), math.round(color.B*255)
            local base   = mkBase(opts.Desc and 52 or 40)

            local ico = Instance.new("ImageLabel")
            ico.Size             = UDim2.new(0, 16, 0, 16)
            ico.Position         = UDim2.new(0, 12, 0.5, -8)
            ico.BackgroundTransparency = 1
            ico.Image            = opts.Icon or "rbxassetid://4483345998"
            ico.ImageColor3      = Theme.Accent
            ico.ScaleType        = Enum.ScaleType.Fit
            ico.Parent           = base

            newLabel({ Text = opts.Text or "Color", Font = Enum.Font.GothamBold,
                       TextSize = 12, TextColor3 = Theme.Text,
                       Size = UDim2.new(1,-120,0,18), Position = UDim2.new(0,36,0,opts.Desc and 8 or 11),
                       Parent = base })

            if opts.Desc then
                newLabel({ Text = opts.Desc, Font = Enum.Font.Gotham,
                           TextSize = 10, TextColor3 = Theme.TextMuted,
                           Size = UDim2.new(1,-120,0,14), Position = UDim2.new(0,36,0,28),
                           Parent = base })
            end

            -- Color swatch
            local swatch = Instance.new("Frame")
            swatch.Size             = UDim2.new(0, 28, 0, 28)
            swatch.Position         = UDim2.new(1,-36, 0.5,-14)
            swatch.BackgroundColor3 = color
            swatch.BorderSizePixel  = 0
            swatch.Parent           = base
            mkCorner(swatch, 8)
            mkStroke(swatch, Theme.Stroke, 1)

            -- Expanded picker (opens below)
            local pickerOpen = false
            local picker = Instance.new("Frame")
            picker.Size             = UDim2.new(0, 220, 0, 112)
            picker.BackgroundColor3 = Theme.Card
            picker.BorderSizePixel  = 0
            picker.ZIndex           = 15
            picker.Visible          = false
            picker.Parent           = sg
            mkCorner(picker, 10)
            mkStroke(picker, Theme.Stroke, 1)

            local function makeSliderRow(label, value, yPos)
                newLabel({ Text = label, Font = Enum.Font.GothamBold,
                           TextSize = 10, TextColor3 = Theme.TextSub,
                           Size = UDim2.new(0,12,0,16),
                           Position = UDim2.new(0,10,0,yPos+4), Parent = picker })

                local trk = Instance.new("Frame")
                trk.Size             = UDim2.new(1,-60,0,5)
                trk.Position         = UDim2.new(0,26,0,yPos+8)
                trk.BackgroundColor3 = Theme.Element
                trk.BorderSizePixel  = 0
                trk.ZIndex           = 16
                trk.Parent           = picker
                mkCorner(trk, 999)

                local fill = Instance.new("Frame")
                fill.Size             = UDim2.new(value/255,0,1,0)
                fill.BackgroundColor3 = Theme.Accent
                fill.BorderSizePixel  = 0
                fill.ZIndex           = 17
                fill.Parent           = trk
                mkCorner(fill, 999)

                local th = Instance.new("Frame")
                th.Size             = UDim2.new(0,12,0,12)
                th.Position         = UDim2.new(value/255,-6,0.5,-6)
                th.BackgroundColor3 = Color3.new(1,1,1)
                th.BorderSizePixel  = 0
                th.ZIndex           = 18
                th.Parent           = trk
                mkCorner(th, 999)
                mkStroke(th, Theme.Stroke, 1)

                local valLabel = newLabel({ Text = tostring(value),
                                            Font = Enum.Font.GothamBold, TextSize = 10,
                                            TextColor3 = Theme.TextSub,
                                            XAlign = Enum.TextXAlignment.Right,
                                            Size = UDim2.new(0,26,0,16),
                                            Position = UDim2.new(1,-32,0,yPos+4), Parent = picker })
                valLabel.ZIndex = 16

                return trk, fill, th, valLabel
            end

            local rTrk, rFill, rTh, rLbl = makeSliderRow("R", R, 8)
            local gTrk, gFill, gTh, gLbl = makeSliderRow("G", G, 38)
            local bTrk, bFill, bTh, bLbl = makeSliderRow("B", B, 68)

            local swatchPrev = Instance.new("Frame")
            swatchPrev.Size             = UDim2.new(0,28,0,28)
            swatchPrev.Position         = UDim2.new(1,-38,0.5,-14)
            swatchPrev.BackgroundColor3 = color
            swatchPrev.BorderSizePixel  = 0
            swatchPrev.ZIndex           = 16
            swatchPrev.Parent           = picker
            mkCorner(swatchPrev, 6)

            local function dragColorSlider(trk, fill, th, lbl, channel)
                local draggingC = false
                local hit = Instance.new("TextButton")
                hit.Size              = UDim2.new(1,0,1,0)
                hit.BackgroundTransparency = 1
                hit.Text              = ""
                hit.ZIndex            = 19
                hit.Parent            = trk
                hit.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                        draggingC = true
                    end
                end)
                UserInputService.InputChanged:Connect(function(inp)
                    if draggingC and inp.UserInputType == Enum.UserInputType.MouseMovement then
                        local t = math.clamp((inp.Position.X - trk.AbsolutePosition.X)/trk.AbsoluteSize.X,0,1)
                        local v = math.round(t * 255)
                        if channel == "R" then R = v
                        elseif channel == "G" then G = v
                        else B = v end
                        fill.Size     = UDim2.new(t,0,1,0)
                        th.Position   = UDim2.new(t,-6,0.5,-6)
                        lbl.Text      = tostring(v)
                        color         = Color3.fromRGB(R,G,B)
                        swatch.BackgroundColor3 = color
                        swatchPrev.BackgroundColor3 = color
                        if opts.Callback then task.spawn(opts.Callback, color) end
                    end
                end)
                UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                        draggingC = false
                    end
                end)
            end
            dragColorSlider(rTrk, rFill, rTh, rLbl, "R")
            dragColorSlider(gTrk, gFill, gTh, gLbl, "G")
            dragColorSlider(bTrk, bFill, bTh, bLbl, "B")

            swatch.InputBegan:Connect(function(inp)
                if inp.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
                pickerOpen = not pickerOpen
                if pickerOpen then
                    local ab = swatch.AbsolutePosition
                    picker.Position = UDim2.new(0, ab.X - 186, 0, ab.Y + 32)
                    picker.Visible  = true
                else
                    picker.Visible = false
                end
            end)

            local hitBase = Instance.new("TextButton")
            hitBase.Size              = UDim2.new(1,-44,1,0)
            hitBase.BackgroundTransparency = 1
            hitBase.Text              = ""
            hitBase.Parent            = base
            hitBase.MouseEnter:Connect(function() tw(base,{BackgroundColor3=Theme.Element},0.15) end)
            hitBase.MouseLeave:Connect(function() tw(base,{BackgroundColor3=Theme.Card},0.15) end)

            local ref = {}
            function ref:Set(c)
                color = c
                R,G,B = math.round(c.R*255), math.round(c.G*255), math.round(c.B*255)
                swatch.BackgroundColor3 = c
                swatchPrev.BackgroundColor3 = c
                rFill.Size = UDim2.new(R/255,0,1,0); rTh.Position=UDim2.new(R/255,-6,0.5,-6); rLbl.Text=tostring(R)
                gFill.Size = UDim2.new(G/255,0,1,0); gTh.Position=UDim2.new(G/255,-6,0.5,-6); gLbl.Text=tostring(G)
                bFill.Size = UDim2.new(B/255,0,1,0); bTh.Position=UDim2.new(B/255,-6,0.5,-6); bLbl.Text=tostring(B)
                if opts.Callback then task.spawn(opts.Callback, color) end
            end
            function ref:Get() return color end
            return ref
        end

        return Tab
    end

    -- Notify shortcut on window
    function Window:Notify(opts) NexusLib:Notify(opts) end

    return Window
end

return NexusLib
