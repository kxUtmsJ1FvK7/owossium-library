local Library = (function()
local UIS         = game:GetService("UserInputService")
local RunService  = game:GetService("RunService")
local Players     = game:GetService("Players")
local Stats       = game:GetService("Stats")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local GuiService  = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local Workspace   = workspace
local frameClock = os.clock()

local genv = getgenv and getgenv() or _G
if genv.owossiumlib then pcall(function() genv.owossiumlib:Unload() end) end

local Library = {
    Flags       = {},
    Options     = {},
    Keybinds    = {},
    Windows     = {},
    Connections = {},
    Open        = true,
    ToggleKey   = Enum.KeyCode.Insert,
    UnlockMouse = true,
    Shimmer       = true,
    ShimmerSpeed  = 5,
    ShimmerAmount = 1,
    ShimmerLength = 54,
    TitleWave     = false,
    WaveSpacing   = 0.6,
    WaveSpeed     = 4,
    LetterSpacing = 1,
    Font          = Enum.Font.BuilderSansMedium,
    FontBold      = Enum.Font.BuilderSansBold,
    TextSize      = 15,
    TitleSize     = 22,
    TabSize       = 15,
    WatermarkSize = 13,
    TextCenter    = 0.55,
    AccentSuffix  = false,
    Frame         = 0,
    Theme = {
        Accent           = Color3.fromRGB(174, 174, 174),
        Header           = Color3.fromRGB(22, 22, 22),
        Body             = Color3.fromRGB(22, 22, 22),
        Group            = Color3.fromRGB(28, 28, 28),
        Edge             = Color3.fromRGB(50, 50, 50),
        Popup            = Color3.fromRGB(32, 32, 32),
        Field            = Color3.fromRGB(36, 36, 36),
        FieldHover       = Color3.fromRGB(44, 44, 44),
        FieldBorder      = Color3.fromRGB(56, 56, 56),
        FieldBorderHover = Color3.fromRGB(96, 96, 96),
        CheckBorder      = Color3.fromRGB(70, 70, 70),
        CheckBorderHover = Color3.fromRGB(112, 112, 112),
        Track            = Color3.fromRGB(16, 16, 16),
        TabActive        = Color3.fromRGB(40, 40, 40),
        Separator        = Color3.fromRGB(44, 44, 44),
        RowHover         = Color3.fromRGB(48, 48, 48),
        Tree             = Color3.fromRGB(70, 70, 70),
        TabText          = Color3.fromRGB(150, 150, 150),
        Text             = Color3.fromRGB(185, 185, 185),
        TextBright       = Color3.fromRGB(245, 245, 245),
        TextDim          = Color3.fromRGB(130, 130, 130),
        White            = Color3.fromRGB(255, 255, 255),
        Black            = Color3.fromRGB(0, 0, 0),
        Checker1         = Color3.fromRGB(190, 190, 190),
        Checker2         = Color3.fromRGB(120, 120, 120),
    },
}
genv.owossiumlib = Library
local Theme = Library.Theme

local HEADER_H, ACCENT_H, PANEL_GAP = 68, 2, 11
local CONTENT_PAD, COL_GAP, SECTION_GAP = 15, 21, 10
local ROW_H, TITLE_H, BAR_H = 29, 28, 2
local GROUP_PAD_X, GROUP_PAD_T, GROUP_PAD_B = 10, 10, 6
local CTRL_FRAC_GROUP, CTRL_FRAC_PLAIN = 0.47, 0.5
local CHECK = 14
local SW_W, SW_H = 23, 13
local STRIP_BAR, STRIP_H = 2, 22

local floor, max, min, clamp = math.floor, math.max, math.min, math.clamp

local Gui = Instance.new("ScreenGui")
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if gethui then pcall(function() Gui.Parent = gethui() end) end
if Gui.Parent == nil then
    pcall(function() Gui.Parent = game:GetService("CoreGui") end)
end
if Gui.Parent == nil then
    Gui.ResetOnSpawn = false
    Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local phone = UIS.TouchEnabled and not UIS.KeyboardEnabled
local zoom = 1
local finger, fingerAt, fingerFrom, fingerMode
if phone then
    zoom = math.clamp(Workspace.CurrentCamera.ViewportSize.Y / 480, 0.6, 1)
    Instance.new("UIScale", Gui).Scale = zoom
end

local function pointer()
    return fingerAt or UIS:GetMouseLocation() / zoom
end

local function touchPoint(input)
    local inset = GuiService:GetGuiInset()
    return (Vector2.new(input.Position.X, input.Position.Y) + inset) / zoom
end

local cache = setmetatable({}, { __mode = "k" })
local shownNow, shownPrev = {}, {}

local function Draw(class)
    local o = Instance.new(class)
    o.Visible = false
    o.BorderSizePixel = 0
    o.Parent = Gui
    cache[o] = {}
    return o
end

local function P(o, k, v)
    local c = cache[o]
    if c[k] ~= v then c[k] = v; o[k] = v end
end

local function show(o)
    local c = cache[o]
    if c.Seen ~= Library.Frame then
        c.Seen = Library.Frame
        shownNow[#shownNow + 1] = o
        if c.Shown ~= true then
            c.Shown = true
            o.Visible = true
        end
    end
end

local function endFrame()
    for _, o in ipairs(shownPrev) do
        local c = cache[o]
        if c and c.Seen ~= Library.Frame and c.Shown then
            c.Shown = false
            o.Visible = false
        end
    end
    table.clear(shownPrev)
    local t = shownPrev
    shownPrev = shownNow
    shownNow = t
end

local function Sq() return Draw("Frame") end

local function RRect(r)
    local o = Sq()
    Instance.new("UICorner", o).CornerRadius = UDim.new(0, r)
    return o
end

local function SqLine()
    local o = Sq()
    o.BackgroundTransparency = 1
    cache[o].Stroke = Instance.new("UIStroke", o)
    return o
end

local function Grad(rotation, key, sequence)
    local o = Sq()
    local g = Instance.new("UIGradient", o)
    g.Rotation = rotation
    g[key] = sequence
    return o
end

local function Tx()
    local o = Draw("TextLabel")
    o.BackgroundTransparency = 1
    o.TextXAlignment = Enum.TextXAlignment.Left
    o.TextYAlignment = Enum.TextYAlignment.Top
    return o
end

local FadeMul, OffY = 1, 0

local function pos(o, x, y)
    x, y = floor(x + 0.5), floor(y + OffY + 0.5)
    local c = cache[o]
    if c.X ~= x or c.Y ~= y then
        c.X, c.Y = x, y
        o.Position = UDim2.fromOffset(x, y)
    end
    show(o)
end

local function place(o, x, y, w, h, z)
    w, h = max(floor(w + 0.5), 0), max(floor(h + 0.5), 0)
    local c = cache[o]
    if c.W ~= w or c.H ~= h then
        c.W, c.H = w, h
        o.Size = UDim2.fromOffset(w, h)
    end
    P(o, "ZIndex", z)
    pos(o, x, y)
end

local function rect(o, x, y, w, h, c, z, tr)
    place(o, x, y, w, h, z)
    P(o, "BackgroundColor3", c)
    P(o, "BackgroundTransparency", 1 - (tr or 1) * FadeMul)
end

local shadowSpreads = { 18, 12, 7, 3 }
local shadowAlphas = { 0.07, 0.1, 0.14, 0.2 }
local shadowLayerCount = 4

local function Shadow(cornerRadius, scale)
    return { CornerRadius = cornerRadius or 0, Scale = scale or 1, Layers = {} }
end

local function drawShadow(shadow, x, y, w, h, z, strength)
    local layers = shadow.Layers
    local scale = shadow.Scale
    local cornerRadius = shadow.CornerRadius
    local offsetY = floor(4 * scale + 0.5)
    local alphaMultiplier = strength or 1
    for index = 1, shadowLayerCount do
        local spread = max(floor(shadowSpreads[index] * scale + 0.5), 1)
        local layer = layers[index]
        if not layer then
            layer = RRect(cornerRadius + spread)
            layers[index] = layer
        end
        local layerZ = max(z - (shadowLayerCount - index + 1), 1)
        rect(layer, x - spread, y - spread + offsetY, w + spread * 2, h + spread * 2,
            Theme.Black, layerZ, shadowAlphas[index] * alphaMultiplier)
    end
end

local function outline(o, x, y, w, h, c, z, tr)
    place(o, x + 1, y + 1, w - 2, h - 2, z)
    local stroke = cache[o].Stroke
    local transparency = 1 - (tr or 1) * FadeMul
    if stroke.Transparency ~= transparency then stroke.Transparency = transparency end
    if stroke.Color ~= c then stroke.Color = c end
end

local function img(o, id, x, y, w, h, z)
    place(o, x, y, w, h, z)
    P(o, "Image", id)
    P(o, "ImageTransparency", 1 - FadeMul)
end

local function text(o, s, x, y, c, z, size, tr, bold)
    P(o, "Text", s)
    P(o, "Font", bold and Library.FontBold or Library.Font)
    P(o, "TextSize", size or Library.TextSize)
    P(o, "TextColor3", c)
    P(o, "ZIndex", z)
    P(o, "TextTransparency", 1 - (tr or 1) * FadeMul)
    pos(o, x, y)
end

local function btext(o, s, x, y, c, z, size, tr)
    text(o, s, x, y, c, z, size, tr, true)
end

local function tY(cy, size)
    return cy - floor((size or Library.TextSize) * Library.TextCenter + 0.5)
end

local function approach(cur, target, speed)
    local v = cur + (target - cur) * (1 - math.exp(-speed * Library.DT))
    if math.abs(target - v) < 0.002 then return target end
    return v
end

local widths, widthCount = {}, 0
local widthLimit = Vector2.new(1e5, 1e5)
local function tw(s, size, bold)
    size = size or Library.TextSize
    local bucket = widths[s]
    if not bucket then
        if widthCount > 4096 then
            table.clear(widths)
            widthCount = 0
        end
        bucket = {}
        widths[s] = bucket
    end
    local sizeBucket = bucket[size]
    if not sizeBucket then
        sizeBucket = {}
        bucket[size] = sizeBucket
    end
    local variant = bold and 2 or 1
    local v = sizeBucket[variant]
    if not v then
        v = TextService:GetTextSize(s, size, bold and Library.FontBold or Library.Font, widthLimit).X
        sizeBucket[variant] = v
        widthCount = widthCount + 1
    end
    return v
end

local function fit(s, maxw, size)
    if tw(s, size) <= maxw then return s end
    local suffix = "..."
    if tw(suffix, size) > maxw then return suffix end
    local low, high = 0, #s
    while low < high do
        local mid = floor((low + high + 1) / 2)
        if tw(s:sub(1, mid) .. suffix, size) <= maxw then
            low = mid
        else
            high = mid - 1
        end
    end
    return s:sub(1, low) .. suffix
end

local function Field() return { o = RRect(3), i = RRect(2) } end
local function drawField(F, x, y, w, h, fill, border, z)
    rect(F.o, x, y, w, h, border, z)
    rect(F.i, x + 1, y + 1, w - 2, h - 2, fill, z + 1)
end

local function PanelBox() return { e = Sq(), f = Sq() } end
local function drawPanelBox(B, x, y, w, h, fill, z)
    rect(B.e, x, y, w, h, Theme.Edge, z + 1)
    rect(B.f, x + 1, y + 1, w - 2, h - 2, fill, z + 2)
end

local GLINT = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.35), NumberSequenceKeypoint.new(0.5, 0),
    NumberSequenceKeypoint.new(0.75, 0.35), NumberSequenceKeypoint.new(1, 1),
})

local function Glow()
    local base = Sq()
    base.ClipsDescendants = true
    return { Base = base, Glint = {} }
end

local function drawGlow(G, x, y, w, h, z)
    rect(G.Base, x, y, w, h, Theme.AccentDark, z)
    if not Library.Shimmer then return end
    local amount = Library.ShimmerAmount
    local glintW = Library.ShimmerLength
    local period = 1.35
    local base = frameClock * Library.ShimmerSpeed * 0.12
    for k = 1, amount do
        local cycle = (base + (k - 1) * period / amount) % period
        if cycle <= 1 then
            local g = G.Glint[k]
            if not g then
                g = Grad(0, "Transparency", GLINT)
                g.Parent = G.Base
                G.Glint[k] = g
            end
            rect(g, cycle * (w + glintW) - glintW, -OffY, glintW, h, Theme.Highlight, 1)
        end
    end
end

local function Strip() return { Box = PanelBox(), Glow = Glow(), Shadow = Shadow(0, 0.55) } end
local function drawStrip(S, x, y, w, h, z, barW)
    drawShadow(S.Shadow, x, y, w, h, z + 1, 0.85)
    drawPanelBox(S.Box, x, y, w, h, Theme.Header, z)
    drawGlow(S.Glow, x, y, barW or w, STRIP_BAR, z + 3)
end

local CurBg = Theme.Group
local CtrlLeft = nil
local function ctrlX(x, w) return CtrlLeft or (x + floor(w * CTRL_FRAC_GROUP)) end

local Hits = {}
local HitPool = {}
local HitCount = 0
local NoHits = false
local function hit(x, y, w, h, layer, left, right, leftArg, rightArg)
    if NoHits then return end
    HitCount = HitCount + 1
    local entry = HitPool[HitCount]
    if not entry then
        entry = {}
        HitPool[HitCount] = entry
    end
    entry.x, entry.y, entry.w, entry.h = x, y, w, h
    entry.layer, entry.left, entry.right = layer, left, right
    entry.leftArg, entry.rightArg = leftArg, rightArg
    Hits[HitCount] = entry
end

local function inside(x, y, w, h)
    local mx, my = Library.MX or 0, Library.MY or 0
    return mx >= x and mx < x + w and my >= y and my < y + h
end

local autoFlagCount = 0
local function flagFor(o, kind)
    if o.NoSave then return nil end
    if o.Flag then return o.Flag end
    autoFlagCount = autoFlagCount + 1
    return string.format("auto_%s_%d", kind, autoFlagCount)
end

local function safe(fn, ...)
    if not fn then return end
    local ok, err = pcall(fn, ...)
    if not ok then warn("[owossium lib] callback error: " .. tostring(err)) end
end

function Library:OpenPopup(obj)
    if self.Popup == obj then self.Popup = nil else self.Popup = obj end
end

local fallbackViewport = Vector2.new(1920, 1080)
local function viewport()
    local cam = Workspace.CurrentCamera
    if not cam then return fallbackViewport end
    if zoom == 1 then return cam.ViewportSize end
    return cam.ViewportSize / zoom
end

local KeyNames = {
    LeftShift = "lshift", RightShift = "rshift", LeftControl = "lctrl", RightControl = "rctrl",
    LeftAlt = "lalt", RightAlt = "ralt", MouseButton1 = "m1", MouseButton2 = "m2", MouseButton3 = "m3",
    Return = "enter", Space = "space", CapsLock = "caps", Insert = "ins", Delete = "del",
    PageUp = "pgup", PageDown = "pgdn", Backquote = "`", Minus = "-", Equals = "=", Period = ".",
    One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
}
local function keyName(k)
    if not k then return "-" end
    return KeyNames[k.Name] or k.Name:lower()
end

local MenuVis
local function activateMenuItem(item)
    if not item or item.Disabled then return end
    item.Fn()
    Library.Popup = nil
end
local function drawMenuList(items, x, y, w, z, current, colors)
    if not MenuVis then MenuVis = { Box = Field(), Hl = Sq(), Texts = {}, Shadow = Shadow(3, 0.55) } end
    local menu = MenuVis
    local rh = 18
    local h = #items * rh + 6
    local vp = viewport()
    x = clamp(x, 0, max(vp.X - w, 0))
    y = clamp(y, 0, max(vp.Y - h, 0))
    drawShadow(menu.Shadow, x, y, w, h, z, 0.95)
    drawField(menu.Box, x, y, w, h, Theme.Popup, Theme.FieldBorder, z)
    hit(x, y, w, h, 2)
    for i, item in ipairs(items) do
        local ry = y + 3 + (i - 1) * rh
        local hov = inside(x + 2, ry, w - 4, rh)
        if hov then rect(menu.Hl, x + 3, ry, w - 6, rh, Theme.RowHover, z + 2) end
        local col
        if colors and colors[item.Text] then
            col = colors[item.Text]
            if item.Text ~= current and not hov then col = col:Lerp(Theme.Popup, 0.35) end
        elseif item.Disabled then
            col = Theme.TextDim
        else
            col = (item.Text == current) and Theme.AccentText or (hov and Theme.TextBright or Theme.Text)
        end
        menu.Texts[i] = menu.Texts[i] or Tx()
        text(menu.Texts[i], item.Text, x + 9, tY(ry + 9), col, z + 3)
        hit(x, ry, w, rh, 2, activateMenuItem, nil, item)
    end
end

local Keybind = {}
Keybind.__index = Keybind

local function newKeybind(o, parent)
    local kb = setmetatable({
        Name = o.Name or (parent and parent.Name) or "keybind",
        Key = o.Default,
        Mode = o.Mode or "toggle",
        Active = false,
        Flag = flagFor(o, "keybind"),
        Callback = o.Callback,
        Parent = parent,
        ShowInList = o.ShowInList ~= false,
        Label = Tx(),
    }, Keybind)
    kb.DefaultKey, kb.DefaultMode = kb.Key, kb.Mode
    table.insert(Library.Keybinds, kb)
    if kb.Flag then
        Library.Options[kb.Flag] = kb
        Library.Flags[kb.Flag] = parent and parent.Value or false
    end
    if kb.Mode == "always" then kb:SetActive(true); kb.Pulse = nil end
    return kb
end

function Keybind:IsActive()
    if self.Parent then return self.Parent.Value end
    return self.Active
end

function Keybind:SetActive(v)
    if self.Parent then
        local previous = self.Parent.Value
        self.Parent:Set(v)
        if self.Parent.Value == previous then return end
        v = self.Parent.Value
        self.Pulse = 1
        if self.Flag then Library.Flags[self.Flag] = v end
        safe(self.Callback, v)
        return
    end
    if self.Active == v then return end
    self.Active = v
    self.Pulse = 1
    if self.Flag then Library.Flags[self.Flag] = v end
    safe(self.Callback, v)
end

function Keybind:SetKey(k)
    if self.Key ~= k then self.Pulse = 1 end
    self.Key = k
end

function Keybind:SetMode(m)
    self.Mode = m
    if m == "always" then self:SetActive(true)
    elseif m == "hold" then self:SetActive(false) end
end

function Keybind:Matches(input)
    local k = self.Key
    return k ~= nil and (input.KeyCode == k or input.UserInputType == k)
end

local function displayKeyText(keybind)
    if keybind.DisplayKeySource ~= keybind.Key or not keybind.DisplayKeyText then
        keybind.DisplayKeySource = keybind.Key
        keybind.DisplayKeyText = "[" .. keyName(keybind.Key) .. "]"
    end
    return keybind.DisplayKeyText
end

function Keybind:Display()
    if Library.Listening == self then return "[...]" end
    return displayKeyText(self)
end

function Keybind:DrawInline(rx, y, z)
    self.LastFrame = Library.Frame
    local s = self:Display()
    local w = tw(s)
    local cy = y + floor(ROW_H / 2)
    local hov = inside(rx - w - 3, cy - 9, w + 6, 18)
    local listening = Library.Listening == self
    local active = self:IsActive()
    self.HoverAmount = approach(self.HoverAmount or 0, hov and 1 or 0, 16)
    self.ListeningAmount = approach(self.ListeningAmount or 0, listening and 1 or 0, 16)
    self.ActiveAmount = approach(self.ActiveAmount or (active and 1 or 0), active and 1 or 0, 14)
    self.Pulse = approach(self.Pulse or 0, 0, 7)
    local hoverAmount, listeningAmount, activeAmount, pulseAmount = self.HoverAmount, self.ListeningAmount, self.ActiveAmount, self.Pulse
    local pillAmount = max(hoverAmount * 0.55, activeAmount * 0.36, pulseAmount * 0.5)
    if pillAmount > 0.01 then
        self.Pill = self.Pill or RRect(3)
        rect(self.Pill, rx - w - 4, cy - 10, w + 8, 20, Theme.TabActive, z, pillAmount)
    end
    if listeningAmount > 0.01 then
        self.ListeningPill = self.ListeningPill or RRect(3)
        local listeningPulse = 0.55 + 0.45 * math.sin(frameClock * 6)
        rect(self.ListeningPill, rx - w - 4, cy - 10, w + 8, 20, Theme.AccentDark, z, listeningAmount * listeningPulse)
    end
    local col = Theme.TextDim:Lerp(Theme.Text, hoverAmount)
    col = col:Lerp(Theme.AccentText, max(activeAmount * 0.65, listeningAmount))
    col = col:Lerp(Theme.TextBright, pulseAmount * 0.7)
    if listening then col = Theme.AccentText:Lerp(Theme.TextBright, 0.25 + 0.25 * math.sin(frameClock * 6)) end
    text(self.Label, s, rx - w, tY(cy), col, z + 1)
    local lineAmount = max(activeAmount, pulseAmount, listeningAmount * (0.55 + 0.45 * math.sin(frameClock * 6)))
    if lineAmount > 0.01 then
        self.AccentLine = self.AccentLine or RRect(1)
        rect(self.AccentLine, rx - w - 2, cy + 9, w + 4, 2, listening and Theme.AccentText or Theme.Accent, z + 2, lineAmount)
    end
    self.AX, self.AY, self.AW = rx - w, cy - 9, w
    if not self.ListenHandler then
        local keybind = self
        self.ListenHandler = function() Library.Listening = keybind end
        self.PopupHandler = function() Library:OpenPopup(keybind) end
    end
    hit(rx - w - 3, cy - 9, w + 6, 18, 1, self.ListenHandler, self.PopupHandler)
    return w
end

local keybindModes = { "hold", "toggle", "always" }
function Keybind:DrawPopup(z)
    if self.LastFrame ~= Library.Frame then Library.Popup = nil; return end
    local items = self.ModeItems
    if not items then
        items = {}
        for index, mode in ipairs(keybindModes) do
            local keybind = self
            items[index] = { Text = mode, Fn = function() keybind:SetMode(mode) end }
        end
        self.ModeItems = items
    end
    local w = 74
    drawMenuList(items, self.AX + self.AW - w + 3, self.AY + 20, w, z, self.Mode)
end

local Colorpicker = {}
Colorpicker.__index = Colorpicker

local SV_W, SV_H, HUE_W, ALPHA_H = 132, 116, 10, 10
local ALPHA_COLS = 46
local CP_PAD = 8

local function newColorpicker(o)
    local default = o.Default or Theme.Accent
    local h, s, v = default:ToHSV()
    local cp = setmetatable({
        Name = o.Name or "color",
        H = h, S = s, V = v,
        A = o.Transparency ~= nil and (1 - o.Transparency) or (o.Alpha or 1),
        Value = default,
        Flag = flagFor(o, "color"),
        Callback = o.Callback,
        Sw = RRect(2), SwChecker = {}, Label = Tx(), Outline = SqLine(),
    }, Colorpicker)
    cp.Menu = {
        Owner = cp,
        DrawPopup = function(menu, z) menu.Owner:DrawMenu(menu, z) end,
    }
    cp.DefaultColor, cp.DefaultA = default, cp.A
    if cp.Flag then Library.Flags[cp.Flag] = cp.Value; Library.Options[cp.Flag] = cp end
    return cp
end

function Colorpicker:Update()
    self.Value = Color3.fromHSV(self.H, self.S, self.V)
    if self.Flag then Library.Flags[self.Flag] = self.Value end
    safe(self.Callback, self.Value, self.A)
end

function Colorpicker:Set(c, a)
    self.H, self.S, self.V = c:ToHSV()
    if a then self.A = a end
    self:Update()
end

function Colorpicker:DrawInline(rx, y, z)
    self.LastFrame = Library.Frame
    local x, sy = rx - SW_W, y + floor((ROW_H - SW_H) / 2)
    local hovered = inside(x - 3, sy - 3, SW_W + 6, SW_H + 6)
    self.HoverAmount = approach(self.HoverAmount or 0, hovered and 1 or 0, 16)
    if self.A < 0.995 then
        local cw, ch = (SW_W - 2) / 4, (SW_H - 2) / 2
        for i = 1, 8 do
            local col, row = (i - 1) % 4, floor((i - 1) / 4)
            local x0, x1 = x + 1 + floor(col * cw), x + 1 + floor((col + 1) * cw)
            local y0, y1 = sy + 1 + floor(row * ch), sy + 1 + floor((row + 1) * ch)
            local o = self.SwChecker[i]
            if not o then o = Sq(); self.SwChecker[i] = o end
            rect(o, x0, y0, x1 - x0, y1 - y0, ((col + row) % 2 == 0) and Theme.Checker1 or Theme.Checker2, z)
        end
    end
    rect(self.Sw, x, sy, SW_W, SW_H, self.Value, z + 1, max(self.A, 0.08))
    if self.HoverAmount > 0.01 then
        outline(self.Outline, x - 1, sy - 1, SW_W + 2, SW_H + 2, Theme.AccentText, z + 2, self.HoverAmount)
    end
    self.AX, self.AY = x, sy
    if not self.PrimaryHandler then
        local picker = self
        self.PrimaryHandler = function() Library:OpenPopup(picker) end
        self.MenuHandler = function() Library:OpenPopup(picker.Menu) end
    end
    hit(x - 3, sy - 3, SW_W + 6, SW_H + 6, 1, self.PrimaryHandler, self.MenuHandler)
    return SW_W
end

function Colorpicker:Copy()
    Library.ColorClipboard = { Color = self.Value, A = self.A }
    pcall(function()
        local c = self.Value
        setclipboard(string.format("%d, %d, %d, %.2f",
            floor(c.R * 255 + 0.5), floor(c.G * 255 + 0.5), floor(c.B * 255 + 0.5), self.A))
    end)
end

function Colorpicker:Paste()
    local clip = Library.ColorClipboard
    if clip then self:Set(clip.Color, clip.A) end
end

function Colorpicker:DrawMenu(menu, z)
    if self.LastFrame ~= Library.Frame then Library.Popup = nil; return end
    local items = self.MenuItems
    if not items then
        local picker = self
        items = {
            { Text = "copy", Fn = function() picker:Copy() end },
            { Text = "paste", Fn = function() picker:Paste() end },
        }
        self.MenuItems = items
    end
    items[2].Disabled = not Library.ColorClipboard
    local w = 64
    drawMenuList(items, self.AX + SW_W - w, self.AY + SW_H + 4, w, z)
end

local CPVis
local function getCPVis()
    if CPVis then return CPVis end
    local hues = {}
    for i = 0, 6 do hues[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)) end
    CPVis = {
        PBox = Field(), Shadow = Shadow(3, 0.55), SVBase = Sq(), Checker = {},
        White = Grad(0, "Transparency", NumberSequence.new(0, 1)),
        Black = Grad(90, "Transparency", NumberSequence.new(1, 0)),
        Hue = Grad(90, "Color", ColorSequence.new(hues)),
        Alpha = Grad(0, "Transparency", NumberSequence.new(1, 0)),
        SVCur = Sq(), SVCur2 = Sq(), HueCurO = Sq(), HueCur = Sq(), ACurO = Sq(), ACur = Sq(),
        HueOut = Sq(), AlphaOut = Sq(), SVOut = Sq(), HexText = Tx(), PctText = Tx(),
    }
    for i = 1, ALPHA_COLS do CPVis.Checker[i] = Sq() end
    return CPVis
end

function Colorpicker:DrawPopup(z)
    if self.LastFrame ~= Library.Frame then Library.Popup = nil; return end
    local vis = getCPVis()
    local vp = viewport()
    local pw = CP_PAD + SV_W + 6 + HUE_W + CP_PAD
    local ph = CP_PAD + SV_H + 6 + ALPHA_H + 6 + 15 + CP_PAD - 2
    local x = clamp(self.AX + SW_W - pw, 0, max(vp.X - pw, 0))
    local y = clamp(self.AY + SW_H + 4, 0, max(vp.Y - ph, 0))
    drawShadow(vis.Shadow, x, y, pw, ph, z, 0.95)
    drawField(vis.PBox, x, y, pw, ph, Theme.Popup, Theme.FieldBorder, z)
    hit(x, y, pw, ph, 2)

    local sx, sy = x + CP_PAD, y + CP_PAD
    self.SVOriginX, self.SVOriginY = sx, sy
    rect(vis.SVOut, sx - 1, sy - 1, SV_W + 2, SV_H + 2, Theme.Edge, z + 3)
    rect(vis.SVBase, sx, sy, SV_W, SV_H, Color3.fromHSV(self.H, 1, 1), z + 4)
    rect(vis.White, sx, sy, SV_W, SV_H, Theme.White, z + 5)
    rect(vis.Black, sx, sy, SV_W, SV_H, Theme.Black, z + 6)
    local cx, cy = sx + self.S * (SV_W - 1), sy + (1 - self.V) * (SV_H - 1)
    rect(vis.SVCur2, cx - 2, cy - 2, 5, 5, Theme.Black, z + 7)
    rect(vis.SVCur, cx - 1, cy - 1, 3, 3, Theme.White, z + 8)
    if not self.SVHandler then
        local picker = self
        self.SVHandler = function()
            local originX, originY = picker.SVOriginX, picker.SVOriginY
            Library.Dragging = function(mx, my)
                picker.S = clamp((mx - originX) / SV_W, 0, 1)
                picker.V = 1 - clamp((my - originY) / SV_H, 0, 1)
                picker:Update()
            end
            Library.Dragging(Library.MX, Library.MY)
        end
        self.HueHandler = function()
            local originY = picker.SVOriginY
            Library.Dragging = function(_, my)
                picker.H = clamp((my - originY) / SV_H, 0, 0.999)
                picker:Update()
            end
            Library.Dragging(Library.MX, Library.MY)
        end
        self.AlphaHandler = function()
            local originX, barWidth = picker.AlphaOriginX, picker.AlphaWidth
            Library.Dragging = function(mx)
                picker.A = clamp((mx - originX) / barWidth, 0, 1)
                picker:Update()
            end
            Library.Dragging(Library.MX, Library.MY)
        end
    end
    hit(sx, sy, SV_W, SV_H, 2, self.SVHandler)

    local hx = sx + SV_W + 6
    rect(vis.HueOut, hx - 1, sy - 1, HUE_W + 2, SV_H + 2, Theme.Edge, z + 3)
    rect(vis.Hue, hx, sy, HUE_W, SV_H, Theme.White, z + 4)
    local hy = sy + self.H * (SV_H - 1)
    rect(vis.HueCurO, hx - 1, hy - 1, HUE_W + 2, 3, Theme.Black, z + 7)
    rect(vis.HueCur, hx, hy, HUE_W, 1, Theme.White, z + 8)
    hit(hx - 2, sy, HUE_W + 4, SV_H, 2, self.HueHandler)

    local ax, ay, aw = sx, sy + SV_H + 6, SV_W + 6 + HUE_W
    self.AlphaOriginX, self.AlphaWidth = ax, aw
    rect(vis.AlphaOut, ax - 1, ay - 1, aw + 2, ALPHA_H + 2, Theme.Edge, z + 3)
    local half = ALPHA_COLS / 2
    for i = 1, ALPHA_COLS do
        local col = (i - 1) % half
        local row = (i - 1) < half and 0 or 1
        local x0 = ax + floor(col * aw / half)
        local x1 = ax + floor((col + 1) * aw / half)
        local c = ((col + row) % 2 == 0) and Theme.Checker1 or Theme.Checker2
        rect(vis.Checker[i], x0, ay + row * (ALPHA_H / 2), x1 - x0, ALPHA_H / 2, c, z + 4)
    end
    rect(vis.Alpha, ax, ay, aw, ALPHA_H, self.Value, z + 5)
    local alx = ax + self.A * (aw - 1)
    rect(vis.ACurO, alx - 1, ay - 1, 3, ALPHA_H + 2, Theme.Black, z + 7)
    rect(vis.ACur, alx, ay, 1, ALPHA_H, Theme.White, z + 8)
    hit(ax, ay - 2, aw, ALPHA_H + 4, 2, self.AlphaHandler)

    local c = self.Value
    local hex = string.format("#%02x%02x%02x", floor(c.R * 255 + 0.5), floor(c.G * 255 + 0.5), floor(c.B * 255 + 0.5))
    local pct = floor(self.A * 100 + 0.5) .. "%"
    local ty = tY(ay + ALPHA_H + 12)
    text(vis.HexText, hex, sx, ty, Theme.Text, z + 3)
    text(vis.PctText, pct, ax + aw - tw(pct), ty, Theme.TextDim, z + 3)
end

local Toggle, Slider, Dropdown, KeybindRow, ColorRow, Label = {}, {}, {}, {}, {}, {}
Toggle.__index, Slider.__index, Dropdown.__index = Toggle, Slider, Dropdown
KeybindRow.__index, ColorRow.__index, Label.__index = KeybindRow, ColorRow, Label

function Toggle:Set(v)
    v = not not v
    if self.Value == v then return end
    self.Value = v
    if self.Flag then Library.Flags[self.Flag] = v end
    for _, addon in ipairs(self.Addons) do
        if getmetatable(addon) == Keybind and addon.Flag then
            Library.Flags[addon.Flag] = v
        end
    end
    safe(self.Callback, v)
end

function Toggle:Colorpicker(o)
    local cp = newColorpicker(o or {})
    table.insert(self.Addons, cp)
    return cp
end
Toggle.AddColorpicker = Toggle.Colorpicker

function Toggle:Keybind(o)
    o = o or {}
    local kb = newKeybind(o, self)
    table.insert(self.Addons, kb)
    return kb
end
Toggle.AddKeybind = Toggle.Keybind

function Toggle:Height() return ROW_H end
function KeybindRow:Height() return ROW_H end
function ColorRow:Height() return ROW_H end
function Label:Height() return 24 end
function Slider:Height() return ROW_H end
function Dropdown:Height() return 30 end

function Toggle:Draw(x, y, w, z)
    local cy = y + floor(ROW_H / 2)
    local rx = x + w
    for i = #self.Addons, 1, -1 do
        rx = rx - self.Addons[i]:DrawInline(rx, y, z) - 8
    end
    local hw = rx - x + 4
    local hov = inside(x - 2, y + 3, hw, ROW_H - 6)
    self.HoverAmount = approach(self.HoverAmount or 0, hov and 1 or 0, 18)
    self.OnAmount = approach(self.OnAmount or (self.Value and 1 or 0), self.Value and 1 or 0, 16)
    local on, hv = self.OnAmount, self.HoverAmount
    if hv > 0.01 then
        self.Hover = self.Hover or RRect(3)
        rect(self.Hover, x - 4, y + 3, hw + 2, ROW_H - 6, Theme.RowHover, z - 1, hv * 0.42)
    end
    local bx, by = x, cy - floor(CHECK / 2)
    rect(self.BoxO, bx, by, CHECK, CHECK, Theme.CheckBorder:Lerp(Theme.CheckBorderHover, max(hv, on)), z)
    rect(self.BoxI, bx + 1, by + 1, CHECK - 2, CHECK - 2, CurBg, z + 1)
    if on > 0 then
        self.Dot = self.Dot or RRect(2)
        local d = (CHECK - 6) * on
        rect(self.Dot, bx + (CHECK - d) / 2, by + (CHECK - d) / 2, d, d, Theme.Accent:Lerp(Theme.Highlight, hv), z + 2, on)
    end
    if hov and self.Tooltip and not NoHits then Library.TooltipReq = self end
    text(self.Label, fit(self.Name, rx - x - CHECK - 12), x + CHECK + 6, tY(cy),
        Theme.Text:Lerp(Theme.TextBright, hv), z + 1)
    hit(x - 2, y + 3, hw, ROW_H - 6, 1, self.ClickHandler)
    return ROW_H
end

function KeybindRow:Draw(x, y, w, z)
    local kb = self.Bind
    local kw = kb:DrawInline(x + w, y, z)
    local cy = y + floor(ROW_H / 2)
    local hov = inside(x, y + 3, w - kw - 8, ROW_H - 6)
    self.HoverAmount = approach(self.HoverAmount or 0, hov and 1 or 0, 16)
    if self.HoverAmount > 0.01 then
        self.Hover = self.Hover or RRect(3)
        rect(self.Hover, x - 4, y + 3, w - kw - 4, ROW_H - 6, Theme.RowHover, z - 1, self.HoverAmount * 0.45)
    end
    text(self.Label, fit(kb.Name, w - kw - 16), x, tY(cy), Theme.Text:Lerp(Theme.TextBright, self.HoverAmount), z + 1)
    if not self.ListenHandler then
        local row = self
        self.ListenHandler = function() Library.Listening = row.Bind end
        self.PopupHandler = function() Library:OpenPopup(row.Bind) end
    end
    hit(x, y + 3, w - kw - 8, ROW_H - 6, 1, self.ListenHandler, self.PopupHandler)
    return ROW_H
end

function ColorRow:Draw(x, y, w, z)
    local cp = self.Picker
    cp:DrawInline(x + w, y, z)
    local cy = y + floor(ROW_H / 2)
    local hov = inside(x, y + 3, w - SW_W - 8, ROW_H - 6)
    self.HoverAmount = approach(self.HoverAmount or 0, hov and 1 or 0, 16)
    if self.HoverAmount > 0.01 then
        self.Hover = self.Hover or RRect(3)
        rect(self.Hover, x - 4, y + 3, w - SW_W - 4, ROW_H - 6, Theme.RowHover, z - 1, self.HoverAmount * 0.45)
    end
    text(self.Label, fit(cp.Name, w - SW_W - 16), x, tY(cy), Theme.Text:Lerp(Theme.TextBright, self.HoverAmount), z + 1)
    hit(x, y + 3, w - SW_W - 8, ROW_H - 6, 1, cp.PrimaryHandler, cp.MenuHandler)
    return ROW_H
end

function Label:Draw(x, y, w, z)
    text(self.Label, fit(self.Text, w), x, tY(y + 12), self.Color or Theme.TextDim, z + 1)
    return 24
end

function Slider:Set(v)
    local step = self.Step
    v = clamp(floor(v / step + 0.5) * step, self.Min, self.Max)
    v = tonumber(string.format("%." .. self.Decimals .. "f", v))
    if self.Value == v then return end
    self.Value = v
    if self.Flag then Library.Flags[self.Flag] = v end
    safe(self.Callback, v)
end

function Slider:Format()
    return string.format("%." .. self.Decimals .. "f", self.Value) .. self.Suffix
end

function Slider:Draw(x, y, w, z)
    local cy = y + floor(ROW_H / 2)
    local bx = ctrlX(x, w)
    local bw = x + w - bx
    local by, bh = cy - 4, 8
    self.BX, self.BY, self.BW = bx, by, bw
    local dragging = Library.DragOwner == self
    local hov = inside(bx - 2, cy - 8, bw + 4, 16)
    self.HoverAmount = approach(self.HoverAmount or 0, (hov or dragging) and 1 or 0, 16)
    if self.HoverAmount > 0.01 then
        self.Hover = self.Hover or RRect(3)
        rect(self.Hover, x - 4, y + 3, w + 8, ROW_H - 6, Theme.RowHover, z - 1, self.HoverAmount * 0.42)
    end
    text(self.Label, fit(self.Name, bx - x - 8), x, tY(cy), Theme.Text:Lerp(Theme.TextBright, self.HoverAmount), z + 1)

    rect(self.TrackR, bx, by, bw, bh, Theme.Track:Lerp(Theme.FieldHover, self.HoverAmount * 0.8), z)
    local range = self.Max - self.Min
    local t = range > 0 and (self.Value - self.Min) / range or 0
    if self.DisplayedRatio == nil then self.DisplayedRatio = t end
    self.DisplayedRatio = approach(self.DisplayedRatio, t, 24)
    local fw = floor(bw * self.DisplayedRatio + 0.5)
    if fw > 0 then
        rect(self.FillR, bx, by, max(fw, 2), bh, Theme.SliderFill:Lerp(Theme.Highlight, self.HoverAmount * 0.25), z + 1)
    end

    self.ValA = approach(self.ValA or 0, (hov or dragging) and 1 or 0, 16)
    if self.ValA > 0.01 then
        local s = self:Format()
        local bubW, bubH = tw(s) + 12, 18
        local px = max(min(bx + fw - floor(bubW / 2), bx + bw - bubW + 4), bx - 4)
        local py = by - bubH - 4
        local sF = FadeMul
        FadeMul = sF * self.ValA
        self.Bubble = self.Bubble or Field()
        self.ValueText = self.ValueText or Tx()
        drawField(self.Bubble, px, py, bubW, bubH, Theme.Popup, Theme.FieldBorder, z + 30)
        text(self.ValueText, s, px + 6, tY(py + 9), Theme.TextBright, z + 33)
        FadeMul = sF
    end

    if not self.DragHandler then
        local slider = self
        self.DragHandler = function()
            local barX, barW = slider.BX, slider.BW
            Library.DragOwner = slider
            Library.Dragging = function(mx)
                slider:Set(slider.Min + (slider.Max - slider.Min) * clamp((mx - barX) / barW, 0, 1))
            end
            Library.Dragging(Library.MX, Library.MY)
        end
        self.ResetHandler = function() slider:Set(slider.Default) end
    end
    hit(bx - 2, cy - 8, bw + 4, 16, 1, self.DragHandler, self.ResetHandler)
    return ROW_H
end

function Dropdown:IsSelected(opt)
    if self.Multi then return table.find(self.Value, opt) ~= nil end
    return self.Value == opt
end

function Dropdown:Set(v)
    if self.Multi then
        self.Value = type(v) == "table" and v or { v }
    else
        self.Value = v
    end
    if self.Flag then Library.Flags[self.Flag] = self.Value end
    safe(self.Callback, self.Value)
end

function Dropdown:Choose(opt)
    if self.Multi then
        local list = table.clone(self.Value)
        local i = table.find(list, opt)
        if i then table.remove(list, i) else table.insert(list, opt) end
        self:Set(list)
    else
        self:Set(opt)
        Library.Popup = nil
    end
end

function Dropdown:Refresh(options, keep)
    self.Options = options or {}
    if keep then return end
    if self.Multi then
        local list = {}
        for _, v in ipairs(self.Value) do
            if table.find(self.Options, v) then list[#list + 1] = v end
        end
        if #list ~= #self.Value then self:Set(list) end
    elseif self.Value == nil or not table.find(self.Options, self.Value) then
        self:Set(self.Options[1])
    end
end

function Dropdown:Display(maxw)
    if self.Multi then
        local parts = {}
        for _, opt in ipairs(self.Options) do
            if table.find(self.Value, opt) then parts[#parts + 1] = tostring(opt) end
        end
        for _, v in ipairs(self.Value) do
            if not table.find(self.Options, v) then parts[#parts + 1] = tostring(v) end
        end
        if #parts == 0 then return "none" end
        local all = table.concat(parts, ", ")
        if not maxw or tw(all) <= maxw then return all end
        local acc = parts[1]
        for i = 2, #parts do
            local try = acc .. ", " .. parts[i]
            if tw(try .. ", ...") > maxw then break end
            acc = try
        end
        return fit(acc .. ", ...", maxw)
    end
    local s = self.Value ~= nil and tostring(self.Value) or "none"
    return maxw and fit(s, maxw) or s
end

function Dropdown:Draw(x, y, w, z)
    self.LastFrame = Library.Frame
    local cy = y + 15
    local bx = ctrlX(x, w)
    local bw, bh = x + w - bx, 24
    local by = cy - 12
    self.BX, self.BY, self.BW, self.BH = bx, by, bw, bh
    local open = Library.Popup == self
    local hov = inside(bx, by, bw, bh)
    self.HoverAmount = approach(self.HoverAmount or 0, (hov or open) and 1 or 0, 18)
    self.OpenAmount = approach(self.OpenAmount or (open and 1 or 0), open and 1 or 0, 18)
    text(self.Label, fit(self.Name, bx - x - 8), x, tY(cy), Theme.Text:Lerp(Theme.TextBright, self.HoverAmount), z + 1)
    drawField(self.Box, bx, by, bw, bh,
        Theme.Field:Lerp(Theme.FieldHover, self.HoverAmount * 0.5),
        Theme.FieldBorder:Lerp(Theme.FieldBorderHover, self.HoverAmount), z)
    text(self.ValueText, self:Display(bw - 32), bx + 9, tY(cy), Theme.TextBright, z + 3)

    local ax, ay = bx + bw - 17, cy - 2
    local openProgress = self.OpenAmount
    for i = 1, 5 do
        local closedWidth = 11 - i * 2
        local openedWidth = i * 2 - 1
        local closedOffset = i - 1
        local openedOffset = 5 - i
        local rowWidth = floor(closedWidth + (openedWidth - closedWidth) * openProgress + 0.5)
        local rowOffset = floor(closedOffset + (openedOffset - closedOffset) * openProgress + 0.5)
        rect(self.ArrowRows[i], ax + rowOffset, ay + i - 1, max(rowWidth, 1), 1, Theme.TextBright, z + 3)
    end
    if not self.HeaderHandler then
        local dropdown = self
        self.HeaderHandler = function() Library:OpenPopup(dropdown) end
    end
    hit(bx, by, bw, bh, 1, self.HeaderHandler)
    return 30
end

local function chooseDropdownRow(state)
    state.Owner:Choose(state.Option)
end

function Dropdown:DrawPopup(z)
    if self.LastFrame ~= Library.Frame then Library.Popup = nil; return end
    local rh, maxRows = 20, 8
    local n = #self.Options
    local rows = min(n, maxRows)
    local x, y, w = self.BX, self.BY + self.BH + 3, self.BW
    local h = max(rows, 1) * rh + 6
    local vp = viewport()
    if y + h > vp.Y - 4 then y = self.BY - h - 3 end

    local pop = self.Pop
    pop.MaxScroll = max(n - rows, 0)
    pop.Scroll = clamp(pop.Scroll, 0, pop.MaxScroll)
    if not self.ListBox then
        self.ListBox, self.RowHl, self.STrack, self.SThumb = Field(), Sq(), Sq(), Sq()
    end
    drawShadow(self.PopShadow, x, y, w, h, z, 0.95)
    drawField(self.ListBox, x, y, w, h, Theme.Popup, Theme.FieldBorder, z)
    hit(x, y, w, h, 2)
    if inside(x, y, w, h) then Library.ScrollHover = pop end
    if n == 0 then
        self.OptTexts[1] = self.OptTexts[1] or Tx()
        text(self.OptTexts[1], "empty", x + 9, tY(y + 13), Theme.TextDim, z + 4)
    end

    for i = 1, rows do
        local opt = self.Options[i + pop.Scroll]
        if opt ~= nil then
            self.OptTexts[i] = self.OptTexts[i] or Tx()
            local ry = y + 3 + (i - 1) * rh
            local hov = inside(x + 2, ry, w - 4, rh)
            if hov then rect(self.RowHl, x + 3, ry, w - 6, rh, Theme.RowHover, z + 2) end
            local sel = self:IsSelected(opt)
            local col = sel and Theme.AccentText or (hov and Theme.TextBright or Theme.Text)
            text(self.OptTexts[i], fit(tostring(opt), w - 26), x + 9, tY(ry + 10), col, z + 4)
            if sel and self.Multi then
                self.Marks[i] = self.Marks[i] or RRect(2)
                rect(self.Marks[i], x + w - 14, ry + 7, 6, 6, Theme.AccentText, z + 4)
            end
            local rowStates = self.RowStates
            if not rowStates then
                rowStates = {}
                self.RowStates = rowStates
            end
            local rowState = rowStates[i]
            if not rowState then
                rowState = { Owner = self, Option = nil }
                rowStates[i] = rowState
            end
            rowState.Option = opt
            hit(x, ry, w, rh, 2, chooseDropdownRow, nil, rowState)
        end
    end
    if pop.MaxScroll > 0 then
        local trackH = h - 8
        local thumbH = max(floor(trackH * rows / n), 12)
        local ty = y + 4 + floor((trackH - thumbH) * (pop.Scroll / pop.MaxScroll))
        rect(self.STrack, x + w - 5, y + 4, 2, trackH, Theme.Track, z + 3)
        rect(self.SThumb, x + w - 5, ty, 2, thumbH, Theme.Accent, z + 4)
    end
end

local Section = {}
Section.__index = Section

function Section:Toggle(o)
    o = o or {}
    local t = setmetatable({
        Name = o.Name or "toggle", Value = o.Default or false,
        Flag = flagFor(o, "toggle"), Callback = o.Callback, Addons = {}, Tooltip = o.Tooltip,
        BoxO = RRect(3), BoxI = RRect(2), Label = Tx(),
    }, Toggle)
    t.Container = self
    t.Default = t.Value
    t.ClickHandler = function() t:Set(not t.Value) end
    if t.Flag then Library.Flags[t.Flag] = t.Value; Library.Options[t.Flag] = t end
    table.insert(self.Elements, t)
    return t
end

function Section:Keybind(o)
    o = o or {}
    local row = setmetatable({ Label = Tx() }, KeybindRow)
    row.Bind = newKeybind(o, nil)
    table.insert(self.Elements, row)
    return row.Bind
end

function Section:Slider(o)
    o = o or {}
    local dec = o.Decimals or 0
    local s = setmetatable({
        Name = o.Name or "slider",
        Min = o.Min or 0, Max = o.Max or 100, Decimals = dec,
        Step = o.Step or (1 / 10 ^ dec),
        Suffix = o.Suffix or "", Flag = flagFor(o, "slider"), Callback = o.Callback,
        Label = Tx(), TrackR = RRect(4), FillR = RRect(4),
    }, Slider)
    s.Value = clamp(o.Default or s.Min, s.Min, s.Max)
    s.Default = s.Value
    if s.Flag then Library.Flags[s.Flag] = s.Value; Library.Options[s.Flag] = s end
    table.insert(self.Elements, s)
    return s
end

function Section:Dropdown(o)
    o = o or {}
    local d = setmetatable({
        Name = o.Name or "dropdown", Options = o.Options or {},
        Multi = o.Multi or false, Flag = flagFor(o, "dropdown"), Callback = o.Callback,
        Label = Tx(), ValueText = Tx(), Box = Field(),
        ArrowRows = { Sq(), Sq(), Sq(), Sq(), Sq() },
        OptTexts = {}, Marks = {}, PopShadow = Shadow(3, 0.55),
        Pop = { Scroll = 0, MaxScroll = 0, ScrollStep = 1 },
    }, Dropdown)
    if d.Multi then
        d.Value = type(o.Default) == "table" and o.Default or (o.Default and { o.Default } or {})
    else
        d.Value = o.Default or d.Options[1]
    end
    d.Default = d.Multi and table.clone(d.Value) or d.Value
    if d.Flag then Library.Flags[d.Flag] = d.Value; Library.Options[d.Flag] = d end
    table.insert(self.Elements, d)
    return d
end

function Section:Colorpicker(o)
    o = o or {}
    local row = setmetatable({ Label = Tx() }, ColorRow)
    row.Picker = newColorpicker(o)
    table.insert(self.Elements, row)
    return row.Picker
end

Library.PlayerStatus = {}
local STATUSES = { "priority", "friendly", "neutral" }
local STATUS_COLORS = {
    priority = Color3.fromRGB(225, 85, 85),
    friendly = Color3.fromRGB(105, 200, 125),
    neutral  = Color3.fromRGB(150, 156, 168),
}

function Library:GetPlayerStatus(plr)
    return (plr and self.PlayerStatus[plr.UserId]) or "neutral"
end

Library.PlayerData = {}
function Library:GetPlayerData(plr)
    local d = self.PlayerData[plr.UserId]
    if not d then d = { Priority = 5, Highlight = false }; self.PlayerData[plr.UserId] = d end
    return d
end

function Library:GetPlayerPriority(plr)
    if self:GetPlayerStatus(plr) ~= "priority" then return 0 end
    return self:GetPlayerData(plr).Priority or 5
end

function Library:SetPlayerStatus(plr, status)
    if not plr or (status ~= "neutral" and not STATUS_COLORS[status]) then return end
    self.PlayerStatus[plr.UserId] = (status ~= "neutral") and status or nil
    for _, pl in ipairs(self.PlayerLists or {}) do safe(pl.Callback, plr, status) end
end

local PlayerList = {}
PlayerList.__index = PlayerList
local PL_ROW, PL_SEARCH_H, PL_HEAD_H = 24, 22, 20

function PlayerList:Height() return 4 + PL_SEARCH_H + 6 + PL_HEAD_H + self.Rows * PL_ROW + 6 + 6 end

local playerVersion = 0
function PlayerList:Filtered()
    local query = self.Query
    if self.FilterResult and self.FilterQuery == query and self.FilterVersion == playerVersion then
        return self.FilterResult
    end
    local lowered = query:lower()
    local out = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if lowered == "" or plr.Name:lower():find(lowered, 1, true) or plr.DisplayName:lower():find(lowered, 1, true) then
            out[#out + 1] = plr
        end
    end
    table.sort(out, function(first, second)
        if first == LocalPlayer then return true elseif second == LocalPlayer then return false end
        return first.Name:lower() < second.Name:lower()
    end)
    self.FilterResult, self.FilterQuery, self.FilterVersion = out, query, playerVersion
    return out
end

function PlayerList:Slot(i)
    local sl = self.Slots[i]
    if not sl then
        sl = {
            Hl = Sq(), Bar = Sq(), Av = RRect(2), AvImg = Draw("ImageLabel"), Name = Tx(), Team = Tx(), Status = Tx(),
            ClickState = { Owner = self, Player = nil, MenuX = 0, MenuY = 0 },
        }
        sl.AvImg.BackgroundTransparency = 1
        self.Slots[i] = sl
    end
    return sl
end

local function selectPlayerSlot(state)
    state.Owner:Select(state.Player)
end

local function openPlayerStatusMenu(state)
    local owner = state.Owner
    owner.Menu.Target, owner.Menu.AX, owner.Menu.AY = state.Player, state.MenuX, state.MenuY
    Library:OpenPopup(owner.Menu)
end

local function cyclePlayerStatus(state)
    local owner, target = state.Owner, state.Player
    local index = table.find(STATUSES, Library:GetPlayerStatus(target)) or 3
    owner:SetStatus(target, STATUSES[index % #STATUSES + 1])
end

local priorityColumnWidth = tw("priority 10") + 16

function PlayerList:Draw(x, y, w, z)
    self.LastFrame = Library.Frame
    local lx, lw = x, w
    if self.Selected and not self.Selected.Parent then self:Select(nil) end

    local sy = y + 4
    local focused = Library.Typing == self
    local sHov = inside(lx, sy, lw, PL_SEARCH_H)
    self.SearchHoverAmount = approach(self.SearchHoverAmount or 0, sHov and 1 or 0, 16)
    self.SearchFocusAmount = approach(self.SearchFocusAmount or (focused and 1 or 0), focused and 1 or 0, 16)
    drawField(self.Search, lx, sy, lw, PL_SEARCH_H,
        Theme.Field:Lerp(Theme.FieldHover, self.SearchHoverAmount * 0.35),
        Theme.FieldBorder:Lerp(Theme.FieldBorderHover, self.SearchHoverAmount):Lerp(Theme.Accent, self.SearchFocusAmount), z)
    local q = self.Query
    if q == "" and not focused then
        text(self.SText, "search players...", lx + 9, tY(sy + 11), Theme.TextDim, z + 4)
    else
        local shown = q
        while #shown > 0 and tw(shown) > lw - 22 do shown = shown:sub(2) end
        text(self.SText, shown, lx + 9, tY(sy + 11), Theme.TextBright, z + 4)
        if focused and (frameClock % 1) < 0.55 then
            rect(self.Caret, lx + 10 + tw(shown), sy + 5, 1, PL_SEARCH_H - 10, Theme.TextBright, z + 4)
        end
    end
    if not self.SearchHandler then
        local playerList = self
        self.SearchHandler = function() Library.Typing = playerList end
    end
    hit(lx, sy, lw, PL_SEARCH_H, 1, self.SearchHandler)

    local players = self:Filtered()
    local hy = sy + PL_SEARCH_H + 6
    local teamX = lx + floor(lw * 0.5)
    text(self.HCount, tostring(#players), lx + 6, tY(hy + 10), Theme.AccentText, z + 1)
    text(self.HName, "player", lx + 32, tY(hy + 10), Theme.TextDim, z + 1)
    text(self.HTeam, "team", teamX, tY(hy + 10), Theme.TextDim, z + 1)
    text(self.HStatus, "status", lx + lw - 12 - tw("status"), tY(hy + 10), Theme.TextDim, z + 1)

    local by = hy + PL_HEAD_H
    local bh = self.Rows * PL_ROW + 6
    drawField(self.List, lx, by, lw, bh, Theme.Body, Theme.FieldBorder, z)

    local maxScroll = max(#players - self.Rows, 0)
    self.Scroll = clamp(self.Scroll, 0, maxScroll)
    self.MaxScroll = maxScroll
    if inside(lx, by, lw, bh) then Library.ScrollHover = self end

    if #players == 0 then
        local msg = "no players found"
        text(self.Empty, msg, lx + floor(lw / 2 - tw(msg) / 2), tY(by + floor(bh / 2)), Theme.TextDim, z + 4)
    end

    for i = 1, self.Rows do
        local plr = players[i + self.Scroll]
        if plr then
            local sl = self:Slot(i)
            local ry = by + 3 + (i - 1) * PL_ROW
            local hov = inside(lx + 2, ry, lw - 4, PL_ROW)
            local sel = self.Selected == plr
            if sl.Player ~= plr then
                sl.Player = plr
                sl.HoverAmount = 0
                sl.SelectedAmount = 0
                sl.StatusHoverAmount = 0
            end
            sl.HoverAmount = approach(sl.HoverAmount or 0, hov and 1 or 0, 18)
            sl.SelectedAmount = approach(sl.SelectedAmount or 0, sel and 1 or 0, 16)
            local highlightAmount = max(sl.SelectedAmount, sl.HoverAmount * 0.65)
            if highlightAmount > 0.01 then
                rect(sl.Hl, lx + 3, ry, lw - 6, PL_ROW, Theme.RowHover:Lerp(Theme.TabActive, sl.SelectedAmount), z + 3, highlightAmount)
            end
            if sl.SelectedAmount > 0.01 then rect(sl.Bar, lx + 3, ry, 2, PL_ROW, Theme.Accent, z + 4, sl.SelectedAmount) end
            local clickState = sl.ClickState
            clickState.Player = plr
            clickState.MenuX, clickState.MenuY = lx + lw - 6, ry + PL_ROW - 1
            hit(lx + 2, ry, lw - 4, PL_ROW, 1, selectPlayerSlot, selectPlayerSlot, clickState, clickState)

            rect(sl.Av, lx + 7, ry + 3, 18, 18, Theme.Tree, z + 4)
            if sl.AvatarPlayerId ~= plr.UserId then
                sl.AvatarPlayerId = plr.UserId
                sl.AvatarUrl = "rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=48&h=48"
            end
            img(sl.AvImg, sl.AvatarUrl, lx + 7, ry + 3, 18, 18, z + 6)

            local isMe = plr == LocalPlayer
            text(sl.Name, fit(plr.Name, teamX - (lx + 32) - 8), lx + 32, tY(ry + 12),
                isMe and Theme.AccentText or Theme.TextBright, z + 6)

            local team = plr.Team
            text(sl.Team, fit(team and team.Name or "none", (lx + lw - priorityColumnWidth) - teamX - 6), teamX, tY(ry + 12),
                team and plr.TeamColor.Color or Theme.TextDim, z + 6)

            local status = isMe and "you" or Library:GetPlayerStatus(plr)
            local sCol = isMe and Theme.TextDim or STATUS_COLORS[status] or STATUS_COLORS.neutral
            if status == "priority" then
                local priorityValue = Library:GetPlayerPriority(plr)
                if sl.PriorityValue ~= priorityValue then
                    sl.PriorityValue = priorityValue
                    sl.PriorityText = "priority " .. priorityValue
                end
                status = sl.PriorityText
            end
            local statusWidth = tw(status)
            local sx = lx + lw - 12 - statusWidth
            local stHov = not isMe and inside(sx - 4, ry, statusWidth + 8, PL_ROW)
            sl.StatusHoverAmount = approach(sl.StatusHoverAmount or 0, stHov and 1 or 0, 16)
            text(sl.Status, status, sx, tY(ry + 12), sCol:Lerp(Theme.White, sl.StatusHoverAmount * 0.35), z + 6)
            if not isMe then
                hit(sx - 4, ry, lw - (sx - lx) + 4, PL_ROW, 1, openPlayerStatusMenu, cyclePlayerStatus, clickState, clickState)
            end
        end
    end

    if maxScroll > 0 then
        local trackH = bh - 8
        local thumbH = max(floor(trackH * self.Rows / #players), 12)
        local ty = by + 4 + floor((trackH - thumbH) * (self.Scroll / maxScroll))
        rect(self.Track, lx + lw - 6, by + 4, 2, trackH, Theme.Track, z + 4)
        rect(self.Thumb, lx + lw - 6, ty, 2, thumbH, Theme.Accent, z + 5)
    end
    return self:Height()
end

function PlayerList:SetStatus(plr, status)
    Library:SetPlayerStatus(plr, status)
end

function PlayerList:Select(plr)
    if self.Selected == plr then return end
    self.Selected = plr
    safe(self.OnSelect, plr)
end

local playerStatusMenuWidth = tw("priority") + 22
function PlayerList:DrawMenu(menu, z)
    if self.LastFrame ~= Library.Frame or not menu.Target or not menu.Target.Parent then
        Library.Popup = nil
        return
    end
    local items = self.StatusMenuItems
    if not items then
        items = {}
        for index, statusName in ipairs(STATUSES) do
            local playerList = self
            items[index] = {
                Text = statusName,
                Fn = function()
                    if playerList.Menu.Target then playerList:SetStatus(playerList.Menu.Target, statusName) end
                end,
            }
        end
        self.StatusMenuItems = items
    end
    drawMenuList(items, menu.AX - playerStatusMenuWidth, menu.AY, playerStatusMenuWidth, z, Library:GetPlayerStatus(menu.Target), STATUS_COLORS)
end

function Section:PlayerList(o)
    o = o or {}
    local pl = setmetatable({
        Rows = o.Rows or 8, Query = "", Scroll = 0, Callback = o.Callback, OnSelect = o.OnSelect, Slots = {},
        Search = Field(), SText = Tx(), Caret = Sq(),
        HName = Tx(), HTeam = Tx(), HStatus = Tx(), HCount = Tx(), Empty = Tx(),
        List = Field(), Track = Sq(), Thumb = Sq(),
    }, PlayerList)
    pl.Menu = { DrawPopup = function(menu, z) pl:DrawMenu(menu, z) end }
    Library.PlayerLists = Library.PlayerLists or {}
    table.insert(Library.PlayerLists, pl)
    table.insert(self.Elements, pl)
    return pl
end

function Library:HandleTyping(input)
    local target = self.Typing
    local before = target.Query
    local kc = input.KeyCode
    if kc == Enum.KeyCode.Return or kc == Enum.KeyCode.Escape or kc == Enum.KeyCode.KeypadEnter then
        self.Typing = nil
    elseif kc == Enum.KeyCode.Backspace then
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl) then
            target.Query = ""
        else
            target.Query = target.Query:sub(1, -2)
        end
        target.Scroll = 0
    elseif kc == Enum.KeyCode.Space then
        target.Query = target.Query .. " "
    else
        local ch = KeyNames[kc.Name] or kc.Name
        if #ch == 1 and #target.Query < 32 then
            local shift = UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)
            if kc == Enum.KeyCode.Minus and shift then ch = "_" end
            target.Query = target.Query .. (shift and ch:upper() or ch:lower())
            target.Scroll = 0
        end
    end
    if target.Query ~= before and target.Changed then safe(target.Changed, target.Query) end
end

local Textbox = {}
Textbox.__index = Textbox
function Textbox:Height() return 30 end
function Textbox:Draw(x, y, w, z)
    local bx, by, bh = x, y + 3, 24
    if self.Name then bx = ctrlX(x, w) end
    local bw = x + w - bx
    local focused = Library.Typing == self
    local hov = inside(bx, by, bw, bh)
    self.HoverAmount = approach(self.HoverAmount or 0, (hov or focused) and 1 or 0, 18)
    self.FocusAmount = approach(self.FocusAmount or (focused and 1 or 0), focused and 1 or 0, 16)
    if self.Name then
        text(self.Label, fit(self.Name, bx - x - 8), x, tY(y + 15),
            Theme.Text:Lerp(Theme.TextBright, max(self.HoverAmount, self.FocusAmount * 0.6)), z + 1)
    end
    drawField(self.Box, bx, by, bw, bh, CurBg:Lerp(Theme.Field, 0.25 + self.HoverAmount * 0.25 + self.FocusAmount * 0.15),
        Theme.FieldBorder:Lerp(Theme.FieldBorderHover, self.HoverAmount):Lerp(Theme.AccentText, self.FocusAmount), z)
    local q = self.Query
    if q == "" and not focused then
        text(self.Text, fit(self.Placeholder, bw - 18), bx + 9, tY(by + 12), Theme.TextDim, z + 4)
    else
        local shown = q
        while #shown > 0 and tw(shown) > bw - 20 do shown = shown:sub(2) end
        text(self.Text, shown, bx + 9, tY(by + 12), Theme.TextBright, z + 4)
        if focused and (frameClock % 1) < 0.55 then
            rect(self.Caret, bx + 10 + tw(shown), by + 6, 1, bh - 12, Theme.TextBright, z + 4)
        end
    end
    if not self.FocusHandler then
        local textbox = self
        self.FocusHandler = function() Library.Typing = textbox end
    end
    hit(bx, by, bw, bh, 1, self.FocusHandler)
    return 30
end
function Textbox:Set(v) self.Query = tostring(v or "") end
function Textbox:Get() return self.Query end

function Section:Textbox(o)
    o = o or {}
    local tb = setmetatable({
        Name = o.Name, Query = o.Default or "", Placeholder = o.Placeholder or "", Scroll = 0,
        Changed = o.Changed or o.Callback,
        Label = Tx(), Box = Field(), Text = Tx(), Caret = Sq(),
    }, Textbox)
    table.insert(self.Elements, tb)
    return tb
end

local Buttons = {}
Buttons.__index = Buttons
function Buttons:Height() return 30 end
function Buttons:Draw(x, y, w, z)
    local n, gap = #self.List, 6
    local bw = floor((w - gap * (n - 1)) / n)
    for i, b in ipairs(self.List) do
        local bx = x + (i - 1) * (bw + gap)
        local width = (i == n) and (x + w - bx) or bw
        local by, bh = y + 3, 24
        local hov = inside(bx, by, width, bh)
        b.HoverAmount = approach(b.HoverAmount or 0, hov and 1 or 0, 18)
        b.PressAmount = approach(b.PressAmount or 0, 0, 14)
        local pressOffset = floor(b.PressAmount + 0.5)
        local flash = clamp(1 - (frameClock - (b.Clicked or -10)) / 0.35, 0, 1)
        drawField(b.Box, bx, by + pressOffset, width, bh - pressOffset,
            Theme.Field:Lerp(Theme.FieldHover, b.HoverAmount),
            Theme.FieldBorder:Lerp(Theme.FieldBorderHover, b.HoverAmount):Lerp(Theme.AccentText, flash), z)
        local label = fit(b.Name, width - 12)
        text(b.Label, label, bx + floor(width / 2 - tw(label) / 2), tY(by + 12 + pressOffset),
            Theme.Text:Lerp(Theme.TextBright, b.HoverAmount):Lerp(Theme.AccentText, flash), z + 3)
        if not b.ClickHandler then
            b.ClickHandler = function()
                b.Clicked = os.clock()
                b.PressAmount = 1
                safe(b.Callback)
            end
        end
        hit(bx, by, width, bh, 1, b.ClickHandler)
    end
    return 30
end

function Section:Buttons(list)
    local row = setmetatable({ List = {} }, Buttons)
    for _, b in ipairs(list) do
        table.insert(row.List, {
            Name = b[1] or b.Name, Callback = b[2] or b.Callback,
            Box = Field(), Label = Tx(),
        })
    end
    table.insert(self.Elements, row)
    return row
end
function Section:Button(name, callback) return self:Buttons({ { name, callback } }) end

function Buttons:SetText(textValue, i)
    local b = self.List[i or 1]
    if b then b.Name = tostring(textValue) end
end

local ListBox = {}
ListBox.__index = ListBox
local LB_ROW = 18
local function chooseListBoxRow(state)
    state.Owner.Selected = state.Item
    safe(state.Owner.Callback, state.Item)
end
function ListBox:Height() return self.Rows * LB_ROW + 6 + 8 end
function ListBox:Draw(x, y, w, z)
    if frameClock - (self.LastRefresh or -10) > 1.5 then self:Refresh() end
    local lx, ly, lw = x, y + 4, w
    local lh = self.Rows * LB_ROW + 6
    drawField(self.Box, lx, ly, lw, lh, Theme.Body, Theme.FieldBorder, z)

    local items = self.Items
    self.MaxScroll = max(#items - self.Rows, 0)
    self.Scroll = clamp(self.Scroll, 0, self.MaxScroll)
    if inside(lx, ly, lw, lh) then Library.ScrollHover = self end
    if #items == 0 then
        text(self.Empty, self.EmptyText, lx + floor(lw / 2 - tw(self.EmptyText) / 2), tY(ly + floor(lh / 2)), Theme.TextDim, z + 4)
    end
    for i = 1, self.Rows do
        local item = items[i + self.Scroll]
        if item then
            local r = self.RowObjs[i]
            if not r then
                r = { Hl = Sq(), Text = Tx(), State = { Owner = self, Item = nil } }
                self.RowObjs[i] = r
            end
            r.State.Item = item
            local ry = ly + 3 + (i - 1) * LB_ROW
            local sel = self.Selected == item
            local hov = inside(lx + 2, ry, lw - 4, LB_ROW)
            if r.Item ~= item then
                r.Item = item
                r.HoverAmount = 0
                r.SelectedAmount = 0
            end
            r.HoverAmount = approach(r.HoverAmount or 0, hov and 1 or 0, 18)
            r.SelectedAmount = approach(r.SelectedAmount or 0, sel and 1 or 0, 16)
            local highlightAmount = max(r.SelectedAmount, r.HoverAmount * 0.65)
            if highlightAmount > 0.01 then
                rect(r.Hl, lx + 3, ry, lw - 6, LB_ROW, Theme.RowHover:Lerp(Theme.TabActive, r.SelectedAmount), z + 3, highlightAmount)
            end
            local labelColor = Theme.Text:Lerp(Theme.TextBright, r.HoverAmount):Lerp(Theme.AccentText, r.SelectedAmount)
            text(r.Text, fit(item, lw - 18), lx + 9, tY(ry + 9), labelColor, z + 4)
            hit(lx + 2, ry, lw - 4, LB_ROW, 1, chooseListBoxRow, nil, r.State)
        end
    end
    if self.MaxScroll > 0 then
        local trackH = lh - 8
        local thumbH = max(floor(trackH * self.Rows / #items), 10)
        local ty = ly + 4 + floor((trackH - thumbH) * (self.Scroll / self.MaxScroll))
        rect(self.Track, lx + lw - 6, ly + 4, 2, trackH, Theme.Track, z + 4)
        rect(self.Thumb, lx + lw - 6, ty, 2, thumbH, Theme.Accent, z + 5)
    end
    return self:Height()
end
function ListBox:Refresh()
    self.LastRefresh = frameClock
    self.Items = self.Source and self.Source() or self.Items
    if self.Selected and not table.find(self.Items, self.Selected) then self.Selected = nil end
end

function Section:ListBox(o)
    o = o or {}
    local lb = setmetatable({
        Rows = o.Rows or 6, Items = o.Items or {}, Source = o.Source, Callback = o.Callback, Scroll = 0,
        EmptyText = o.EmptyText or "empty", RowObjs = {},
        Box = Field(), Empty = Tx(), Track = Sq(), Thumb = Sq(),
    }, ListBox)
    table.insert(self.Elements, lb)
    return lb
end

function Section:Label(textValue)
    local l = setmetatable({ Text = textValue or "label", Label = Tx() }, Label)
    table.insert(self.Elements, l)
    return l
end

local ClipTop, ClipBottom = nil, nil
local GroupMeta

local function drawClipped(el, x, y, w, z)
    if ClipTop and getmetatable(el) ~= GroupMeta then
        local eh = el:Height()
        if y < ClipTop or y + eh > ClipBottom then return eh end
    end
    return el:Draw(x, y, w, z)
end

local Group = setmetatable({}, { __index = Section })
Group.__index = Group
GroupMeta = Group

function Toggle:Nest()
    local container = self.Container
    local g = setmetatable({
        Elements = {}, Parent = self, Page = container.Page,
        Open = self.Value and 1 or 0, Guide = Sq(),
    }, Group)
    local idx = table.find(container.Elements, self) or #container.Elements
    while container.Elements[idx + 1] and getmetatable(container.Elements[idx + 1]) == Group
        and container.Elements[idx + 1].Parent == self do
        idx = idx + 1
    end
    table.insert(container.Elements, idx + 1, g)
    return g
end
Toggle.Nested = Toggle.Nest

function Group:FullHeight()
    if self.HeightFrame == Library.Frame then return self.CachedFullHeight end
    local total = 0
    for _, el in ipairs(self.Elements) do total = total + el:Height() end
    self.HeightFrame = Library.Frame
    self.CachedFullHeight = total
    return total
end

function Group:Height()
    return self:FullHeight() * (self.Open or 0)
end

function Group:Draw(x, y, w, z)
    local target = self.Parent.Value and 1 or 0
    self.Open = approach(self.Open or target, target, 11)
    local open = self.Open
    if open <= 0.001 then return 0 end

    local full = self:FullHeight()
    local eased = 1 - (1 - open) ^ 2
    local reveal = full * eased
    local INDENT = 14

    local gTop, gBot = y - 5, y + reveal - 8
    if ClipTop then gTop, gBot = max(gTop, ClipTop), min(gBot, ClipBottom) end
    if gBot > gTop then rect(self.Guide, x + floor(CHECK / 2), gTop, 1, gBot - gTop, Theme.Tree, z, eased) end

    local acc = 0
    for _, el in ipairs(self.Elements) do
        local eh = el:Height()
        local frac = eh > 0 and clamp((reveal - acc) / eh, 0, 1) or 1
        if frac > 0 then
            local sF, sO, sN = FadeMul, OffY, NoHits
            FadeMul = sF * frac * frac
            OffY = sO - floor((1 - frac) * 6 + 0.5)
            NoHits = sN or frac < 0.95
            drawClipped(el, x + INDENT, y + acc, w - INDENT, z)
            FadeMul, OffY, NoHits = sF, sO, sN
        end
        acc = acc + eh
    end
    return reveal
end

function Section:Draw(x, y, w, z)
    if self.Plain then
        local sBg, sCtrl = CurBg, CtrlLeft
        CurBg, CtrlLeft = Theme.Body, x + floor(w * CTRL_FRAC_PLAIN)
        local ey = y
        for _, el in ipairs(self.Elements) do ey = ey + drawClipped(el, x, ey, w, z + 5) end
        CurBg, CtrlLeft = sBg, sCtrl
        return ey - y
    end

    local contentH = GROUP_PAD_T + GROUP_PAD_B
    for _, el in ipairs(self.Elements) do contentH = contentH + el:Height() end

    local maxBottom = self.Room or self.Page.MaxBottom
    local availBody = max((maxBottom and (maxBottom - y) or math.huge) - TITLE_H, 40)
    local scrollable = contentH > availBody + 0.5
    local bodyH = scrollable and availBody or max(contentH, min(self.Height or 0, availBody))
    self.ContentH = min(contentH, availBody)
    self.MaxScroll = scrollable and (contentH - availBody) or 0
    self.ScrollStep = ROW_H
    self.Scroll = clamp(self.Scroll or 0, 0, self.MaxScroll)
    self.ScrollAnim = clamp(approach(self.ScrollAnim or self.Scroll, self.Scroll, 18), 0, self.MaxScroll)
    local by = y + TITLE_H
    if scrollable and inside(x, by, w, bodyH) then Library.ScrollHover = self end

    local titleHovered = inside(x, y - 2, w, TITLE_H + 2) and not NoHits
    local draggingSection = Library.SectionDrag and Library.SectionDrag.Sec == self
    self.TitleHoverAmount = approach(self.TitleHoverAmount or 0, (titleHovered or draggingSection) and 1 or 0, 16)
    text(self.Title, self.Name, x + 3, tY(y + 11), Theme.AccentText:Lerp(Theme.TextBright, self.TitleHoverAmount * 0.7), z + 2)
    drawGlow(self.Glow, x, by - BAR_H, w, BAR_H, z + 2)
    drawShadow(self.Shadow, x, by, w, bodyH, z, 0.72)
    rect(self.Bg, x, by, w, bodyH, Theme.Group, z)

    local ix, iw = x + GROUP_PAD_X, w - GROUP_PAD_X * 2 - (scrollable and 4 or 0)
    local sTop, sBot, sBg, sCtrl = ClipTop, ClipBottom, CurBg, CtrlLeft
    CurBg, CtrlLeft = Theme.Group, ix + floor(iw * CTRL_FRAC_GROUP)
    if scrollable then
        ClipTop, ClipBottom = by + 2, by + bodyH - 2
        if sTop then ClipTop, ClipBottom = max(ClipTop, sTop), min(ClipBottom, sBot) end
    end
    local ey = by + GROUP_PAD_T - (scrollable and floor(self.ScrollAnim + 0.5) or 0)
    for _, el in ipairs(self.Elements) do
        ey = ey + drawClipped(el, ix, ey, iw, z + 5)
    end
    ClipTop, ClipBottom, CurBg, CtrlLeft = sTop, sBot, sBg, sCtrl

    if scrollable then
        local trackY, trackH = by + 5, bodyH - 10
        local thumbH = max(floor(trackH * availBody / contentH), 14)
        local ty = trackY + floor((trackH - thumbH) * (self.ScrollAnim / self.MaxScroll))
        rect(self.Track, x + w - 6, trackY, 2, trackH, Theme.Track, z + 4)
        rect(self.Thumb, x + w - 6, ty, 2, thumbH, Theme.Accent, z + 5)
    end
    local h = TITLE_H + bodyH
    self.RX, self.RY, self.RW, self.RH = x, y, w, h

    if not self.DragHandler then
        self.DragHandler = function()
            local section = self
            local ox, oy = Library.MX - section.RX, Library.MY - section.RY
            Library.SectionDrag = { Sec = section, Page = section.Page, OX = ox, OY = oy }
            Library.Popup = nil
            Library.Dragging = function() end
            Library.DragEnd = function()
                local dragState = Library.SectionDrag
                Library.SectionDrag = nil
                if dragState then dragState.Page:Drop(dragState.Sec, Library.MX, Library.MY) end
            end
        end
    end
    hit(x, y - 2, w, TITLE_H + 2, 1, self.DragHandler)

    local gx, gy = x + w - 11, y + h - 11
    local gHov = inside(gx - 2, gy - 2, 13, 13) or Library.Resizing == self
    self.GripA = approach(self.GripA or 0, gHov and 1 or 0, 14)
    if self.GripA > 0.01 then
        for i = 1, 3 do
            rect(self.Grip[i], x + w - 4 - (i - 1) * 3, y + h - 4, 1, 1, Theme.AccentText, z + 6, self.GripA)
            rect(self.Grip[i + 3], x + w - 4, y + h - 4 - (i - 1) * 3, 1, 1, Theme.AccentText, z + 6, self.GripA)
        end
        rect(self.Grip[7], x + w - 7, y + h - 7, 1, 1, Theme.AccentText, z + 6, self.GripA)
    end
    if not self.ResizeHandler then
        self.ResizeHandler = function()
            local section = self
            local startY, startH = Library.MY, section.DrawHeight
            local startX, startW = Library.MX, section.DrawWidth
            Library.Resizing = section
            Library.Dragging = function(mx, my)
                local room = section.Room or section.Page.MaxBottom
                local limit = room and (room - section.RY - TITLE_H) or math.huge
                section.Height = clamp(startH + (my - startY), section.ContentH or 0, max(limit, section.ContentH or 0))
                section.Page:ResizeColumn(section.Col, startW + (mx - startX))
            end
            Library.DragEnd = function() Library.Resizing = nil end
        end
    end
    self.DrawHeight, self.DrawWidth = bodyH, w
    hit(gx - 2, gy - 2, 13, 13, 1, self.ResizeHandler)
    return h
end

local Page = {}
Page.__index = Page

local function newPage(name, columns)
    return setmetatable({
        Name = name, Sections = {}, Tops = {}, Subs = {}, Columns = columns or 2, Fracs = {},
        Label = Tx(), HoverPill = RRect(3),
        Ghost = SqLine(), Ghost2 = SqLine(), Target = SqLine(),
    }, Page)
end

local sectionIds = 0
function Page:Section(name, side)
    sectionIds = sectionIds + 1
    local s = setmetatable({
        Id = sectionIds, IdText = tostring(sectionIds), Name = name or "section", Side = side or 1, Elements = {}, Page = self,
        Bg = Sq(), Glow = Glow(), Title = Tx(), Grip = {}, Track = Sq(), Thumb = Sq(), Shadow = Shadow(0, 0.72),
    }, Section)
    for i = 1, 7 do s.Grip[i] = Sq() end
    table.insert(self.Sections, s)
    return s
end

function Section:SetName(name)
    self.Name = tostring(name)
end

function Section:ShowIf(fn)
    self.Condition = fn
    return self
end

function Section:IsShown()
    if not self.Condition then return true end
    if self.ConditionFrame == Library.Frame then return self.ConditionValue end
    local condition = self.Condition
    local ok, v = pcall(condition)
    self.ConditionFrame = Library.Frame
    self.ConditionValue = ok and v and true or false
    return self.ConditionValue
end

function Page:Top(side)
    local s = setmetatable({ Name = "", Side = side or 1, Elements = {}, Page = self, Plain = true }, Section)
    table.insert(self.Tops, s)
    return s
end

function Page:SubTab(name, columns)
    local p = newPage(name, columns or self.Columns)
    table.insert(self.Subs, p)
    if not self.ActiveSub then self.ActiveSub = p end
    return p
end

function Page:GetFracs()
    local cols, f = self.Columns, self.Fracs
    if #f ~= cols then
        table.clear(f)
        for i = 1, cols do f[i] = 1 / cols end
    end
    return f
end

function Page:ResizeColumn(c, newW)
    local cols = self.Columns
    if not c or c >= cols or not self.LastW then return end
    local f = self:GetFracs()
    local avail = self.LastW
    local pair = f[c] + f[c + 1]
    local minF = min(150 / avail, pair / 2)
    local nf = clamp(newW / avail, minF, pair - minF)
    f[c], f[c + 1] = nf, pair - nf
end

function Page:Drop(sec, mx, my)
    if sec.RX and mx >= sec.RX and mx < sec.RX + sec.RW
        and my >= sec.RY - 6 and my < sec.RY + sec.RH then
        return
    end
    for i, other in ipairs(self.Sections) do
        if other ~= sec and other.RX and mx >= other.RX and mx < other.RX + other.RW
            and my >= other.RY - 6 and my < other.RY + other.RH then
            local j = table.find(self.Sections, sec)
            self.Sections[i], self.Sections[j] = sec, other
            sec.Side, other.Side = other.Side, sec.Side
            return
        end
    end
    for c, col in ipairs(self.ColRects or {}) do
        if mx >= col.x and mx < col.x + col.w then
            local j = table.find(self.Sections, sec)
            table.remove(self.Sections, j)
            table.insert(self.Sections, sec)
            sec.Side = c
            return
        end
    end
end

function Page:Draw(x, y, w, z)
    local cols = self.Columns
    local avail = w - COL_GAP * (cols - 1)
    self.LastW = avail
    local f = self:GetFracs()
    local colX = self.ColX or {}
    self.ColX = colX
    local colW = self.ColW or {}
    self.ColW = colW
    local colRects = self.ColRects or {}
    self.ColRects = colRects
    local cx = x
    for c = 1, cols do
        colX[c] = cx
        colW[c] = (c == cols) and (x + w - cx) or floor(avail * f[c])
        cx = cx + colW[c] + COL_GAP
        local rectEntry = colRects[c]
        if not rectEntry then
            rectEntry = {}
            colRects[c] = rectEntry
        end
        rectEntry.x, rectEntry.w = colX[c], colW[c]
    end

    local band = 0
    for _, s in ipairs(self.Tops) do
        if s:IsShown() then
            local c = clamp(s.Side, 1, cols)
            band = max(band, s:Draw(colX[c], y, colW[c], z))
        end
    end
    if band > 0 then y = y + band + 10 else y = y + 11 end

    local shown = self.ShownBuffer or {}
    self.ShownBuffer = shown
    table.clear(shown)
    local keyParts = self.KeyBuffer or {}
    self.KeyBuffer = keyParts
    table.clear(keyParts)
    for _, sec in ipairs(self.Sections) do
        if sec:IsShown() then
            shown[#shown + 1] = sec
            keyParts[#keyParts + 1] = sec.IdText
        else
            sec.RX = nil
        end
    end
    table.sort(keyParts)
    local key = table.concat(keyParts, ",")
    if self.ShownKey ~= nil and self.ShownKey ~= key then self.SwapFade = 0 end
    self.ShownKey = key
    self.SwapFade = approach(self.SwapFade or 1, 1, 10)
    local sF0, sO0 = FadeMul, OffY
    FadeMul, OffY = sF0 * self.SwapFade, sO0 + floor((1 - self.SwapFade) * 6 + 0.5)

    local drag = Library.SectionDrag
    local colY = self.ColY or {}
    self.ColY = colY
    local below = self.Below or {}
    self.Below = below
    for c = 1, cols do
        colY[c] = nil
        below[c] = 0
    end
    for _, sec in ipairs(shown) do
        local c = clamp(sec.Side, 1, cols)
        local need = TITLE_H + GROUP_PAD_T + GROUP_PAD_B + SECTION_GAP
        for _, el in ipairs(sec.Elements) do need = need + el:Height() end
        sec.Need = need
        below[c] = below[c] + need
    end
    for _, sec in ipairs(shown) do
        local c = clamp(sec.Side, 1, cols)
        below[c] = below[c] - sec.Need
        sec.Room = self.MaxBottom and self.MaxBottom - below[c]
        sec.Col = c
        local sy = colY[c] or y
        local dragging = drag and drag.Sec == sec
        local saved = FadeMul
        if dragging then FadeMul = saved * 0.35 end
        local h = sec:Draw(colX[c], sy, colW[c], z)
        FadeMul = saved
        colY[c] = sy + h + SECTION_GAP
    end
    FadeMul, OffY = sF0, sO0

    if drag and drag.Page == self then
        local sec = drag.Sec
        local gx, gy = Library.MX - drag.OX, Library.MY - drag.OY
        outline(self.Ghost2, gx - 1, gy - 1, sec.RW + 2, sec.RH + 2, Theme.Black, z + 40)
        outline(self.Ghost, gx, gy, sec.RW, sec.RH, Theme.Accent, z + 41)
        local mx, my = Library.MX, Library.MY
        for _, other in ipairs(self.Sections) do
            if other ~= sec and other.RX and mx >= other.RX and mx < other.RX + other.RW
                and my >= other.RY - 6 and my < other.RY + other.RH then
                outline(self.Target, other.RX - 2, other.RY - 2, other.RW + 4, other.RH + 4, Theme.AccentText, z + 39, 0.8)
                break
            end
        end
    end
end

local function titleWidth(name, suffix, size)
    local full = name .. suffix
    local wdt = tw(full, size, true)
    if Library.TitleWave then wdt = wdt + (#full - 1) * Library.LetterSpacing end
    return wdt
end

local function drawTitle(obj, name, suffix, x, y, z, size)
    local sufCol = Library.AccentSuffix and Theme.AccentText or Theme.TextBright
    if Library.TitleWave then
        local full = name .. suffix
        local t = frameClock * Library.WaveSpeed
        local spacing = Library.WaveSpacing
        local ls = Library.LetterSpacing
        local offsets = obj.TitleOffsets
        local characters = obj.TitleCharStrings
        if not offsets or obj.TitleCacheText ~= full or obj.TitleCacheSize ~= size then
            offsets = {}
            characters = {}
            for index = 1, #full do
                offsets[index] = tw(full:sub(1, index - 1), size, true)
                characters[index] = full:sub(index, index)
            end
            obj.TitleOffsets = offsets
            obj.TitleCharStrings = characters
            obj.TitleCacheText = full
            obj.TitleCacheSize = size
        end
        for index = 1, #full do
            local titleCharacter = obj.TitleChars[index]
            if not titleCharacter then
                titleCharacter = Tx()
                obj.TitleChars[index] = titleCharacter
            end
            local offsetY = math.sin(t - (index - 1) * spacing) * 2.5
            btext(titleCharacter, characters[index], x + offsets[index] + (index - 1) * ls, y + offsetY,
                index <= #name and Theme.TextBright or sufCol, z, size)
        end
    else
        btext(obj.TitleA, name, x, y, Theme.TextBright, z, size)
        btext(obj.TitleB, suffix, x + tw(name, size, true), y, sufCol, z, size)
    end
    return titleWidth(name, suffix, size)
end

local Window = {}
Window.__index = Window

function Library:Window(o)
    o = o or {}
    local vp = viewport()
    local W, H = (o.Size and o.Size.X) or 640, (o.Size and o.Size.Y) or min(640, floor(vp.Y - 60))
    local win = setmetatable({
        Name = o.Name or "owossium lib", Suffix = o.Suffix or "",
        X = o.Position and o.Position.X or floor(vp.X / 2 - W / 2),
        Y = o.Position and o.Position.Y or floor(vp.Y / 2 - H / 2),
        W = W, H = H, Tabs = {}, Columns = o.Columns or 2,
        HeadBox = PanelBox(), BodyBox = PanelBox(), Glow = Glow(), Shadow = Shadow(0, 1),
        TitleA = Tx(), TitleB = Tx(), TitleChars = {},
        Sep = Sq(), Pill = RRect(3), SubPill = RRect(3), SubSep = Sq(), Grip = { Sq(), Sq(), Sq() },
        MinW = (o.MinSize and o.MinSize.X) or 460, MinH = (o.MinSize and o.MinSize.Y) or 360,
    }, Window)
    table.insert(self.Windows, win)
    return win
end

function Window:Tab(name, columns)
    local p = newPage(name, columns or self.Columns)
    table.insert(self.Tabs, p)
    if not self.ActiveTab then self.ActiveTab = p end
    return p
end

local windowGripDots = { { 4, 4 }, { 8, 4 }, { 4, 8 } }

function Window:Draw()
    local x, y, W, H = self.X, self.Y, self.W, self.H
    local z = 10
    local by, bh = y + HEADER_H + PANEL_GAP, H - HEADER_H - PANEL_GAP
    if not self.StartDragHandler then
        self.StartDragHandler = function()
            local window = self
            local offsetX, offsetY = Library.MX - window.X, Library.MY - window.Y
            Library.Dragging = function(mx, my) window.X, window.Y = floor(mx - offsetX), floor(my - offsetY) end
        end
    end
    local startDrag = self.StartDragHandler

    drawShadow(self.Shadow, x, y, W, H, z + 1, 1)
    drawPanelBox(self.HeadBox, x, y, W, HEADER_H, Theme.Header, z)
    drawGlow(self.Glow, x, y, W, ACCENT_H, z + 3)
    hit(x, y, W, HEADER_H, 1, startDrag)

    local cy = y + ACCENT_H + floor((HEADER_H - ACCENT_H) / 2) + 1
    local ts = Library.TitleSize
    local titleW = drawTitle(self, self.Name, self.Suffix, x + 23, tY(cy, ts), z + 6, ts)
    local sepX = x + 23 + titleW + 24
    rect(self.Sep, sepX, cy - 15, 1, 31, Theme.Separator, z + 3)

    local tx = sepX + 22
    local pillT, pillW
    for _, tab in ipairs(self.Tabs) do
        local nameW = tw(tab.Name, Library.TabSize, true)
        local px, pw = tx - 9, nameW + 18
        local active = self.ActiveTab == tab
        local hov = inside(px, cy - 12, pw, 24)
        tab.Hl = approach(tab.Hl or (active and 1 or 0), active and 1 or 0, 14)
        tab.Hv = approach(tab.Hv or 0, hov and 1 or 0, 16)
        if active then pillT, pillW = px - x, pw end
        if tab.Hv > 0.01 and not active then
            rect(tab.HoverPill, px, cy - 12, pw, 24, Theme.TabActive, z + 3, tab.Hv * 0.5)
        end
        btext(tab.Label, tab.Name, tx, tY(cy, Library.TabSize), Theme.TabText:Lerp(Theme.TextBright, max(tab.Hl, tab.Hv)), z + 6, Library.TabSize)
        if not tab.ClickHandler then
            local window, page = self, tab
            tab.ClickHandler = function()
                if window.ActiveTab ~= page then
                    window.ActiveTab = page
                    Library.Popup = nil
                end
            end
        end
        hit(px, cy - 12, pw, 24, 1, tab.ClickHandler)
        tx = tx + nameW + 20
    end
    self.NeedW = (tx - 20 + 9 + 14) - x
    if pillT then
        self.PillX = approach(self.PillX or pillT, pillT, 18)
        self.PillW = approach(self.PillW or pillW, pillW, 18)
        rect(self.Pill, x + self.PillX, cy - 12, self.PillW, 24, Theme.TabActive, z + 4)
    end

    drawPanelBox(self.BodyBox, x, by, W, bh, Theme.Body, z)
    hit(x, by, W, bh, 1, startDrag)

    local tab = self.ActiveTab
    local cx, top, cw = x + CONTENT_PAD, by + 14, W - CONTENT_PAD * 2
    if tab and #tab.Subs > 0 then
        local sx, sy = cx, by + 11
        local spT, spW
        for _, sub in ipairs(tab.Subs) do
            local pw = tw(sub.Name) + 18
            local sel = tab.ActiveSub == sub
            local hov = inside(sx, sy, pw, 22)
            sub.Hl = approach(sub.Hl or (sel and 1 or 0), sel and 1 or 0, 14)
            sub.Hv = approach(sub.Hv or 0, hov and 1 or 0, 16)
            if sel then spT, spW = sx - x, pw end
            if sub.Hv > 0.01 and not sel then
                rect(sub.HoverPill, sx, sy, pw, 22, Theme.TabActive, z + 3, sub.Hv * 0.5)
            end
            text(sub.Label, sub.Name, sx + 9, tY(sy + 11),
                Theme.TextDim:Lerp(Theme.Text, sub.Hv):Lerp(Theme.TextBright, sub.Hl), z + 6)
            if not sub.ClickHandler then
                local ownerPage, subPage = tab, sub
                sub.ClickHandler = function()
                    if ownerPage.ActiveSub ~= subPage then
                        ownerPage.ActiveSub = subPage
                        Library.Popup = nil
                    end
                end
            end
            hit(sx, sy, pw, 22, 1, sub.ClickHandler)
            sx = sx + pw + 4
        end
        if spT then
            tab.SubPillX = approach(tab.SubPillX or spT, spT, 18)
            tab.SubPillW = approach(tab.SubPillW or spW, spW, 18)
            rect(self.SubPill, x + tab.SubPillX, sy, tab.SubPillW, 22, Theme.TabActive, z + 4)
        end
        rect(self.SubSep, cx, sy + 30, cw, 1, Theme.Separator, z + 3)
        top = sy + 43
    end

    local page = tab and (tab.ActiveSub or tab)
    if page then
        if page ~= self.LastPage then
            self.LastPage = page
            self.Fade = 0
        end
        self.Fade = approach(self.Fade or 1, 1, 9)
        local sF, sO = FadeMul, OffY
        FadeMul, OffY = sF * self.Fade, sO + floor((1 - self.Fade) * 8 + 0.5)
        page.MaxBottom = by + bh - 14
        page:Draw(cx, top, cw, z + 8)
        FadeMul, OffY = sF, sO
    end

    local gHov = inside(x + W - 14, y + H - 14, 14, 14) or Library.Resizing == self
    self.GripA = approach(self.GripA or 0, gHov and 1 or 0.4, 14)
    for i, dot in ipairs(windowGripDots) do
        rect(self.Grip[i], x + W - dot[1] - 2, y + H - dot[2] - 2, 2, 2,
            gHov and Theme.AccentText or Theme.Tree, z + 6, self.GripA)
    end
    if not self.ResizeHandler then
        self.ResizeHandler = function()
            local window = self
            local startX, startY, startW, startH = Library.MX, Library.MY, window.W, window.H
            Library.Resizing = window
            Library.Dragging = function(mx, my)
                local vp = viewport()
                local minW = max(window.MinW, window.NeedW or 0)
                window.W = floor(clamp(startW + (mx - startX), minW, max(minW, vp.X - window.X)))
                window.H = floor(clamp(startH + (my - startY), window.MinH, max(window.MinH, vp.Y - window.Y)))
            end
            Library.DragEnd = function() Library.Resizing = nil end
        end
    end
    hit(x + W - 14, y + H - 14, 14, 14, 1, self.ResizeHandler)
    if self.NeedW and self.W < self.NeedW then self.W = self.NeedW end
end

local function startPanelDrag(obj)
    return function()
        local panel = obj
        panel.Centered = false
        panel.Anchor = nil
        local offsetX, offsetY = Library.MX - panel.X, Library.MY - panel.Y
        Library.Dragging = function(mx, my) panel.X, panel.Y = floor(mx - offsetX), floor(my - offsetY) end
    end
end

function Library:Watermark(o)
    o = o or {}
    local wm = {
        Name = o.Name or "owossium lib", Suffix = o.Suffix or "",
        X = (o.Position and o.Position.X) or 0, Y = (o.Position and o.Position.Y) or 10,
        Anchor = (o.Position == nil) and "right" or nil,
        Visible = true, Panel = Strip(), Text = Tx(),
        Fps = 0, Ping = 0,
    }
    self.WatermarkObj = wm
    if self.Options.ui_watermark then self.Options.ui_watermark:Set(true) end
    return wm
end

local clockCacheSecond, clockCacheText = nil, ""
local function clockText()
    local second = floor(frameClock)
    if clockCacheSecond == second then return clockCacheText end
    local ok, t = pcall(os.date, "*t")
    if not ok then return "" end
    clockCacheSecond = second
    clockCacheText = string.format("%d:%02d:%02d %s", (t.hour - 1) % 12 + 1, t.min, t.sec, t.hour < 12 and "am" or "pm")
    return clockCacheText
end

local function drawWatermark(wm)
    local size = Library.WatermarkSize
    local str = string.format("%s%s | %s | delay: %dms | %dfps | %s",
        wm.Name, wm.Suffix, LocalPlayer and LocalPlayer.Name or "user", wm.Ping, wm.Fps, clockText())
    local PADX, BODY_H = 8, 19
    local w, h = tw(str, size) + PADX * 2, STRIP_BAR + BODY_H
    if wm.Anchor == "right" then
        wm.X = floor(viewport().X - w - 10)
    end
    drawStrip(wm.Panel, wm.X, wm.Y, w, h, 1)
    wm.W, wm.H = w, h
    text(wm.Text, str, wm.X + PADX, tY(wm.Y + STRIP_BAR + floor(BODY_H / 2), size), Theme.TextBright, 6, size)
    if Library.Open then
        wm.DragHandler = wm.DragHandler or startPanelDrag(wm)
        hit(wm.X, wm.Y, w, h, 1, wm.DragHandler)
    end
end

Library.Notifications = {}
local NotifPool = {}

function Library:Notify(content, duration, color)
    local n = table.remove(NotifPool) or { Panel = Strip(), Texts = {} }
    if type(content) == "table" then
        n.Segs = content
    else
        n.Segs = { { tostring(content), color } }
    end
    n.Start, n.Duration, n.Y = os.clock(), duration or 4, nil
    table.insert(self.Notifications, n)
    return n
end

local function segColor(c)
    if c == "accent" then return Theme.AccentText end
    return c or Theme.Text
end

local function drawNotifications()
    local list = Library.Notifications
    if #list == 0 then return end
    local wm = Library.WatermarkObj
    local vpX = viewport().X
    local rightSide = wm and wm.W and (wm.X + wm.W / 2 > vpX / 2)
    local edge = wm and (rightSide and (wm.X + wm.W) or wm.X) or 14
    local y = wm and (wm.Y + ((wm.Visible and wm.H) and (wm.H + 6) or 0)) or 64
    local now = frameClock
    local PADX = 10
    local i = 1
    while i <= #list do
        local n = list[i]
        local age = now - n.Start
        if age >= n.Duration then
            table.remove(list, i)
            table.insert(NotifPool, n)
        else
            local a = min(clamp(age / 0.25, 0, 1), clamp((n.Duration - age) / 0.35, 0, 1))
            local eased = 1 - (1 - a) ^ 3
            local total = 0
            for _, sg in ipairs(n.Segs) do total = total + tw(sg[1]) end
            local w, h = total + PADX * 2, STRIP_BAR + STRIP_H
            n.Y = approach(n.Y or y, y, 14)

            local sF = FadeMul
            FadeMul = sF * eased
            local slide = floor((1 - eased) * 24 + 0.5)
            local x = rightSide and (edge - w + slide) or (edge - slide)
            local prog = clamp(1 - age / n.Duration, 0, 1)
            drawStrip(n.Panel, x, n.Y, w, h, 20, floor(w * prog + 0.5))
            local tx, ty = x + PADX, tY(n.Y + STRIP_BAR + floor(STRIP_H / 2))
            for k, sg in ipairs(n.Segs) do
                local o = n.Texts[k]
                if not o then o = Tx(); n.Texts[k] = o end
                text(o, sg[1], tx, ty, segColor(sg[2]), 26)
                tx = tx + tw(sg[1])
            end
            FadeMul = sF

            y = y + h + 5
            i = i + 1
        end
    end
end

local TT = { Box = Field(), Text = Tx(), Shadow = Shadow(3, 0.5) }
local TOOLTIP_DELAY, TOOLTIP_FADE = 0.35, 0.15

local function drawTooltip()
    local req = Library.TooltipReq
    if not req or not Library.Open or Library.Popup or Library.Dragging or Library.Typing then
        Library.TooltipOwner = nil
        return
    end
    if Library.TooltipOwner ~= req then
        Library.TooltipOwner = req
        Library.TooltipStart = frameClock
    end
    local a = clamp((frameClock - Library.TooltipStart - TOOLTIP_DELAY) / TOOLTIP_FADE, 0, 1)
    if a <= 0 then return end

    local str = tostring(req.Tooltip)
    local w, h = tw(str) + 16, 22
    local vp = viewport()
    local x = clamp(Library.MX + 14, 0, max(vp.X - w, 0))
    local y = clamp(Library.MY + 18, 0, max(vp.Y - h, 0))
    local sF = FadeMul
    FadeMul = a * a * (3 - 2 * a)
    drawShadow(TT.Shadow, x, y, w, h, 70, 0.95)
    drawField(TT.Box, x, y, w, h, Theme.Popup, Theme.FieldBorder, 70)
    text(TT.Text, str, x + 8, tY(y + 11), Theme.TextBright, 73)
    FadeMul = sF
end

function Library:KeybindList(o)
    o = o or {}
    local kl = {
        X = (o.Position and o.Position.X) or 14, Y = (o.Position and o.Position.Y) or 0,
        Centered = o.Position == nil,
        Visible = Library.Flags.ui_keybindlist ~= false, Panel = Strip(), ListBox = PanelBox(), Title = Tx(), Rows = {},
        Name = o.Name or "keybinds",
    }
    self.KeybindListObj = kl
    return kl
end

local function drawKeybindList(kl)
    local list = kl.Buffer
    if not list then
        list = {}
        kl.Buffer = list
    end
    table.clear(list)
    for _, kb in ipairs(Library.Keybinds) do
        if kb.ShowInList and (kb.Key or kb.Mode == "always") then list[#list + 1] = kb end
    end

    local ROW, PADX = 18, 9
    local nameW, rightW = 0, 0
    for _, kb in ipairs(list) do
        nameW = max(nameW, tw(kb.Name))
        rightW = max(rightW, tw(displayKeyText(kb)) + 6 + tw(kb.Mode))
    end
    local w = max(180, PADX + nameW + 24 + rightW + PADX)
    local headH = STRIP_BAR + STRIP_H
    local listH = #list > 0 and (8 + #list * ROW) or 0
    if kl.Centered then kl.Y = floor(viewport().Y / 2 - (headH + 2 + listH) / 2) end

    drawStrip(kl.Panel, kl.X, kl.Y, w, headH, 1)
    local title = kl.Name
    btext(kl.Title, title, kl.X + floor(w / 2 - tw(title, nil, true) / 2), tY(kl.Y + STRIP_BAR + floor(STRIP_H / 2)), Theme.TextBright, 6)

    if #list > 0 then
        local ly = kl.Y + headH + 2
        drawPanelBox(kl.ListBox, kl.X, ly, w, listH, Theme.Body, 1)
        for i, kb in ipairs(list) do
            local r = kl.Rows[i]
            if not r then r = { Tx(), Tx(), Tx(), Bar = RRect(1) }; kl.Rows[i] = r end
            local rowTop = ly + 4 + (i - 1) * ROW
            local ry = tY(rowTop + floor(ROW / 2))
            local active = kb:IsActive()
            local on = active and 1 or 0
            if r.Bind ~= kb then
                r.Bind = kb
                r.LastActiveState = nil
                r.ActiveAmount = on
                r.Pulse = 0
            end
            if r.LastActiveState ~= on then
                if r.LastActiveState ~= nil and on == 1 then r.Pulse = 1 end
                r.LastActiveState = on
            end
            r.ActiveAmount = approach(r.ActiveAmount or on, on, 12)
            r.Pulse = approach(r.Pulse or 0, 0, 6)
            local activeAmount, pulseAmount = r.ActiveAmount, r.Pulse
            local glow = max(activeAmount, pulseAmount)
            if glow > 0.01 then
                rect(r.Bar, kl.X + 3, rowTop + 2, 2, ROW - 4, Theme.Accent, 7, glow)
            end
            local modeW = tw(kb.Mode)
            local key = displayKeyText(kb)
            text(r[1], kb.Name, kl.X + PADX, ry, Theme.Text:Lerp(Theme.TextBright, activeAmount):Lerp(Theme.White, pulseAmount * 0.35), 6)
            text(r[3], kb.Mode, kl.X + w - PADX - modeW, ry, Theme.TextDim:Lerp(Theme.AccentText, activeAmount), 6)
            text(r[2], key, kl.X + w - PADX - modeW - 6 - tw(key), ry, Theme.TextDim:Lerp(Theme.Text, activeAmount), 6)
        end
    end

    if Library.Open then
        kl.DragHandler = kl.DragHandler or startPanelDrag(kl)
        hit(kl.X, kl.Y, w, headH, 1, kl.DragHandler)
    end
end

local fpsFrames, fpsTimer = 0, 0

function Library:EndDrag()
    self.Dragging = nil
    self.DragOwner = nil
    local fn = self.DragEnd
    self.DragEnd = nil
    if fn then
        local m = pointer()
        self.MX, self.MY = m.X, m.Y
        safe(fn)
    end
end

local function onClick(button)
    Library.Typing = nil
    local m = pointer()
    local mx, my = m.X, m.Y
    local best
    for i = HitCount, 1, -1 do
        local h = Hits[i]
        if mx >= h.x and mx < h.x + h.w and my >= h.y and my < h.y + h.h then
            if not best or h.layer > best.layer then best = h end
        end
    end
    if Library.Popup and (not best or best.layer < 2) then
        Library.Popup = nil
        return
    end
    if not best then return end
    local fn, argument = best.left, best.leftArg
    if button ~= 1 then fn, argument = best.right, best.rightArg end
    if fn then fn(argument) end
end

local function renderFrame(dt)
    Library.Frame = Library.Frame + 1
    Library.DT = math.min(dt, 0.1)
    frameClock = os.clock()
    local m = pointer()
    Library.MX, Library.MY = m.X, m.Y
    Library.ScrollHover = nil
    Library.TooltipReq = nil
    HitCount = 0

    if Library.Dragging then
        if finger or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            Library.Dragging(m.X, m.Y)
        else
            Library:EndDrag()
        end
    end

    fpsFrames, fpsTimer = fpsFrames + 1, fpsTimer + dt
    local wm = Library.WatermarkObj
    if wm and fpsTimer >= 0.5 then
        wm.Fps = floor(fpsFrames / fpsTimer + 0.5)
        fpsFrames, fpsTimer = 0, 0
        pcall(function()
            wm.Ping = floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
        end)
    end

    if wm and wm.Visible then drawWatermark(wm) end
    drawNotifications()
    local kl = Library.KeybindListObj
    if kl and kl.Visible then drawKeybindList(kl) end

    local target = Library.Open and 1 or 0
    Library.OpenAnim = approach(Library.OpenAnim or target, target, Library.Open and 12 or 15)
    local a = Library.OpenAnim
    if a > 0.004 then
        local eased = Library.Open and (1 - (1 - a) ^ 3) or (a * a)
        FadeMul, OffY = eased, floor((1 - eased) * 14 + 0.5)
        NoHits = not Library.Open
        for _, w in ipairs(Library.Windows) do w:Draw() end

        local pop = Library.Open and Library.Popup or nil
        if pop ~= Library.LastPopup then
            Library.LastPopup = pop
            Library.PopupAnim = 0
        end
        if pop then
            Library.PopupAnim = approach(Library.PopupAnim or 0, 1, 20)
            local pa = Library.PopupAnim
            local sF, sO = FadeMul, OffY
            FadeMul, OffY = sF * pa, sO - floor((1 - pa) * 4 + 0.5)
            pop:DrawPopup(60)
            FadeMul, OffY = sF, sO
        end
        drawTooltip()
        FadeMul, OffY, NoHits = 1, 0, false
    end

    if Library.Open then
        if Library.UnlockMouse then
            if UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then UIS.MouseBehavior = Enum.MouseBehavior.Default end
            if not UIS.MouseIconEnabled then UIS.MouseIconEnabled = true end
        end
    else
        Library.Popup = nil
        Library.Listening = nil
        Library.Typing = nil
        if Library.Dragging then Library:EndDrag() end
    end
end

table.insert(Library.Connections, RunService.RenderStepped:Connect(function(dt)
    local ok, err = pcall(renderFrame, dt)
    if not ok then
        FadeMul, OffY, NoHits = 1, 0, false
        ClipTop, ClipBottom, CurBg, CtrlLeft = nil, nil, Theme.Group, nil
        if not Library.RenderWarned then
            Library.RenderWarned = true
            warn("[owossium lib] render error: " .. tostring(err))
        end
    end
    endFrame()
end))

if phone then
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(64, 30)
    button.AnchorPoint = Vector2.new(0.5, 0)
    button.Position = UDim2.new(0.5, 0, 0, 6)
    button.BackgroundColor3 = Theme.Header
    button.TextColor3 = Theme.TextBright
    button.Font = Library.Font
    button.TextSize = 15
    button.Text = "menu"
    button.ZIndex = 1000
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
    button.Parent = Gui
    local shield = Instance.new("Frame")
    shield.BackgroundTransparency = 1
    shield.Active = true
    shield.ZIndex = 0
    shield.Parent = Gui
    table.insert(Library.Connections, button.Activated:Connect(function() Library.Open = not Library.Open end))
    local shieldVisible, shieldX, shieldY, shieldWidth, shieldHeight = nil, nil, nil, nil, nil
    table.insert(Library.Connections, RunService.RenderStepped:Connect(function()
        local mainWindow = Library.Windows[1]
        local visible = Library.Open and mainWindow ~= nil
        if shieldVisible ~= visible then
            shieldVisible = visible
            shield.Visible = visible
        end
        if mainWindow and (shieldX ~= mainWindow.X or shieldY ~= mainWindow.Y or shieldWidth ~= mainWindow.W or shieldHeight ~= mainWindow.H) then
            shieldX, shieldY, shieldWidth, shieldHeight = mainWindow.X, mainWindow.Y, mainWindow.W, mainWindow.H
            shield.Position = UDim2.fromOffset(shieldX, shieldY)
            shield.Size = UDim2.fromOffset(shieldWidth, shieldHeight)
        end
    end))
    table.insert(Library.Connections, UIS.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch or finger or not Library.Open then return end
        finger, fingerMode = input, nil
        fingerAt = touchPoint(input)
        fingerFrom = fingerAt
    end))
    table.insert(Library.Connections, UIS.InputChanged:Connect(function(input)
        if input ~= finger then return end
        local at = touchPoint(input)
        local moved = at - fingerFrom
        if not fingerMode and moved.Magnitude > 10 then
            local target = Library.ScrollHover
            if target and (target.MaxScroll or 0) > 0 and math.abs(moved.Y) > math.abs(moved.X) then
                fingerMode = target
            else
                fingerMode = "drag"
                fingerAt = fingerFrom
                onClick(1)
            end
        end
        if type(fingerMode) == "table" and math.abs(moved.Y) >= 24 then
            local step = fingerMode.ScrollStep or 1
            fingerMode.Scroll = clamp(fingerMode.Scroll - (moved.Y > 0 and step or -step), 0, fingerMode.MaxScroll)
            fingerFrom = at
        end
        fingerAt = at
    end))
    table.insert(Library.Connections, UIS.InputEnded:Connect(function(input)
        if input ~= finger then return end
        if not fingerMode and Library.Open then onClick(1) end
        Library:EndDrag()
        finger, fingerAt, fingerFrom, fingerMode = nil, nil, nil, nil
    end))
end

table.insert(Library.Connections, UIS.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseWheel and Library.Open then
        local target = Library.ScrollHover
        if target and target.MaxScroll then
            local step = target.ScrollStep or 1
            target.Scroll = clamp(target.Scroll - (input.Position.Z > 0 and step or -step), 0, target.MaxScroll)
        end
    end
end))

table.insert(Library.Connections, UIS.InputBegan:Connect(function(input)
    local uit = input.UserInputType
    local isMouse = uit == Enum.UserInputType.MouseButton1 or uit == Enum.UserInputType.MouseButton2
        or uit == Enum.UserInputType.MouseButton3

    if Library.Typing and uit == Enum.UserInputType.Keyboard then
        if Library.Open then Library:HandleTyping(input) else Library.Typing = nil end
        return
    end

    local listening = Library.Listening
    if listening then
        if uit == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                if not listening.NoClear then listening:SetKey(nil) end
            else
                listening:SetKey(input.KeyCode)
            end
            Library.Listening = nil
            return
        elseif isMouse then
            if not listening.NoClear then listening:SetKey(uit) end
            Library.Listening = nil
            return
        end
    end

    if uit == Enum.UserInputType.Keyboard and UIS:GetFocusedTextBox() then return end

    local menuBind = Library.MenuBind
    if (menuBind and menuBind:Matches(input)) or (not menuBind and input.KeyCode == Library.ToggleKey) then
        Library.Open = not Library.Open
    end

    if Library.Open then
        if uit == Enum.UserInputType.MouseButton1 then onClick(1)
        elseif uit == Enum.UserInputType.MouseButton2 then onClick(2) end
    end

    for _, kb in ipairs(Library.Keybinds) do
        if kb ~= Library.Listening and kb ~= Library.MenuBind and kb:Matches(input) then
            if kb.Mode == "toggle" then
                kb:SetActive(not kb:IsActive())
                if Library.Log.Keybinds then
                    Library:Notify({ { kb.Name .. " " }, { kb:IsActive() and "on" or "off", "accent" } }, 2)
                end
            elseif kb.Mode == "hold" then kb:SetActive(true) end
        end
    end
end))

Library.Log = { Keybinds = false, Players = false }
pcall(function()
    table.insert(Library.Connections, Players.PlayerAdded:Connect(function(plr)
        playerVersion = playerVersion + 1
        if Library.Log.Players then Library:Notify({ { plr.Name, "accent" }, { " joined" } }, 3) end
    end))
    table.insert(Library.Connections, Players.PlayerRemoving:Connect(function(plr)
        playerVersion = playerVersion + 1
        if Library.Log.Players then Library:Notify({ { plr.Name, "accent" }, { " left" } }, 3) end
    end))
end)

table.insert(Library.Connections, UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then Library:EndDrag() end
    for _, kb in ipairs(Library.Keybinds) do
        if kb.Mode == "hold" and kb:Matches(input) then kb:SetActive(false) end
    end
end))

function Library:SetAccent(c)
    local h, s, v = c:ToHSV()
    Theme.Accent     = c
    Theme.AccentDark = c:Lerp(Theme.Black, 0.35)
    Theme.Highlight  = Color3.fromHSV(h, s * 0.2, math.min(1, v + 0.25))
    Theme.AccentText = Color3.fromHSV(h, s * 0.69, math.min(1, v + 0.25))
    Theme.SliderFill = Color3.fromHSV(h, s * 0.97, v * 0.9)
end

Library.ConfigFolder = "@_@/configs"

local function ensureFolders()
    pcall(function()
        if not isfolder("@_@") then makefolder("@_@") end
        if not isfolder(Library.ConfigFolder) then makefolder(Library.ConfigFolder) end
    end)
end

local function cleanName(name)
    name = tostring(name or ""):gsub("[^%w%s_%-%.]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    return name
end

local function configPath(name) return Library.ConfigFolder .. "/" .. name .. ".json" end

function Library:GetConfigData()
    local data = {}
    for flag, el in pairs(self.Options) do
        local t = getmetatable(el)
        if t == Toggle then
            data[flag] = { type = "toggle", value = el.Value }
        elseif t == Slider then
            data[flag] = { type = "slider", value = el.Value }
        elseif t == Dropdown then
            data[flag] = { type = "dropdown", value = el.Value }
        elseif t == Colorpicker then
            local c = el.Value
            data[flag] = { type = "color", r = c.R, g = c.G, b = c.B, a = el.A }
        elseif t == Keybind then
            local k = el.Key
            data[flag] = {
                type = "keybind", mode = el.Mode,
                key = k and k.Name or nil,
                keytype = k and (k.EnumType == Enum.UserInputType and "UserInputType" or "KeyCode") or nil,
            }
        end
    end
    local players = {}
    for uid, st in pairs(self.PlayerStatus) do
        local d = self.PlayerData[uid]
        players[tostring(uid)] = { status = st, priority = d and d.Priority or nil }
    end
    data.__players = players
    return data
end

local validStatuses = { priority = true, friendly = true, neutral = true }
local validKeybindModes = { hold = true, toggle = true, always = true }
function Library:ApplyConfigData(data)
    if type(data) ~= "table" then return end
    if type(data.__players) == "table" then
        table.clear(self.PlayerStatus)
        for uid, v in pairs(data.__players) do
            local id = tonumber(uid)
            if id and type(v) == "table" and validStatuses[v.status] then
                if v.status ~= "neutral" then self.PlayerStatus[id] = v.status end
                local priority = tonumber(v.priority)
                if priority then
                    self.PlayerData[id] = self.PlayerData[id] or { Priority = 5, Highlight = false }
                    self.PlayerData[id].Priority = priority
                end
            end
        end
    end
    for _, pass in ipairs({ "other", "keybind" }) do
        for flag, v in pairs(data) do
            local el = self.Options[flag]
            if el and type(v) == "table" and ((v.type == "keybind") == (pass == "keybind")) then
                pcall(function()
                    if v.type == "toggle" then
                        el:Set(v.value)
                    elseif v.type == "slider" then
                        el:Set(tonumber(v.value) or el.Value)
                    elseif v.type == "dropdown" then
                        if el.Multi then
                            if type(v.value) == "table" then
                                local filtered = {}
                                for _, option in ipairs(v.value) do
                                    if table.find(el.Options, option) then filtered[#filtered + 1] = option end
                                end
                                el:Set(filtered)
                            end
                        elseif table.find(el.Options, v.value) ~= nil then
                            el:Set(v.value)
                        end
                    elseif v.type == "color" then
                        el:Set(Color3.new(tonumber(v.r) or 0, tonumber(v.g) or 0, tonumber(v.b) or 0), tonumber(v.a))
                    elseif v.type == "keybind" then
                        local key = nil
                        if v.key then
                            local enum = Enum[v.keytype or "KeyCode"]
                            key = enum and enum[v.key] or nil
                        end
                        if not (el.NoClear and key == nil) then el:SetKey(key) end
                        if v.mode and validKeybindModes[v.mode] then
                            local parentOption = el.Parent
                            local parentData = parentOption and parentOption.Flag and data[parentOption.Flag]
                            if type(parentData) == "table" and parentData.type == "toggle" then
                                el.Mode = v.mode
                            else
                                el:SetMode(v.mode)
                            end
                        end
                    end
                end)
            end
        end
    end
end

function Library:LoadDefaults()
    for _, el in pairs(self.Options) do
        pcall(function()
            local t = getmetatable(el)
            if t == Keybind then
                if not (el.NoClear and el.DefaultKey == nil) then el:SetKey(el.DefaultKey) end
                el:SetMode(el.DefaultMode)
            end
        end)
    end
    for _, el in pairs(self.Options) do
        pcall(function()
            local t = getmetatable(el)
            if t == Toggle or t == Slider then
                el:Set(el.Default)
            elseif t == Dropdown then
                el:Set(el.Multi and table.clone(el.Default) or el.Default)
            elseif t == Colorpicker then
                el:Set(el.DefaultColor, el.DefaultA)
            end
        end)
    end
end

function Library:ListConfigs()
    ensureFolders()
    local out = {}
    pcall(function()
        for _, path in ipairs(listfiles(self.ConfigFolder)) do
            local name = tostring(path):gsub("\\", "/"):match("([^/]+)%.json$")
            if name then table.insert(out, name) end
        end
    end)
    table.sort(out, function(a, b) return a:lower() < b:lower() end)
    return out
end

function Library:ConfigExists(name)
    local ok, res = pcall(function() return isfile(configPath(name)) end)
    return ok and res
end

function Library:SaveConfig(name)
    name = cleanName(name)
    if name == "" then return false, "enter a config name" end
    ensureFolders()
    local ok, err = pcall(function()
        writefile(configPath(name), HttpService:JSONEncode(self:GetConfigData()))
    end)
    return ok, ok and ("saved '" .. name .. "'") or tostring(err)
end

function Library:CreateConfig(name)
    name = cleanName(name)
    if name == "" then return false, "enter a config name" end
    if self:ConfigExists(name) then return false, "'" .. name .. "' already exists" end
    local ok, msg = self:SaveConfig(name)
    return ok, ok and ("created '" .. name .. "'") or msg
end

function Library:LoadConfig(name)
    name = cleanName(name)
    if name == "" then return false, "select or type a config" end
    if not self:ConfigExists(name) then return false, "'" .. name .. "' not found" end
    local ok, err = pcall(function()
        self:ApplyConfigData(HttpService:JSONDecode(readfile(configPath(name))))
    end)
    return ok, ok and ("loaded '" .. name .. "'") or tostring(err)
end

function Library:DeleteConfig(name)
    name = cleanName(name)
    if name == "" then return false, "select or type a config" end
    if not self:ConfigExists(name) then return false, "'" .. name .. "' not found" end
    local ok, err = pcall(function() delfile(configPath(name)) end)
    return ok, ok and ("deleted '" .. name .. "'") or tostring(err)
end

function Library:Unload()
    for _, connection in ipairs(self.Connections) do connection:Disconnect() end
    table.clear(self.Connections)
    self.Popup, self.Listening, self.Typing, self.Dragging, self.DragEnd = nil, nil, nil, nil, nil
    Gui:Destroy()
    if genv.owossiumlib == self then genv.owossiumlib = nil end
end

Library:SetAccent(Theme.Accent)

function Library:Settings(page)
    local ui = page:Section("ui", 1)
    ui:Toggle({ Name = "watermark", Default = Library.WatermarkObj ~= nil, Flag = "ui_watermark", Callback = function(v)
        if v and not Library.WatermarkObj then Library:Watermark() end
        if Library.WatermarkObj then Library.WatermarkObj.Visible = v end
    end })
    ui:Toggle({ Name = "keybind list", Flag = "ui_keybindlist", Callback = function(v)
        if v and not Library.KeybindListObj then Library:KeybindList() end
        if Library.KeybindListObj then Library.KeybindListObj.Visible = v end
    end })

    local shimmer = ui:Toggle({ Name = "shimmer", Default = Library.Shimmer, Flag = "ui_shimmer", Callback = function(v)
        Library.Shimmer = v
    end }):Nest()
    shimmer:Slider({ Name = "speed", Min = 1, Max = 10, Default = Library.ShimmerSpeed, Decimals = 1,
        Flag = "ui_shimmer_speed", Callback = function(v) Library.ShimmerSpeed = v end })
    shimmer:Slider({ Name = "amount", Min = 1, Max = 5, Default = Library.ShimmerAmount,
        Flag = "ui_shimmer_amount", Callback = function(v) Library.ShimmerAmount = v end })
    shimmer:Slider({ Name = "length", Min = 10, Max = 200, Default = Library.ShimmerLength, Suffix = "px",
        Flag = "ui_shimmer_length", Callback = function(v) Library.ShimmerLength = v end })

    local wave = ui:Toggle({ Name = "title wave", Default = Library.TitleWave, Flag = "ui_titlewave", Callback = function(v)
        Library.TitleWave = v
    end }):Nest()
    wave:Slider({ Name = "spacing", Min = 0.1, Max = 1.5, Default = Library.WaveSpacing, Decimals = 2,
        Flag = "ui_wave_spacing", Callback = function(v) Library.WaveSpacing = v end })
    wave:Slider({ Name = "speed", Min = 1, Max = 12, Default = Library.WaveSpeed, Decimals = 1,
        Flag = "ui_wave_speed", Callback = function(v) Library.WaveSpeed = v end })
    wave:Slider({ Name = "letter spacing", Min = 0, Max = 8, Default = Library.LetterSpacing, Decimals = 1,
        Suffix = "px", Flag = "ui_letter_spacing", Callback = function(v) Library.LetterSpacing = v end })

    ui:Dropdown({ Name = "log", Multi = true, Options = { "keybinds", "players" }, Flag = "ui_log", Callback = function(list)
        Library.Log.Keybinds = table.find(list, "keybinds") ~= nil
        Library.Log.Players = table.find(list, "players") ~= nil
    end })

    local menuKey = ui:Keybind({ Name = "menu keybind", Default = Library.ToggleKey, Mode = "toggle",
        ShowInList = false, Flag = "ui_menukey" })
    menuKey.NoClear = true
    Library.MenuBind = menuKey

    local panicKey = ui:Keybind({ Name = "panic", Default = Enum.KeyCode.End, Mode = "toggle",
        Flag = "ui_panickey", Callback = function() Library:Unload() end })
    panicKey.NoClear = true

    ui:Colorpicker({ Name = "accent", Default = Theme.Accent, Flag = "ui_accent", Callback = function(c)
        Library:SetAccent(c)
    end })

    local cfg = page:Section("configs", 2)
    local cfgName = cfg:Textbox({ Placeholder = "config name..." })
    local cfgList = cfg:ListBox({ Rows = 6, EmptyText = "no configs yet",
        Source = function() return Library:ListConfigs() end,
        Callback = function(name) cfgName:Set(name) end })
    local function report(ok, msg)
        Library:Notify(msg, 3, not ok and Color3.fromRGB(225, 75, 75) or nil)
        cfgList:Refresh()
    end
    local function current() return cfgName:Get() ~= "" and cfgName:Get() or (cfgList.Selected or "") end

    cfg:Buttons({
        { "create", function() report(Library:CreateConfig(cfgName:Get())) end },
        { "save",   function() report(Library:SaveConfig(current())) end },
    })
    cfg:Buttons({
        { "load",   function() report(Library:LoadConfig(current())) end },
        { "delete", function()
            local ok, msg = Library:DeleteConfig(current())
            if ok then cfgName:Set("") end
            report(ok, msg)
        end },
    })
end

return Library
end)()

return Library
