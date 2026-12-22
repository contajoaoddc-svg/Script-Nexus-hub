--[[
    ================================================================================
    NEXUS UNIVERSAL v4.0 — SUITE COMPLETA PARA MOBILE & PC (DELTA EXECUTOR)
    ================================================================================
    v4: Nexus v3 + funcoes do Kurama Hub + extras universais, na estetica Nexus.
    TUDO que voce liga, desliga ou ajusta e salvo sozinho (NexusVisuals/config_v3.json)
    e volta igual quando voce executa de novo. Waypoints e checkpoints sao salvos
    por jogo (NexusVisuals/waypoints_v4.json).

    ABAS: Efeitos (6.480) | Movimento | Corpo | Camera | Mundo | Teleporte |
          Utilidades | ESP | HUD | Atalhos | Combate (+hitbox) | Comandos | Perfis | Config

    CONTROLES:
      - Celular: toque na pilula "Nexus" no topo da tela
      - Computador: RightShift abre/fecha (tecla configuravel na aba Atalhos)
    ================================================================================
]]

local G = (getgenv and getgenv()) or _G
if G.__NexusVisualsUnload then
    pcall(G.__NexusVisualsUnload)
    task.wait(0.25)
end
if not game:IsLoaded() then game.Loaded:Wait() end

--------------------------------------------------------------------- services
local function svc(name)
    local s = game:GetService(name)
    if cloneref then
        local ok, c = pcall(cloneref, s)
        if ok and c then return c end
    end
    return s
end

local Players = svc("Players")
local RunService = svc("RunService")
local UIS = svc("UserInputService")
local TweenService = svc("TweenService")
local Lighting = svc("Lighting")
local HttpService = svc("HttpService")
local Stats = svc("Stats")
local CoreGui = svc("CoreGui")
local Workspace = svc("Workspace")
local SoundService = svc("SoundService")
local Market = svc("MarketplaceService")
local TeleportService = svc("TeleportService")
local VirtualUser = svc("VirtualUser")
local Debris = svc("Debris")

local LP = Players.LocalPlayer
if not LP then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LP = Players.LocalPlayer
end

--------------------------------------------------------------------- core utils
local alive = true
local conns, cleanups = {}, {}
local function keep(c) conns[#conns + 1] = c return c end
local function onClean(f) cleanups[#cleanups + 1] = f end
local function try(f, ...)
    local ok, err = pcall(f, ...)
    if not ok then G.__NexusLastError = tostring(err) end
    return ok
end
local function pc(f, ...) local ok, r = pcall(f, ...) if ok then return r end return nil end
local function setp(o, p, v) pcall(function() o[p] = v end) end
local function getp(o, p) local ok, v = pcall(function() return o[p] end) if ok then return v end return nil end
local function clamp(x, a, b) if x < a then return a elseif x > b then return b end return x end
local function lerp(a, b, t) return a + (b - a) * t end
local function trim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
local function thumb(uid) return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(uid) .. "&w=150&h=150" end
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function seq2(a, b)
    return NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, b) })
end

-- módulos principais
local HUD, Music, Menu, ESP, FX, Move, CamUtil, Tools, Xtra = {}, {}, {}, {}, {}, {}, {}, {}, {}

--------------------------------------------------------------------- executor env
local httpReq = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
local clipFn = setclipboard or toclipboard or (syn and syn.write_clipboard)
local FS = (writefile and readfile and isfile and makefolder) and true or false
local IS_TOUCH = UIS.TouchEnabled and not UIS.KeyboardEnabled

--------------------------------------------------------------------- config
local DIR = "NexusVisuals"
local CFG = {
    theme = "Roxo",
    scale = 1,
    esp = { on = true, box = true, chams = true, tag = true, health = true, team = false, range = 900, target = true },
    efx = {
        on = true,
        sel = {
            floor = 2, jump = 2, touch = 0, acc = 0, aura = 0, trail = 0,
            step = 0, land = 2, orbit = 2, sky = 0, shield = 0, tool = 0,
        },
    },
    move = {
        speedOn = false, speed = 28,
        jumpOn = false, jump = 65,
        infJump = false,
        noclip = false,
        fly = false, flySpeed = 45,
        gravOn = false, grav = 196.2,
        antiVoid = true,
        spinOn = false, spinSpeed = 6,
    },
    cam = {
        fovOn = false, fov = 85,
        fullbright = false,
        noFog = false,
        crosshair = false,
        fovRing = false, fovRadius = 110,
        freecam = false, freecamSpeed = 48,
        maxZoom = 400,
    },
    util = {
        antiAfk = true, autoRejoin = false,
    },
    hud = { info = true, music = true, vol = 0.6, pos = false, speed = false, mem = false },
    body = {
        sprint = false, sprintMul = 1.8,
        bhop = false, autoWalk = false,
        hipOn = false, hip = 4,
        noRagdoll = false,
        flyNoclip = true, flyBoost = 2.2, flySmooth = 10,
        dashPower = 90, dashCd = 1.2,
        outline = false, outlineFill = 0.7,
        aura = false, auraRate = 25,
        light = false, lightBright = 2, lightRange = 18,
        trail = false, hideSelf = false,
        clickTp = false, deathTp = false,
    },
    env = {
        brightOn = false, bright = 2,
        clockOn = false, clock = 14, dayCycle = false, daySpeed = 1,
        expOn = false, exposure = 0,
        ambOn = false, amb = 0.3,
        shadowsOff = false,
        blur = 0, dof = 0, rays = 0,
    },
    screen = { vignette = false, vignetteAmt = 0.55, bars = false, capOn = false, cap = 60, perf = false },
    cam2 = { zoomOn = false, zoomMin = 6, offOn = false, offX = 0, offY = 0, offZ = 0 },
    tp = { fwd = 30, up = 25, rand = 120, smooth = false, time = 0.6 },
    route = { speed = 40, wait = 0.4, loop = false, pingPong = false, noclip = true, show = true, pillar = true },
    keys = {
        on = false, menu = "RightShift", fly = "F", noclip = "N", speed = "G", infjump = "", dash = "Q",
        freecam = "Z", clicktp = "L", esp = "H", fullbright = "J", hide = "", cpset = "C", cpgo = "V",
        tpspawn = "Y", tpfwd = "", theme = "T", zoom = "X",
    },
    profiles = { s1 = "", s2 = "", s3 = "" },
    aim = {
        on = false, showFov = true, fov = 140, smooth = 0.3, dist = 600, predict = 0,
        team = true, wall = true, hold = true, sticky = false, head = true,
        mode = 1, predictDist = false, targetInfo = false,
        trigger = false, trigDelay = 0.05,
        radar = false, radarRange = 150, alert = false, alertDist = 40,
        zoomOn = false, zoomFov = 25,
    },
    misc = { antiFling = false, flingMax = 200, clickRate = 10 },
    hb = { on = false, part = 1, size = 8, trans = 0.7, team = true },
    cat = { keep = true, emoteLoop = false, emoteStop = true },
    cmds = {},
}

local function deepCopy(t)
    local r = {}
    for k, v in pairs(t) do r[k] = (type(v) == "table") and deepCopy(v) or v end
    return r
end
local function merge(dst, src)
    if type(src) ~= "table" then return end
    for k, v in pairs(src) do
        if k == "cmds" and type(dst[k]) == "table" and type(v) == "table" then
            for ck, cv in pairs(v) do
                if type(cv) == "boolean" then dst[k][ck] = cv end
            end
        elseif type(dst[k]) == "table" and type(v) == "table" then
            merge(dst[k], v)
        elseif dst[k] ~= nil and type(dst[k]) == type(v) then
            dst[k] = v
        end
    end
end
local function ensureDir(path)
    if not FS then return end
    pcall(function()
        if isfolder then
            if not isfolder(path) then makefolder(path) end
        else
            makefolder(path)
        end
    end)
end

local DEFAULTS = deepCopy(CFG)

if FS then
    pcall(function()
        if isfile(DIR .. "/config_v3.json") then
            merge(CFG, HttpService:JSONDecode(readfile(DIR .. "/config_v3.json")))
        end
    end)
end

local saveQueued = false
local function saveNow()
    if not FS then return end
    pcall(function()
        ensureDir(DIR)
        writefile(DIR .. "/config_v3.json", HttpService:JSONEncode(deepCopy(CFG)))
    end)
end
local function saveConfig()
    if not FS or saveQueued or not alive then return end
    saveQueued = true
    task.delay(0.4, function()
        saveQueued = false
        saveNow()
    end)
end

--------------------------------------------------------------------- theme
local PRESETS = {
    { "Roxo",     rgb(139, 92, 246),  rgb(196, 150, 255) },
    { "Azul",     rgb(59, 130, 246),  rgb(135, 190, 255) },
    { "Ciano",    rgb(8, 190, 214),   rgb(110, 235, 250) },
    { "Verde",    rgb(34, 197, 94),   rgb(134, 239, 172) },
    { "Rosa",     rgb(236, 72, 153),  rgb(250, 170, 214) },
    { "Vermelho", rgb(239, 68, 68),   rgb(252, 165, 165) },
}

local T = {
    bg = rgb(11, 8, 20), panel = rgb(18, 13, 32),
    card = rgb(28, 21, 50), card2 = rgb(42, 32, 72),
    line = rgb(70, 52, 120), text = rgb(244, 240, 255),
    sub = rgb(156, 146, 190), good = rgb(74, 222, 128),
    bad = rgb(248, 113, 113), warn = rgb(250, 204, 21),
    accent = PRESETS[1][2], accent2 = PRESETS[1][3],
}
local binds, hooks = {}, {}
local function bindAccent(o, prop, which)
    binds[#binds + 1] = { o, prop, which or "accent" }
    o[prop] = T[which or "accent"]
end
local function onTheme(f) hooks[#hooks + 1] = f end
local function applyTheme(name)
    for _, p in ipairs(PRESETS) do
        if p[1] == name then
            T.accent, T.accent2 = p[2], p[3]
            CFG.theme = name
        end
    end
    for i = #binds, 1, -1 do
        local b = binds[i]
        local ok = pcall(function() b[1][b[2]] = T[b[3]] end)
        local parent = pc(function() return b[1].Parent end)
        if not ok or parent == nil then table.remove(binds, i) end
    end
    for _, f in ipairs(hooks) do try(f) end
end
applyTheme(CFG.theme)

--------------------------------------------------------------------- ui toolkit
local function mk(class, props, kids)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    for _, kid in ipairs(kids or {}) do kid.Parent = o end
    if parent then o.Parent = parent end
    return o
end
local function corner(o, r)
    return mk("UICorner", { CornerRadius = UDim.new(0, r), Parent = o })
end
local function stroke(o, color, th, tr)
    return mk("UIStroke", {
        Color = color, Thickness = th or 1, Transparency = tr or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o,
    })
end
local function pad(o, l, t, r, b)
    return mk("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or l or 0),
        PaddingRight = UDim.new(0, r or l or 0), PaddingBottom = UDim.new(0, b or t or l or 0), Parent = o,
    })
end
local function vlist(o, gap, halign)
    return mk("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, gap or 6), HorizontalAlignment = halign or Enum.HorizontalAlignment.Left, Parent = o,
    })
end
local function hlist(o, gap, valign)
    return mk("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, gap or 6), VerticalAlignment = valign or Enum.VerticalAlignment.Top, Parent = o,
    })
end
local function tw(o, t, props, style)
    local ok, tween = pcall(function()
        local tr = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
        tr:Play()
        return tr
    end)
    if ok then return tween end
    return nil
end
local function lbl(parent, text, size, color, font, align)
    return mk("TextLabel", {
        Parent = parent, BackgroundTransparency = 1, Text = text, TextSize = size or 13,
        TextColor3 = color or T.text, Font = font or Enum.Font.GothamMedium,
        TextXAlignment = align or Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, 0, 0, (size or 13) + 6),
    })
end

local scales = {}
local function addScale(o)
    local s = mk("UIScale", { Scale = CFG.scale, Parent = o })
    scales[#scales + 1] = s
    return s
end
local function applyScale()
    for _, s in ipairs(scales) do setp(s, "Scale", CFG.scale) end
end

local function Row(parent, h)
    local f = mk("Frame", {
        Parent = parent, BackgroundColor3 = T.card, BackgroundTransparency = 0.2,
        Size = UDim2.new(1, 0, 0, h or 44), BorderSizePixel = 0,
    })
    corner(f, 10)
    stroke(f, T.line, 1, 0.6)
    return f
end

local function Section(page, title)
    local l = lbl(page, title, 10, T.accent2, Enum.Font.GothamBold)
    l.Size = UDim2.new(1, 0, 0, 18)
    bindAccent(l, "TextColor3", "accent2")
    return l
end

local toggleReg = {}
local function refreshToggles()
    for _, r in ipairs(toggleReg) do
        pcall(function() r.w.set(r.get()) end)
    end
end

local function Toggle(page, name, desc, get, set)
    local row = Row(page, desc and 50 or 42)
    local title = lbl(row, name, 13, T.text, Enum.Font.GothamBold)
    title.Position = UDim2.new(0, 12, 0, desc and 7 or 0)
    title.Size = UDim2.new(1, -72, 0, desc and 18 or 42)
    if desc then
        local d = lbl(row, desc, 11, T.sub, Enum.Font.Gotham)
        d.Position = UDim2.new(0, 12, 0, 26)
        d.Size = UDim2.new(1, -72, 0, 16)
    end
    local sw = mk("Frame", {
        Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(40, 22), BorderSizePixel = 0,
    })
    corner(sw, 11)
    local knob = mk("Frame", {
        Parent = sw, AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    })
    corner(knob, 8)
    local hit = mk("TextButton", { Parent = row, BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1) })
    local state = get() and true or false
    local function paint(animate)
        local col = state and T.accent or T.card2
        local pos = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if animate then
            tw(sw, 0.15, { BackgroundColor3 = col })
            tw(knob, 0.15, { Position = pos })
        else
            sw.BackgroundColor3 = col
            knob.Position = pos
        end
    end
    paint(false)
    onTheme(function() paint(false) end)
    hit.MouseButton1Click:Connect(function()
        state = not state
        paint(true)
        set(state)
    end)
    local w = {
        set = function(v)
            state = v and true or false
            paint(true)
        end,
    }
    toggleReg[#toggleReg + 1] = { w = w, get = get }
    return w
end

local function Slider(page, name, min, max, step, get, set, fmt)
    local row = Row(page, 54)
    local title = lbl(row, name, 13, T.text, Enum.Font.GothamBold)
    title.Position = UDim2.new(0, 12, 0, 6)
    title.Size = UDim2.new(1, -96, 0, 18)
    local val = lbl(row, "", 12, T.accent2, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
    bindAccent(val, "TextColor3", "accent2")
    val.AnchorPoint = Vector2.new(1, 0)
    val.Position = UDim2.new(1, -12, 0, 6)
    val.Size = UDim2.new(0, 76, 0, 18)
    local bar = mk("Frame", {
        Parent = row, Position = UDim2.new(0, 12, 0, 37), Size = UDim2.new(1, -24, 0, 6),
        BackgroundColor3 = T.card2, BorderSizePixel = 0,
    })
    corner(bar, 3)
    local fill = mk("Frame", { Parent = bar, Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 })
    corner(fill, 3)
    bindAccent(fill, "BackgroundColor3")
    local knob = mk("Frame", {
        Parent = bar, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    })
    corner(knob, 7)
    local function show(v)
        local r = (v - min) / (max - min)
        fill.Size = UDim2.fromScale(r, 1)
        knob.Position = UDim2.new(r, 0, 0.5, 0)
        val.Text = fmt and fmt(v) or tostring(v)
    end
    show(get())
    local hit = mk("TextButton", {
        Parent = row, BackgroundTransparency = 1, Text = "",
        Position = UDim2.new(0, 0, 0, 24), Size = UDim2.new(1, 0, 0, 30),
    })
    local dragging = false
    local scroller = page:IsA("ScrollingFrame") and page or page:FindFirstAncestorOfClass("ScrollingFrame")
    local function update(x)
        local r = clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
        local v = min + (max - min) * r
        if step and step > 0 then v = math.floor(v / step + 0.5) * step end
        v = clamp(v, min, max)
        show(v)
        set(v)
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            if scroller then scroller.ScrollingEnabled = false end
            update(i.Position.X)
        end
    end)
    keep(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            update(i.Position.X)
        end
    end))
    keep(UIS.InputEnded:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if scroller then scroller.ScrollingEnabled = true end
        end
    end))
    return { set = function(v) show(v) end }
end

local function Button(page, text, cb, kind)
    local b = mk("TextButton", {
        Parent = page, AutoButtonColor = false, Text = text, Font = Enum.Font.GothamBold, TextSize = 13,
        TextColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 0, 38), BorderSizePixel = 0,
        BackgroundColor3 = (kind == "bad") and T.bad or T.card2,
    })
    corner(b, 10)
    if kind == "accent" then bindAccent(b, "BackgroundColor3") end
    b.MouseButton1Click:Connect(cb)
    b.MouseEnter:Connect(function() tw(b, 0.1, { BackgroundTransparency = 0.15 }) end)
    b.MouseLeave:Connect(function() tw(b, 0.1, { BackgroundTransparency = 0 }) end)
    return b
end

local function ThemeChips(page)
    local row = Row(page, 58)
    local t = lbl(row, "Cor do tema", 13, T.text, Enum.Font.GothamBold)
    t.Position = UDim2.fromOffset(12, 6)
    t.Size = UDim2.new(1, -24, 0, 18)
    local holder = mk("Frame", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 24),
    })
    hlist(holder, 10, Enum.VerticalAlignment.Center)
    local btns = {}
    local function mark()
        for name, b in pairs(btns) do b.stroke.Enabled = (name == CFG.theme) end
    end
    for _, pr in ipairs(PRESETS) do
        local b = mk("TextButton", {
            Parent = holder, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(24, 24),
            BackgroundColor3 = pr[2], BorderSizePixel = 0,
        })
        corner(b, 12)
        btns[pr[1]] = { btn = b, stroke = stroke(b, Color3.new(1, 1, 1), 2, 0) }
        b.MouseButton1Click:Connect(function()
            applyTheme(pr[1])
            mark()
            saveConfig()
        end)
    end
    mark()
end

--------------------------------------------------------------------- gui roots
local function guiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok = pcall(function()
        local f = Instance.new("Folder")
        f.Parent = CoreGui
        f:Destroy()
    end)
    if ok then return CoreGui end
    return LP:WaitForChild("PlayerGui")
end
local ROOT = guiParent()
local function newGui(name, order)
    local g = Instance.new("ScreenGui")
    g.Name = name
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = order
    g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    g.Parent = ROOT
    return g
end
local gOverlay = newGui("NXOverlay", 1)
local gHud = newGui("NXHud", 20)
local gMenu = newGui("NXMenu", 30)
local stage = Instance.new("Folder")
stage.Name = "NXStage"
stage.Parent = ROOT
local fxFolder = Instance.new("Folder")
fxFolder.Name = "NXFx"
fxFolder.Parent = Workspace
onClean(function()
    gOverlay:Destroy()
    gHud:Destroy()
    gMenu:Destroy()
    stage:Destroy()
    fxFolder:Destroy()
end)

--------------------------------------------------------------------- hud
local function fmtTime(s)
    s = math.max(0, math.floor((tonumber(s) or 0) + 0.5))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

function HUD.build()
    local root = mk("Frame", { Name = "Root", Parent = gHud, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
    HUD.root = root

    -- barra de informacoes (topo esquerdo)
    local info = mk("Frame", {
        Name = "Info", Parent = root, BackgroundColor3 = T.bg, BackgroundTransparency = 0.18, BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28),
        Position = IS_TOUCH and UDim2.fromOffset(12, 52) or UDim2.fromOffset(176, 8),
    })
    corner(info, 14)
    stroke(info, T.line, 1, 0.35)
    pad(info, 12, 0, 12, 0)
    hlist(info, 8, Enum.VerticalAlignment.Center)
    addScale(info)
    local dot = mk("Frame", { Parent = info, Size = UDim2.fromOffset(7, 7), BorderSizePixel = 0, LayoutOrder = 1 })
    corner(dot, 4)
    bindAccent(dot, "BackgroundColor3")
    local function il(text, color, font, order)
        return mk("TextLabel", {
            Parent = info, BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 28), Text = text, TextSize = 12, TextColor3 = color or T.text,
            Font = font or Enum.Font.GothamMedium, LayoutOrder = order,
        })
    end
    il("Nexus", T.text, Enum.Font.GothamBold, 2)
    local chip = mk("Frame", {
        Parent = info, BackgroundTransparency = 0.7, BorderSizePixel = 0, LayoutOrder = 3,
        AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16),
    })
    corner(chip, 8)
    bindAccent(chip, "BackgroundColor3")
    pad(chip, 7, 0, 7, 0)
    mk("TextLabel", {
        Parent = chip, BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16),
        Text = "universal v3", TextSize = 10, Font = Enum.Font.GothamBold, TextColor3 = T.text,
    })
    HUD.fps = il("-- fps", T.sub, nil, 4)
    HUD.ping = il("-- ms", T.sub, nil, 5)
    HUD.time = il(os.date("%H:%M"), T.sub, nil, 6)
    HUD.info = info
    info.Visible = CFG.hud.info

    -- pilula do topo (abre o menu)
    local pill = mk("TextButton", {
        Name = "Pill", Parent = root, AutoButtonColor = false, Text = "", BackgroundColor3 = T.bg,
        BackgroundTransparency = 0.15, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(162, 34),
    })
    corner(pill, 17)
    bindAccent(stroke(pill, T.accent, 1, 0.45), "Color")
    addScale(pill)
    local ic = mk("Frame", { Parent = pill, Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(24, 24), BorderSizePixel = 0 })
    corner(ic, 12)
    bindAccent(ic, "BackgroundColor3")
    mk("TextLabel", {
        Parent = ic, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "N",
        Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
    })
    local p1 = lbl(pill, "Nexus v3", 13, T.text, Enum.Font.GothamBold)
    p1.Position = UDim2.fromOffset(38, 4)
    p1.Size = UDim2.new(1, -44, 0, 15)
    local p2 = lbl(pill, "abrir o menu", 10, T.sub, Enum.Font.Gotham)
    p2.Position = UDim2.fromOffset(38, 19)
    p2.Size = UDim2.new(1, -44, 0, 12)
    pill.MouseButton1Click:Connect(function() Menu.show() end)
    HUD.pill = pill

    -- avisos
    local holder = mk("Frame", {
        Name = "Toasts", Parent = root, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 50), Size = UDim2.fromOffset(320, 0), AutomaticSize = Enum.AutomaticSize.Y,
    })
    vlist(holder, 6, Enum.HorizontalAlignment.Center)
    HUD.toasts = holder

    -- card do alvo (embaixo, centro)
    local card = mk("Frame", {
        Name = "Target", Parent = root, Visible = false, AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -86), Size = UDim2.fromOffset(244, 58),
        BackgroundColor3 = T.bg, BackgroundTransparency = 0.12, BorderSizePixel = 0,
    })
    corner(card, 15)
    bindAccent(stroke(card, T.accent, 1, 0.5), "Color")
    addScale(card)
    local av = mk("ImageLabel", {
        Parent = card, Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(38, 38),
        BackgroundColor3 = T.card2, BorderSizePixel = 0,
    })
    corner(av, 19)
    local nm = lbl(card, "", 13, T.text, Enum.Font.GothamBold)
    nm.Position = UDim2.fromOffset(58, 8)
    nm.Size = UDim2.new(1, -124, 0, 17)
    local hd = lbl(card, "", 10, T.sub, Enum.Font.Gotham)
    hd.Position = UDim2.fromOffset(58, 25)
    hd.Size = UDim2.new(1, -124, 0, 13)
    local dc = mk("TextLabel", {
        Parent = card, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 9),
        Size = UDim2.fromOffset(48, 18), BackgroundTransparency = 0.75, BorderSizePixel = 0,
        Text = "0m", Font = Enum.Font.GothamBold, TextSize = 11,
    })
    corner(dc, 9)
    bindAccent(dc, "BackgroundColor3")
    bindAccent(dc, "TextColor3", "accent2")
    local trk = mk("Frame", {
        Parent = card, Position = UDim2.fromOffset(58, 44), Size = UDim2.new(1, -68, 0, 5),
        BackgroundColor3 = T.card2, BorderSizePixel = 0,
    })
    corner(trk, 3)
    local fl = mk("Frame", { Parent = trk, Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 })
    corner(fl, 3)
    bindAccent(fl, "BackgroundColor3")
    HUD.card = { root = card, av = av, name = nm, handle = hd, dist = dc, fill = fl }

    -- mira central & anel visual de FOV
    local cross = mk("Frame", {
        Name = "Crosshair", Parent = gOverlay, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18, 18),
        BackgroundTransparency = 1, Visible = CFG.cam.crosshair,
    })
    local chH = mk("Frame", {
        Parent = cross, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(14, 2), BorderSizePixel = 0,
    })
    local chV = mk("Frame", {
        Parent = cross, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(2, 14), BorderSizePixel = 0,
    })
    bindAccent(chH, "BackgroundColor3", "accent2")
    bindAccent(chV, "BackgroundColor3", "accent2")
    HUD.cross = cross

    local ring = mk("Frame", {
        Name = "FovRing", Parent = gOverlay, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(CFG.cam.fovRadius * 2, CFG.cam.fovRadius * 2),
        BackgroundTransparency = 1, Visible = CFG.cam.fovRing,
    })
    corner(ring, 9999)
    bindAccent(stroke(ring, T.accent2, 1.5, 0.25), "Color", "accent2")
    HUD.fovRing = ring

    Music.build(root)
end

function HUD.notify(msg, kind)
    if not HUD.toasts or not alive then return end
    local col = (kind == "bad" and T.bad) or (kind == "good" and T.good) or T.accent2
    local f = mk("Frame", {
        Parent = HUD.toasts, BackgroundColor3 = T.bg, BackgroundTransparency = 0.08, BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 30),
    })
    corner(f, 15)
    stroke(f, col, 1, 0.3)
    pad(f, 14, 0, 14, 0)
    local l = mk("TextLabel", {
        Parent = f, BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30),
        Text = string.sub(tostring(msg), 1, 90), Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.text,
    })
    task.delay(3.4, function()
        if f.Parent then
            tw(f, 0.25, { BackgroundTransparency = 1 })
            tw(l, 0.25, { TextTransparency = 1 })
            task.wait(0.3)
            f:Destroy()
        end
    end)
end

local hudFrames, hudAcc = 0, 0
function HUD.tick(dt)
    hudFrames = hudFrames + 1
    hudAcc = hudAcc + dt
    if hudAcc < 0.5 then return end
    local fps = math.floor(hudFrames / hudAcc + 0.5)
    hudFrames, hudAcc = 0, 0
    if HUD.fps then
        HUD.fps.Text = fps .. " fps"
        HUD.fps.TextColor3 = (fps < 30) and T.warn or T.sub
    end
    local ping = pc(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if HUD.ping then HUD.ping.Text = math.floor((ping or 0) + 0.5) .. " ms" end
    if HUD.time then HUD.time.Text = os.date("%H:%M") end
end

function HUD.setTarget(plr, hum, d)
    local c = HUD.card
    if not c then return end
    if HUD.tUid ~= plr.UserId then
        HUD.tUid = plr.UserId
        c.av.Image = thumb(plr.UserId)
        c.name.Text = plr.DisplayName
        c.handle.Text = "@" .. plr.Name
    end
    c.dist.Text = math.floor(d * 0.28 + 0.5) .. "m"
    local hp = clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
    c.fill.Size = UDim2.new(hp, 0, 1, 0)
    if not c.root.Visible then
        c.root.Visible = true
        c.root.Position = UDim2.new(0.5, 0, 1, -70)
        tw(c.root, 0.25, { Position = UDim2.new(0.5, 0, 1, -86) })
    end
end

function HUD.clearTarget()
    if HUD.card and HUD.card.root.Visible then
        HUD.card.root.Visible = false
        HUD.tUid = nil
    end
end

--------------------------------------------------------------------- music
Music.tracks = {}
Music.idx = 0
Music.playing = false
Music.loop = false

function Music.refresh()
    if not Music.title then return end
    local t = Music.tracks[Music.idx]
    Music.title.Text = t and t.title or "Nenhuma faixa"
    Music.sub.Text = t and (Music.playing and "Tocando agora" or "Pausado") or "Toque em + para adicionar"
    Music.playBtn.Text = Music.playing and "II" or "▶"
end

function Music.add(src, title)
    src = trim(src)
    if src == "" then return false, "Digite um ID ou nome de arquivo" end
    local url, name
    if src:match("^%d+$") then
        url = "rbxassetid://" .. src
        name = title or ("Audio " .. src)
    elseif src:match("^rbxassetid://%d+$") then
        url = src
        name = title or ("Audio " .. src:match("%d+$"))
    elseif FS and getcustomasset then
        local path = src
        if not src:find("[/\\]") then path = DIR .. "/Music/" .. src end
        if isfile(path) then
            url = pc(getcustomasset, path)
            name = title or (path:match("([^/\\]+)%.%w+$") or path)
        end
    end
    if not url then return false, "Não encontrei esse áudio" end
    local t = { title = name, url = url, id = src:match("^%d+$"), path = (not src:match("^%d+$")) and src or nil }
    Music.tracks[#Music.tracks + 1] = t
    if Music.idx == 0 then Music.idx = 1 end
    if t.id and not title then
        task.spawn(function()
            local pi = pc(function() return Market:GetProductInfo(tonumber(t.id)) end)
            if pi and pi.Name and alive then
                t.title = pi.Name
                Music.refresh()
            end
        end)
    end
    Music.refresh()
    return true, #Music.tracks
end

function Music.scan()
    if not (FS and listfiles and getcustomasset) then return nil end
    ensureDir(DIR)
    ensureDir(DIR .. "/Music")
    local files = pc(listfiles, DIR .. "/Music")
    if type(files) ~= "table" then return 0 end
    local n = 0
    for _, f in ipairs(files) do
        local ext = f:match("%.(%w+)$")
        ext = ext and ext:lower()
        if ext == "mp3" or ext == "ogg" or ext == "wav" or ext == "flac" then
            local known = false
            for _, t in ipairs(Music.tracks) do
                if t.path == f then known = true end
            end
            if not known then
                local url = pc(getcustomasset, f)
                if url then
                    Music.tracks[#Music.tracks + 1] = { title = f:match("([^/\\]+)%.%w+$") or f, url = url, path = f }
                    n = n + 1
                end
            end
        end
    end
    if Music.idx == 0 and #Music.tracks > 0 then Music.idx = 1 end
    Music.refresh()
    return n
end

function Music.play(i)
    local t = Music.tracks[i]
    if not t or not Music.sound then return end
    Music.idx = i
    local s = Music.sound
    s:Stop()
    s.SoundId = t.url
    s.TimePosition = 0
    s:Play()
    Music.playing = true
    Music.refresh()
end

function Music.toggle()
    if #Music.tracks == 0 then
        HUD.notify("Toque em + para adicionar uma faixa")
        return
    end
    local s = Music.sound
    local t = Music.tracks[Music.idx] or Music.tracks[1]
    if Music.playing then
        s:Pause()
        Music.playing = false
        Music.refresh()
    elseif s.SoundId ~= t.url then
        Music.play(Music.idx > 0 and Music.idx or 1)
    else
        s:Resume()
        Music.playing = true
        Music.refresh()
    end
end

function Music.skip(d)
    local n = #Music.tracks
    if n == 0 then return end
    local i = Music.idx + d
    if i > n then i = 1 elseif i < 1 then i = n end
    Music.play(i)
end

function Music.step()
    local s = Music.sound
    if not s or not Music.fill then return end
    local len, pos = s.TimeLength, s.TimePosition
    Music.fill.Size = UDim2.fromScale((len > 0) and clamp(pos / len, 0, 1) or 0, 1)
    Music.t1.Text = fmtTime(pos)
    Music.t2.Text = fmtTime(len)
end

function Music.build(root)
    local card = mk("Frame", {
        Name = "Music", Parent = root, BackgroundColor3 = T.bg, BackgroundTransparency = 0.16, BorderSizePixel = 0,
        Position = IS_TOUCH and UDim2.fromOffset(12, 88) or UDim2.fromOffset(12, 46), Size = UDim2.fromOffset(252, 102),
    })
    corner(card, 16)
    stroke(card, T.line, 1, 0.3)
    addScale(card)
    card.Visible = CFG.hud.music
    Music.card = card

    local art = mk("Frame", { Parent = card, Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(44, 44), BorderSizePixel = 0 })
    corner(art, 12)
    bindAccent(art, "BackgroundColor3")
    mk("UIGradient", { Parent = art, Rotation = 45, Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(150, 150, 150)) })
    mk("TextLabel", {
        Parent = art, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "♪",
        Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = Color3.new(1, 1, 1),
    })

    Music.title = lbl(card, "Nenhuma faixa", 13, T.text, Enum.Font.GothamBold)
    Music.title.Position = UDim2.fromOffset(64, 12)
    Music.title.Size = UDim2.new(1, -76, 0, 18)
    Music.sub = lbl(card, "Toque em + para adicionar", 11, T.sub, Enum.Font.Gotham)
    Music.sub.Position = UDim2.fromOffset(64, 31)
    Music.sub.Size = UDim2.new(1, -76, 0, 14)

    Music.t1 = lbl(card, "0:00", 9, T.sub, Enum.Font.Gotham)
    Music.t1.Position = UDim2.fromOffset(10, 55)
    Music.t1.Size = UDim2.fromOffset(40, 11)
    Music.t2 = lbl(card, "0:00", 9, T.sub, Enum.Font.Gotham, Enum.TextXAlignment.Right)
    Music.t2.AnchorPoint = Vector2.new(1, 0)
    Music.t2.Position = UDim2.new(1, -10, 0, 55)
    Music.t2.Size = UDim2.fromOffset(40, 11)

    local hit = mk("TextButton", {
        Parent = card, AutoButtonColor = false, Text = "", BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 64), Size = UDim2.new(1, -20, 0, 14),
    })
    local trk = mk("Frame", {
        Parent = hit, Position = UDim2.new(0, 0, 0.5, -2), Size = UDim2.new(1, 0, 0, 4),
        BackgroundColor3 = T.card2, BorderSizePixel = 0,
    })
    corner(trk, 2)
    Music.fill = mk("Frame", { Parent = trk, Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 })
    corner(Music.fill, 2)
    bindAccent(Music.fill, "BackgroundColor3")
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            local s = Music.sound
            if s and s.TimeLength > 0 then
                local r = clamp((i.Position.X - trk.AbsolutePosition.X) / math.max(1, trk.AbsoluteSize.X), 0, 1)
                s.TimePosition = r * s.TimeLength
            end
        end
    end)

    local function cbtn(text, ax, pos, size, cb, filled)
        local b = mk("TextButton", {
            Parent = card, AutoButtonColor = false, Text = text, Font = Enum.Font.GothamBold, TextSize = 15,
            AnchorPoint = Vector2.new(ax, 0), Position = pos, Size = UDim2.fromOffset(size, size), BorderSizePixel = 0,
            BackgroundColor3 = filled and Color3.new(1, 1, 1) or T.card2, BackgroundTransparency = filled and 0 or 0.35,
            TextColor3 = filled and rgb(20, 14, 36) or T.text,
        })
        corner(b, math.floor(size / 2))
        b.MouseButton1Click:Connect(cb)
        return b
    end
    cbtn("+", 0, UDim2.fromOffset(10, 74), 24, function() Music.pop.Visible = not Music.pop.Visible end)
    cbtn("«", 0.5, UDim2.new(0.5, -40, 0, 74), 24, function() Music.skip(-1) end)
    Music.playBtn = cbtn("▶", 0.5, UDim2.new(0.5, 0, 0, 72), 28, function() Music.toggle() end, true)
    cbtn("»", 0.5, UDim2.new(0.5, 40, 0, 74), 24, function() Music.skip(1) end)

    local loop = mk("TextButton", {
        Parent = card, AutoButtonColor = false, Text = "loop", Font = Enum.Font.GothamBold, TextSize = 10,
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 74), Size = UDim2.fromOffset(36, 24),
        BackgroundColor3 = T.card2, BackgroundTransparency = 0.35, TextColor3 = T.sub, BorderSizePixel = 0,
    })
    corner(loop, 12)
    local function paintLoop()
        loop.BackgroundColor3 = Music.loop and T.accent or T.card2
        loop.BackgroundTransparency = Music.loop and 0.15 or 0.35
        loop.TextColor3 = Music.loop and T.text or T.sub
    end
    paintLoop()
    onTheme(paintLoop)
    loop.MouseButton1Click:Connect(function()
        Music.loop = not Music.loop
        paintLoop()
    end)

    local pop = mk("Frame", {
        Parent = root, Visible = false, BackgroundColor3 = T.bg, BackgroundTransparency = 0.1, BorderSizePixel = 0,
        Position = IS_TOUCH and UDim2.fromOffset(12, 196) or UDim2.fromOffset(12, 154), Size = UDim2.fromOffset(252, 118),
    })
    corner(pop, 14)
    stroke(pop, T.line, 1, 0.3)
    addScale(pop)
    Music.pop = pop
    local box = mk("TextBox", {
        Parent = pop, Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 30), BackgroundColor3 = T.card2,
        BorderSizePixel = 0, Text = "", PlaceholderText = "ID do áudio ou nome do arquivo", PlaceholderColor3 = T.sub,
        TextColor3 = T.text, Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    corner(box, 8)
    pad(box, 10, 0, 10, 0)
    local function pbtn(text, pos, cb, accent)
        local b = mk("TextButton", {
            Parent = pop, AutoButtonColor = false, Text = text, Font = Enum.Font.GothamBold, TextSize = 12,
            TextColor3 = Color3.new(1, 1, 1), Position = pos, Size = UDim2.new(0.5, -14, 0, 30), BorderSizePixel = 0,
            BackgroundColor3 = T.card2,
        })
        corner(b, 8)
        if accent then bindAccent(b, "BackgroundColor3") end
        b.MouseButton1Click:Connect(cb)
        return b
    end
    pbtn("Adicionar", UDim2.fromOffset(10, 48), function()
        local ok, res = Music.add(box.Text)
        if ok then
            box.Text = ""
            pop.Visible = false
            Music.play(#Music.tracks)
            HUD.notify("Faixa adicionada", "good")
        else
            HUD.notify(res, "bad")
        end
    end, true)
    pbtn("Escanear pasta", UDim2.new(0.5, 4, 0, 48), function()
        local n = Music.scan()
        if n == nil then
            HUD.notify("Este executor não tem listfiles/getcustomasset", "bad")
        elseif n > 0 then
            HUD.notify(n .. " faixa(s) encontradas", "good")
        else
            HUD.notify("Nenhum arquivo novo em " .. DIR .. "/Music")
        end
    end)
    local hint = lbl(pop, "Arquivos .mp3/.ogg em workspace/" .. DIR .. "/Music", 10, T.sub, Enum.Font.Gotham)
    hint.Position = UDim2.fromOffset(10, 86)
    hint.Size = UDim2.new(1, -20, 0, 22)
    hint.TextWrapped = true
    hint.TextTruncate = Enum.TextTruncate.None
    hint.TextYAlignment = Enum.TextYAlignment.Top
end

function Music.init()
    local s = Instance.new("Sound")
    s.Name = "NXMusic"
    s.Volume = CFG.hud.vol
    s.Looped = false
    s.Parent = SoundService
    Music.sound = s
    onClean(function() pcall(function() s:Stop() s:Destroy() end) end)
    keep(s.Ended:Connect(function()
        if not alive then return end
        if Music.loop then
            s.TimePosition = 0
            s:Play()
        elseif #Music.tracks > 1 then
            Music.skip(1)
        else
            Music.playing = false
            Music.refresh()
        end
    end))
    Music.scan()
    Music.refresh()
end

--------------------------------------------------------------------- esp
ESP.entries = {}

function ESP.make(plr, ch, hum, hrp, head)
    local e = { plr = plr, char = ch }
    e.hl = mk("Highlight", {
        Adornee = ch, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, FillTransparency = 0.72,
        OutlineTransparency = 0.05, FillColor = T.accent, OutlineColor = T.accent2, Parent = stage,
    })
    e.sb = mk("SelectionBox", {
        Adornee = ch, LineThickness = 0.02, SurfaceTransparency = 1, Color3 = rgb(236, 230, 255),
        Transparency = 0.1, Parent = stage,
    })
    e.bb = mk("BillboardGui", {
        Adornee = head or hrp, AlwaysOnTop = true, Size = UDim2.fromOffset(176, 46),
        StudsOffsetWorldSpace = Vector3.new(0, 2.7, 0), LightInfluence = 0, ResetOnSpawn = false,
        MaxDistance = CFG.esp.range, Parent = stage,
    })
    local pill = mk("Frame", {
        Parent = e.bb, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.bg, BackgroundTransparency = 0.12, BorderSizePixel = 0,
    })
    corner(pill, 12)
    e.stroke = stroke(pill, T.accent, 1, 0.5)
    e.sc = mk("UIScale", { Parent = pill })
    local av = mk("ImageLabel", {
        Parent = pill, Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = T.card2, BorderSizePixel = 0, Image = thumb(plr.UserId),
    })
    corner(av, 17)
    local nm = lbl(pill, plr.DisplayName, 12, T.text, Enum.Font.GothamBold)
    nm.Position = UDim2.fromOffset(46, 5)
    nm.Size = UDim2.new(1, -98, 0, 16)
    local hd = lbl(pill, "@" .. plr.Name, 9, T.sub, Enum.Font.Gotham)
    hd.Position = UDim2.fromOffset(46, 21)
    hd.Size = UDim2.new(1, -98, 0, 12)
    e.dist = mk("TextLabel", {
        Parent = pill, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(40, 16),
        BackgroundColor3 = T.accent, BackgroundTransparency = 0.75, BorderSizePixel = 0, Text = "0m",
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = T.accent2,
    })
    corner(e.dist, 8)
    local trk = mk("Frame", {
        Parent = pill, Position = UDim2.fromOffset(46, 36), Size = UDim2.new(1, -56, 0, 4),
        BackgroundColor3 = T.card2, BorderSizePixel = 0,
    })
    corner(trk, 2)
    e.fill = mk("Frame", { Parent = trk, Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.accent, BorderSizePixel = 0 })
    corner(e.fill, 2)

    e.hb = mk("BillboardGui", {
        Adornee = hrp, AlwaysOnTop = true, Size = UDim2.new(4.6, 0, 6.2, 0), LightInfluence = 0,
        ResetOnSpawn = false, MaxDistance = CFG.esp.range, Parent = stage,
    })
    local vt = mk("Frame", {
        Parent = e.hb, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, -4, 0.5, 0), Size = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0,
    })
    e.vfill = mk("Frame", {
        Parent = vt, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = T.good, BorderSizePixel = 0,
    })
    return e
end

function ESP.drop(plr)
    local e = ESP.entries[plr]
    if not e then return end
    for _, k in ipairs({ "hl", "sb", "bb", "hb" }) do
        if e[k] then pcall(function() e[k]:Destroy() end) end
    end
    ESP.entries[plr] = nil
end

function ESP.clear()
    for plr in pairs(ESP.entries) do ESP.drop(plr) end
end

function ESP.recolor()
    for _, e in pairs(ESP.entries) do
        e.hl.FillColor = T.accent
        e.hl.OutlineColor = T.accent2
        e.stroke.Color = T.accent
        e.dist.BackgroundColor3 = T.accent
        e.dist.TextColor3 = T.accent2
    end
end

function ESP.update(e, hum, d)
    local cfg = CFG.esp
    e.hl.Enabled = cfg.chams
    e.sb.Visible = cfg.box
    e.bb.Enabled = cfg.tag
    e.hb.Enabled = cfg.health
    e.bb.MaxDistance = cfg.range
    e.hb.MaxDistance = cfg.range
    local hp = clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
    e.fill.Size = UDim2.new(hp, 0, 1, 0)
    e.fill.BackgroundColor3 = (hp < 0.3) and T.bad or T.accent
    e.vfill.Size = UDim2.fromScale(1, hp)
    e.vfill.BackgroundColor3 = (hp < 0.3) and T.bad or T.good
    e.dist.Text = math.floor(d * 0.28 + 0.5) .. "m"
    e.sc.Scale = clamp(36 / math.max(d, 1), 0.55, 1)
end

function ESP.step()
    local cfg = CFG.esp
    local cam = Workspace.CurrentCamera
    if not cfg.on or not cam then
        ESP.clear()
        HUD.clearTarget()
        return
    end
    local camPos = cam.CFrame.Position
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local seen = {}
    local bestPlr, bestHum, bestD, bestScore
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local ch = plr.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            local skip = (not hum) or (not hrp) or hum.Health <= 0
            if not skip and cfg.team and plr.Team ~= nil and plr.Team == LP.Team then skip = true end
            if not skip then
                local d = (hrp.Position - camPos).Magnitude
                if d > cfg.range then skip = true end
                if not skip then
                    seen[plr] = true
                    local e = ESP.entries[plr]
                    if e and e.char ~= ch then
                        ESP.drop(plr)
                        e = nil
                    end
                    if not e then
                        e = ESP.make(plr, ch, hum, hrp, ch:FindFirstChild("Head"))
                        ESP.entries[plr] = e
                    end
                    ESP.update(e, hum, d)
                    local sp, on = cam:WorldToViewportPoint(hrp.Position)
                    local score
                    if on then
                        score = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    else
                        score = 1e6 + d
                    end
                    if not bestScore or score < bestScore then
                        bestScore, bestPlr, bestHum, bestD = score, plr, hum, d
                    end
                end
            end
        end
    end
    for plr in pairs(ESP.entries) do
        if not seen[plr] then ESP.drop(plr) end
    end
    if cfg.target and bestPlr then
        HUD.setTarget(bestPlr, bestHum, bestD)
    else
        HUD.clearTarget()
    end
end

--------------------------------------------------------------------- movimento & fisica local
Move.bv = nil
Move.bg = nil
Move.defaultSpeed = 16
Move.defaultJump = 50
Move.defaultGrav = Workspace.Gravity

function Move.dash(dist)
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -(dist or 18))
    FX.trigger("jump", FX.ground(hrp.Position))
    HUD.notify("Dash executado (" .. tostring(dist or 18) .. " st)")
end

function Move.stopFly()
    if Move.bv then pcall(function() Move.bv:Destroy() end) Move.bv = nil end
    if Move.bg then pcall(function() Move.bg:Destroy() end) Move.bg = nil end
end

function Move.step(dt)
    local m = CFG.move
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")

    Workspace.Gravity = m.gravOn and m.grav or Move.defaultGrav

    if not hum or not hrp or hum.Health <= 0 then
        Move.stopFly()
        return
    end

    if m.speedOn then
        hum.WalkSpeed = m.speed
    end
    if m.jumpOn then
        if hum.UseJumpPower then
            hum.JumpPower = m.jump
        else
            hum.JumpHeight = m.jump * 0.144
        end
    end

    if m.noclip then
        for _, part in ipairs(ch:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end

    if m.antiVoid and hrp.Position.Y < -180 then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = CFrame.new(hrp.Position.X, 65, hrp.Position.Z)
        HUD.notify("Anti-Void ativado: retornando à superfície", "warn")
    end

    if m.spinOn then
        hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(m.spinSpeed * 60 * dt), 0)
    end

    if m.fly then
        if not Move.bv or Move.bv.Parent ~= hrp then
            Move.stopFly()
            Move.bv = mk("BodyVelocity", {
                MaxForce = Vector3.new(1e5, 1e5, 1e5), Velocity = Vector3.zero, Parent = hrp,
            })
            Move.bg = mk("BodyGyro", {
                MaxTorque = Vector3.new(1e5, 1e5, 1e5), P = 9e4, CFrame = hrp.CFrame, Parent = hrp,
            })
        end
        local cam = Workspace.CurrentCamera
        local dir = Vector3.zero
        if cam then
            local md = hum.MoveDirection
            if md.Magnitude > 0.05 then
                local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                local forward = (flatLook.Magnitude > 0.01) and flatLook.Unit or Vector3.new(0, 0, -1)
                local right = Vector3.new(-forward.Z, 0, forward.X)
                local fAmt = md:Dot(forward)
                local rAmt = md:Dot(right)
                dir = (cam.CFrame.LookVector * fAmt) + (cam.CFrame.RightVector * rAmt)
            end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
            Move.bg.CFrame = cam.CFrame
        end
        local goal = (dir.Magnitude > 0.01) and (dir.Unit * m.flySpeed * Xtra.flyMul()) or Vector3.zero
        local sm = CFG.body.flySmooth
        if sm > 0 then
            Move.bv.Velocity = Move.bv.Velocity:Lerp(goal, clamp(dt * sm, 0, 1))
        else
            Move.bv.Velocity = goal
        end
        hum.PlatformStand = true
    else
        if Move.bv then
            Move.stopFly()
            hum.PlatformStand = false
        end
    end
end

keep(UIS.JumpRequest:Connect(function()
    if not alive or not CFG.move.infJump then return end
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

onClean(function()
    Move.stopFly()
    Workspace.Gravity = Move.defaultGrav
end)

--------------------------------------------------------------------- camera & ambiente
CamUtil.orig = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    Brightness = Lighting.Brightness,
    FogEnd = Lighting.FogEnd,
    GlobalShadows = Lighting.GlobalShadows,
}
CamUtil.fcCF = nil

function CamUtil.step(dt)
    local c = CFG.cam
    local cam = Workspace.CurrentCamera
    if cam then
        if c.fovOn then cam.FieldOfView = c.fov end
        if HUD.cross then HUD.cross.Visible = c.crosshair end
        if HUD.fovRing then
            HUD.fovRing.Visible = c.fovRing
            HUD.fovRing.Size = UDim2.fromOffset(c.fovRadius * 2, c.fovRadius * 2)
        end

        if c.freecam then
            if not CamUtil.fcCF then CamUtil.fcCF = cam.CFrame end
            cam.CameraType = Enum.CameraType.Scriptable
            local moveVec = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then moveVec = moveVec + CamUtil.fcCF.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then moveVec = moveVec - CamUtil.fcCF.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then moveVec = moveVec + CamUtil.fcCF.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then moveVec = moveVec - CamUtil.fcCF.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space) then moveVec = moveVec + Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.Q) then moveVec = moveVec - Vector3.new(0, 1, 0) end
            local ch = LP.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if hum and hum.MoveDirection.Magnitude > 0.05 then
                moveVec = moveVec + CamUtil.fcCF.LookVector * 0.85
            end
            if moveVec.Magnitude > 0.01 then
                CamUtil.fcCF = CamUtil.fcCF + (moveVec.Unit * c.freecamSpeed * dt)
            end
            cam.CFrame = CamUtil.fcCF
        elseif CamUtil.fcCF then
            CamUtil.fcCF = nil
            cam.CameraType = Enum.CameraType.Custom
        end
    end

    pcall(function() LP.CameraMaxZoomDistance = c.maxZoom end)

    if c.fullbright then
        Lighting.Ambient = rgb(185, 185, 185)
        Lighting.OutdoorAmbient = rgb(185, 185, 185)
        Lighting.Brightness = 2
        Lighting.GlobalShadows = false
    else
        Lighting.Ambient = CamUtil.orig.Ambient
        Lighting.OutdoorAmbient = CamUtil.orig.OutdoorAmbient
        Lighting.Brightness = CamUtil.orig.Brightness
        Lighting.GlobalShadows = CamUtil.orig.GlobalShadows
    end

    if c.noFog then
        Lighting.FogEnd = 1e6
    else
        Lighting.FogEnd = CamUtil.orig.FogEnd
    end
end

onClean(function()
    local cam = Workspace.CurrentCamera
    if cam then cam.CameraType = Enum.CameraType.Custom end
    for k, v in pairs(CamUtil.orig) do setp(Lighting, k, v) end
end)

--------------------------------------------------------------------- utilidades & waypoints
Tools.waypoints = {}
Tools.route = {}
Tools.recording = false
Tools.replaying = false

function Tools.saveWaypoint(name)
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then
        HUD.notify("Personagem indisponível", "bad")
        return nil
    end
    local labelName = trim(name)
    if labelName == "" then labelName = "Ponto #" .. (#Tools.waypoints + 1) end
    local wp = { name = labelName, cf = hrp.CFrame, pos = hrp.Position }
    Tools.waypoints[#Tools.waypoints + 1] = wp
    Tools.persist()
    HUD.notify("Salvo: " .. labelName, "good")
    return wp
end

function Tools.tpWaypoint(idx)
    local wp = Tools.waypoints[idx]
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not wp or not hrp then return end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.CFrame = wp.cf + Vector3.new(0, 2, 0)
    FX.trigger("land", FX.ground(hrp.Position))
    HUD.notify("Teleportado para " .. wp.name)
end

function Tools.tpToPlayer(plr)
    if not plr or not plr.Character then return end
    local targetHrp = plr.Character:FindFirstChild("HumanoidRootPart")
    local myHrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if targetHrp and myHrp then
        myHrp.AssemblyLinearVelocity = Vector3.zero
        myHrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, 3.5)
        HUD.notify("Foi até " .. plr.DisplayName, "good")
    end
end

keep(LP.Idled:Connect(function()
    if not alive or not CFG.util.antiAfk then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end))

--------------------------------------------------------------------- v4: salvamento, corpo, mundo, tela, atalhos, perfis, rotas
Xtra.last = { death = nil }
Xtra.prev = {}
Xtra.fx = {}
Xtra.envOn = {}
Xtra.visAcc = 0
Xtra.hudAcc = 0
Xtra.route = { running = false, paused = false, token = 0 }
Xtra.defaultFov = 70
Xtra.envOrig = { ClockTime = Lighting.ClockTime, ExposureCompensation = Lighting.ExposureCompensation }

local function chr()
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    return ch, hum, hrp
end

local function killObj(o)
    if o then pcall(function() o:Destroy() end) end
end

---------------------------------------------------------------- waypoints & checkpoints salvos por jogo
local WP_FILE = DIR .. "/waypoints_v4.json"
local PID = tostring(game.PlaceId)
local WPS = {}
Tools.cps = {}
Tools.listeners = {}

local function cfToList(cf) return { cf:GetComponents() } end
local function listToCf(t)
    if type(t) == "table" and #t == 12 then
        local ok, cf = pcall(function() return CFrame.new(table.unpack(t)) end)
        if ok then return cf end
    end
    return nil
end

function Tools.persist()
    if FS then
        local rec = { wp = {}, cp = {} }
        for _, w in ipairs(Tools.waypoints) do
            rec.wp[#rec.wp + 1] = { n = w.name, c = cfToList(w.cf) }
        end
        for i = 1, 3 do
            if Tools.cps[i] then rec.cp[tostring(i)] = cfToList(Tools.cps[i]) end
        end
        WPS[PID] = rec
        pcall(function()
            ensureDir(DIR)
            writefile(WP_FILE, HttpService:JSONEncode(WPS))
        end)
    end
    if Xtra.routeRender then pcall(Xtra.routeRender) end
    for _, f in ipairs(Tools.listeners) do pcall(f) end
end

if FS then
    pcall(function()
        if isfile(WP_FILE) then
            local data = HttpService:JSONDecode(readfile(WP_FILE))
            if type(data) == "table" then WPS = data end
        end
    end)
    local rec = WPS[PID]
    if type(rec) == "table" then
        if type(rec.wp) == "table" then
            for _, w in ipairs(rec.wp) do
                local cf = listToCf(w.c)
                if cf then
                    Tools.waypoints[#Tools.waypoints + 1] = { name = tostring(w.n or "Ponto"), cf = cf, pos = cf.Position }
                end
            end
        end
        if type(rec.cp) == "table" then
            for k, c in pairs(rec.cp) do
                local i, cf = tonumber(k), listToCf(c)
                if i and cf then Tools.cps[i] = cf end
            end
        end
    end
end

---------------------------------------------------------------- teleporte
function Xtra.tp(cf, label)
    local _, _, hrp = chr()
    if not hrp then
        HUD.notify("Personagem indisponível", "bad")
        return
    end
    if CFG.tp.smooth then
        local info = TweenInfo.new(CFG.tp.time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        pcall(function() TweenService:Create(hrp, info, { CFrame = cf }):Play() end)
    else
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = cf
    end
    if label then HUD.notify(label, "good") end
end

local function downRay(pos, ignore)
    local p = RaycastParams.new()
    p.FilterType = Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances = ignore or {}
    return Workspace:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -2000, 0), p)
end

local function rotOnly(cf) return cf - cf.Position end

function Xtra.tpForward()
    local _, _, hrp = chr()
    if hrp then Xtra.tp(hrp.CFrame * CFrame.new(0, 0, -CFG.tp.fwd), "Teleporte à frente") end
end

function Xtra.tpUp()
    local _, _, hrp = chr()
    if hrp then Xtra.tp(hrp.CFrame + Vector3.new(0, CFG.tp.up, 0), "Teleporte para cima") end
end

function Xtra.tpGround()
    local ch, _, hrp = chr()
    if not hrp then return end
    local hit = downRay(hrp.Position, { ch })
    if hit then
        Xtra.tp(CFrame.new(hit.Position + Vector3.new(0, 3.2, 0)) * rotOnly(hrp.CFrame), "No chão")
    else
        HUD.notify("Nenhum chão abaixo", "bad")
    end
end

function Xtra.tpSpawn()
    local sp = Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
    if sp then
        Xtra.tp(sp.CFrame + Vector3.new(0, 4, 0), "Spawn")
    else
        HUD.notify("Este jogo não tem SpawnLocation", "bad")
    end
end

function Xtra.tpDeath()
    if Xtra.last.death then
        Xtra.tp(Xtra.last.death + Vector3.new(0, 3, 0), "Local da última morte")
    else
        HUD.notify("Ainda não morreu nesta sessão", "bad")
    end
end

function Xtra.tpRandom()
    local ch, _, hrp = chr()
    if not hrp then return end
    local a = math.random() * math.pi * 2
    local r = CFG.tp.rand
    local x, z = hrp.Position.X + math.cos(a) * r, hrp.Position.Z + math.sin(a) * r
    local hit = downRay(Vector3.new(x, hrp.Position.Y + 100, z), { ch })
    if hit then
        Xtra.tp(CFrame.new(hit.Position + Vector3.new(0, 3.2, 0)) * rotOnly(hrp.CFrame), "Teleporte aleatório")
    else
        HUD.notify("Sem chão no ponto sorteado, tente de novo", "warn")
    end
end

function Xtra.cpSet(i)
    local _, _, hrp = chr()
    if not hrp then return end
    Tools.cps[i] = hrp.CFrame
    Tools.persist()
    HUD.notify("Checkpoint " .. i .. " salvo", "good")
end

function Xtra.cpGo(i)
    local cf = Tools.cps[i]
    if not cf then
        HUD.notify("Checkpoint " .. i .. " está vazio", "bad")
        return
    end
    Xtra.tp(cf + Vector3.new(0, 3, 0), "Checkpoint " .. i)
end

local function clickTarget(x, y, screen)
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local ray = screen and cam:ScreenPointToRay(x, y) or cam:ViewportPointToRay(x, y)
    local p = RaycastParams.new()
    p.FilterType = Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances = { LP.Character }
    local hit = Workspace:Raycast(ray.Origin, ray.Direction * 5000, p)
    local _, _, hrp = chr()
    if hit and hrp then
        Xtra.tp(CFrame.new(hit.Position + Vector3.new(0, 3.2, 0)) * rotOnly(hrp.CFrame))
    end
end

keep(UIS.InputBegan:Connect(function(i, gp)
    if gp or not alive then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 and CFG.body.clickTp and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        local m = UIS:GetMouseLocation()
        clickTarget(m.X, m.Y, false)
    end
end))
keep(UIS.TouchTapInWorld:Connect(function(pos, processed)
    if processed or not alive or not CFG.body.clickTp then return end
    clickTarget(pos.X, pos.Y, true)
end))

---------------------------------------------------------------- dash, voo, espectar
function Xtra.dash()
    local b = CFG.body
    local now = os.clock()
    if now - (Xtra.lastDash or 0) < b.dashCd then return end
    local _, hum, hrp = chr()
    if not hrp then return end
    Xtra.lastDash = now
    local look = hrp.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if hum and hum.MoveDirection.Magnitude > 0.1 then flat = hum.MoveDirection end
    if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
    local vy = hrp.AssemblyLinearVelocity.Y
    hrp.AssemblyLinearVelocity = flat.Unit * b.dashPower + Vector3.new(0, vy, 0)
    pcall(function() FX.trigger("jump", FX.ground(hrp.Position)) end)
end

function Xtra.flyMul()
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then return CFG.body.flyBoost end
    return 1
end

function Xtra.spectate(plr)
    local cam = Workspace.CurrentCamera
    if not cam then return end
    if plr and plr.Character then
        local h = plr.Character:FindFirstChildOfClass("Humanoid")
        if h then
            cam.CameraSubject = h
            Xtra.spec = plr
            HUD.notify("Observando " .. plr.DisplayName)
            return
        end
    end
    local _, hum = chr()
    if hum then cam.CameraSubject = hum end
    Xtra.spec = nil
end

---------------------------------------------------------------- servidor
function Xtra.hop(small)
    if not httpReq then
        HUD.notify("Este executor não tem request", "bad")
        return
    end
    HUD.notify("Procurando servidor...", "warn")
    task.spawn(function()
        local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
            .. "/servers/Public?sortOrder=" .. (small and "Asc" or "Desc") .. "&limit=100"
        local ok, res = pcall(httpReq, { Url = url, Method = "GET" })
        if not ok or not res or not res.Body then
            HUD.notify("Falha ao listar servidores", "bad")
            return
        end
        local okj, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
        if not okj or type(data) ~= "table" or type(data.data) ~= "table" then
            HUD.notify("Resposta inválida da lista", "bad")
            return
        end
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers - 1 then
                HUD.notify("Entrando em outro servidor", "good")
                pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP) end)
                return
            end
        end
        HUD.notify("Nenhum servidor livre encontrado", "bad")
    end)
end

function Xtra.rejoinInit()
    pcall(function()
        local pg = CoreGui:FindFirstChild("RobloxPromptGui")
        local ov = pg and pg:FindFirstChild("promptOverlay")
        if not ov then return end
        keep(ov.ChildAdded:Connect(function(c)
            if c.Name == "ErrorPrompt" and CFG.util.autoRejoin then
                task.wait(1.5)
                pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
            end
        end))
    end)
end

---------------------------------------------------------------- visual da rota no mundo (bolinhas numeradas, linhas, pilar)
Xtra.rv = { folder = nil, balls = {}, pillar = nil, active = 0, acc = 0 }

local function rvPart(props, parent)
    props.Anchored = true
    props.CanCollide = false
    props.CanQuery = false
    props.CanTouch = false
    props.CastShadow = false
    props.Material = Enum.Material.Neon
    props.Parent = parent
    return mk("Part", props)
end

local function rvLabel(part, text, color)
    local bb = mk("BillboardGui", {
        Size = UDim2.fromOffset(44, 20), StudsOffset = Vector3.new(0, 2, 0), AlwaysOnTop = true, Parent = part,
    })
    mk("TextLabel", {
        Parent = bb, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = text, Font = Enum.Font.GothamBold,
        TextSize = 14, TextColor3 = color or Color3.new(1, 1, 1), TextStrokeTransparency = 0.4,
    })
end

local function rvLine(a, b, color, trans, parent)
    local len = (b - a).Magnitude
    if len < 0.05 then return end
    rvPart({
        Name = "L", Size = Vector3.new(0.18, 0.18, len), CFrame = CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2),
        Color = color, Transparency = trans,
    }, parent)
end

function Xtra.routeRender()
    local rv = Xtra.rv
    if not rv.folder or rv.folder.Parent == nil then
        rv.folder = mk("Folder", { Name = "NXRoute", Parent = Workspace })
    end
    rv.folder:ClearAllChildren()
    rv.balls = {}
    rv.pillar = nil
    if not CFG.route.show then return end

    local pts = Tools.waypoints
    local prev, first
    for i, wp in ipairs(pts) do
        local v = wp.pos
        local ball = rvPart({
            Name = "P" .. i, Shape = Enum.PartType.Ball, Size = Vector3.new(1.4, 1.4, 1.4), Color = T.accent, Position = v,
        }, rv.folder)
        rvLabel(ball, tostring(i))
        rv.balls[i] = ball
        if prev then rvLine(prev, v, T.accent2, 0.35, rv.folder) end
        first = first or v
        prev = v
    end
    if CFG.route.loop and #pts > 2 and prev and first then
        rvLine(prev, first, T.accent2, 0.75, rv.folder)
    end

    for i = 1, 3 do
        local cf = Tools.cps[i]
        if cf then
            local d = rvPart({
                Name = "C" .. i, Size = Vector3.new(1.2, 1.2, 1.2), Color = T.good, CFrame = CFrame.new(cf.Position) * CFrame.Angles(0.6, 0.6, 0),
            }, rv.folder)
            rvLabel(d, "C" .. i, T.good)
        end
    end
    Xtra.routeMark()
end

function Xtra.routeMark()
    local rv = Xtra.rv
    for i, ball in pairs(rv.balls) do
        if ball and ball.Parent then
            local on = (i == rv.active)
            ball.Color = on and Color3.new(1, 1, 1) or T.accent
            ball.Size = on and Vector3.new(2.2, 2.2, 2.2) or Vector3.new(1.4, 1.4, 1.4)
        end
    end
    if rv.pillar and rv.pillar.Parent then
        rv.pillar:Destroy()
    end
    rv.pillar = nil
    local wp = rv.active > 0 and Tools.waypoints[rv.active]
    if wp and CFG.route.show and CFG.route.pillar and rv.folder and rv.folder.Parent then
        rv.pillar = rvPart({
            Name = "Pillar", Size = Vector3.new(0.6, 60, 0.6), Color = T.accent2, Transparency = 0.5,
            Position = wp.pos + Vector3.new(0, 30, 0),
        }, rv.folder)
    end
end

function Xtra.routeWatch(dt)
    local rv = Xtra.rv
    rv.acc = rv.acc + dt
    if rv.acc < 1 then return end
    rv.acc = 0
    if CFG.route.show and (not rv.folder or rv.folder.Parent == nil) then Xtra.routeRender() end
end

onTheme(function() pcall(Xtra.routeRender) end)
onClean(function()
    killObj(Xtra.rv.folder)
    Xtra.rv.folder = nil
end)

function Xtra.routeExport()
    local list = {}
    for _, w in ipairs(Tools.waypoints) do
        list[#list + 1] = { n = w.name, x = w.pos.X, y = w.pos.Y, z = w.pos.Z }
    end
    local json = HttpService:JSONEncode(list)
    if clipFn then
        clipFn(json)
        HUD.notify("Rota copiada (" .. #list .. " pontos)", "good")
    else
        HUD.notify("Executor sem clipboard", "bad")
    end
    return json
end

function Xtra.routeImport(text)
    local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
    if not ok or type(data) ~= "table" then
        HUD.notify("JSON da rota inválido", "bad")
        return
    end
    Xtra.routeStop(true)
    local t = Tools.waypoints
    for i = #t, 1, -1 do t[i] = nil end
    for _, p in ipairs(data) do
        if type(p) == "table" and tonumber(p.x) and tonumber(p.y) and tonumber(p.z) and #t < 60 then
            local cf = CFrame.new(tonumber(p.x), tonumber(p.y), tonumber(p.z))
            t[#t + 1] = { name = tostring(p.n or ("Ponto #" .. (#t + 1))), cf = cf, pos = cf.Position }
        end
    end
    Tools.persist()
    HUD.notify(#t .. " pontos importados", "good")
end

---------------------------------------------------------------- rota entre waypoints
function Xtra.routeStop(silent)
    local r = Xtra.route
    if r.running then
        r.token = r.token + 1
        r.running = false
        r.paused = false
        Xtra.rv.active = 0
        pcall(Xtra.routeMark)
        if not silent then HUD.notify("Rota parada", "warn") end
    end
end

function Xtra.routeStart()
    local r = Xtra.route
    if r.running then return end
    if #Tools.waypoints < 1 then
        HUD.notify("Salve pontos primeiro (aba Teleporte)", "bad")
        return
    end
    r.token = r.token + 1
    local my = r.token
    r.running = true
    r.paused = false
    HUD.notify("Rota iniciada: " .. #Tools.waypoints .. " pontos", "good")
    task.spawn(function()
        local dir, i = 1, 1
        local function go() return alive and r.running and r.token == my end
        while go() do
            local wp = Tools.waypoints[i]
            if not wp then break end
            Xtra.rv.active = i
            Xtra.routeMark()
            local _, _, hrp = chr()
            if not hrp then break end
            local a = hrp.Position
            local b = wp.pos + Vector3.new(0, 3, 0)
            local dur = math.max(0.05, (b - a).Magnitude / math.max(1, CFG.route.speed))
            local t = 0
            while t < dur and go() do
                local dt = RunService.Heartbeat:Wait()
                if not r.paused then
                    t = t + dt
                    local _, _, h2 = chr()
                    if not h2 then break end
                    h2.AssemblyLinearVelocity = Vector3.zero
                    h2.CFrame = CFrame.new(a:Lerp(b, math.min(1, t / dur))) * rotOnly(h2.CFrame)
                end
            end
            if not go() then break end
            local waited = 0
            while waited < CFG.route.wait and go() do
                waited = waited + RunService.Heartbeat:Wait()
            end
            i = i + dir
            local n = #Tools.waypoints
            if i > n or i < 1 then
                if CFG.route.pingPong and n > 1 then
                    dir = -dir
                    i = clamp(i + 2 * dir, 1, n)
                elseif CFG.route.loop then
                    i = 1
                else
                    break
                end
            end
        end
        if r.token == my then
            r.running = false
            r.paused = false
            Xtra.rv.active = 0
            Xtra.routeMark()
            HUD.notify("Rota finalizada", "good")
        end
    end)
end

function Xtra.routePause()
    local r = Xtra.route
    if not r.running then return end
    r.paused = not r.paused
    HUD.notify(r.paused and "Rota pausada" or "Rota retomada", "warn")
end

function Xtra.routeReverse()
    local t = Tools.waypoints
    local n = #t
    for i = 1, math.floor(n / 2) do t[i], t[n - i + 1] = t[n - i + 1], t[i] end
    Tools.persist()
    HUD.notify("Ordem dos pontos invertida")
end

function Xtra.routeClear()
    Xtra.routeStop(true)
    local t = Tools.waypoints
    for i = #t, 1, -1 do t[i] = nil end
    Tools.persist()
    HUD.notify("Pontos apagados", "warn")
end

---------------------------------------------------------------- ambiente (so no seu cliente)
local function fxSet(class, name, on, props)
    local o = Xtra.fx[name]
    if on then
        if not o or o.Parent ~= Lighting then
            o = mk(class, { Name = name, Parent = Lighting })
            Xtra.fx[name] = o
        end
        for k, v in pairs(props) do o[k] = v end
        o.Enabled = true
    elseif o then
        killObj(o)
        Xtra.fx[name] = nil
    end
end

function Xtra.envStep(dt)
    local e = CFG.env
    local on = Xtra.envOn

    if e.brightOn then Lighting.Brightness = e.bright end
    if e.shadowsOff then Lighting.GlobalShadows = false end
    if e.ambOn then
        local white = rgb(200, 200, 200)
        Lighting.Ambient = CamUtil.orig.Ambient:Lerp(white, e.amb)
        Lighting.OutdoorAmbient = CamUtil.orig.OutdoorAmbient:Lerp(white, e.amb)
    end

    if e.clockOn then
        if e.dayCycle then e.clock = (e.clock + dt * 0.25 * e.daySpeed) % 24 end
        Lighting.ClockTime = e.clock
        on.clock = true
    elseif on.clock then
        on.clock = false
        Lighting.ClockTime = Xtra.envOrig.ClockTime
    end

    if e.expOn then
        Lighting.ExposureCompensation = e.exposure
        on.exp = true
    elseif on.exp then
        on.exp = false
        Lighting.ExposureCompensation = Xtra.envOrig.ExposureCompensation
    end

    fxSet("BlurEffect", "NXBlur", e.blur > 0, { Size = e.blur })
    fxSet("DepthOfFieldEffect", "NXDof", e.dof > 0, { FarIntensity = e.dof, NearIntensity = 0, FocusDistance = 30, InFocusRadius = 20 })
    fxSet("SunRaysEffect", "NXRays", e.rays > 0, { Intensity = e.rays, Spread = 1 })
end

onClean(function()
    for k, o in pairs(Xtra.fx) do killObj(o) Xtra.fx[k] = nil end
    setp(Lighting, "ClockTime", Xtra.envOrig.ClockTime)
    setp(Lighting, "ExposureCompensation", Xtra.envOrig.ExposureCompensation)
end)

---------------------------------------------------------------- tela: vinheta, barras, fps, performance
function Xtra.screenBuild()
    local root = mk("Frame", { Name = "NXScreen", Parent = gOverlay, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
    local vig = mk("Frame", { Name = "Vig", Parent = root, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false })
    local grads = {}
    local sides = {
        { UDim2.fromScale(1, 0.32), UDim2.fromScale(0, 0), 90 },
        { UDim2.fromScale(1, 0.32), UDim2.fromScale(0, 0.68), -90 },
        { UDim2.fromScale(0.22, 1), UDim2.fromScale(0, 0), 0 },
        { UDim2.fromScale(0.22, 1), UDim2.fromScale(0.78, 0), 180 },
    }
    for _, s in ipairs(sides) do
        local f = mk("Frame", { Parent = vig, Size = s[1], Position = s[2], BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 })
        grads[#grads + 1] = mk("UIGradient", { Parent = f, Rotation = s[3], Transparency = seq2(0.5, 1) })
    end
    local bars = mk("Frame", { Name = "Bars", Parent = root, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false })
    mk("Frame", { Parent = bars, Size = UDim2.fromScale(1, 0.11), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 })
    mk("Frame", {
        Parent = bars, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 0.11), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0,
    })
    Xtra.scr = { root = root, vig = vig, grads = grads, bars = bars }
end

function Xtra.screenApply()
    local s = CFG.screen
    if not Xtra.scr then return end
    Xtra.scr.vig.Visible = s.vignette
    for _, g in ipairs(Xtra.scr.grads) do g.Transparency = seq2(1 - s.vignetteAmt, 1) end
    Xtra.scr.bars.Visible = s.bars
end

function Xtra.fpsApply()
    local s = CFG.screen
    if setfpscap and (s.capOn or Xtra.capped) then
        pcall(setfpscap, s.capOn and s.cap or 0)
        Xtra.capped = s.capOn
    end
end

function Xtra.perfApply(on)
    if on then
        Xtra.perfOrig = Xtra.perfOrig or {
            q = pc(function() return settings().Rendering.QualityLevel end),
            deco = pc(function() return Workspace.Terrain.Decoration end),
        }
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        pcall(function() Workspace.Terrain.Decoration = false end)
    elseif Xtra.perfOrig then
        local o = Xtra.perfOrig
        if o.q then pcall(function() settings().Rendering.QualityLevel = o.q end) end
        if o.deco ~= nil then pcall(function() Workspace.Terrain.Decoration = o.deco end) end
        Xtra.perfOrig = nil
    end
end

---------------------------------------------------------------- hud extra (posicao, velocidade, memoria)
function Xtra.hudBuild()
    local h = mk("TextLabel", {
        Name = "NXHudx", Parent = gHud, BackgroundColor3 = T.bg, BackgroundTransparency = 0.25, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, IS_TOUCH and 52 or 10),
        AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0), Text = "", Font = Enum.Font.Code,
        TextSize = 12, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left, Visible = false,
    })
    corner(h, 8)
    pad(h, 8, 6, 8, 6)
    Xtra.hudx = h
end

function Xtra.hudApply()
    local h = CFG.hud
    if Xtra.hudx then Xtra.hudx.Visible = (h.pos or h.speed or h.mem) and true or false end
end

function Xtra.hudStep(dt)
    Xtra.hudAcc = Xtra.hudAcc + dt
    if Xtra.hudAcc < 0.2 or not Xtra.hudx then return end
    Xtra.hudAcc = 0
    local h = CFG.hud
    if not (h.pos or h.speed or h.mem) then return end
    local _, _, hrp = chr()
    local lines = {}
    if h.pos and hrp then
        local p = hrp.Position
        lines[#lines + 1] = string.format("pos %.0f, %.0f, %.0f", p.X, p.Y, p.Z)
    end
    if h.speed and hrp then
        lines[#lines + 1] = string.format("vel %.0f st/s", hrp.AssemblyLinearVelocity.Magnitude)
    end
    if h.mem then
        local mb = pc(function() return Stats:GetTotalMemoryUsageMb() end)
        lines[#lines + 1] = string.format("mem %.0f MB", mb or 0)
    end
    Xtra.hudx.Text = table.concat(lines, "\n")
end

---------------------------------------------------------------- transicoes (desligar restaura o valor original)
function Xtra.edges()
    local m, c = CFG.move, CFG.cam
    local _, hum = chr()
    local pv = Xtra.prev
    if hum then
        if pv.speedOn and not m.speedOn then hum.WalkSpeed = Move.defaultSpeed end
        if pv.jumpOn and not m.jumpOn then pcall(function() hum.JumpPower = Move.defaultJump end) end
        if pv.fly and not m.fly then hum.PlatformStand = false end
    end
    if pv.fovOn and not c.fovOn then
        local cam = Workspace.CurrentCamera
        if cam then cam.FieldOfView = Xtra.defaultFov end
    end
    if pv.perf ~= CFG.screen.perf then
        if CFG.screen.perf or pv.perf ~= nil then Xtra.perfApply(CFG.screen.perf) end
    end
    pv.speedOn, pv.jumpOn, pv.fly, pv.fovOn, pv.perf = m.speedOn, m.jumpOn, m.fly, c.fovOn, CFG.screen.perf
end

---------------------------------------------------------------- efeitos visuais do corpo
function Xtra.visuals(ch, hrp)
    local b = CFG.body

    if b.outline then
        if not Xtra.hl or Xtra.hl.Parent ~= ch then
            killObj(Xtra.hl)
            Xtra.hl = mk("Highlight", { Name = "NXOutline", Adornee = ch, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Parent = ch })
        end
        Xtra.hl.FillColor = T.accent
        Xtra.hl.OutlineColor = T.accent2
        Xtra.hl.FillTransparency = b.outlineFill
    elseif Xtra.hl then
        killObj(Xtra.hl)
        Xtra.hl = nil
    end

    if b.aura then
        if not Xtra.aura or Xtra.aura.Parent ~= hrp then
            killObj(Xtra.aura)
            Xtra.aura = mk("ParticleEmitter", {
                Name = "NXAura", Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(1, 4),
                SpreadAngle = Vector2.new(180, 180), Size = seq2(0.5, 0), LightEmission = 1, Parent = hrp,
            })
        end
        Xtra.aura.Rate = b.auraRate
        Xtra.aura.Color = ColorSequence.new(T.accent, T.accent2)
    elseif Xtra.aura then
        killObj(Xtra.aura)
        Xtra.aura = nil
    end

    if b.light then
        if not Xtra.lamp or Xtra.lamp.Parent ~= hrp then
            killObj(Xtra.lamp)
            Xtra.lamp = mk("PointLight", { Name = "NXLight", Shadows = false, Parent = hrp })
        end
        Xtra.lamp.Brightness = b.lightBright
        Xtra.lamp.Range = b.lightRange
        Xtra.lamp.Color = T.accent2
    elseif Xtra.lamp then
        killObj(Xtra.lamp)
        Xtra.lamp = nil
    end

    if b.trail then
        if not Xtra.trail or Xtra.trail.Parent ~= hrp then
            killObj(Xtra.trail)
            killObj(Xtra.a0)
            killObj(Xtra.a1)
            Xtra.a0 = mk("Attachment", { Name = "NXT0", Position = Vector3.new(0, 1, 0), Parent = hrp })
            Xtra.a1 = mk("Attachment", { Name = "NXT1", Position = Vector3.new(0, -1.5, 0), Parent = hrp })
            Xtra.trail = mk("Trail", {
                Name = "NXTrail", Attachment0 = Xtra.a0, Attachment1 = Xtra.a1, Lifetime = 0.6,
                LightEmission = 0.8, Transparency = seq2(0.2, 1), Parent = hrp,
            })
        end
        Xtra.trail.Color = ColorSequence.new(T.accent, T.accent2)
    elseif Xtra.trail then
        killObj(Xtra.trail)
        killObj(Xtra.a0)
        killObj(Xtra.a1)
        Xtra.trail, Xtra.a0, Xtra.a1 = nil, nil, nil
    end

    if b.hideSelf or Xtra.hidden then
        local v = b.hideSelf and 1 or 0
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") then d.LocalTransparencyModifier = v end
        end
        Xtra.hidden = b.hideSelf
    end
end

onClean(function()
    killObj(Xtra.hl)
    killObj(Xtra.aura)
    killObj(Xtra.lamp)
    killObj(Xtra.trail)
    killObj(Xtra.a0)
    killObj(Xtra.a1)
    if Xtra.hudx then killObj(Xtra.hudx) end
    if Xtra.scr then killObj(Xtra.scr.root) end
    Xtra.routeStop(true)
    Xtra.perfApply(false)
    local _, hum = chr()
    if hum then
        pcall(function() hum.CameraOffset = Vector3.zero end)
        if Xtra.origHip ~= nil then hum.HipHeight = Xtra.origHip end
    end
    pcall(function() LP.CameraMinZoomDistance = 0.5 end)
    if Xtra.capped and setfpscap then pcall(setfpscap, 0) end
end)

---------------------------------------------------------------- passo principal
function Xtra.step(dt)
    local b, m = CFG.body, CFG.move
    Xtra.edges()
    Xtra.envStep(dt)
    Xtra.hudStep(dt)
    Xtra.routeWatch(dt)
    if Xtra.cmdStep then Xtra.cmdStep(dt) end

    local ch, hum, hrp = chr()
    if not ch or not hum or not hrp or hum.Health <= 0 then return end

    -- sprint
    local base = m.speedOn and m.speed or Move.defaultSpeed
    local sprintNow = false
    if b.sprint then
        if IS_TOUCH then
            sprintNow = hum.MoveDirection.Magnitude > 0.1
        else
            sprintNow = UIS:IsKeyDown(Enum.KeyCode.LeftShift)
        end
    end
    if sprintNow then
        hum.WalkSpeed = base * b.sprintMul
        Xtra.sprinting = true
    elseif Xtra.sprinting then
        Xtra.sprinting = false
        if not m.speedOn then hum.WalkSpeed = Move.defaultSpeed end
    end

    -- bhop
    if b.bhop and (UIS:IsKeyDown(Enum.KeyCode.Space) or hum.Jump) and hum.FloorMaterial ~= Enum.Material.Air then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end

    -- altura do quadril
    if b.hipOn then
        if Xtra.origHip == nil then Xtra.origHip = hum.HipHeight end
        hum.HipHeight = b.hip
    elseif Xtra.origHip ~= nil then
        hum.HipHeight = Xtra.origHip
        Xtra.origHip = nil
    end

    -- sem ragdoll / queda
    local want = b.noRagdoll and true or false
    if want ~= (Xtra.ragState or false) or (want and Xtra.ragHum ~= hum) then
        Xtra.ragState, Xtra.ragHum = want, hum
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not want)
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not want)
        end)
    end

    -- andar sozinho
    if b.autoWalk and not m.fly and hum.MoveDirection.Magnitude < 0.1 then
        hum:Move(Vector3.new(0, 0, -1), true)
    end

    -- noclip extra (voando ou em rota)
    local routeNoclip = Xtra.route.running and CFG.route.noclip
    if (m.fly and b.flyNoclip) or routeNoclip then
        for _, part in ipairs(ch:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
        end
    end

    -- camera extra
    local cx = CFG.cam2
    if cx.zoomOn then
        pcall(function() LP.CameraMinZoomDistance = cx.zoomMin end)
        Xtra.zoomed = true
    elseif Xtra.zoomed then
        Xtra.zoomed = false
        pcall(function() LP.CameraMinZoomDistance = 0.5 end)
    end
    if cx.offOn then
        hum.CameraOffset = Vector3.new(cx.offX, cx.offY, cx.offZ)
        Xtra.offed = true
    elseif Xtra.offed then
        Xtra.offed = false
        hum.CameraOffset = Vector3.zero
    end

    Xtra.visAcc = Xtra.visAcc + dt
    if Xtra.visAcc >= 0.25 then
        Xtra.visAcc = 0
        Xtra.visuals(ch, hrp)
    end
end

---------------------------------------------------------------- personagem: respawn, morte
function Xtra.onChar(ch, first)
    Xtra.origHip = nil
    Xtra.hl, Xtra.aura, Xtra.lamp, Xtra.trail, Xtra.a0, Xtra.a1 = nil, nil, nil, nil, nil, nil
    Xtra.ragState, Xtra.ragHum, Xtra.offed = nil, nil, false
    task.spawn(function()
        local hum = ch:WaitForChild("Humanoid", 8)
        local hrp = ch:WaitForChild("HumanoidRootPart", 8)
        if not hum or not alive then return end
        if not CFG.move.speedOn then Move.defaultSpeed = hum.WalkSpeed end
        if not CFG.move.jumpOn then
            pcall(function() if hum.UseJumpPower then Move.defaultJump = hum.JumpPower end end)
        end
        hum.Died:Connect(function()
            local r = ch:FindFirstChild("HumanoidRootPart")
            if r then Xtra.last.death = r.CFrame end
        end)
        if not first and CFG.body.deathTp and Xtra.last.death and hrp then
            task.wait(0.35)
            if hrp.Parent then hrp.CFrame = Xtra.last.death + Vector3.new(0, 3, 0) end
        end
    end)
end

---------------------------------------------------------------- atalhos de teclado
local function flip(tbl, key, msg)
    tbl[key] = not tbl[key]
    HUD.notify(msg .. (tbl[key] and ": ligado" or ": desligado"), tbl[key] and "good" or "warn")
    refreshToggles()
    saveConfig()
end

Xtra.actionList = {
    { "menu", "Abrir / fechar menu", function() Menu.show() end },
    { "fly", "Voar", function() flip(CFG.move, "fly", "Voo") end },
    { "noclip", "Noclip", function() flip(CFG.move, "noclip", "Noclip") end },
    { "speed", "Velocidade customizada", function() flip(CFG.move, "speedOn", "Velocidade") end },
    { "infjump", "Pulo infinito", function() flip(CFG.move, "infJump", "Pulo infinito") end },
    { "dash", "Dash", function() Xtra.dash() end },
    { "freecam", "Freecam", function() flip(CFG.cam, "freecam", "Freecam") end },
    { "clicktp", "Click-TP (Ctrl + clique)", function() flip(CFG.body, "clickTp", "Click-TP") end },
    { "esp", "ESP de jogadores", function() flip(CFG.esp, "on", "ESP") end },
    { "fullbright", "Fullbright", function() flip(CFG.cam, "fullbright", "Fullbright") end },
    { "hide", "Esconder personagem", function() flip(CFG.body, "hideSelf", "Esconder personagem") end },
    { "cpset", "Salvar checkpoint 1", function() Xtra.cpSet(1) end },
    { "cpgo", "Ir ao checkpoint 1", function() Xtra.cpGo(1) end },
    { "tpspawn", "Teleportar ao spawn", function() Xtra.tpSpawn() end },
    { "tpfwd", "Teleportar à frente", function() Xtra.tpForward() end },
    { "theme", "Próximo tema", function()
        local idx = 1
        for i, p in ipairs(PRESETS) do if p[1] == CFG.theme then idx = i end end
        applyTheme(PRESETS[(idx % #PRESETS) + 1][1])
        saveConfig()
    end },
}

keep(UIS.InputBegan:Connect(function(i, gp)
    if not alive then return end
    if Xtra.capture then
        if i.UserInputType == Enum.UserInputType.Keyboard then Xtra.capture(i.KeyCode) end
        return
    end
    if gp or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local name = i.KeyCode.Name
    if name == CFG.keys.menu then
        Menu.show()
        return
    end
    if not CFG.keys.on then return end
    for _, a in ipairs(Xtra.actionList) do
        if a[1] ~= "menu" and name ~= "" and CFG.keys[a[1]] == name then try(a[3]) end
    end
end))

---------------------------------------------------------------- perfis
local function snapshot()
    local t = deepCopy(CFG)
    t.profiles = nil
    return HttpService:JSONEncode(t)
end

function Xtra.applyAll()
    pcall(applyTheme, CFG.theme)
    pcall(applyScale)
    pcall(function()
        if HUD.info then HUD.info.Visible = CFG.hud.info end
        if Music.card then Music.card.Visible = CFG.hud.music end
        if Music.sound then Music.sound.Volume = CFG.hud.vol end
    end)
    pcall(function() ESP.recolor() end)
    pcall(function() FX.markAll() end)
    Xtra.screenApply()
    Xtra.fpsApply()
    Xtra.hudApply()
end

function Xtra.applyJson(json, label)
    local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
    if not ok or type(data) ~= "table" then
        HUD.notify("Dados inválidos", "bad")
        return false
    end
    data.profiles = nil
    merge(CFG, data)
    Xtra.applyAll()
    saveNow()
    Menu.rebuild()
    HUD.notify(label, "good")
    return true
end

function Xtra.profileSave(i)
    CFG.profiles["s" .. i] = snapshot()
    saveNow()
    HUD.notify("Perfil " .. i .. " salvo", "good")
end

function Xtra.profileLoad(i)
    local s = CFG.profiles["s" .. i]
    if not s or s == "" then
        HUD.notify("Perfil " .. i .. " está vazio", "bad")
        return
    end
    Xtra.applyJson(s, "Perfil " .. i .. " carregado")
end

function Xtra.exportClip()
    if clipFn then
        clipFn(snapshot())
        HUD.notify("Configuração copiada", "good")
    else
        HUD.notify("Executor sem clipboard", "bad")
    end
end

function Xtra.exportFile()
    if not FS then
        HUD.notify("Executor sem writefile", "bad")
        return
    end
    ensureDir(DIR)
    writefile(DIR .. "/export_v4.json", snapshot())
    HUD.notify("Salvo em " .. DIR .. "/export_v4.json", "good")
end

function Xtra.importFile()
    if FS and isfile(DIR .. "/export_v4.json") then
        Xtra.applyJson(readfile(DIR .. "/export_v4.json"), "Importado do arquivo")
    else
        HUD.notify("Arquivo export_v4.json não encontrado", "bad")
    end
end

function Xtra.resetAll()
    local d = deepCopy(DEFAULTS)
    d.profiles = nil
    merge(CFG, d)
    Xtra.applyAll()
    saveNow()
    Menu.rebuild()
    HUD.notify("Padrões restaurados", "warn")
end

---------------------------------------------------------------- init
function Xtra.init()
    Xtra.screenBuild()
    Xtra.hudBuild()
    Xtra.screenApply()
    Xtra.hudApply()
    Xtra.fpsApply()
    Xtra.rejoinInit()
    Xtra.routeRender()
    if Xtra.cmdsBoot then Xtra.cmdsBoot() end
    keep(LP.CharacterAdded:Connect(function(ch) Xtra.onChar(ch, false) end))
    if LP.Character then Xtra.onChar(LP.Character, true) end
    keep(Players.PlayerRemoving:Connect(function(p)
        if p == LP then pcall(saveNow) end
    end))
end

--------------------------------------------------------------------- efeitos: catalogo (12 categorias x 540 variacoes = 6.480 efeitos)
-- cada variacao = modelo (9 por categoria) x cor (20) x intensidade (3)
local EFX = { cats = {}, byId = {} }

local PAL = {
    { n = "Roxo Neon", a = rgb(139, 92, 246), b = rgb(196, 150, 255) },
    { n = "Azul Gelo", a = rgb(59, 130, 246), b = rgb(165, 215, 255) },
    { n = "Ciano Elétrico", a = rgb(8, 190, 214), b = rgb(150, 245, 255) },
    { n = "Verde Esmeralda", a = rgb(16, 185, 100), b = rgb(134, 239, 172) },
    { n = "Lima Tóxico", a = rgb(132, 204, 22), b = rgb(217, 249, 100) },
    { n = "Amarelo Solar", a = rgb(250, 204, 21), b = rgb(255, 240, 150) },
    { n = "Dourado Real", a = rgb(212, 160, 23), b = rgb(255, 224, 130) },
    { n = "Laranja Fogo", a = rgb(249, 115, 22), b = rgb(255, 190, 90) },
    { n = "Coral Vivo", a = rgb(244, 100, 90), b = rgb(255, 170, 150) },
    { n = "Vermelho Sangue", a = rgb(185, 20, 40), b = rgb(255, 90, 90) },
    { n = "Rosa Chiclete", a = rgb(236, 72, 153), b = rgb(250, 170, 214) },
    { n = "Magenta", a = rgb(217, 30, 180), b = rgb(255, 120, 240) },
    { n = "Lavanda", a = rgb(167, 139, 250), b = rgb(221, 214, 254) },
    { n = "Índigo Profundo", a = rgb(67, 56, 202), b = rgb(129, 140, 248) },
    { n = "Turquesa", a = rgb(20, 184, 166), b = rgb(153, 246, 228) },
    { n = "Prata Lunar", a = rgb(148, 163, 184), b = rgb(241, 245, 249) },
    { n = "Branco Puro", a = rgb(235, 235, 245), b = rgb(255, 255, 255) },
    { n = "Sombra", a = rgb(30, 20, 50), b = rgb(110, 90, 160) },
    { n = "Pôr do Sol", a = rgb(255, 94, 98), b = rgb(255, 195, 113) },
    { n = "Arco-íris", a = rgb(255, 60, 60), b = rgb(170, 70, 255), rb = true },
}
local MOD = { { "Suave", 0.6 }, { "Normal", 1 }, { "Intenso", 1.7 } }
local PER = #PAL * #MOD

local RAINBOW = ColorSequence.new({
    ColorSequenceKeypoint.new(0, rgb(255, 70, 70)), ColorSequenceKeypoint.new(0.2, rgb(255, 190, 50)),
    ColorSequenceKeypoint.new(0.4, rgb(90, 230, 90)), ColorSequenceKeypoint.new(0.6, rgb(60, 200, 255)),
    ColorSequenceKeypoint.new(0.8, rgb(110, 90, 255)), ColorSequenceKeypoint.new(1, rgb(230, 80, 255)),
})
local function cseq(p)
    if p.rb then return RAINBOW end
    return ColorSequence.new(p.a, p.b)
end
local function pcol(p, t)
    t = t % 1
    if p.rb then return Color3.fromHSV(t, 0.75, 1) end
    return p.a:Lerp(p.b, t)
end

local TEX = {
    spark = "rbxasset://textures/particles/sparkles_main.dds",
    smoke = "rbxasset://textures/particles/smoke_main.dds",
    fire = "rbxasset://textures/particles/fire_main.dds",
}

local function mkEmitter(parent, s, p, m, burst)
    local lt, sp, sz = s.lt or { 0.8, 1.6 }, s.sp or { 1, 3 }, s.sz or { 0.4, 0 }
    local ms = math.sqrt(m)
    local e = mk("ParticleEmitter", {
        Texture = TEX[s.tex or "spark"], Rate = burst and 0 or ((s.rate or 20) * m),
        Lifetime = NumberRange.new(lt[1], lt[2]), Speed = NumberRange.new(sp[1] * ms, sp[2] * ms),
        SpreadAngle = Vector2.new(s.spread or 180, s.spread or 180), LightEmission = s.le or 1,
        Size = seq2(sz[1] * ms, sz[2] * ms), Color = cseq(p), Transparency = seq2(s.t0 or 0.1, 1),
        Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-80, 80),
        Acceleration = Vector3.new(0, s.ay or 0, 0), Parent = parent,
    })
    if s.shape then
        pcall(function()
            e.Shape = Enum.ParticleEmitterShape[s.shape]
            e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
        end)
    end
    if s.dir then pcall(function() e.EmissionDirection = Enum.NormalId[s.dir] end) end
    if s.vel then pcall(function() e.Orientation = Enum.ParticleOrientation.VelocityParallel end) end
    return e
end

--------------------------------------------------------------- disparos
local function holder(pos, life)
    local h = mk("Part", {
        Name = "NXE", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
        Transparency = 1, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(pos), Parent = fxFolder,
    })
    Debris:AddItem(h, life)
    return h
end

local function ringBurst(pos, p, R, dur, th)
    local part = holder(pos, dur + 0.3)
    part.Size = Vector3.new(R * 2, 0.05, R * 2)
    local sg = mk("SurfaceGui", {
        Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40,
        LightInfluence = 0, AlwaysOnTop = false, Adornee = part, Parent = part,
    })
    local f = mk("Frame", {
        Parent = sg, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.05, 0.05), BackgroundTransparency = 1, BorderSizePixel = 0,
    })
    corner(f, 999)
    local st = stroke(f, pcol(p, 0.4), th, 0)
    tw(f, dur, { Size = UDim2.fromScale(1, 1) })
    tw(st, dur, { Transparency = 1 }, Enum.EasingStyle.Sine)
end

local function column(pos, p, h, w, dur)
    local c = holder(pos, dur + 0.3)
    c.Shape = Enum.PartType.Cylinder
    c.Material = Enum.Material.Neon
    c.Color = pcol(p, 0.25)
    c.Transparency = 0.25
    c.Size = Vector3.new(h, w, w)
    c.CFrame = CFrame.new(pos + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
    tw(c, dur, { Transparency = 1, Size = Vector3.new(h * 1.25, w * 0.2, w * 0.2) })
end

local function rays(pos, p, n, len, dur)
    for i = 1, n do
        local a = (i / n) * math.pi * 2
        local dir = Vector3.new(math.cos(a), 0, math.sin(a))
        local r = holder(pos, dur + 0.3)
        r.Material = Enum.Material.Neon
        r.Color = pcol(p, i / n)
        r.Transparency = 0.1
        r.Size = Vector3.new(0.14, 0.14, 0.4)
        r.CFrame = CFrame.lookAt(pos, pos + dir)
        local mid = pos + dir * (len * 0.55)
        tw(r, dur, { Size = Vector3.new(0.05, 0.05, len), Transparency = 1, CFrame = CFrame.lookAt(mid, mid + dir) })
    end
end

local function orbs(pos, p, n, R, dur, size)
    for i = 1, n do
        local a = (i / n) * math.pi * 2 + math.random() * 0.5
        local o = holder(pos, dur + 0.3)
        o.Shape = Enum.PartType.Ball
        o.Material = Enum.Material.Neon
        o.Color = pcol(p, i / n)
        o.Transparency = 0
        o.Size = Vector3.new(size, size, size)
        local dest = pos + Vector3.new(math.cos(a) * R, 0.8 + math.random() * R * 0.6, math.sin(a) * R)
        tw(o, dur, { Position = dest, Transparency = 1, Size = Vector3.new(0.05, 0.05, 0.05) })
    end
end

local function fireBurst(s, pos, p, m)
    local ms = math.sqrt(m)
    if s.e then
        local h = holder(pos + Vector3.new(0, s.oy or 0.5, 0), ((s.e.lt and s.e.lt[2]) or 1.6) + 0.6)
        local e = mkEmitter(h, s.e, p, m, true)
        e:Emit(math.max(1, math.floor((s.e.n or 20) * m + 0.5)))
    end
    if s.ring then ringBurst(pos, p, s.ring[1] * ms, s.ring[2], s.ring[3]) end
    if s.ring2 then ringBurst(pos, p, s.ring2[1] * ms, s.ring2[2], s.ring2[3]) end
    if s.col then column(pos, p, s.col[1] * ms, s.col[2], s.col[3]) end
    if s.ray then rays(pos, p, math.max(3, math.floor(s.ray[1] * m + 0.5)), s.ray[2] * ms, s.ray[3]) end
    if s.orb then orbs(pos, p, math.max(2, math.floor(s.orb[1] * m + 0.5)), s.orb[2] * ms, s.orb[3], s.orb[4]) end
end

--------------------------------------------------------------- ajudantes UI chao & 3d
local function ringF(parent, scale, th, tr, col)
    local f = mk("Frame", {
        Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(scale, scale), BackgroundTransparency = 1, BorderSizePixel = 0,
    })
    corner(f, 999)
    return f, stroke(f, col, th, tr)
end
local function boxF(parent, w, h, th, tr, col, rot)
    local f = mk("Frame", {
        Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(w, h), BackgroundTransparency = 1, BorderSizePixel = 0, Rotation = rot or 0,
    })
    return f, stroke(f, col, th, tr)
end
local function barF(parent, x, y, w, h, col, tr)
    return mk("Frame", {
        Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y),
        Size = UDim2.fromScale(w, h), BackgroundColor3 = col, BackgroundTransparency = tr, BorderSizePixel = 0,
    })
end
local function discF(parent, scale, col, tr)
    local f = barF(parent, 0.5, 0.5, scale, scale, col, tr)
    corner(f, 999)
    return f
end
local function emptyF(parent)
    return mk("Frame", {
        Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
    })
end
local function nPart(c, shape, size, col, tr, mat)
    return c.add(mk("Part", {
        Name = "NXA", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
        Shape = shape or Enum.PartType.Block, Size = size, Color = col, Material = mat or Enum.Material.Neon,
        Transparency = tr or 0, Parent = fxFolder,
    }))
end

--------------------------------------------------------------- construtores das categorias continuas
local function makeFloor(c, t, p, m)
    local part = c.add(mk("Part", {
        Name = "NXFloor", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
        Transparency = 1, Size = Vector3.new(7, 0.05, 7), Parent = fxFolder,
    }))
    local sg = mk("SurfaceGui", {
        Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50,
        LightInfluence = 0, AlwaysOnTop = false, Adornee = part, Parent = part,
    })
    local st = t.fn(sg, p, m, part)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { c.ch, fxFolder }
    rp.IgnoreWater = true
    return function(time, dt)
        local pos = c.hrp.Position
        local hit = Workspace:Raycast(pos, Vector3.new(0, -14, 0), rp)
        part.CFrame = CFrame.new(pos.X, hit and (hit.Position.Y + 0.06) or (pos.Y - 3), pos.Z)
        if st then st(time, dt) end
    end
end

local function makeAcc(c, t, p, m)
    local st = t.fn(c, p, m)
    return function(time)
        local head = c.ch:FindFirstChild("Head")
        if not (head and head:IsA("BasePart")) then head = c.hrp end
        if st then st(time, c.hrp, head) end
    end
end

local function makeAura(c, t, p, m)
    local hl, light
    if t.hl then
        hl = c.add(mk("Highlight", {
            Adornee = c.ch, FillColor = pcol(p, 0.3), OutlineColor = pcol(p, 0.85), FillTransparency = t.fillOff and 1 or 0.6,
            OutlineTransparency = 0.15, DepthMode = Enum.HighlightDepthMode.Occluded, Parent = stage,
        }))
    end
    if t.light then
        light = c.add(mk("PointLight", { Color = pcol(p, 0.5), Range = 16, Brightness = 2, Parent = c.hrp }))
    end
    if t.e then c.add(mkEmitter(c.hrp, t.e, p, m)) end
    return function(time)
        if hl then
            if not t.fillOff then hl.FillTransparency = 0.65 + 0.2 * math.sin(time * 2.2 * m) end
            if p.rb then
                hl.FillColor = Color3.fromHSV((time * 0.2) % 1, 0.7, 1)
                hl.OutlineColor = Color3.fromHSV((time * 0.2 + 0.3) % 1, 0.6, 1)
            end
        end
        if light then
            light.Brightness = (1.6 + math.sin(time * 3 * m)) * m
            if p.rb then light.Color = Color3.fromHSV((time * 0.2) % 1, 0.7, 1) end
        end
    end
end

local function makeTrail(c, t, p, m)
    local hrp = c.hrp
    local function pair(v0, v1)
        local a0 = c.add(mk("Attachment", { Position = v0, Parent = hrp }))
        local a1 = c.add(mk("Attachment", { Position = v1, Parent = hrp }))
        c.add(mk("Trail", {
            Attachment0 = a0, Attachment1 = a1, Lifetime = t.life * (0.7 + 0.3 * m), MinLength = 0.05, FaceCamera = true,
            LightEmission = 1, Color = cseq(p), Transparency = seq2(t.tr or 0.3, 1), WidthScale = seq2(1, 0), Parent = hrp,
        }))
    end
    if t.a0 then
        pair(t.a0, t.a1)
        if t.dual then pair(Vector3.new(-t.a0.X, t.a0.Y, t.a0.Z), Vector3.new(-t.a1.X, t.a1.Y, t.a1.Z)) end
    end
    if t.e then
        local at = c.add(mk("Attachment", { Position = t.ey or Vector3.new(0, -2.5, 0), Parent = hrp }))
        c.add(mkEmitter(at, t.e, p, m))
    end
    return nil
end

local function makeOrbit(c, t, p, m)
    local list = {}
    for i = 1, t.cnt do
        local sz = t.sz
        local o = nPart(c, (not t.box) and Enum.PartType.Ball or nil, t.size or Vector3.new(sz, sz, sz), pcol(p, i / t.cnt))
        if t.trail then
            local a0 = mk("Attachment", { Position = Vector3.new(0, sz * 0.6, 0), Parent = o })
            local a1 = mk("Attachment", { Position = Vector3.new(0, -sz * 0.6, 0), Parent = o })
            mk("Trail", {
                Attachment0 = a0, Attachment1 = a1, Lifetime = t.tl or 0.65, MinLength = 0, FaceCamera = true,
                LightEmission = 1, Color = cseq(p), Transparency = seq2(0.05, 1), WidthScale = seq2(1, 0), Parent = o,
            })
        end
        list[i] = { o = o, ph = ((i - 1) / t.cnt) * math.pi * 2, k = i }
    end
    return function(time)
        local pos = c.hrp.Position
        for _, d in ipairs(list) do
            local r, w = t.r, t.w
            if t.vary then
                r = r * (0.6 + 0.4 * d.k)
                w = w / (0.6 + 0.4 * d.k)
            end
            local a = time * w * m + d.ph
            local h = t.y0 + t.ya * math.sin(time * t.yw * m + d.ph * 2)
            local pp = pos + Vector3.new(math.cos(a) * r, h, math.sin(a) * r)
            if t.face then
                d.o.CFrame = CFrame.lookAt(pp, pp + Vector3.new(-math.sin(a), 0, math.cos(a)))
            elseif t.spin then
                d.o.CFrame = CFrame.new(pp) * CFrame.Angles(time * 2, time * 1.5, d.ph)
            else
                d.o.Position = pp
            end
        end
    end
end

local function makeSky(c, t, p, m)
    local sky = c.add(mk("Part", {
        Name = "NXSky", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
        Transparency = 1, Size = t.area, Parent = fxFolder,
    }))
    c.add(mkEmitter(sky, t.e, p, m))
    return function() sky.Position = c.hrp.Position + Vector3.new(0, t.oy, 0) end
end

local function makeShield(c, t, p, m)
    local st = t.fn(c, p, m)
    return function(time)
        if st then st(time, c.hrp) end
    end
end

--------------------------------------------------------------- registro das 12 categorias (9 modelos cada = 6.480 efeitos)
local function cat(id, name, when, desc, live, make, tpls)
    local c = { id = id, n = name, when = when, d = desc, live = live, make = make, t = tpls }
    EFX.cats[#EFX.cats + 1] = c
    EFX.byId[id] = c
end

-- 1) CHAO (9 modelos)
cat("floor", "Chão", "contínuo, sob os seus pés", "Desenhos que ficam no chão e seguem você.", true, makeFloor, {
    { n = "Anel Pulsante", d = "Dois anéis fixos e uma onda que nasce no centro e se expande.", a = "A onda cresce e some em ciclos de ~1.8s.",
        fn = function(sg, p, m)
            ringF(sg, 0.92, 5, 0.05, pcol(p, 0.7))
            ringF(sg, 0.62, 2.5, 0.35, pcol(p, 0.3))
            local rip, rs = ringF(sg, 0.3, 3, 0.2, pcol(p, 0.5))
            return function(t)
                local f = (t * 0.55 * m) % 1
                rip.Size = UDim2.fromScale(0.3 + 0.7 * f, 0.3 + 0.7 * f)
                rs.Transparency = 0.2 + 0.8 * f
            end
        end },
    { n = "Círculo Rúnico", d = "Selo mágico com dois quadrados sobrepostos formando uma estrela de 8 pontas.", a = "Os quadrados giram em sentidos opostos.",
        fn = function(sg, p, m)
            ringF(sg, 0.95, 4, 0.1, pcol(p, 0.7))
            ringF(sg, 0.8, 2, 0.35, pcol(p, 0.3))
            local s1 = boxF(sg, 0.56, 0.56, 3, 0.15, pcol(p, 0.5), 0)
            local s2 = boxF(sg, 0.56, 0.56, 3, 0.15, pcol(p, 0.5), 45)
            ringF(sg, 0.22, 3, 0.2, pcol(p, 0.9))
            return function(t)
                s1.Rotation = t * 28 * m
                s2.Rotation = 45 - t * 28 * m
            end
        end },
    { n = "Radar", d = "Três anéis concêntricos, mira em cruz e uma linha de varredura.", a = "A linha de varredura gira como um radar.",
        fn = function(sg, p, m)
            ringF(sg, 0.95, 4, 0.1, pcol(p, 0.7))
            ringF(sg, 0.62, 2, 0.4, pcol(p, 0.4))
            ringF(sg, 0.3, 2, 0.5, pcol(p, 0.2))
            barF(sg, 0.5, 0.5, 0.95, 0.008, pcol(p, 0.5), 0.55)
            barF(sg, 0.5, 0.5, 0.008, 0.95, pcol(p, 0.5), 0.55)
            local sw = emptyF(sg)
            barF(sw, 0.5, 0.25, 0.014, 0.48, pcol(p, 0.9), 0.05)
            return function(t) sw.Rotation = t * 150 * m end
        end },
    { n = "Grade Neon", d = "Quadro com grade de linhas finas, estilo holograma.", a = "As linhas piscam em ondas, uma depois da outra.",
        fn = function(sg, p, m)
            boxF(sg, 0.92, 0.92, 3, 0.15, pcol(p, 0.6), 0)
            local L = {}
            for i = 1, 5 do
                L[#L + 1] = barF(sg, 0.5, 0.04 + (i / 6) * 0.92, 0.92, 0.01, pcol(p, i / 6), 0.3)
                L[#L + 1] = barF(sg, 0.04 + (i / 6) * 0.92, 0.5, 0.01, 0.92, pcol(p, i / 6), 0.3)
            end
            return function(t)
                for i, f in ipairs(L) do f.BackgroundTransparency = 0.55 + 0.35 * math.sin(t * 2.4 * m + i * 0.7) end
            end
        end },
    { n = "Mandala de Pétalas", d = "Doze pétalas em elipse formando uma flor com centro brilhante.", a = "A flor inteira gira devagar.",
        fn = function(sg, p, m)
            local g = emptyF(sg)
            for i = 0, 5 do
                local f = mk("Frame", {
                    Parent = g, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromScale(0.24, 0.88), BackgroundTransparency = 1, BorderSizePixel = 0, Rotation = i * 30,
                })
                corner(f, 999)
                stroke(f, pcol(p, i / 6), 2.5, 0.2)
            end
            ringF(sg, 0.16, 3, 0.1, pcol(p, 0.9))
            return function(t) g.Rotation = t * 20 * m end
        end },
    { n = "Disco de Energia", d = "Dois discos translúcidos sobrepostos com borda brilhante.", a = "Os discos respiram: um cresce enquanto o outro encolhe.",
        fn = function(sg, p, m)
            local d1 = discF(sg, 0.9, pcol(p, 0.2), 0.75)
            local d2 = discF(sg, 0.55, pcol(p, 0.6), 0.5)
            ringF(sg, 0.92, 3, 0.2, pcol(p, 0.8))
            return function(t)
                local k = 0.5 + 0.5 * math.sin(t * 2.2 * m)
                d1.Size = UDim2.fromScale(0.8 + 0.12 * k, 0.8 + 0.12 * k)
                d2.Size = UDim2.fromScale(0.5 + 0.12 * (1 - k), 0.5 + 0.12 * (1 - k))
            end
        end },
    { n = "Chão de Faíscas", d = "Anel discreto com faíscas que nascem do chão e sobem.", a = "Faíscas sobem continuamente e desaparecem no ar.",
        fn = function(sg, p, m, part)
            ringF(sg, 0.95, 3, 0.3, pcol(p, 0.6))
            mkEmitter(part, { tex = "spark", rate = 34, sz = { 0.4, 0 }, lt = { 0.8, 1.6 }, sp = { 2, 5 }, spread = 12, ay = 2 }, p, m)
        end },
    { n = "Turbina Arcana", d = "Oito pás diagonais girando dentro de um aro duplo.", a = "Gira acelerando suavemente.",
        fn = function(sg, p, m)
            ringF(sg, 0.95, 4, 0.1, pcol(p, 0.8))
            local hub = emptyF(sg)
            for i = 0, 7 do
                local b = barF(hub, 0.5, 0.5, 0.82, 0.025, pcol(p, i / 8), 0.2)
                b.Rotation = i * 22.5
            end
            return function(t) hub.Rotation = t * 65 * m end
        end },
    { n = "Bússola Celestial", d = "Ponteiros cardeais e anel graduado no solo.", a = "Os ponteiros oscilam e giram em sentidos opostos.",
        fn = function(sg, p, m)
            ringF(sg, 0.94, 3.5, 0.15, pcol(p, 0.7))
            ringF(sg, 0.45, 2.5, 0.25, pcol(p, 0.4))
            local n1 = emptyF(sg)
            barF(n1, 0.5, 0.5, 0.9, 0.02, pcol(p, 0.9), 0.1)
            local n2 = emptyF(sg)
            barF(n2, 0.5, 0.5, 0.02, 0.9, pcol(p, 0.2), 0.1)
            return function(t)
                n1.Rotation = math.sin(t * 1.4 * m) * 35
                n2.Rotation = -t * 18 * m
            end
        end },
})

-- 2) PULO (9 modelos)
cat("jump", "Pulo", "ao pular", "Explosões visuais no instante em que você pula.", false, nil, {
    { n = "Impulso de Faíscas", d = "Leque de faíscas disparado para cima.", a = "Explode em leque e some em ~1s.",
        s = { e = { tex = "spark", n = 26, sp = { 6, 14 }, sz = { 0.5, 0 }, lt = { 0.6, 1.2 }, spread = 40, ay = -4 } } },
    { n = "Coluna de Luz", d = "Pilar neon que sobe do chão com faíscas.", a = "O pilar afina e desaparece em ~0.8s.",
        s = { col = { 9, 2.4, 0.8 }, e = { tex = "spark", n = 10, sp = { 1, 4 }, sz = { 0.4, 0 }, lt = { 0.6, 1 } } } },
    { n = "Onda Dupla", d = "Dois anéis de energia se expandindo no chão.", a = "Os anéis crescem em tempos diferentes.",
        s = { ring = { 8, 0.8, 5 }, ring2 = { 5, 0.55, 3 } } },
    { n = "Propulsores de Fogo", d = "Jatos de chama apontando para baixo.", a = "Chamas saem dos pés e se dissipam rápido.",
        s = { e = { tex = "fire", n = 22, sp = { 3, 8 }, sz = { 1.1, 0 }, lt = { 0.4, 0.9 }, spread = 20, dir = "Bottom" } } },
    { n = "Explosão Estelar", d = "Estrelas em todas as direções e um anel de choque.", a = "Estrelas voam e caem com gravidade.",
        s = { e = { tex = "spark", n = 40, sp = { 10, 22 }, sz = { 0.7, 0 }, lt = { 0.7, 1.4 }, ay = -8 }, ring = { 5, 0.5, 3 } } },
    { n = "Nuvem de Impulso", d = "Nuvem de fumaça macia onde você saltou.", a = "A nuvem cresce e se dissolve em ~1.5s.",
        s = { e = { tex = "smoke", n = 14, sp = { 2, 6 }, sz = { 2, 4 }, lt = { 0.8, 1.5 }, le = 0.2, t0 = 0.5 } } },
    { n = "Chuva de Confete", d = "Confete colorido lançado para o alto e orbes brilhantes.", a = "Cai girando com gravidade forte.",
        s = { e = { tex = "spark", n = 36, sp = { 8, 16 }, sz = { 0.45, 0.2 }, lt = { 1.2, 2 }, spread = 70, ay = -18, le = 0.6 }, orb = { 6, 4, 0.9, 0.35 } } },
    { n = "Ruptura Radial", d = "Oito feixes de luz rasgando o chão ao saltar.", a = "Disparam para os lados em ~0.5s.",
        s = { ray = { 8, 6.5, 0.5 }, ring = { 4.5, 0.45, 3 } } },
    { n = "Ascensão de Orbes", d = "Esferas neon que sobem em espiral no impulso.", a = "Sobe e desaparece em ~0.9s.",
        s = { orb = { 9, 5.2, 0.9, 0.32 }, col = { 6, 1.4, 0.55 } } },
})

-- 3) TOQUE (9 modelos)
cat("touch", "Toque", "ao encostar em algo", "Efeito no ponto em que seu corpo encosta em objetos.", false, nil, {
    { n = "Faíscas de Contato", d = "Faíscas curtas no ponto de contato.", a = "Estouram e somem em ~0.7s.",
        s = { e = { tex = "spark", n = 12, sp = { 3, 8 }, sz = { 0.35, 0 }, lt = { 0.4, 0.9 } } } },
    { n = "Pulso Curto", d = "Pequeno anel de energia ao tocar.", a = "O anel cresce e some em ~0.45s.",
        s = { ring = { 3.5, 0.45, 3 } } },
    { n = "Estrelinhas", d = "Poucas estrelas grandes que flutuam.", a = "Flutuam devagar e murcham.",
        s = { e = { tex = "spark", n = 6, sp = { 1, 3 }, sz = { 0.9, 0.3 }, lt = { 0.8, 1.4 } } } },
    { n = "Bolhas de Energia", d = "Orbes neon que saltam do ponto tocado.", a = "Os orbes voam para fora e encolhem.",
        s = { orb = { 5, 2.4, 0.7, 0.3 } } },
    { n = "Fumaça Leve", d = "Sopro de fumaça translúcida.", a = "Sobe e se dissolve.",
        s = { e = { tex = "smoke", n = 6, sp = { 1, 3 }, sz = { 0.8, 1.8 }, lt = { 0.6, 1.1 }, le = 0.2, t0 = 0.5 } } },
    { n = "Raio Curto", d = "Raios finos saindo do ponto de contato.", a = "Os raios disparam e desaparecem em ~0.3s.",
        s = { ray = { 6, 3, 0.3 } } },
    { n = "Chama Rápida", d = "Uma labareda curta no ponto tocado.", a = "Sobe e apaga em ~0.5s.",
        s = { e = { tex = "fire", n = 8, sp = { 1, 3 }, sz = { 0.7, 0 }, lt = { 0.3, 0.6 }, spread = 30, ay = 6 } } },
    { n = "Eco Duplo", d = "Dois anéis rápidos na superfície tocada.", a = "Expandem em sequência curta.",
        s = { ring = { 4.2, 0.5, 2.5 }, ring2 = { 2.4, 0.35, 2 } } },
    { n = "Centelha Densa", d = "Explosão compacta de faíscas rápidas.", a = "Dura menos de meio segundo.",
        s = { e = { tex = "spark", n = 18, sp = { 5, 11 }, sz = { 0.3, 0 }, lt = { 0.25, 0.5 } } } },
})

-- 4) ACESSORIO 3D (9 modelos)
cat("acc", "Acessório 3D", "contínuo, preso ao corpo", "Objetos 3D neon que acompanham o seu personagem.", true, makeAcc, {
    { n = "Halo Angelical", d = "Anel de 14 segmentos neon flutuando sobre a cabeça.", a = "Gira e sobe/desce levemente.",
        fn = function(c, p, m)
            local P = {}
            for i = 1, 14 do P[i] = nPart(c, nil, Vector3.new(0.14, 0.1, 0.42), pcol(p, i / 14)) end
            return function(t, hrp, head)
                local o = head.Position + Vector3.new(0, 1.55 + math.sin(t * 2) * 0.06, 0)
                for i, q in ipairs(P) do
                    local a = t * 1.2 * m + (i / 14) * math.pi * 2
                    q.CFrame = CFrame.new(o) * CFrame.Angles(0, a, 0) * CFrame.new(1.3, 0, 0)
                end
            end
        end },
    { n = "Asas de Luz", d = "Duas asas de 5 penas neon cada, nas costas.", a = "As asas batem num vai-e-vem contínuo.",
        fn = function(c, p, m)
            local F = {}
            for s = -1, 1, 2 do
                for i = 1, 5 do
                    F[#F + 1] = { s = s, i = i, o = nPart(c, nil, Vector3.new(2.6 - i * 0.32, 0.08, 0.3), pcol(p, i / 5), 0.1) }
                end
            end
            return function(t, hrp)
                local flap = math.sin(t * 2.4 * m) * 0.28
                local base = hrp.CFrame * CFrame.new(0, 0.7, 0.6)
                for _, f in ipairs(F) do
                    local len = f.o.Size.X
                    local ang = math.rad(8 + f.i * 15) + flap
                    f.o.CFrame = base * CFrame.Angles(0, -f.s * 0.45, 0) * CFrame.Angles(0, 0, f.s * ang) * CFrame.new(f.s * len / 2, 0, 0)
                end
            end
        end },
    { n = "Coroa Radiante", d = "Coroa de 8 espinhos neon de alturas alternadas.", a = "Gira devagar sobre a cabeça.",
        fn = function(c, p, m)
            local P = {}
            for i = 1, 8 do
                P[i] = nPart(c, nil, Vector3.new(0.16, (i % 2 == 0) and 0.9 or 0.6, 0.16), pcol(p, i / 8))
            end
            return function(t, hrp, head)
                local o = head.Position + Vector3.new(0, 0.5, 0)
                for i, q in ipairs(P) do
                    local a = t * 0.8 * m + (i / 8) * math.pi * 2
                    q.CFrame = CFrame.new(o) * CFrame.Angles(0, a, 0) * CFrame.new(0.85, q.Size.Y / 2, 0)
                end
            end
        end },
    { n = "Cauda Ondulante", d = "Cauda de 9 esferas que diminuem de tamanho.", a = "Serpenteia em onda atrás de você.",
        fn = function(c, p, m)
            local P = {}
            for i = 1, 9 do
                local sz = 0.62 - i * 0.05
                P[i] = nPart(c, Enum.PartType.Ball, Vector3.new(sz, sz, sz), pcol(p, i / 9))
            end
            return function(t, hrp)
                for i, q in ipairs(P) do
                    local x = math.sin(t * 3 * m - i * 0.6) * 0.35
                    local y = -0.6 + math.sin(t * 2 * m - i * 0.5) * 0.15 - i * 0.04
                    q.CFrame = hrp.CFrame * CFrame.new(x, y, 0.8 + i * 0.48)
                end
            end
        end },
    { n = "Cristais Flutuantes", d = "Cinco cristais alongados pairando nas costas.", a = "Flutuam e giram, cada um num ritmo.",
        fn = function(c, p, m)
            local P = {}
            for i = 1, 5 do P[i] = nPart(c, nil, Vector3.new(0.32, 0.9, 0.32), pcol(p, i / 5), 0.05) end
            return function(t, hrp)
                for i, q in ipairs(P) do
                    local x = (i - 3) * 0.62
                    local y = 1.3 - math.abs(i - 3) * 0.25 + math.sin(t * 1.8 * m + i) * 0.12
                    q.CFrame = hrp.CFrame * CFrame.new(x, y, 1.1) * CFrame.Angles(math.rad(25), t * 1.4 * m + i, math.rad(12))
                end
            end
        end },
    { n = "Visor Cibernético", d = "Visor luminoso nos olhos e duas antenas.", a = "O visor pulsa em brilho constante.",
        fn = function(c, p, m)
            local v = nPart(c, nil, Vector3.new(1.3, 0.28, 0.12), pcol(p, 0.4))
            local l = nPart(c, nil, Vector3.new(0.1, 0.55, 0.1), pcol(p, 0.8))
            local r = nPart(c, nil, Vector3.new(0.1, 0.55, 0.1), pcol(p, 0.8))
            return function(t, hrp, head)
                local h = head.CFrame
                v.CFrame = h * CFrame.new(0, 0.1, -0.56)
                l.CFrame = h * CFrame.new(-0.62, 0.65, 0)
                r.CFrame = h * CFrame.new(0.62, 0.65, 0)
                v.Transparency = 0.1 + 0.3 * (0.5 + 0.5 * math.sin(t * 3 * m))
            end
        end },
    { n = "Discos Gravitacionais", d = "Três discos translúcidos de tamanhos diferentes ao redor do corpo.", a = "Cada disco gira inclinado, como órbitas planetárias.",
        fn = function(c, p, m)
            local P = {}
            for k = 1, 3 do
                P[k] = nPart(c, Enum.PartType.Cylinder, Vector3.new(0.05, 2.8 + k * 0.9, 2.8 + k * 0.9), pcol(p, k / 3), 0.55)
            end
            return function(t, hrp)
                local pos = hrp.Position
                for k, q in ipairs(P) do
                    q.CFrame = CFrame.new(pos) * CFrame.Angles(0, t * (0.8 + 0.3 * k) * m, 0)
                        * CFrame.Angles(math.rad(25 * k), 0, math.rad(12 * k)) * CFrame.Angles(0, 0, math.pi / 2)
                end
            end
        end },
    { n = "Chifres Neon", d = "Dois chifres curvados iluminados sobre a testa.", a = "Pulsam suavemente em sincronia.",
        fn = function(c, p, m)
            local l1 = nPart(c, nil, Vector3.new(0.16, 0.75, 0.16), pcol(p, 0.35))
            local r1 = nPart(c, nil, Vector3.new(0.16, 0.75, 0.16), pcol(p, 0.75))
            return function(t, hrp, head)
                local h = head.CFrame
                l1.CFrame = h * CFrame.new(-0.42, 0.75, -0.15) * CFrame.Angles(math.rad(18), 0, math.rad(24))
                r1.CFrame = h * CFrame.new(0.42, 0.75, -0.15) * CFrame.Angles(math.rad(18), 0, math.rad(-24))
            end
        end },
    { n = "Ombreiras Reator", d = "Dois núcleos neon flutuando sobre os ombros.", a = "Giram nos dois ombros.",
        fn = function(c, p, m)
            local l = nPart(c, nil, Vector3.new(0.48, 0.48, 0.48), pcol(p, 0.25), 0.1)
            local r = nPart(c, nil, Vector3.new(0.48, 0.48, 0.48), pcol(p, 0.75), 0.1)
            return function(t, hrp)
                l.CFrame = hrp.CFrame * CFrame.new(-1.55, 0.95, 0) * CFrame.Angles(t * 2 * m, t * 1.4 * m, 0)
                r.CFrame = hrp.CFrame * CFrame.new(1.55, 0.95, 0) * CFrame.Angles(-t * 2 * m, t * 1.4 * m, 0)
            end
        end },
})

-- 5) AURA (9 modelos)
cat("aura", "Aura", "contínuo, no corpo", "Energia que envolve todo o personagem.", true, makeAura, {
    { n = "Brilho Corporal", d = "Silhueta neon que contorna o corpo inteiro.", a = "O preenchimento pulsa suavemente.", hl = true },
    { n = "Chamas", d = "Labaredas saindo do corpo.", a = "As chamas sobem e se apagam no ar.",
        e = { tex = "fire", rate = 40, sz = { 1.4, 0 }, lt = { 0.5, 1 }, sp = { 0.5, 2 }, spread = 30, ay = 6, shape = "Cylinder" } },
    { n = "Faíscas Subindo", d = "Faíscas que nascem do corpo e sobem.", a = "Sobem girando e desaparecem.",
        e = { tex = "spark", rate = 22, sz = { 0.4, 0 }, lt = { 1, 2 }, sp = { 0.5, 2 }, ay = 1.4, shape = "Cylinder" } },
    { n = "Fumaça Sombria", d = "Fumaça densa e lenta ao redor.", a = "Se espalha e se dissolve.",
        e = { tex = "smoke", rate = 12, sz = { 1.8, 3.5 }, lt = { 1.2, 2.2 }, sp = { 0.3, 1 }, ay = 0.8, le = 0.1, t0 = 0.55 } },
    { n = "Estática Elétrica", d = "Centelhas muito rápidas e curtas.", a = "Estalam em todas as direções, sem parar.",
        e = { tex = "spark", rate = 45, sz = { 0.25, 0 }, lt = { 0.12, 0.3 }, sp = { 6, 14 }, t0 = 0 } },
    { n = "Luz Pulsante", d = "Luz que ilumina o ambiente, contorno brilhante e brilhos.", a = "A luz pulsa no ritmo de ~2s.", hl = true, fillOff = true, light = true,
        e = { tex = "spark", rate = 8, sz = { 0.5, 0 }, lt = { 1, 1.8 }, sp = { 0.3, 1 } } },
    { n = "Estrelas Vagantes", d = "Estrelas grandes que vagam lentamente.", a = "Flutuam e se apagam devagar.",
        e = { tex = "spark", rate = 10, sz = { 1, 0.4 }, lt = { 1.6, 2.6 }, sp = { 0.2, 0.8 }, shape = "Sphere" } },
    { n = "Núcleo Solar", d = "Contorno brilhante intenso com luz ambiente forte.", a = "Brilha continuamente sem preenchimento.", hl = true, fillOff = true, light = true },
    { n = "Vórtice Interno", d = "Partículas em espiral apertada ao redor do tronco.", a = "Giram subindo em torno do torso.",
        e = { tex = "spark", rate = 32, sz = { 0.35, 0 }, lt = { 0.7, 1.3 }, sp = { 1.5, 3.5 }, ay = 2.5, shape = "Sphere" } },
})

-- 6) RASTRO (9 modelos)
cat("trail", "Rastro", "contínuo, ao se mover", "Rastros que ficam para trás quando você anda.", true, makeTrail, {
    { n = "Rastro Vertical", d = "Faixa da cabeça aos pés que deixa um véu atrás.", a = "O véu desaparece em ~0.4s.",
        a0 = Vector3.new(0, 2.2, 0), a1 = Vector3.new(0, -2.4, 0), life = 0.4, tr = 0.55 },
    { n = "Fita Dupla", d = "Duas fitas finas, uma de cada lado do corpo.", a = "As fitas ondulam atrás de você.",
        a0 = Vector3.new(1.1, 0.9, 0), a1 = Vector3.new(1.1, -0.9, 0), life = 0.8, dual = true },
    { n = "Rastro Rasteiro", d = "Faixa larga rente ao chão.", a = "Fica no chão e some em ~0.9s.",
        a0 = Vector3.new(-1.2, -2.7, 0), a1 = Vector3.new(1.2, -2.7, 0), life = 0.9 },
    { n = "Cometa", d = "Cauda fina e longa com faíscas.", a = "Cauda de ~1.4s com brilhos soltos.",
        a0 = Vector3.new(0, 0.3, 0), a1 = Vector3.new(0, -0.3, 0), life = 1.4,
        e = { tex = "spark", rate = 25, sz = { 0.4, 0 }, lt = { 0.6, 1.2 }, sp = { 0, 1 } }, ey = Vector3.new(0, 0, 0.5) },
    { n = "Rastro Longo", d = "Faixa translúcida que dura bastante.", a = "Dura mais de 2s e vai esvaecendo.",
        a0 = Vector3.new(0, 1, 0), a1 = Vector3.new(0, -1, 0), life = 2.2, tr = 0.35 },
    { n = "Chamas nos Pés", d = "Fogo saindo dos pés enquanto você anda.", a = "As chamas sobem e somem rápido.",
        e = { tex = "fire", rate = 28, sz = { 1, 0 }, lt = { 0.35, 0.7 }, sp = { 0.5, 2 }, spread = 10, ay = 2.5 }, ey = Vector3.new(0, -2.8, 0) },
    { n = "Poeira Estelar", d = "Estrelas que ficam suspensas onde você passou.", a = "Ficam paradas no ar por ~2s.",
        e = { tex = "spark", rate = 30, sz = { 0.5, 0 }, lt = { 1.2, 2.2 }, sp = { 0, 0.6 } }, ey = Vector3.new(0, -0.5, 0) },
    { n = "Asas de Velocidade", d = "Duas faixas altas nos ombros.", a = "Deixa dois rastros paralelos no ar.",
        a0 = Vector3.new(1.5, 1.6, 0), a1 = Vector3.new(1.5, 1.1, 0), life = 0.75, dual = true, tr = 0.25 },
    { n = "Rastro de Fumaça", d = "Trilha densa de fumaça atrás do personagem.", a = "Permanece no caminho por ~1.6s.",
        e = { tex = "smoke", rate = 20, sz = { 1.2, 2.5 }, lt = { 1, 1.8 }, sp = { 0.2, 0.8 }, le = 0.15, t0 = 0.5 }, ey = Vector3.new(0, -1.8, 0) },
})

-- 7) PASSOS (9 modelos)
cat("step", "Passos", "a cada passo", "Marcas que surgem sob cada passo que você dá.", false, nil, {
    { n = "Pegada de Fogo", d = "Pequena chama a cada passo.", a = "Acende e apaga em ~0.5s.",
        s = { e = { tex = "fire", n = 5, sp = { 0.5, 2 }, sz = { 0.6, 0 }, lt = { 0.3, 0.6 }, spread = 20, ay = 3 } } },
    { n = "Pegada de Faíscas", d = "Faíscas curtas no chão.", a = "Saltam e caem.",
        s = { e = { tex = "spark", n = 6, sp = { 1, 4 }, sz = { 0.3, 0 }, lt = { 0.4, 0.8 }, spread = 60, ay = -2 } } },
    { n = "Ondinha", d = "Mini anel de energia sob o pé.", a = "Cresce e some em ~0.5s.",
        s = { ring = { 2, 0.5, 2 } } },
    { n = "Poeira Leve", d = "Pequeno sopro de poeira.", a = "Sobe devagar e se dissolve.",
        s = { e = { tex = "smoke", n = 3, sp = { 0.5, 2 }, sz = { 0.7, 1.6 }, lt = { 0.6, 1 }, spread = 60, t0 = 0.55, le = 0.1 } } },
    { n = "Estrelas no Chão", d = "Estrelinhas que ficam brilhando onde você pisou.", a = "Brilham por ~1.2s.",
        s = { e = { tex = "spark", n = 3, sp = { 0.5, 1.5 }, sz = { 0.8, 0.2 }, lt = { 0.9, 1.4 }, spread = 90, ay = 1 } } },
    { n = "Gotas de Luz", d = "Orbes minúsculos saltando do pé.", a = "Saltam e encolhem.",
        s = { orb = { 3, 1.6, 0.6, 0.25 } } },
    { n = "Raios Rasteiros", d = "Linhas de luz que se espalham pelo chão.", a = "Disparam rente ao chão e somem.",
        s = { ray = { 5, 2.2, 0.35 } } },
    { n = "Selo de Passo", d = "Anel duplo pequeno em cada pisada.", a = "Expande rápido sob a bota.",
        s = { ring = { 2.4, 0.45, 2 }, ring2 = { 1.3, 0.3, 1.5 } } },
    { n = "Brasas Rápidas", d = "Centelhas quentes que sobem a cada passo.", a = "Sobem ~1 stud e apagam.",
        s = { e = { tex = "fire", n = 4, sp = { 1, 2.5 }, sz = { 0.45, 0 }, lt = { 0.4, 0.7 }, ay = 4 } } },
})

-- 8) ATERRISSAGEM (9 modelos)
cat("land", "Aterrissagem", "ao cair no chão", "Impacto visual quando você pousa.", false, nil, {
    { n = "Onda de Choque", d = "Dois anéis grandes de impacto.", a = "Os anéis se expandem pelo chão.",
        s = { ring = { 11, 0.7, 6 }, ring2 = { 6, 0.5, 3 } } },
    { n = "Poeira de Impacto", d = "Nuvem de poeira levantada pelo impacto.", a = "Se espalha e baixa em ~1.4s.",
        s = { oy = 0.3, e = { tex = "smoke", n = 18, sp = { 4, 9 }, sz = { 1.6, 3.4 }, lt = { 0.8, 1.4 }, spread = 80, le = 0.1, t0 = 0.4 } } },
    { n = "Rachadura de Raios", d = "Raios radiais e um anel central.", a = "Os raios disparam e somem em ~0.45s.",
        s = { ray = { 12, 7, 0.45 }, ring = { 5, 0.45, 3 } } },
    { n = "Erupção de Brasas", d = "Brasas lançadas para cima com um anel.", a = "Sobem e caem com gravidade.",
        s = { e = { tex = "fire", n = 24, sp = { 8, 16 }, sz = { 0.9, 0 }, lt = { 0.5, 1 }, spread = 35, ay = -10 }, ring = { 6, 0.5, 3 } } },
    { n = "Pilar de Impacto", d = "Coluna de luz e anel largo.", a = "A coluna sobe e some em ~0.6s.",
        s = { col = { 7, 3.2, 0.6 }, ring = { 8, 0.6, 4 } } },
    { n = "Orbes Saltitantes", d = "Orbes grandes lançados em volta.", a = "Voam para os lados e encolhem.",
        s = { orb = { 10, 6, 0.9, 0.45 }, e = { tex = "spark", n = 10, sp = { 3, 7 }, sz = { 0.4, 0 }, lt = { 0.5, 1 } } } },
    { n = "Faíscas Radiais", d = "Faíscas rasantes em leque aberto.", a = "Voam baixo e caem rápido.",
        s = { e = { tex = "spark", n = 34, sp = { 12, 20 }, sz = { 0.5, 0 }, lt = { 0.4, 0.8 }, spread = 90, ay = -20 } } },
    { n = "Cratera Estelar", d = "Anel de choque combinado com 16 raios curtos.", a = "Explode no ponto de pouso.",
        s = { ray = { 16, 5.5, 0.4 }, ring = { 9, 0.65, 5 } } },
    { n = "Gêiser Neon", d = "Coluna estreita alta com chuva de faíscas.", a = "Sobe rápido ao tocar o solo.",
        s = { col = { 11, 1.8, 0.65 }, e = { tex = "spark", n = 20, sp = { 6, 14 }, sz = { 0.45, 0 }, lt = { 0.6, 1.1 }, ay = -12 } } },
})

-- 9) ORBITAS (9 modelos)
cat("orbit", "Órbitas", "contínuo, ao redor", "Objetos que giram ao seu redor.", true, makeOrbit, {
    { n = "Orbes Cometa", d = "Quatro esferas neon com rastro luminoso.", a = "Giram subindo e descendo em ondas.",
        cnt = 4, r = 3.1, w = 2.2, y0 = 0.4, ya = 1.5, yw = 1.6, sz = 0.34, trail = true },
    { n = "Anel de Orbes", d = "Dez esferas pequenas num anel perfeito.", a = "O anel gira na altura do peito.",
        cnt = 10, r = 2.6, w = 1.5, y0 = 1.2, ya = 0, yw = 1, sz = 0.22 },
    { n = "Hélice", d = "Oito esferas em espiral vertical com rastro.", a = "Sobem e descem em espiral.",
        cnt = 8, r = 2, w = 2.4, y0 = 0.5, ya = 1.8, yw = 2.4, sz = 0.26, trail = true },
    { n = "Planetas", d = "Três esferas em raios e velocidades diferentes.", a = "Quanto mais longe, mais devagar.",
        cnt = 3, r = 1.8, w = 2.2, y0 = 0.6, ya = 0.4, yw = 1, sz = 0.5, vary = true, trail = true, tl = 0.9 },
    { n = "Lâminas Giratórias", d = "Cinco lâminas neon apontadas na direção do giro.", a = "Cortam o ar em círculo.",
        cnt = 5, r = 3, w = 3, y0 = 0.8, ya = 0.3, yw = 2, sz = 0.3, box = true, size = Vector3.new(0.12, 0.5, 1), face = true },
    { n = "Cubos em Órbita", d = "Seis cubos que giram em torno de si mesmos.", a = "Orbitam e rodam em todos os eixos.",
        cnt = 6, r = 2.8, w = 1.8, y0 = 0.9, ya = 0.8, yw = 1.4, sz = 0.35, box = true, spin = true },
    { n = "Cometas Rápidos", d = "Duas esferas velozes com rastro longo.", a = "Cruzam o espaço ao seu redor num flash.",
        cnt = 2, r = 3.6, w = 4.5, y0 = 0.8, ya = 0.8, yw = 3, sz = 0.3, trail = true, tl = 1.1 },
    { n = "Satélites Altos", d = "Seis orbes orbitando acima da cabeça.", a = "Formam uma coroa orbital elevada.",
        cnt = 6, r = 2.2, w = 2.6, y0 = 2.9, ya = 0.25, yw = 2, sz = 0.24, trail = true, tl = 0.5 },
    { n = "Escudos Orbitais", d = "Quatro placas verticais girando em guarda.", a = "Protegem visualmente os quatro lados.",
        cnt = 4, r = 2.7, w = 2.0, y0 = 0.5, ya = 0.2, yw = 1.5, sz = 0.4, box = true, size = Vector3.new(0.9, 1.4, 0.14), face = true },
})

-- 10) CLIMA (9 modelos)
cat("sky", "Clima", "contínuo, no ambiente", "Partículas no ar à sua volta, só no seu cliente.", true, makeSky, {
    { n = "Neve", d = "Flocos que caem devagar sobre você.", a = "Caem lentamente balançando.",
        area = Vector3.new(30, 1, 30), oy = 14,
        e = { tex = "spark", rate = 40, sz = { 0.35, 0.35 }, lt = { 4, 6 }, sp = { 1, 3 }, spread = 25, ay = -0.5, dir = "Bottom", le = 0.3, t0 = 0.1 } },
    { n = "Chuva", d = "Gotas rápidas caindo de cima.", a = "Riscos velozes cruzam a tela.",
        area = Vector3.new(30, 1, 30), oy = 16,
        e = { tex = "spark", rate = 120, sz = { 1, 1 }, lt = { 0.6, 0.8 }, sp = { 45, 60 }, spread = 3, dir = "Bottom", le = 0.2, t0 = 0.4, vel = true } },
    { n = "Pétalas", d = "Pétalas macias levadas pelo vento.", a = "Caem girando de lado a lado.",
        area = Vector3.new(26, 1, 26), oy = 12,
        e = { tex = "spark", rate = 14, sz = { 0.5, 0.5 }, lt = { 5, 7 }, sp = { 1, 2 }, spread = 40, ay = -0.3, dir = "Bottom", le = 0.4 } },
    { n = "Vaga-lumes", d = "Pontinhos de luz vagando em volta.", a = "Vagam devagar e piscam.",
        area = Vector3.new(26, 10, 26), oy = 3,
        e = { tex = "spark", rate = 9, sz = { 0.35, 0.35 }, lt = { 3, 5 }, sp = { 0.2, 0.8 }, ay = 0.1 } },
    { n = "Brasas Ascendentes", d = "Brasas quentes subindo do chão.", a = "Sobem tremendo e apagam.",
        area = Vector3.new(26, 1, 26), oy = -3,
        e = { tex = "fire", rate = 22, sz = { 0.5, 0 }, lt = { 2, 3 }, sp = { 1, 3 }, spread = 25, ay = 2 } },
    { n = "Confete", d = "Confete caindo como numa festa.", a = "Cai girando em todas as direções.",
        area = Vector3.new(24, 1, 24), oy = 13,
        e = { tex = "spark", rate = 30, sz = { 0.45, 0.45 }, lt = { 3, 4.5 }, sp = { 2, 5 }, spread = 30, ay = -2, dir = "Bottom", le = 0.3 } },
    { n = "Névoa Rasteira", d = "Neblina baixa cobrindo o chão.", a = "Se arrasta bem devagar.",
        area = Vector3.new(26, 1, 26), oy = -2.5,
        e = { tex = "smoke", rate = 7, sz = { 6, 9 }, lt = { 4, 6 }, sp = { 0.3, 0.8 }, le = 0.1, t0 = 0.75 } },
    { n = "Tempestade Arcana", d = "Chuva intensa de centelhas inclinadas.", a = "Cai em diagonal com brilho alto.",
        area = Vector3.new(28, 1, 28), oy = 15,
        e = { tex = "spark", rate = 95, sz = { 0.7, 0.2 }, lt = { 0.9, 1.3 }, sp = { 28, 40 }, spread = 18, dir = "Bottom", le = 0.9, vel = true } },
    { n = "Pólen Dourado", d = "Partículas leves flutuando em suspensão.", a = "Derivam lentamente ao redor.",
        area = Vector3.new(24, 8, 24), oy = 2,
        e = { tex = "spark", rate = 16, sz = { 0.3, 0.1 }, lt = { 4, 6 }, sp = { 0.3, 1.1 }, spread = 180, ay = 0.05, le = 0.7 } },
})

-- 11) ESCUDO / CAMPO DE FORCA (9 modelos)
cat("shield", "Escudo 3D", "contínuo, ao redor do corpo", "Campos de força e barreiras visuais 3D.", true, makeShield, {
    { n = "Esfera Translúcida", d = "Bolha de energia envolvendo o personagem.", a = "Pulsa suavemente em transparência.",
        fn = function(c, p, m)
            local b = nPart(c, Enum.PartType.Ball, Vector3.new(7.5, 7.5, 7.5), pcol(p, 0.5), 0.78, Enum.Material.ForceField)
            return function(t, hrp)
                b.Position = hrp.Position
                b.Transparency = 0.74 + 0.1 * math.sin(t * 2.5 * m)
            end
        end },
    { n = "Cilindro de Contenção", d = "Barreira cilíndrica vertical neon.", a = "Gira em torno do eixo vertical.",
        fn = function(c, p, m)
            local cy = nPart(c, Enum.PartType.Cylinder, Vector3.new(7, 6.2, 6.2), pcol(p, 0.4), 0.8, Enum.Material.ForceField)
            return function(t, hrp)
                cy.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, t * 1.5 * m, math.pi / 2)
            end
        end },
    { n = "Gaiola Hexagonal", d = "Seis pilares verticais formando um prisma.", a = "Os pilares orbitam lentamente.",
        fn = function(c, p, m)
            local P = {}
            for i = 1, 6 do P[i] = nPart(c, nil, Vector3.new(0.14, 6.2, 0.14), pcol(p, i / 6), 0.2) end
            return function(t, hrp)
                for i, q in ipairs(P) do
                    local a = t * 1.1 * m + (i / 6) * math.pi * 2
                    q.CFrame = CFrame.new(hrp.Position + Vector3.new(math.cos(a) * 3.1, 0, math.sin(a) * 3.1))
                end
            end
        end },
    { n = "Anéis Cruzados", d = "Dois aros inclinados em X ao redor do tronco.", a = "Giram em eixos opostos.",
        fn = function(c, p, m)
            local a1 = nPart(c, Enum.PartType.Cylinder, Vector3.new(0.08, 6.4, 6.4), pcol(p, 0.3), 0.65, Enum.Material.ForceField)
            local a2 = nPart(c, Enum.PartType.Cylinder, Vector3.new(0.08, 6.4, 6.4), pcol(p, 0.7), 0.65, Enum.Material.ForceField)
            return function(t, hrp)
                local pos = hrp.Position
                a1.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(45), t * 1.8 * m, math.pi / 2)
                a2.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(-45), -t * 1.8 * m, math.pi / 2)
            end
        end },
    { n = "Cubo Protetor", d = "Cubo de campo de força rotativo.", a = "Inclina e gira continuamente.",
        fn = function(c, p, m)
            local bx = nPart(c, nil, Vector3.new(6.2, 6.2, 6.2), pcol(p, 0.5), 0.82, Enum.Material.ForceField)
            return function(t, hrp)
                bx.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(t * 0.7 * m, t * 1.1 * m, 0)
            end
        end },
    { n = "Barreira Frontal", d = "Escudo curvo posicionado à frente do corpo.", a = "Acompanha a direção do olhar.",
        fn = function(c, p, m)
            local sh = nPart(c, nil, Vector3.new(3.6, 4.4, 0.12), pcol(p, 0.5), 0.65, Enum.Material.ForceField)
            return function(t, hrp)
                sh.CFrame = hrp.CFrame * CFrame.new(0, 0.2, -2.6)
            end
        end },
    { n = "Cúpula Dupla", d = "Duas esferas concêntricas de campo de força.", a = "Pulsam em fases alternadas.",
        fn = function(c, p, m)
            local s1 = nPart(c, Enum.PartType.Ball, Vector3.new(6.5, 6.5, 6.5), pcol(p, 0.25), 0.8, Enum.Material.ForceField)
            local s2 = nPart(c, Enum.PartType.Ball, Vector3.new(8.2, 8.2, 8.2), pcol(p, 0.75), 0.86, Enum.Material.ForceField)
            return function(t, hrp)
                s1.Position = hrp.Position
                s2.Position = hrp.Position
            end
        end },
    { n = "Grades de Laser", d = "Quatro barras horizontais cercando o personagem.", a = "Sobem e descem em onda.",
        fn = function(c, p, m)
            local P = {}
            for i = 1, 4 do P[i] = nPart(c, nil, Vector3.new(5.2, 0.1, 5.2), pcol(p, i / 4), 0.75, Enum.Material.ForceField) end
            return function(t, hrp)
                for i, q in ipairs(P) do
                    local y = -2 + i * 1.1 + math.sin(t * 2.5 * m + i) * 0.25
                    q.CFrame = CFrame.new(hrp.Position + Vector3.new(0, y, 0)) * CFrame.Angles(0, t * m, 0)
                end
            end
        end },
    { n = "Aura Prismática", d = "Octaedro alongado envolvendo o corpo.", a = "Gira lentamente em torno do eixo Y.",
        fn = function(c, p, m)
            local b1 = nPart(c, nil, Vector3.new(4.8, 4.8, 4.8), pcol(p, 0.4), 0.82, Enum.Material.ForceField)
            local b2 = nPart(c, nil, Vector3.new(4.8, 4.8, 4.8), pcol(p, 0.8), 0.82, Enum.Material.ForceField)
            return function(t, hrp)
                local pos = hrp.Position
                b1.CFrame = CFrame.new(pos) * CFrame.Angles(0, t * 1.2 * m, math.rad(45))
                b2.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(45), -t * 1.2 * m, 0)
            end
        end },
})

-- 12) IMPACTO DE FERRAMENTA (9 modelos)
cat("tool", "Ação / Clique", "ao clicar na tela", "Efeitos visuais disparados ao usar ferramentas ou clicar.", false, nil, {
    { n = "Corte de Energia", d = "Raios e faíscas na direção do impacto.", a = "Dispara instantaneamente ao clicar.",
        s = { ray = { 6, 4.5, 0.35 }, e = { tex = "spark", n = 14, sp = { 4, 10 }, sz = { 0.4, 0 }, lt = { 0.35, 0.7 } } } },
    { n = "Nova Estelar", d = "Anel de choque e estrelas no ponto clicado.", a = "Expande em ~0.5s.",
        s = { ring = { 6, 0.5, 4 }, orb = { 6, 3.8, 0.65, 0.3 } } },
    { n = "Explosão Ígnea", d = "Chamas e brasas no alvo do clique.", a = "Sobe e dissipa em ~0.7s.",
        s = { e = { tex = "fire", n = 18, sp = { 4, 10 }, sz = { 0.9, 0 }, lt = { 0.4, 0.8 }, ay = 4 }, ring = { 4, 0.4, 3 } } },
    { n = "Coluna Arcana", d = "Feixe vertical estreito no ponto clicado.", a = "Sobe 8 studs e some.",
        s = { col = { 8, 1.6, 0.5 }, e = { tex = "spark", n = 10, sp = { 2, 6 }, sz = { 0.35, 0 }, lt = { 0.4, 0.8 } } } },
    { n = "Fumaça Tática", d = "Nuvem rápida no ponto clicado.", a = "Expande e some em ~1s.",
        s = { e = { tex = "smoke", n = 12, sp = { 3, 7 }, sz = { 1.4, 2.8 }, lt = { 0.6, 1.1 }, le = 0.15, t0 = 0.45 } } },
    { n = "Pulso Duplo", d = "Dois anéis concêntricos rápidos.", a = "Expandem em ~0.45s.",
        s = { ring = { 5.5, 0.45, 3 }, ring2 = { 3.2, 0.35, 2 } } },
    { n = "Dispersão de Orbes", d = "Oito esferas neon espalhadas no clique.", a = "Voam para fora e encolhem.",
        s = { orb = { 8, 4.5, 0.7, 0.32 } } },
    { n = "Estrela de 10 Pontas", d = "Dez raios finos disparados em círculo.", a = "Dura ~0.35s.",
        s = { ray = { 10, 5.2, 0.35 } } },
    { n = "Chuva Curta", d = "Faíscas densas caindo no ponto clicado.", a = "Cintila por ~0.8s.",
        s = { e = { tex = "spark", n = 24, sp = { 3, 8 }, sz = { 0.45, 0 }, lt = { 0.5, 0.9 }, ay = -10 } } },
})

--------------------------------------------------------------- consulta ao catalogo
function EFX.total(c) return #c.t * PER end
function EFX.grand()
    local n = 0
    for _, c in ipairs(EFX.cats) do n = n + EFX.total(c) end
    return n
end
function EFX.decode(c, i)
    i = math.floor(clamp(i, 1, EFX.total(c)))
    local ti = math.floor((i - 1) / PER) + 1
    local r = (i - 1) % PER
    return c.t[ti], PAL[math.floor(r / #MOD) + 1], MOD[r % #MOD + 1]
end
function EFX.name(c, i)
    local t, p, m = EFX.decode(c, i)
    return t.n .. " · " .. p.n .. " · " .. m[1]
end

--------------------------------------------------------------- motor (personagem)
FX.live, FX.conns, FX.dirty = {}, {}, {}
FX.t, FX.char, FX.rp = 0, nil, nil
FX.lastTouch, FX.stepAcc, FX.side = 0, 3, 1

function FX.mark(id) FX.dirty[id] = true end
function FX.markAll()
    for _, c in ipairs(EFX.cats) do FX.dirty[c.id] = true end
end

function FX.clearLive(id)
    local L = FX.live[id]
    if L then
        for _, o in ipairs(L.objs) do pcall(function() o:Destroy() end) end
        FX.live[id] = nil
    end
end

function FX.destroy()
    for _, c in ipairs(EFX.cats) do FX.clearLive(c.id) end
    for _, cn in ipairs(FX.conns) do pcall(function() cn:Disconnect() end) end
    FX.conns, FX.char, FX.rp = {}, nil, nil
end

function FX.buildLive(c, idx, ch, hrp, hum)
    FX.clearLive(c.id)
    if not idx or idx <= 0 then return end
    local t, p, mo = EFX.decode(c, idx)
    local L = { objs = {} }
    local ctx = { ch = ch, hrp = hrp, hum = hum, add = function(o) L.objs[#L.objs + 1] = o return o end }
    FX.live[c.id] = L
    local ok, st = pcall(c.make, ctx, t, p, mo[2])
    if ok then
        L.step = st
    else
        G.__NexusLastError = tostring(st)
    end
end

function FX.ground(pos)
    local hit = FX.rp and Workspace:Raycast(pos, Vector3.new(0, -10, 0), FX.rp)
    if hit then return hit.Position + Vector3.new(0, 0.05, 0) end
    return pos - Vector3.new(0, 3, 0)
end

function FX.burst(c, idx, pos)
    if #fxFolder:GetChildren() > 400 then return end
    local t, p, mo = EFX.decode(c, idx)
    if t and t.s then pcall(fireBurst, t.s, pos, p, mo[2]) end
end

function FX.trigger(id, pos)
    if not CFG.efx.on then return end
    local idx = CFG.efx.sel[id]
    if idx and idx > 0 then FX.burst(EFX.byId[id], idx, pos) end
end

function FX.apply(c, idx)
    CFG.efx.sel[c.id] = idx
    if c.live then
        FX.mark(c.id)
    elseif idx > 0 then
        FX.preview(c, idx)
    end
    if idx > 0 and not CFG.efx.on then HUD.notify("Os efeitos estão desligados (chave no topo)", "bad") end
    saveConfig()
end

function FX.preview(c, idx)
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if c.live then
        FX.mark(c.id)
    else
        FX.burst(c, idx, FX.ground(hrp.Position + hrp.CFrame.LookVector * 3))
    end
end

function FX.hook(ch, hrp, hum)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { ch, fxFolder }
    rp.IgnoreWater = true
    FX.rp = rp
    local cons = FX.conns
    cons[#cons + 1] = hum.StateChanged:Connect(function(_, new)
        if new == Enum.HumanoidStateType.Jumping then
            FX.trigger("jump", FX.ground(hrp.Position))
        elseif new == Enum.HumanoidStateType.Landed then
            FX.trigger("land", FX.ground(hrp.Position))
        end
    end)
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") and not d:FindFirstAncestorOfClass("Accessory") then
            cons[#cons + 1] = d.Touched:Connect(function(hit)
                local now = os.clock()
                if now - FX.lastTouch < 0.18 then return end
                if hit:IsDescendantOf(ch) or hit:IsDescendantOf(fxFolder) then return end
                FX.lastTouch = now
                FX.trigger("touch", d.Position)
            end)
        end
    end
end

keep(UIS.InputBegan:Connect(function(i, gp)
    if gp or not alive then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        local ch = LP.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if hrp and (CFG.efx.sel.tool or 0) > 0 then
            FX.trigger("tool", FX.ground(hrp.Position + hrp.CFrame.LookVector * 4.5))
        end
    end
end))

function FX.step(dt)
    local ef = CFG.efx
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if not ef.on or not hrp or not hum or hum.Health <= 0 then
        if FX.char then FX.destroy() end
        return
    end
    if FX.char ~= ch then
        FX.destroy()
        FX.char = ch
        FX.hook(ch, hrp, hum)
        FX.markAll()
    end
    for _, c in ipairs(EFX.cats) do
        if FX.dirty[c.id] then
            FX.dirty[c.id] = nil
            if c.live then FX.buildLive(c, ef.sel[c.id], ch, hrp, hum) end
        end
    end
    FX.t = FX.t + dt
    for _, L in pairs(FX.live) do
        if L.step then try(L.step, FX.t, dt) end
    end
    local v = hrp.AssemblyLinearVelocity
    if hum.MoveDirection.Magnitude > 0.1 and hum.FloorMaterial ~= Enum.Material.Air then
        FX.stepAcc = FX.stepAcc + Vector3.new(v.X, 0, v.Z).Magnitude * dt
        if FX.stepAcc >= 3.2 then
            FX.stepAcc = 0
            FX.side = -FX.side
            FX.trigger("step", FX.ground(hrp.Position + hrp.CFrame.RightVector * 0.5 * FX.side))
        end
    else
        FX.stepAcc = 2.6
    end
end

--------------------------------------------------------------------- menu & paginas
local Unload

local function pct(v) return math.floor(v * 100 + 0.5) .. "%" end
local function num0(v) return tostring(math.floor(v + 0.5)) end
local function mult(v) return string.format("%.2fx", v) end

local function newPage(parent)
    local sf = mk("ScrollingFrame", {
        Parent = parent, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
        ScrollingDirection = Enum.ScrollingDirection.Y, VerticalScrollBarInset = Enum.ScrollBarInset.None, Visible = false,
    })
    bindAccent(sf, "ScrollBarImageColor3")
    vlist(sf, 6)
    pad(sf, 0, 0, 6, 8)
    return sf
end

local function buildESP(p)
    local e = CFG.esp
    Section(p, "JOGADORES")
    local function tg(k, name, desc)
        Toggle(p, name, desc, function() return e[k] end, function(v)
            e[k] = v
            saveConfig()
        end)
    end
    tg("on", "ESP de jogadores", "Pílula com avatar, nome, distância e vida")
    tg("box", "Caixa 3D", "Contorno em wireframe")
    tg("chams", "Brilho (chams)", "Silhueta neon através das paredes")
    tg("tag", "Pílula do jogador")
    tg("health", "Barra de vida lateral")
    tg("target", "Card do alvo", "Jogador mais próximo da mira")
    tg("team", "Ignorar meu time")
    Slider(p, "Alcance", 100, 2000, 50, function() return e.range end, function(v)
        e.range = v
        saveConfig()
    end, function(v) return num0(v) .. " st" end)
end

local function buildMove(p)
    local m = CFG.move
    Section(p, "LOCOMOÇÃO & FÍSICA")
    Toggle(p, "Velocidade customizada", "Altera WalkSpeed continuamente", function() return m.speedOn end, function(v)
        m.speedOn = v
        if not v then
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = Move.defaultSpeed end
        end
        saveConfig()
    end)
    Slider(p, "Velocidade (WalkSpeed)", 8, 250, 1, function() return m.speed end, function(v)
        m.speed = v
        saveConfig()
    end, num0)

    Toggle(p, "Pulo customizado", "Altera JumpPower / JumpHeight", function() return m.jumpOn end, function(v)
        m.jumpOn = v
        if not v then
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.JumpPower = Move.defaultJump end
        end
        saveConfig()
    end)
    Slider(p, "Força do pulo", 20, 300, 2, function() return m.jump end, function(v)
        m.jump = v
        saveConfig()
    end, num0)

    Toggle(p, "Pulo infinito", "Permite pular novamente no ar", function() return m.infJump end, function(v)
        m.infJump = v
        saveConfig()
    end)
    Toggle(p, "Atravessar paredes (Noclip)", "Desativa colisão local das partes do corpo", function() return m.noclip end, function(v)
        m.noclip = v
        saveConfig()
    end)
    Toggle(p, "Voar (Fly Mobile / PC)", "Usa o analógico ou WASD na direção da câmera", function() return m.fly end, function(v)
        m.fly = v
        saveConfig()
    end)
    Slider(p, "Velocidade de voo", 10, 200, 2, function() return m.flySpeed end, function(v)
        m.flySpeed = v
        saveConfig()
    end, num0)

    Toggle(p, "Gravidade customizada", "Altera Workspace.Gravity localmente", function() return m.gravOn end, function(v)
        m.gravOn = v
        saveConfig()
    end)
    Slider(p, "Gravidade", 0, 400, 5, function() return m.grav end, function(v)
        m.grav = v
        saveConfig()
    end, num0)

    Toggle(p, "Proteção Anti-Void", "Teleporta de volta se cair abaixo de Y = -180", function() return m.antiVoid end, function(v)
        m.antiVoid = v
        saveConfig()
    end)
    Toggle(p, "Giro contínuo (Spin)", "Rotaciona o personagem no próprio eixo", function() return m.spinOn end, function(v)
        m.spinOn = v
        saveConfig()
    end)
    Slider(p, "Velocidade de giro", 1, 30, 1, function() return m.spinSpeed end, function(v)
        m.spinSpeed = v
        saveConfig()
    end, num0)

    Section(p, "AÇÕES RÁPIDAS")
    Button(p, "Dash para frente (20 studs)", function() Move.dash(20) end, "accent")
    Button(p, "Resetar personagem", function()
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
    end, "bad")
end

local function buildCam(p)
    local c = CFG.cam
    Section(p, "CÂMERA & MIRA VISUAL")
    Toggle(p, "FOV customizado", "Altera o campo de visão da câmera", function() return c.fovOn end, function(v)
        c.fovOn = v
        if not v and Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = 70 end
        saveConfig()
    end)
    Slider(p, "Campo de visão (FOV)", 40, 120, 1, function() return c.fov end, function(v)
        c.fov = v
        saveConfig()
    end, function(v) return num0(v) .. "°" end)

    Slider(p, "Zoom máximo da câmera", 30, 1500, 10, function() return c.maxZoom end, function(v)
        c.maxZoom = v
        saveConfig()
    end, function(v) return num0(v) .. " st" end)

    Toggle(p, "Câmera livre (Freecam)", "Desacopla a câmera para explorar o mapa", function() return c.freecam end, function(v)
        c.freecam = v
        saveConfig()
    end)
    Slider(p, "Velocidade do Freecam", 10, 200, 2, function() return c.freecamSpeed end, function(v)
        c.freecamSpeed = v
        saveConfig()
    end, num0)

    Toggle(p, "Mira central (Crosshair)", "Exibe cruz no centro da tela", function() return c.crosshair end, function(v)
        c.crosshair = v
        saveConfig()
    end)
    Toggle(p, "Anel visual de FOV", "Exibe círculo de referência no centro", function() return c.fovRing end, function(v)
        c.fovRing = v
        saveConfig()
    end)
    Slider(p, "Raio do anel FOV", 30, 320, 5, function() return c.fovRadius end, function(v)
        c.fovRadius = v
        saveConfig()
    end, function(v) return num0(v) .. " px" end)

    Section(p, "ILUMINAÇÃO & AMBIENTE")
    Toggle(p, "Fullbright (Visão clara)", "Remove sombras escuras do mapa", function() return c.fullbright end, function(v)
        c.fullbright = v
        saveConfig()
    end)
    Toggle(p, "Remover neblina (No Fog)", "Aumenta a visibilidade à distância", function() return c.noFog end, function(v)
        c.noFog = v
        saveConfig()
    end)
end

local function buildUtil(p)
    Section(p, "WAYPOINTS & TELEPORTE LOCAL")
    local wpRow = Row(p, 40)
    local wpBox = mk("TextBox", {
        Parent = wpRow, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0),
        Text = "", PlaceholderText = "Nome do ponto (ex: Base, Topo)...", PlaceholderColor3 = T.sub,
        TextColor3 = T.text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    })

    local wpListHolder = mk("Frame", {
        Parent = p, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    })
    vlist(wpListHolder, 4)

    local function renderWaypoints()
        for _, child in ipairs(wpListHolder:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end
        for idx, wp in ipairs(Tools.waypoints) do
            local r = Row(wpListHolder, 38)
            local l = lbl(r, string.format("%d. %s (%.0f, %.0f, %.0f)", idx, wp.name, wp.pos.X, wp.pos.Y, wp.pos.Z), 11, T.text, Enum.Font.GothamBold)
            l.Position = UDim2.fromOffset(10, 0)
            l.Size = UDim2.new(1, -110, 1, 0)
            local go = mk("TextButton", {
                Parent = r, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -42, 0.5, 0),
                Size = UDim2.fromOffset(52, 26), Text = "Ir", Font = Enum.Font.GothamBold, TextSize = 11,
                TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            })
            corner(go, 7)
            bindAccent(go, "BackgroundColor3")
            go.MouseButton1Click:Connect(function() Tools.tpWaypoint(idx) end)

            local del = mk("TextButton", {
                Parent = r, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(28, 26), Text = "×", Font = Enum.Font.GothamBold, TextSize = 14,
                BackgroundColor3 = T.bad, TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            })
            corner(del, 7)
            del.MouseButton1Click:Connect(function()
                table.remove(Tools.waypoints, idx)
                Tools.persist()
                renderWaypoints()
            end)
        end
    end

    renderWaypoints()
    Tools.listeners[#Tools.listeners + 1] = renderWaypoints
    Button(p, "Salvar posição atual", function()
        if Tools.saveWaypoint(wpBox.Text) then
            wpBox.Text = ""
            renderWaypoints()
        end
    end, "accent")

    Button(p, "Copiar coordenadas atuais", function()
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp and clipFn then
            local pos = hrp.Position
            clipFn(string.format("Vector3.new(%.2f, %.2f, %.2f)", pos.X, pos.Y, pos.Z))
            HUD.notify("Coordenadas copiadas!", "good")
        else
            HUD.notify("Sem personagem ou clipboard indisponível", "bad")
        end
    end)

    Section(p, "JOGADORES NO SERVIDOR")
    local plrHolder = mk("Frame", {
        Parent = p, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    })
    vlist(plrHolder, 4)

    local function renderPlayers()
        for _, child in ipairs(plrHolder:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local r = Row(plrHolder, 36)
                local l = lbl(r, plr.DisplayName .. " (@" .. plr.Name .. ")", 11, T.text, Enum.Font.GothamMedium)
                l.Position = UDim2.fromOffset(10, 0)
                l.Size = UDim2.new(1, -74, 1, 0)
                local tpBtn = mk("TextButton", {
                    Parent = r, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
                    Size = UDim2.fromOffset(56, 24), Text = "Ir até", Font = Enum.Font.GothamBold, TextSize = 11,
                    BackgroundColor3 = T.card2, TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
                })
                corner(tpBtn, 7)
                tpBtn.MouseButton1Click:Connect(function() Tools.tpToPlayer(plr) end)
            end
        end
    end
    renderPlayers()
    Button(p, "Atualizar lista de jogadores", renderPlayers)

    Section(p, "SESSÃO & PROTEÇÃO")
    Toggle(p, "Anti-AFK automático", "Evita desconexão por inatividade", function() return CFG.util.antiAfk end, function(v)
        CFG.util.antiAfk = v
        saveConfig()
    end)
    Button(p, "Reentrar no servidor (Rejoin)", function()
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
    end)
end

local function buildFX(p)
    local ef = CFG.efx
    local PAGE = 10

    Section(p, "CATÁLOGO · " .. EFX.grand() .. " EFEITOS")
    Toggle(p, "Efeitos ligados", "Liga ou desliga todas as categorias", function() return ef.on end, function(v)
        ef.on = v
        FX.markAll()
        saveConfig()
    end)

    local cur, query, pageN = EFX.cats[1], "", 1
    local matches, chips, rows = {}, {}, {}
    local refreshInfo, refreshList

    local chipRow = Row(p, 46)
    local sc = mk("ScrollingFrame", {
        Parent = chipRow, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(6, 6),
        Size = UDim2.new(1, -12, 1, -12), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
        ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X,
    })
    hlist(sc, 6, Enum.VerticalAlignment.Center)

    local card = Row(p, 132)
    local function wl(text, size, color, font, y, h)
        local l = lbl(card, text, size, color, font)
        l.Position = UDim2.fromOffset(12, y)
        l.Size = UDim2.new(1, -24, 0, h)
        l.TextWrapped = true
        l.TextTruncate = Enum.TextTruncate.None
        l.TextYAlignment = Enum.TextYAlignment.Top
        return l
    end
    local iHead = wl("", 10, T.accent2, Enum.Font.GothamBold, 8, 14)
    bindAccent(iHead, "TextColor3", "accent2")
    local iName = wl("", 13, T.text, Enum.Font.GothamBlack, 23, 30)
    local iDesc = wl("", 11, T.text, Enum.Font.Gotham, 55, 28)
    local iAnim = wl("", 10, T.sub, Enum.Font.Gotham, 85, 26)
    local sw = mk("Frame", {
        Parent = card, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -10),
        Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    })
    corner(sw, 3)
    local swGrad = mk("UIGradient", { Parent = sw })

    local sRow = Row(p, 40)
    local box = mk("TextBox", {
        Parent = sRow, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0),
        Text = "", PlaceholderText = "Buscar: nome, cor ou intensidade...", PlaceholderColor3 = T.sub,
        TextColor3 = T.text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    })

    local actRow = Row(p, 46)
    local actHolder = mk("Frame", {
        Parent = actRow, BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12),
    })
    hlist(actHolder, 6, Enum.VerticalAlignment.Center)
    local function abtn(text, cb)
        local b = mk("TextButton", {
            Parent = actHolder, AutoButtonColor = false, Text = text, Font = Enum.Font.GothamBold, TextSize = 12,
            TextColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1 / 3, -4, 1, 0), BackgroundColor3 = T.card2, BorderSizePixel = 0,
        })
        corner(b, 8)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    local pgRow = Row(p, 40)
    local function pbtn(text, x, cb)
        local b = mk("TextButton", {
            Parent = pgRow, AutoButtonColor = false, Text = text, Font = Enum.Font.GothamBlack, TextSize = 15,
            TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(x, 0.5), Position = UDim2.new(x, x == 0 and 6 or -6, 0.5, 0),
            Size = UDim2.fromOffset(44, 30), BackgroundColor3 = T.card2, BorderSizePixel = 0,
        })
        corner(b, 8)
        b.MouseButton1Click:Connect(cb)
        return b
    end
    local pgLbl = lbl(pgRow, "", 11, T.sub, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    pgLbl.Position = UDim2.fromOffset(54, 0)
    pgLbl.Size = UDim2.new(1, -108, 1, 0)
    pbtn("<", 0, function() pageN = pageN - 1 refreshList() end)
    pbtn(">", 1, function() pageN = pageN + 1 refreshList() end)

    for k = 1, PAGE do
        local b = mk("TextButton", {
            Parent = p, AutoButtonColor = false, Text = "", Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = T.card, BackgroundTransparency = 0.2, BorderSizePixel = 0,
        })
        corner(b, 10)
        local sq = mk("Frame", { Parent = b, Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 })
        corner(sq, 8)
        local g = mk("UIGradient", { Parent = sq, Rotation = 45 })
        local n1 = lbl(b, "", 12, T.text, Enum.Font.GothamBold)
        n1.Position = UDim2.fromOffset(46, 6)
        n1.Size = UDim2.new(1, -54, 0, 16)
        local n2 = lbl(b, "", 10, T.sub, Enum.Font.Gotham)
        n2.Position = UDim2.fromOffset(46, 24)
        n2.Size = UDim2.new(1, -54, 0, 14)
        local r = { root = b, grad = g, n1 = n1, n2 = n2, idx = nil }
        rows[k] = r
        b.MouseButton1Click:Connect(function()
            if not r.idx then return end
            FX.apply(cur, r.idx)
            refreshInfo()
            refreshList()
        end)
    end

    function refreshInfo()
        local idx = ef.sel[cur.id] or 0
        iHead.Text = string.upper(cur.n) .. "  ·  " .. EFX.total(cur) .. " variações  ·  " .. cur.when
        if idx > 0 then
            local t, pl, mo = EFX.decode(cur, idx)
            iName.Text = t.n .. " · " .. pl.n .. " · " .. mo[1]
            iDesc.Text = t.d
            iAnim.Text = "Animação: " .. t.a
            swGrad.Color = (pl.rb and ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 0.75, 1)), ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 0.75, 1)),
                ColorSequenceKeypoint.new(0.66, Color3.fromHSV(0.66, 0.75, 1)), ColorSequenceKeypoint.new(1, Color3.fromHSV(0.95, 0.75, 1)),
            })) or ColorSequence.new(pl.a, pl.b)
        else
            iName.Text = "Nenhum efeito escolhido"
            iDesc.Text = cur.d
            iAnim.Text = "Toque em uma variação da lista para ativar."
            swGrad.Color = ColorSequence.new(T.card2)
        end
        for id, b in pairs(chips) do
            local on = (id == cur.id)
            b.BackgroundColor3 = on and T.accent or T.card2
            b.TextColor3 = on and Color3.new(1, 1, 1) or T.sub
        end
    end

    function refreshList(focus)
        local q = string.lower(query)
        matches = {}
        for i = 1, EFX.total(cur) do
            if q == "" or string.find(string.lower(EFX.name(cur, i)), q, 1, true) then matches[#matches + 1] = i end
        end
        local sel = ef.sel[cur.id] or 0
        if focus and sel > 0 then
            for k, i in ipairs(matches) do
                if i == sel then
                    pageN = math.ceil(k / PAGE)
                    break
                end
            end
        end
        local pages = math.max(1, math.ceil(#matches / PAGE))
        pageN = clamp(pageN, 1, pages)
        for k = 1, PAGE do
            local r = rows[k]
            local idx = matches[(pageN - 1) * PAGE + k]
            r.idx = idx
            if idx then
                local t, pl, mo = EFX.decode(cur, idx)
                r.root.Visible = true
                r.n1.Text = t.n
                r.n2.Text = pl.n .. " · " .. mo[1] .. " · " .. t.d
                r.grad.Color = cseq(pl)
                local on = (idx == sel)
                r.root.BackgroundColor3 = on and T.accent or T.card
                r.root.BackgroundTransparency = on and 0.5 or 0.2
            else
                r.root.Visible = false
            end
        end
        pgLbl.Text = pageN .. " / " .. pages .. "  ·  " .. #matches .. " resultados"
    end

    for _, c in ipairs(EFX.cats) do
        local b = mk("TextButton", {
            Parent = sc, AutoButtonColor = false, Text = c.n, Font = Enum.Font.GothamBold, TextSize = 12,
            Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.card2, BorderSizePixel = 0,
            TextColor3 = T.sub,
        })
        corner(b, 8)
        pad(b, 12, 0, 12, 0)
        chips[c.id] = b
        b.MouseButton1Click:Connect(function()
            cur = c
            pageN = 1
            query = ""
            box.Text = ""
            refreshInfo()
            refreshList(true)
        end)
    end

    abtn("Desligar", function()
        FX.apply(cur, 0)
        refreshInfo()
        refreshList()
    end)
    abtn("Aleatório", function()
        if #matches == 0 then return end
        FX.apply(cur, matches[math.random(#matches)])
        refreshInfo()
        refreshList(true)
    end)
    abtn("Testar", function()
        local idx = ef.sel[cur.id] or 0
        if idx > 0 then FX.preview(cur, idx) else HUD.notify("Escolha uma variação primeiro", "bad") end
    end)

    box:GetPropertyChangedSignal("Text"):Connect(function()
        query = box.Text
        pageN = 1
        refreshList()
    end)
    onTheme(function()
        refreshInfo()
        refreshList()
    end)
    refreshInfo()
    refreshList(true)
end

local function buildHUD(p)
    local h = CFG.hud
    Section(p, "INTERFACE")
    Toggle(p, "Barra de informações", "FPS, ping e hora", function() return h.info end, function(v)
        h.info = v
        HUD.info.Visible = v
        saveConfig()
    end)
    Toggle(p, "Player de música", "Cartão no canto esquerdo", function() return h.music end, function(v)
        h.music = v
        Music.card.Visible = v
        if not v then Music.pop.Visible = false end
        saveConfig()
    end)
    Slider(p, "Volume da música", 0, 1, 0.05, function() return h.vol end, function(v)
        h.vol = v
        Music.sound.Volume = v
        saveConfig()
    end, pct)
end

local function buildCfg(p)
    Section(p, "APARÊNCIA")
    ThemeChips(p)
    Slider(p, "Escala da interface", 0.7, 1.3, 0.05, function() return CFG.scale end, function(v)
        CFG.scale = v
        applyScale()
        saveConfig()
    end, mult)
    Section(p, "DADOS")
    Button(p, "Salvar configurações", function()
        saveConfig()
        HUD.notify(FS and "Configurações salvas" or "Este executor não tem writefile", FS and "good" or "bad")
    end)
    Button(p, "Descarregar Nexus Universal", function() Unload() end, "bad")
    local info2 = lbl(p, (IS_TOUCH and "Toque na pílula do topo para abrir o menu" or "RightShift abre e fecha o menu"), 10, T.sub, Enum.Font.Gotham, Enum.TextXAlignment.Center)
    info2.Size = UDim2.new(1, 0, 0, 16)
end

--------------------------------------------------------------------- v4: paginas novas
local function dec1(v) return string.format("%.1f", v) end
local function dec2(v) return string.format("%.2f", v) end
local function secs(v) return string.format("%.1fs", v) end
local function studs(v) return num0(v) .. " st" end

local function TG(p, name, desc, tbl, key, after)
    Toggle(p, name, desc, function() return tbl[key] end, function(v)
        tbl[key] = v
        if after then after(v) end
        saveConfig()
    end)
end

local function SL(p, name, min, max, step, tbl, key, fmt, after)
    Slider(p, name, min, max, step, function() return tbl[key] end, function(v)
        tbl[key] = v
        if after then after(v) end
        saveConfig()
    end, fmt)
end

local function Duo(page, label, a, aCb, b, bCb)
    local row = Row(page, 40)
    local l = lbl(row, label, 12, T.text, Enum.Font.GothamBold)
    l.Position = UDim2.fromOffset(12, 0)
    l.Size = UDim2.new(1, -160, 1, 0)
    local function mkb(txt, x, cb, accent)
        local btn = mk("TextButton", {
            Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0),
            Size = UDim2.fromOffset(64, 26), Text = txt, Font = Enum.Font.GothamBold, TextSize = 11,
            TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, AutoButtonColor = false, BackgroundColor3 = T.card2,
        })
        corner(btn, 7)
        if accent then bindAccent(btn, "BackgroundColor3") end
        btn.MouseButton1Click:Connect(cb)
        return btn
    end
    mkb(a, -80, aCb, false)
    mkb(b, -10, bCb, true)
    return row, l
end

local function Keybind(page, label, id)
    local row = Row(page, 40)
    local l = lbl(row, label, 13, T.text, Enum.Font.GothamBold)
    l.Position = UDim2.fromOffset(12, 0)
    l.Size = UDim2.new(1, -140, 1, 0)
    local btn = mk("TextButton", {
        Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(110, 26), BackgroundColor3 = T.card2, TextColor3 = T.text, Font = Enum.Font.GothamBold,
        TextSize = 11, AutoButtonColor = false, BorderSizePixel = 0, Text = "",
    })
    corner(btn, 8)
    local function paint()
        local k = CFG.keys[id]
        btn.Text = (k == nil or k == "") and "nenhuma" or k
    end
    paint()
    btn.MouseButton1Click:Connect(function()
        btn.Text = "pressione..."
        Xtra.capture = function(code)
            Xtra.capture = nil
            if code == Enum.KeyCode.Escape then
                paint()
                return
            end
            if code == Enum.KeyCode.Backspace then
                CFG.keys[id] = ""
            else
                CFG.keys[id] = code.Name
            end
            paint()
            saveConfig()
        end
    end)
end

---------------------------------------------------------------- corpo
local function buildBody(p)
    local b = CFG.body
    Section(p, "MOVIMENTO EXTRA")
    TG(p, "Correr (Sprint)", "PC: segure Shift. Celular: corre enquanto anda", b, "sprint")
    SL(p, "Multiplicador do sprint", 1.1, 4, 0.1, b, "sprintMul", mult)
    TG(p, "Bunny hop", "Pula sozinho ao tocar o chão com o pulo apertado", b, "bhop")
    TG(p, "Andar sozinho", "Anda para frente quando você solta o analógico", b, "autoWalk")
    TG(p, "Altura do quadril", "Levanta ou abaixa o personagem do chão", b, "hipOn")
    SL(p, "Altura (HipHeight)", 0, 30, 0.5, b, "hip", dec1)
    TG(p, "Sem ragdoll / queda", "Desativa os estados Ragdoll e FallingDown", b, "noRagdoll")

    Section(p, "VOO")
    TG(p, "Noclip automático ao voar", "Atravessa paredes enquanto voa", b, "flyNoclip")
    SL(p, "Turbo do voo (Shift)", 1, 6, 0.1, b, "flyBoost", mult)
    SL(p, "Suavização do voo", 0, 30, 1, b, "flySmooth", num0)

    Section(p, "DASH")
    SL(p, "Força do dash", 20, 250, 5, b, "dashPower", num0)
    SL(p, "Recarga do dash", 0.1, 5, 0.1, b, "dashCd", secs)
    Button(p, "Dash agora", function() Xtra.dash() end, "accent")

    Section(p, "VISUAL DO PERSONAGEM")
    TG(p, "Contorno brilhante", "Highlight na cor do tema", b, "outline")
    SL(p, "Preenchimento do contorno", 0, 1, 0.05, b, "outlineFill", pct)
    TG(p, "Aura de partículas", nil, b, "aura")
    SL(p, "Quantidade da aura", 5, 100, 1, b, "auraRate", num0)
    TG(p, "Luz no corpo", "PointLight que acompanha você", b, "light")
    SL(p, "Brilho da luz", 0.5, 8, 0.5, b, "lightBright", dec1)
    SL(p, "Alcance da luz", 6, 60, 1, b, "lightRange", studs)
    TG(p, "Rastro", "Trail atrás do personagem", b, "trail")
    TG(p, "Esconder meu personagem", "Só na sua tela", b, "hideSelf")

    Section(p, "TELEPORTE AUTOMÁTICO")
    TG(p, "Click-TP", "PC: Ctrl + clique. Celular: toque no mundo", b, "clickTp")
    TG(p, "Voltar onde morri", "Ao renascer, teleporta para o local da morte", b, "deathTp")
end

---------------------------------------------------------------- mundo
local function buildWorld(p)
    local e, s, c, h = CFG.env, CFG.screen, CFG.cam2, CFG.hud
    Section(p, "AMBIENTE (SÓ NO SEU CLIENTE)")
    TG(p, "Brilho da luz", nil, e, "brightOn")
    SL(p, "Intensidade", 0, 10, 0.1, e, "bright", dec1)
    TG(p, "Hora do dia fixa", nil, e, "clockOn")
    SL(p, "Hora", 0, 24, 0.1, e, "clock", dec1)
    TG(p, "Ciclo de dia e noite", "Faz a hora andar sozinha", e, "dayCycle")
    SL(p, "Velocidade do ciclo", 0.1, 20, 0.1, e, "daySpeed", mult)
    TG(p, "Exposição", nil, e, "expOn")
    SL(p, "Valor da exposição", -3, 3, 0.1, e, "exposure", dec1)
    TG(p, "Clarear ambiente", "Mistura a luz ambiente com branco", e, "ambOn")
    SL(p, "Quanto clarear", 0, 1, 0.05, e, "amb", pct)
    TG(p, "Desligar sombras", nil, e, "shadowsOff")
    SL(p, "Desfoque (Blur)", 0, 40, 1, e, "blur", num0)
    SL(p, "Profundidade de campo", 0, 1, 0.05, e, "dof", pct)
    SL(p, "Raios de sol", 0, 1, 0.05, e, "rays", pct)

    Section(p, "TELA")
    TG(p, "Vinheta", "Escurece as bordas da tela", s, "vignette", function() Xtra.screenApply() end)
    SL(p, "Força da vinheta", 0.1, 1, 0.05, s, "vignetteAmt", pct, function() Xtra.screenApply() end)
    TG(p, "Barras de cinema", nil, s, "bars", function() Xtra.screenApply() end)
    TG(p, "Limitar FPS", "Precisa de setfpscap no executor", s, "capOn", function() Xtra.fpsApply() end)
    SL(p, "Limite de FPS", 20, 360, 5, s, "cap", num0, function() Xtra.fpsApply() end)
    TG(p, "Modo performance", "Baixa qualidade gráfica e remove decoração do terreno", s, "perf")

    Section(p, "CÂMERA EXTRA")
    TG(p, "Zoom mínimo", "Impede de chegar perto demais", c, "zoomOn")
    SL(p, "Distância mínima", 0.5, 30, 0.5, c, "zoomMin", dec1)
    TG(p, "Deslocar câmera", "Move a câmera em relação ao personagem", c, "offOn")
    SL(p, "Deslocamento X", -15, 15, 0.5, c, "offX", dec1)
    SL(p, "Deslocamento Y", -15, 15, 0.5, c, "offY", dec1)
    SL(p, "Deslocamento Z", -15, 15, 0.5, c, "offZ", dec1)

    Section(p, "INFORMAÇÕES NA TELA")
    TG(p, "Mostrar posição", nil, h, "pos", function() Xtra.hudApply() end)
    TG(p, "Mostrar velocidade", nil, h, "speed", function() Xtra.hudApply() end)
    TG(p, "Mostrar memória", nil, h, "mem", function() Xtra.hudApply() end)
end

---------------------------------------------------------------- teleporte, rota, jogadores, servidor
local function buildTp(p)
    local t, r = CFG.tp, CFG.route
    Section(p, "TELEPORTE RÁPIDO")
    Button(p, "Ir para frente", function() Xtra.tpForward() end, "accent")
    Button(p, "Ir para cima", function() Xtra.tpUp() end)
    Button(p, "Descer ao chão", function() Xtra.tpGround() end)
    Button(p, "Ir ao spawn", function() Xtra.tpSpawn() end)
    Button(p, "Ir ao local da última morte", function() Xtra.tpDeath() end)
    Button(p, "Ponto aleatório por perto", function() Xtra.tpRandom() end)
    SL(p, "Distância à frente", 5, 300, 5, t, "fwd", studs)
    SL(p, "Altura para cima", 5, 300, 5, t, "up", studs)
    SL(p, "Raio do ponto aleatório", 20, 500, 10, t, "rand", studs)
    TG(p, "Teleporte suave", "Desliza até o destino em vez de saltar", t, "smooth")
    SL(p, "Duração do deslize", 0.1, 3, 0.1, t, "time", secs)

    Section(p, "CHECKPOINTS (SALVOS POR JOGO)")
    for i = 1, 3 do
        local row, l
        local function refresh()
            local cf = Tools.cps[i]
            l.Text = cf and string.format("Checkpoint %d  (%.0f, %.0f, %.0f)", i, cf.X, cf.Y, cf.Z) or ("Checkpoint " .. i .. "  (vazio)")
        end
        row, l = Duo(p, "", "Salvar", function()
            Xtra.cpSet(i)
            refresh()
        end, "Ir", function() Xtra.cpGo(i) end)
        refresh()
    end

    Section(p, "ROTA ENTRE OS WAYPOINTS")
    local info = lbl(p, "", 11, T.sub, Enum.Font.Gotham)
    info.Size = UDim2.new(1, 0, 0, 16)
    local function refreshInfo()
        info.Text = "Pontos na rota: " .. #Tools.waypoints .. "  (salvos por jogo)"
    end
    refreshInfo()
    Tools.listeners[#Tools.listeners + 1] = refreshInfo
    Button(p, "Adicionar ponto na minha posição", function() Tools.saveWaypoint("") end)
    Button(p, "Iniciar rota", function() Xtra.routeStart() end, "accent")
    Button(p, "Pausar / continuar", function() Xtra.routePause() end)
    Button(p, "Parar rota", function() Xtra.routeStop() end)
    Button(p, "Inverter ordem dos pontos", function() Xtra.routeReverse() end)
    Button(p, "Apagar todos os pontos", function() Xtra.routeClear() end, "bad")
    TG(p, "Repetir em loop", nil, r, "loop", function() Xtra.routeRender() end)
    TG(p, "Ida e volta", nil, r, "pingPong")
    TG(p, "Atravessar paredes na rota", nil, r, "noclip")
    TG(p, "Mostrar rota no mundo", "Bolinhas numeradas e linhas entre os pontos", r, "show", function() Xtra.routeRender() end)
    TG(p, "Pilar no ponto atual", "Feixe de luz no destino durante a rota", r, "pillar", function() Xtra.routeMark() end)
    SL(p, "Velocidade da rota", 5, 300, 5, r, "speed", function(v) return num0(v) .. " st/s" end)
    SL(p, "Espera em cada ponto", 0, 5, 0.1, r, "wait", secs)

    local rbox = mk("TextBox", {
        Parent = Row(p, 40), BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0),
        Text = "", PlaceholderText = "JSON da rota (cole aqui para importar)...", PlaceholderColor3 = T.sub, TextColor3 = T.text,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
    })
    Button(p, "Copiar rota (JSON)", function() rbox.Text = Xtra.routeExport() end)
    Button(p, "Importar rota do texto", function()
        if rbox.Text ~= "" then Xtra.routeImport(rbox.Text) end
    end)

    Section(p, "JOGADORES")
    local holder = mk("Frame", { Parent = p, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    vlist(holder, 4)
    local function renderPlayers()
        for _, ch in ipairs(holder:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                Duo(holder, plr.DisplayName, "Olhar", function() Xtra.spectate(plr) end, "Ir até", function() Tools.tpToPlayer(plr) end)
            end
        end
    end
    renderPlayers()
    Button(p, "Atualizar lista", renderPlayers)
    Button(p, "Parar de observar", function() Xtra.spectate(nil) end)

    Section(p, "SERVIDOR")
    Button(p, "Trocar para servidor vazio", function() Xtra.hop(true) end, "accent")
    Button(p, "Trocar para servidor cheio", function() Xtra.hop(false) end)
    Button(p, "Copiar JobId", function()
        if clipFn then
            clipFn(tostring(game.JobId))
            HUD.notify("JobId copiado", "good")
        end
    end)
    Button(p, "Copiar PlaceId", function()
        if clipFn then
            clipFn(tostring(game.PlaceId))
            HUD.notify("PlaceId copiado", "good")
        end
    end)
    TG(p, "Reentrar ao ser kickado", "Volta ao jogo sozinho se aparecer erro de desconexão", CFG.util, "autoRejoin")
end

---------------------------------------------------------------- atalhos
local function buildKeys(p)
    Section(p, "TECLADO")
    TG(p, "Ativar atalhos", "O atalho do menu funciona mesmo com isto desligado", CFG.keys, "on")
    local note = lbl(p, "Clique na tecla, aperte a nova. Backspace limpa. Esc cancela.", 10, T.sub, Enum.Font.Gotham)
    note.Size = UDim2.new(1, 0, 0, 16)
    for _, a in ipairs(Xtra.actionList) do
        Keybind(p, a[2], a[1])
    end
end

---------------------------------------------------------------- perfis
local function buildProf(p)
    Section(p, "PERFIS (3 SLOTS)")
    for i = 1, 3 do
        local row, l
        local function refresh()
            local s = CFG.profiles["s" .. i]
            l.Text = "Perfil " .. i .. ((s and s ~= "") and "  (salvo)" or "  (vazio)")
        end
        row, l = Duo(p, "", "Salvar", function()
            Xtra.profileSave(i)
            refresh()
        end, "Carregar", function() Xtra.profileLoad(i) end)
        refresh()
    end

    Section(p, "EXPORTAR / IMPORTAR")
    Button(p, "Copiar configuração (clipboard)", function() Xtra.exportClip() end, "accent")
    Button(p, "Salvar em arquivo", function() Xtra.exportFile() end)
    Button(p, "Carregar do arquivo", function() Xtra.importFile() end)
    local box = mk("TextBox", {
        Parent = Row(p, 40), BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0),
        Text = "", PlaceholderText = "Cole aqui a configuração exportada...", PlaceholderColor3 = T.sub, TextColor3 = T.text,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
    })
    Button(p, "Importar do texto colado", function()
        if box.Text ~= "" then Xtra.applyJson(box.Text, "Configuração importada") end
    end)

    Section(p, "RESTAURAR")
    Button(p, "Restaurar padrões", function() Xtra.resetAll() end, "bad")
end

---------------------------------------------------------------- reconstruir janela (apos carregar perfil)
function Menu.rebuild()
    local vis = Menu.win and Menu.win.Visible
    local pos = Menu.win and Menu.win.Position
    Menu.startTab = Menu.cur
    if Menu.win then pcall(function() Menu.win:Destroy() end) end
    for i = #toggleReg, 1, -1 do toggleReg[i] = nil end
    for i = #Tools.listeners, 1, -1 do Tools.listeners[i] = nil end
    Menu.build()
    if pos and Menu.win then Menu.win.Position = pos end
    Menu.show(vis ~= false)
end

--------------------------------------------------------------------- v4.1: aimbot, anti-fling, comandos
Xtra.sv = {}

local function isCharPart(d)
    local m = d:FindFirstAncestorOfClass("Model")
    return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
end

local function isNX(d)
    return d:FindFirstAncestor("NXRoute") ~= nil or d.Name:sub(1, 2) == "NX"
end

local function nearestPlayer()
    local _, _, hrp = chr()
    if not hrp then return nil end
    local best, bd
    for _, p in ipairs(Players:GetPlayers()) do
        local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if r then
            local d = (r.Position - hrp.Position).Magnitude
            if not bd or d < bd then best, bd = p, d end
        end
    end
    return best
end

local function say(msg, kind) HUD.notify(msg, kind) end

local function toClip(text, label)
    if clipFn then
        clipFn(text)
        say(label .. " copiado", "good")
    else
        say("Executor sem clipboard", "bad")
    end
end

---------------------------------------------------------------- aimbot e ferramentas de combate
local function aimCenter()
    if IS_TOUCH then
        local cam = Workspace.CurrentCamera
        local vs = cam and cam.ViewportSize or Vector2.new(0, 0)
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    return UIS:GetMouseLocation()
end

local function aimValid(part)
    if not part or not part.Parent then return false end
    local hum = part.Parent:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function isEnemy(plr)
    if plr == LP then return false end
    if CFG.aim.team and plr.Team ~= nil and plr.Team == LP.Team then return false end
    return true
end

function Xtra.aimPick()
    local a = CFG.aim
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local center = aimCenter()
    local origin = cam.CFrame.Position
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { LP.Character }
    local names = a.head and { "Head", "HumanoidRootPart" } or { "HumanoidRootPart", "Head" }
    local best, bestScore
    for _, plr in ipairs(Players:GetPlayers()) do
        local ch = plr.Character
        if ch and isEnemy(plr) then
            local hum = ch:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                for _, nm in ipairs(names) do
                    local part = ch:FindFirstChild(nm)
                    if part then
                        local pos = part.Position
                        local dist = (pos - origin).Magnitude
                        local sp, onScreen = cam:WorldToViewportPoint(pos)
                        local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if dist <= a.dist and onScreen and d <= a.fov then
                            local visible = true
                            if a.wall then
                                local hit = Workspace:Raycast(origin, pos - origin, rp)
                                visible = hit == nil or hit.Instance:IsDescendantOf(ch)
                            end
                            if visible then
                                local score = d
                                if a.mode == 2 then score = dist elseif a.mode == 3 then score = hum.Health end
                                if not bestScore or score < bestScore then best, bestScore = part, score end
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

function Xtra.aimApply()
    local a = CFG.aim
    if not a.on or CFG.cam.freecam then
        Xtra.aimLock = nil
        return
    end
    local active = IS_TOUCH or not a.hold or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    if not active then
        Xtra.aimLock = nil
        return
    end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local part
    if a.sticky and aimValid(Xtra.aimLock) then
        part = Xtra.aimLock
    else
        part = Xtra.aimPick()
        Xtra.aimLock = part
    end
    if part then
        local pos = part.Position
        if a.predict > 0 then
            local k = a.predict
            if a.predictDist then k = k * ((pos - cam.CFrame.Position).Magnitude / 150) end
            pos = pos + part.AssemblyLinearVelocity * k
        end
        cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, pos), clamp(a.smooth, 0.02, 1))
    end
end

function Xtra.triggerStep()
    local a = CFG.aim
    if not a.trigger then
        Xtra.trigSince = nil
        return
    end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local c = aimCenter()
    local ray = cam:ViewportPointToRay(c.X, c.Y)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { LP.Character }
    local hit = Workspace:Raycast(ray.Origin, ray.Direction * a.dist, rp)
    local target = false
    if hit then
        local ch = hit.Instance:FindFirstAncestorOfClass("Model")
        local plr = ch and Players:GetPlayerFromCharacter(ch)
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        target = plr ~= nil and isEnemy(plr) and hum ~= nil and hum.Health > 0
    end
    if not target then
        Xtra.trigSince = nil
        return
    end
    local now = os.clock()
    Xtra.trigSince = Xtra.trigSince or now
    if now - Xtra.trigSince >= a.trigDelay and now - (Xtra.trigLast or 0) >= 1 / math.max(1, CFG.misc.clickRate) then
        Xtra.trigLast = now
        local ch = LP.Character
        local tool = ch and ch:FindFirstChildOfClass("Tool")
        if tool then
            pcall(function() tool:Activate() end)
        elseif mouse1click then
            pcall(mouse1click)
        else
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton1(Vector2.new(0, 0))
            end)
        end
    end
end

function Xtra.targetInfoStep()
    local lb = Xtra.tinfo
    if not lb then return end
    local part
    if CFG.aim.targetInfo then
        part = aimValid(Xtra.aimLock) and Xtra.aimLock or Xtra.aimPick()
    end
    if part then
        local plr = Players:GetPlayerFromCharacter(part.Parent)
        local hum = part.Parent:FindFirstChildOfClass("Humanoid")
        local _, _, hrp = chr()
        local d = hrp and (part.Position - hrp.Position).Magnitude or 0
        lb.Text = string.format("%s  |  vida %.0f/%.0f  |  %.0f st", plr and plr.DisplayName or part.Parent.Name, hum.Health, hum.MaxHealth, d)
        lb.Visible = true
    else
        lb.Visible = false
    end
end

function Xtra.radarStep()
    local r = Xtra.radar
    if not r then return end
    local a = CFG.aim
    r.frame.Visible = a.radar
    if not a.radar then return end
    local cam = Workspace.CurrentCamera
    local _, _, hrp = chr()
    if not cam or not hrp then return end
    local used = 0
    for _, plr in ipairs(Players:GetPlayers()) do
        local rr = plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        local hum = rr and plr.Character:FindFirstChildOfClass("Humanoid")
        if rr and hum and hum.Health > 0 then
            local rel = cam.CFrame:VectorToObjectSpace(rr.Position - hrp.Position)
            local x, y = rel.X / a.radarRange, rel.Z / a.radarRange
            local mag = math.sqrt(x * x + y * y)
            if mag > 1 then x, y = x / mag, y / mag end
            used = used + 1
            local dot = r.dots[used]
            if not dot then
                dot = mk("Frame", { Parent = r.frame, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(7, 7), BorderSizePixel = 0 })
                corner(dot, 4)
                r.dots[used] = dot
            end
            dot.Visible = true
            dot.Position = UDim2.new(0.5, x * 71, 0.5, y * 71)
            dot.BackgroundColor3 = isEnemy(plr) and Color3.fromRGB(255, 70, 70) or Color3.fromRGB(80, 160, 255)
        end
    end
    for i = used + 1, #r.dots do r.dots[i].Visible = false end
end

function Xtra.alertStep(dt)
    local a = CFG.aim
    if not a.alert then return end
    Xtra.alertAcc = (Xtra.alertAcc or 0) + (dt or 0)
    if Xtra.alertAcc < 0.25 then return end
    Xtra.alertAcc = 0
    local _, _, hrp = chr()
    if not hrp then return end
    Xtra.near = Xtra.near or {}
    for _, plr in ipairs(Players:GetPlayers()) do
        local rr = plr ~= LP and isEnemy(plr) and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if rr then
            local d = (rr.Position - hrp.Position).Magnitude
            local inside = d <= a.alertDist
            if inside and not Xtra.near[plr] then
                HUD.notify(string.format("%s perto: %.0f studs", plr.DisplayName, d), "warn")
            end
            Xtra.near[plr] = inside
        end
    end
end

function Xtra.zoomStep(cam)
    local a = CFG.aim
    local held = false
    if a.zoomOn and not IS_TOUCH then
        local ok, kc = pcall(function() return Enum.KeyCode[CFG.keys.zoom] end)
        held = ok and kc ~= nil and UIS:IsKeyDown(kc) and not UIS:GetFocusedTextBox()
    end
    if held then
        if not Xtra.zoomed2 then
            Xtra.zoomed2 = true
            Xtra.preZoom = cam.FieldOfView
        end
        cam.FieldOfView = a.zoomFov
    elseif Xtra.zoomed2 then
        Xtra.zoomed2 = false
        cam.FieldOfView = Xtra.preZoom or 70
    end
end

function Xtra.aimStep(dt)
    local a = CFG.aim
    local ring = Xtra.aimRing
    if ring then
        ring.Visible = a.on and a.showFov
        if ring.Visible then
            local c = aimCenter()
            ring.Size = UDim2.fromOffset(a.fov * 2, a.fov * 2)
            ring.Position = UDim2.fromOffset(c.X, c.Y)
        end
    end
    Xtra.aimApply()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    Xtra.triggerStep()
    Xtra.targetInfoStep()
    Xtra.radarStep()
    Xtra.alertStep(dt)
    Xtra.zoomStep(cam)
end

function Xtra.aimInit()
    local ring = mk("Frame", {
        Name = "NXAimRing", Parent = gOverlay, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
        Size = UDim2.fromOffset(280, 280), Visible = false,
    })
    corner(ring, 999)
    local st = mk("UIStroke", { Parent = ring, Thickness = 1.5, Color = T.accent, Transparency = 0.2 })
    bindAccent(st, "Color")
    Xtra.aimRing = ring

    local tinfo = mk("TextLabel", {
        Name = "NXTargetInfo", Parent = gHud, BackgroundColor3 = T.bg, BackgroundTransparency = 0.25, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, IS_TOUCH and 62 or 44),
        AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0), Text = "", Font = Enum.Font.GothamBold,
        TextSize = 12, TextColor3 = T.text, Visible = false,
    })
    corner(tinfo, 8)
    pad(tinfo, 10, 5, 10, 5)
    Xtra.tinfo = tinfo

    local radar = mk("Frame", {
        Name = "NXRadar", Parent = gHud, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(150, 150), BackgroundColor3 = T.bg, BackgroundTransparency = 0.35, BorderSizePixel = 0, Visible = false,
    })
    corner(radar, 999)
    mk("UIStroke", { Parent = radar, Thickness = 1, Color = T.accent, Transparency = 0.4 })
    local me = mk("Frame", {
        Parent = radar, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    })
    corner(me, 3)
    Xtra.radar = { frame = radar, dots = {} }

    pcall(function() RunService:UnbindFromRenderStep("NXAimbot") end)
    RunService:BindToRenderStep("NXAimbot", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if alive then try(Xtra.aimStep, dt) end
    end)
end

onClean(function()
    pcall(function() RunService:UnbindFromRenderStep("NXAimbot") end)
    killObj(Xtra.aimRing)
    killObj(Xtra.tinfo)
    if Xtra.radar then killObj(Xtra.radar.frame) end
    local cam = Workspace.CurrentCamera
    if cam and Xtra.zoomed2 then cam.FieldOfView = Xtra.preZoom or 70 end
end)

---------------------------------------------------------------- anti-fling
function Xtra.antiFlingStep()
    local m = CFG.misc
    for _, plr in ipairs(Players:GetPlayers()) do
        local ch = plr ~= LP and plr.Character
        if ch then
            for _, d in ipairs(ch:GetChildren()) do
                if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end
            end
        end
    end
    local _, _, hrp = chr()
    if hrp and not CFG.move.fly and not Xtra.route.running and os.clock() - (Xtra.lastDash or 0) > 0.7 then
        local v = hrp.AssemblyLinearVelocity
        if Vector3.new(v.X, 0, v.Z).Magnitude > m.flingMax then
            hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
        end
        if hrp.AssemblyAngularVelocity.Magnitude > 40 then hrp.AssemblyAngularVelocity = Vector3.zero end
    end
end

---------------------------------------------------------------- registro de comandos
local function setEnv(tbl)
    for k, v in pairs(tbl) do CFG.env[k] = v end
    refreshToggles()
    saveConfig()
end

local function eachInstance(classes, fn)
    for _, d in ipairs(Workspace:GetDescendants()) do
        for _, c in ipairs(classes) do
            if d:IsA(c) then
                fn(d)
                break
            end
        end
    end
end

local function coreToggle(id, name, kind)
    return {
        id = id, cat = "Interface", name = "Esconder " .. name, kind = "toggle",
        on = function() pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(kind, false) end) end,
        off = function() pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(kind, true) end) end,
    }
end

local function restoreMap(key, prop)
    local sv = Xtra.sv[key]
    if sv then
        for inst, val in pairs(sv) do
            if inst.Parent then pcall(function() inst[prop] = val end) end
        end
    end
    Xtra.sv[key] = nil
end

Xtra.cmds = {
    -- personagem
    { id = "sit", cat = "Personagem", name = "Sentar", kind = "action", run = function()
        local _, hum = chr()
        if hum then hum.Sit = true end
    end },
    { id = "jump", cat = "Personagem", name = "Pular agora", kind = "action", run = function()
        local _, hum = chr()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end },
    { id = "reset", cat = "Personagem", name = "Resetar personagem", kind = "action", run = function()
        local _, hum = chr()
        if hum then hum.Health = 0 end
    end },
    { id = "unequip", cat = "Personagem", name = "Guardar ferramenta", kind = "action", run = function()
        local _, hum = chr()
        if hum then hum:UnequipTools() end
    end },
    { id = "tpNearest", cat = "Personagem", name = "Ir até o jogador mais próximo", kind = "action", run = function()
        local p = nearestPlayer()
        local r = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if r then Xtra.tp(r.CFrame + Vector3.new(0, 3, 0), "Indo até " .. p.DisplayName) else say("Ninguém por perto", "bad") end
    end },
    { id = "tpRandomPlayer", cat = "Personagem", name = "Ir até um jogador aleatório", kind = "action", run = function()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then list[#list + 1] = p end
        end
        if #list == 0 then say("Nenhum jogador disponível", "bad") return end
        local p = list[math.random(1, #list)]
        Xtra.tp(p.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0), "Indo até " .. p.DisplayName)
    end },
    { id = "noSit", cat = "Personagem", name = "Nunca sentar", desc = "Levanta sozinho de qualquer assento", kind = "toggle",
        step = function(dt)
            local _, hum = chr()
            if hum and hum.Sit then hum.Sit = false end
        end },
    { id = "noStun", cat = "Personagem", name = "Anti-stun", desc = "Mantém PlatformStand desligado", kind = "toggle",
        step = function(dt)
            local _, hum = chr()
            if hum and hum.PlatformStand and not CFG.move.fly then hum.PlatformStand = false end
        end },
    { id = "freeze", cat = "Personagem", name = "Congelar no lugar", desc = "Ancora o personagem", kind = "toggle",
        step = function(dt)
            local _, _, hrp = chr()
            if hrp then hrp.Anchored = true end
        end,
        off = function()
            local _, _, hrp = chr()
            if hrp then hrp.Anchored = false end
        end },
    { id = "platform", cat = "Personagem", name = "Plataforma sob os pés", desc = "Fixa uma plataforma invisível na altura em que você ligou", kind = "toggle",
        step = function(dt)
            local _, _, hrp = chr()
            if not hrp then return end
            local p = Xtra.sv.platform
            if not p or not p.Parent then
                p = mk("Part", {
                    Name = "NXPlatform", Size = Vector3.new(9, 1, 9), Anchored = true, Transparency = 1, CastShadow = false,
                    Parent = Workspace,
                })
                Xtra.sv.platform = p
            end
            Xtra.sv.platY = Xtra.sv.platY or (hrp.Position.Y - 3.5)
            p.CFrame = CFrame.new(hrp.Position.X, Xtra.sv.platY, hrp.Position.Z)
        end,
        off = function()
            killObj(Xtra.sv.platform)
            Xtra.sv.platform = nil
            Xtra.sv.platY = nil
        end },
    { id = "faceCam", cat = "Personagem", name = "Personagem olha para onde a câmera olha", kind = "toggle",
        step = function(dt)
            local _, hum, hrp = chr()
            local cam = Workspace.CurrentCamera
            if hum and hrp and cam then
                hum.AutoRotate = false
                local l = cam.CFrame.LookVector
                hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + Vector3.new(l.X, 0, l.Z))
            end
        end,
        off = function()
            local _, hum = chr()
            if hum then hum.AutoRotate = true end
        end },
    { id = "autoJump", cat = "Personagem", name = "Pulo automático", desc = "Pula obstáculos baixos sozinho", kind = "toggle",
        step = function(dt)
            local _, hum = chr()
            if hum then hum.AutoJumpEnabled = true end
        end },
    { id = "spamJump", cat = "Personagem", name = "Pular sem parar", kind = "toggle",
        step = function(dt)
            local _, hum = chr()
            if hum and hum.FloorMaterial ~= Enum.Material.Air then hum.Jump = true end
        end },
    { id = "autoClick", cat = "Automático", name = "Auto-clique", desc = "Clica sozinho na velocidade definida em Combate", kind = "toggle",
        step = function(dt)
            Xtra.sv.clickAcc = (Xtra.sv.clickAcc or 0) + dt
            local gap = 1 / math.max(1, CFG.misc.clickRate)
            if Xtra.sv.clickAcc >= gap then
                Xtra.sv.clickAcc = 0
                if mouse1click then
                    pcall(mouse1click)
                else
                    pcall(function()
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton1(Vector2.new(0, 0))
                    end)
                end
            end
        end },

    -- mundo e graficos
    { id = "xray", cat = "Mundo", name = "Raio-X", desc = "Deixa paredes e objetos semi-transparentes", kind = "toggle",
        on = function()
            local sv = {}
            Xtra.sv.xray = sv
            eachInstance({ "BasePart" }, function(d)
                if not d:IsA("Terrain") and d.Transparency < 0.7 and not isCharPart(d) and not isNX(d) then
                    sv[d] = d.Transparency
                    d.Transparency = 0.7
                end
            end)
        end,
        off = function() restoreMap("xray", "Transparency") end },
    { id = "noParticles", cat = "Mundo", name = "Sem partículas", desc = "Desliga partículas, rastros e raios do mapa", kind = "toggle",
        on = function()
            local sv = {}
            Xtra.sv.noParticles = sv
            eachInstance({ "ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles" }, function(d)
                if d.Enabled and not isNX(d) then
                    sv[d] = true
                    d.Enabled = false
                end
            end)
        end,
        off = function() restoreMap("noParticles", "Enabled") end },
    { id = "noDecals", cat = "Mundo", name = "Sem decalques e texturas", kind = "toggle",
        on = function()
            local sv = {}
            Xtra.sv.noDecals = sv
            eachInstance({ "Decal", "Texture" }, function(d)
                if d.Transparency < 1 and not isNX(d) then
                    sv[d] = d.Transparency
                    d.Transparency = 1
                end
            end)
        end,
        off = function() restoreMap("noDecals", "Transparency") end },
    { id = "plasticMats", cat = "Mundo", name = "Materiais simples", desc = "Troca tudo por plástico liso (mais fps)", kind = "toggle",
        on = function()
            local sv = {}
            Xtra.sv.plasticMats = sv
            eachInstance({ "BasePart" }, function(d)
                if not d:IsA("Terrain") and d.Material ~= Enum.Material.SmoothPlastic and d.Material ~= Enum.Material.Neon
                    and not isCharPart(d) and not isNX(d) then
                    sv[d] = d.Material
                    d.Material = Enum.Material.SmoothPlastic
                end
            end)
        end,
        off = function() restoreMap("plasticMats", "Material") end },
    { id = "noEffects", cat = "Mundo", name = "Remover efeitos do jogo", desc = "Desliga blur, bloom, cor e raios do próprio jogo", kind = "toggle",
        on = function()
            local sv = {}
            Xtra.sv.noEffects = sv
            for _, d in ipairs(Lighting:GetChildren()) do
                if d:IsA("PostEffect") or d:IsA("SunRaysEffect") or d:IsA("BlurEffect") or d:IsA("DepthOfFieldEffect") or d:IsA("ColorCorrectionEffect") then
                    if d.Enabled and not isNX(d) then
                        sv[d] = true
                        d.Enabled = false
                    end
                end
            end
        end,
        off = function() restoreMap("noEffects", "Enabled") end },
    { id = "noFog", cat = "Mundo", name = "Sem neblina", kind = "toggle",
        on = function()
            local sv = {}
            Xtra.sv.noFog = sv
            for _, d in ipairs(Lighting:GetChildren()) do
                if d:IsA("Atmosphere") then
                    sv[d] = d.Density
                    d.Density = 0
                end
            end
        end,
        step = function(dt) Lighting.FogEnd = 1000000 end,
        off = function() restoreMap("noFog", "Density") end },
    { id = "muteAll", cat = "Mundo", name = "Silenciar o jogo", desc = "Volume geral do Roblox em zero", kind = "toggle",
        on = function()
            pcall(function()
                local u = UserSettings():GetService("UserGameSettings")
                Xtra.sv.vol = u.MasterVolume
                u.MasterVolume = 0
            end)
        end,
        off = function()
            pcall(function()
                if Xtra.sv.vol then UserSettings():GetService("UserGameSettings").MasterVolume = Xtra.sv.vol end
            end)
            Xtra.sv.vol = nil
        end },
    { id = "firstPerson", cat = "Mundo", name = "Forçar primeira pessoa", kind = "toggle",
        on = function() pcall(function() LP.CameraMode = Enum.CameraMode.LockFirstPerson end) end,
        off = function() pcall(function() LP.CameraMode = Enum.CameraMode.Classic end) end },
    { id = "envDay", cat = "Ambiente", name = "Preset: meio-dia", kind = "action", run = function()
        setEnv({ clockOn = true, clock = 13, dayCycle = false, brightOn = true, bright = 2.5, expOn = false, ambOn = true, amb = 0.3 })
    end },
    { id = "envNight", cat = "Ambiente", name = "Preset: noite", kind = "action", run = function()
        setEnv({ clockOn = true, clock = 0, dayCycle = false, brightOn = true, bright = 0.6, expOn = true, exposure = -0.2, ambOn = false })
    end },
    { id = "envSunset", cat = "Ambiente", name = "Preset: pôr do sol", kind = "action", run = function()
        setEnv({ clockOn = true, clock = 18.2, dayCycle = false, brightOn = true, bright = 2, expOn = true, exposure = 0.1 })
    end },
    { id = "envGloom", cat = "Ambiente", name = "Preset: sombrio", kind = "action", run = function()
        setEnv({ clockOn = true, clock = 5.5, dayCycle = false, brightOn = true, bright = 0.8, expOn = true, exposure = -0.6, blur = 3 })
    end },
    { id = "envNeon", cat = "Ambiente", name = "Preset: brilho forte", kind = "action", run = function()
        setEnv({ brightOn = true, bright = 4, expOn = true, exposure = 0.8, ambOn = true, amb = 0.6, rays = 0.4 })
    end },
    { id = "envReset", cat = "Ambiente", name = "Desligar tudo do ambiente", kind = "action", run = function()
        setEnv({ brightOn = false, clockOn = false, dayCycle = false, expOn = false, ambOn = false, shadowsOff = false, blur = 0, dof = 0, rays = 0 })
    end },

    -- interface
    coreToggle("hideChat", "chat", Enum.CoreGuiType.Chat),
    coreToggle("hidePlayerList", "lista de jogadores", Enum.CoreGuiType.PlayerList),
    coreToggle("hideBackpack", "mochila", Enum.CoreGuiType.Backpack),
    coreToggle("hideHealth", "barra de vida", Enum.CoreGuiType.Health),
    coreToggle("hideEmotes", "menu de emotes", Enum.CoreGuiType.EmotesMenu),
    coreToggle("hideAllGui", "toda a interface do Roblox", Enum.CoreGuiType.All),

    -- servidor e informacao
    { id = "joinNotify", cat = "Servidor", name = "Avisar quando alguém entra ou sai", kind = "toggle",
        on = function()
            local list = {}
            Xtra.sv.join = list
            list[1] = Players.PlayerAdded:Connect(function(p) say(p.DisplayName .. " entrou", "good") end)
            list[2] = Players.PlayerRemoving:Connect(function(p) say(p.DisplayName .. " saiu", "warn") end)
        end,
        off = function()
            for _, c in ipairs(Xtra.sv.join or {}) do pcall(function() c:Disconnect() end) end
            Xtra.sv.join = nil
        end },
    { id = "playerCount", cat = "Servidor", name = "Quantos jogadores no servidor", kind = "action", run = function()
        say(#Players:GetPlayers() .. " de " .. Players.MaxPlayers .. " jogadores")
    end },
    { id = "uptime", cat = "Servidor", name = "Tempo do servidor", kind = "action", run = function()
        local s = math.floor(Workspace.DistributedGameTime)
        say(string.format("Servidor aberto há %dh %02dmin", math.floor(s / 3600), math.floor(s % 3600 / 60)))
    end },
    { id = "copyPlayers", cat = "Servidor", name = "Copiar lista de jogadores", kind = "action", run = function()
        local names = {}
        for _, p in ipairs(Players:GetPlayers()) do names[#names + 1] = p.Name .. " (" .. p.DisplayName .. ")" end
        toClip(table.concat(names, "\n"), "Lista")
    end },
    { id = "copyUser", cat = "Servidor", name = "Copiar meu usuário", kind = "action", run = function() toClip(LP.Name, "Usuário") end },
    { id = "copyUserId", cat = "Servidor", name = "Copiar meu UserId", kind = "action", run = function() toClip(tostring(LP.UserId), "UserId") end },
    { id = "copyPos", cat = "Servidor", name = "Copiar minha posição", kind = "action", run = function()
        local _, _, hrp = chr()
        if hrp then
            local p = hrp.Position
            toClip(string.format("%.2f, %.2f, %.2f", p.X, p.Y, p.Z), "Posição")
        end
    end },
    { id = "copyJoin", cat = "Servidor", name = "Copiar código para entrar neste servidor", kind = "action", run = function()
        toClip(string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game.Players.LocalPlayer)',
            game.PlaceId, tostring(game.JobId)), "Código")
    end },
    { id = "leave", cat = "Servidor", name = "Sair do jogo", kind = "action", run = function() game:Shutdown() end },
}

function Xtra.cmdSet(c, v)
    CFG.cmds[c.id] = v and true or false
    local f = v and c.on or c.off
    if f then try(f) end
    saveConfig()
end

function Xtra.cmdStep(dt)
    local m = CFG.misc
    if m.antiFling then Xtra.antiFlingStep() end
    local st = CFG.cmds
    for _, c in ipairs(Xtra.cmds) do
        if c.step and st[c.id] then try(c.step, dt) end
    end
end

function Xtra.cmdsBoot()
    Xtra.aimInit()
    for _, c in ipairs(Xtra.cmds) do
        if c.kind == "toggle" and CFG.cmds[c.id] and c.on then try(c.on) end
    end
end

onClean(function()
    for _, c in ipairs(Xtra.cmds) do
        if c.kind == "toggle" and CFG.cmds[c.id] and c.off then pcall(c.off) end
    end
end)

---------------------------------------------------------------- v4.2: hitbox + catalogo de avatar (so no seu cliente)
-- tudo dentro de do...end: o script principal ja esta perto do limite de 200 variaveis locais
do
    ------------------------------------------------------------ hitbox
    Xtra.hb = { orig = {}, acc = 0 }

    local function hbRestoreOne(part)
        local o = Xtra.hb.orig[part]
        if not o then return end
        Xtra.hb.orig[part] = nil
        pcall(function()
            part.Size = o.Size
            part.Transparency = o.Transparency
            part.CanCollide = o.CanCollide
            part.Massless = o.Massless
        end)
    end

    function Xtra.hbRestore()
        for part in pairs(Xtra.hb.orig) do hbRestoreOne(part) end
    end

    function Xtra.hbStep(dt)
        local h, s = CFG.hb, Xtra.hb
        s.acc = s.acc + (dt or 0)
        if s.acc < 0.1 then return end
        s.acc = 0
        if not h.on then
            if next(s.orig) then Xtra.hbRestore() end
            return
        end
        local mode = math.floor(h.part + 0.5)
        local want = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            local ch = plr ~= LP and plr.Character
            local sameTeam = h.team and plr.Team ~= nil and plr.Team == LP.Team
            if ch and not sameTeam then
                local hum = ch:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    if mode ~= 2 then
                        local hd = ch:FindFirstChild("Head")
                        if hd and hd:IsA("BasePart") then want[hd] = true end
                    end
                    if mode ~= 1 then
                        local rt = ch:FindFirstChild("HumanoidRootPart")
                        if rt and rt:IsA("BasePart") then want[rt] = true end
                    end
                end
            end
        end
        for part in pairs(s.orig) do
            if not want[part] or not part.Parent then hbRestoreOne(part) end
        end
        local size = Vector3.new(h.size, h.size, h.size)
        for part in pairs(want) do
            if not s.orig[part] then
                s.orig[part] = {
                    Size = part.Size, Transparency = part.Transparency,
                    CanCollide = part.CanCollide, Massless = part.Massless,
                }
            end
            part.Size = size
            part.Transparency = h.trans
            part.CanCollide = false
            part.Massless = true
        end
    end

    keep(RunService.Heartbeat:Connect(function(dt)
        if alive then try(Xtra.hbStep, dt) end
    end))
    onClean(function() Xtra.hbRestore() end)

end

---------------------------------------------------------------- paginas: combate e comandos
local function grab(page, fn)
    local before = {}
    for _, c in ipairs(page:GetChildren()) do before[c] = true end
    fn()
    local out = {}
    for _, c in ipairs(page:GetChildren()) do
        if not before[c] and c:IsA("GuiObject") then out[#out + 1] = c end
    end
    return out
end

local function buildAim(p)
    local a, m = CFG.aim, CFG.misc
    Section(p, "AIMBOT")
    TG(p, "Aimbot", "Gira a câmera até o inimigo escolhido", a, "on")
    TG(p, "Mostrar círculo de alcance", nil, a, "showFov")
    TG(p, "Segurar botão direito (PC)", "No celular fica sempre ativo enquanto ligado", a, "hold")
    TG(p, "Travar no alvo", "Mantém o mesmo alvo até ele morrer ou sair", a, "sticky")
    TG(p, "Mirar na cabeça", "Se estiver coberta, mira no tronco", a, "head")
    TG(p, "Ignorar meu time", nil, a, "team")
    TG(p, "Só mirar se estiver visível", "Não mira através de paredes", a, "wall")
    SL(p, "Prioridade do alvo", 1, 3, 1, a, "mode", function(v)
        return ({ "Mais perto da mira", "Mais perto de você", "Menos vida" })[math.floor(v + 0.5)] or ""
    end)
    SL(p, "Tamanho do círculo", 30, 600, 5, a, "fov", function(v) return num0(v) .. " px" end)
    SL(p, "Suavidade", 0.02, 1, 0.01, a, "smooth", dec2)
    SL(p, "Distância máxima", 50, 2000, 25, a, "dist", studs)
    SL(p, "Previsão de movimento", 0, 0.5, 0.01, a, "predict", dec2)
    TG(p, "Previsão cresce com a distância", "Mira mais à frente em alvos distantes", a, "predictDist")

    Section(p, "HITBOX")
    TG(p, "Expandir hitbox", "Aumenta a área de acerto dos inimigos (só no seu cliente)", CFG.hb, "on", function(v)
        if not v then Xtra.hbRestore() end
    end)
    SL(p, "Parte do corpo", 1, 3, 1, CFG.hb, "part", function(v)
        return ({ "Cabeça", "Corpo", "Cabeça + corpo" })[math.floor(v + 0.5)] or ""
    end)
    SL(p, "Tamanho", 2, 30, 1, CFG.hb, "size", studs)
    SL(p, "Transparência", 0, 1, 0.05, CFG.hb, "trans", dec2)
    TG(p, "Ignorar meu time", nil, CFG.hb, "team")

    Section(p, "GATILHO AUTOMÁTICO")
    TG(p, "Gatilho", "Atira sozinho quando a mira passa sobre um inimigo", a, "trigger")
    SL(p, "Atraso antes de atirar", 0, 0.4, 0.01, a, "trigDelay", secs)

    Section(p, "INFORMAÇÃO")
    TG(p, "Dados do alvo", "Nome, vida e distância do inimigo na mira", a, "targetInfo")
    TG(p, "Radar", "Mapa circular com os jogadores ao redor", a, "radar")
    SL(p, "Alcance do radar", 40, 600, 10, a, "radarRange", studs)
    TG(p, "Alerta de inimigo perto", "Avisa quando alguém entra no raio", a, "alert")
    SL(p, "Raio do alerta", 10, 200, 5, a, "alertDist", studs)

    Section(p, "ZOOM")
    TG(p, "Zoom ao segurar tecla (PC)", "Reduz o FOV enquanto a tecla está apertada", a, "zoomOn")
    SL(p, "FOV do zoom", 10, 60, 1, a, "zoomFov", num0)
    Keybind(p, "Tecla do zoom", "zoom")

    Section(p, "DEFESA")
    TG(p, "Anti-fling", "Atravessa os outros jogadores e zera impulsos absurdos", m, "antiFling")
    SL(p, "Limite de velocidade horizontal", 60, 600, 10, m, "flingMax", function(v) return num0(v) .. " st/s" end)

    Section(p, "VELOCIDADE DE CLIQUE")
    SL(p, "Cliques por segundo", 1, 40, 1, m, "clickRate", num0)
    local note = lbl(p, "Vale para gatilho, auto-clique e ferramenta sem parar.", 10, T.sub, Enum.Font.Gotham)
    note.Size = UDim2.new(1, 0, 0, 16)
end

local function buildCmds(p)
    local box
    grab(p, function()
        box = mk("TextBox", {
            Parent = Row(p, 40), BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0),
            Text = "", PlaceholderText = "Buscar comando...", PlaceholderColor3 = T.sub, TextColor3 = T.text,
            Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
        })
    end)
    local entries, groups, order = {}, {}, {}
    for _, c in ipairs(Xtra.cmds) do
        if not groups[c.cat] then
            groups[c.cat] = { header = nil, rows = {} }
            order[#order + 1] = c.cat
        end
    end
    for _, cat in ipairs(order) do
        local g = groups[cat]
        g.header = grab(p, function() Section(p, string.upper(cat)) end)[1]
        for _, c in ipairs(Xtra.cmds) do
            if c.cat == cat then
                local made = grab(p, function()
                    if c.kind == "toggle" then
                        Toggle(p, c.name, c.desc, function() return CFG.cmds[c.id] and true or false end, function(v) Xtra.cmdSet(c, v) end)
                    elseif c.kind == "input" then
                        local row = Row(p, 40)
                        local tb = mk("TextBox", {
                            Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -100, 1, 0),
                            Text = "", PlaceholderText = c.name .. "...", PlaceholderColor3 = T.sub, TextColor3 = T.text,
                            Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
                        })
                        local go = mk("TextButton", {
                            Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(70, 26),
                            Text = "Executar", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
                            AutoButtonColor = false, BackgroundColor3 = T.accent,
                        })
                        corner(go, 7)
                        bindAccent(go, "BackgroundColor3")
                        go.MouseButton1Click:Connect(function() try(c.run, tb.Text) end)
                    else
                        Button(p, c.name, function() try(c.run) end)
                    end
                end)
                for _, row in ipairs(made) do
                    entries[#entries + 1] = { row = row, text = (c.name .. " " .. (c.desc or "")):lower(), group = g }
                    g.rows[#g.rows + 1] = row
                end
            end
        end
    end
    local function filter()
        local q = box.Text:lower()
        local any = {}
        for _, e in ipairs(entries) do
            local ok = q == "" or e.text:find(q, 1, true) ~= nil
            e.row.Visible = ok
            if ok then any[e.group] = true end
        end
        for _, g in pairs(groups) do
            if g.header then g.header.Visible = any[g] == true end
        end
    end
    box:GetPropertyChangedSignal("Text"):Connect(filter)
end

--------------------------------------------------------------------- v4.3: fisica extra
local more = {
    { id = "glide", cat = "Física", name = "Planar", desc = "Segure pulo no ar para cair devagar", kind = "toggle",
        step = function(dt)
            local _, hum, hrp = chr()
            if not hum or not hrp then return end
            local v = hrp.AssemblyLinearVelocity
            if hum.FloorMaterial == Enum.Material.Air and v.Y < -12 and (UIS:IsKeyDown(Enum.KeyCode.Space) or hum.Jump) then
                hrp.AssemblyLinearVelocity = Vector3.new(v.X, -12, v.Z)
            end
        end },
    { id = "wallClimb", cat = "Física", name = "Escalar paredes", desc = "Anda para frente contra uma parede e sobe", kind = "toggle",
        step = function(dt)
            local ch, hum, hrp = chr()
            if not hum or not hrp or hum.MoveDirection.Magnitude < 0.1 then return end
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            rp.FilterDescendantsInstances = { ch }
            if Workspace:Raycast(hrp.Position, hrp.CFrame.LookVector * 3, rp) then
                local v = hrp.AssemblyLinearVelocity
                hrp.AssemblyLinearVelocity = Vector3.new(v.X, 24, v.Z)
            end
        end },
    { id = "quickStop", cat = "Física", name = "Parada instantânea", desc = "Para de escorregar quando solta o analógico", kind = "toggle",
        step = function(dt)
            local _, hum, hrp = chr()
            if hum and hrp and hum.MoveDirection.Magnitude < 0.05 and hum.FloorMaterial ~= Enum.Material.Air then
                local v = hrp.AssemblyLinearVelocity
                hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
            end
        end },
}

for _, c in ipairs(more) do Xtra.cmds[#Xtra.cmds + 1] = c end

--------------------------------------------------------------------- janela
function Menu.drag(handle, target)
    local dragging, startPos, startInput = false, nil, nil
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = i.Position
            startPos = target.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    keep(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startInput
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
end

function Menu.show(v)
    local win = Menu.win
    if not win then return end
    if v == nil then v = not win.Visible end
    if v then
        win.Visible = true
        Menu.scale.Scale = CFG.scale * 0.92
        tw(Menu.scale, 0.18, { Scale = CFG.scale }, Enum.EasingStyle.Back)
    else
        win.Visible = false
        if Menu.ov then
            pcall(function() Menu.ov:Destroy() end)
            Menu.ov = nil
        end
    end
end

function Menu.build()
    local cam = Workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    local w = clamp(vp.X * 0.72, 440, 720)
    local h = clamp(vp.Y * 0.86, 290, 450)

    local win = mk("Frame", {
        Name = "Window", Parent = gMenu, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.54),
        Size = UDim2.fromOffset(w, h), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
        Visible = false, Active = true,
    })
    corner(win, 18)
    bindAccent(stroke(win, T.accent, 1.2, 0.55), "Color")
    mk("UIGradient", {
        Parent = win, Rotation = 90,
        Color = ColorSequence.new(rgb(32, 22, 58), rgb(13, 9, 24)),
    })
    Menu.win = win
    Menu.scale = addScale(win)

    local side = mk("Frame", {
        Parent = win, Position = UDim2.fromOffset(8, 8), Size = UDim2.new(0, 134, 1, -16),
        BackgroundColor3 = T.bg, BackgroundTransparency = 0.3, BorderSizePixel = 0,
    })
    corner(side, 14)
    local logo = mk("Frame", { Parent = side, Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(30, 30), BorderSizePixel = 0 })
    corner(logo, 9)
    bindAccent(logo, "BackgroundColor3")
    mk("TextLabel", {
        Parent = logo, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "N",
        Font = Enum.Font.GothamBlack, TextSize = 17, TextColor3 = Color3.new(1, 1, 1),
    })
    local nm = lbl(side, "Nexus", 15, T.text, Enum.Font.GothamBlack)
    nm.Position = UDim2.fromOffset(48, 9)
    nm.Size = UDim2.new(1, -54, 0, 17)
    local sb = lbl(side, "universal · v4.0", 10, T.sub, Enum.Font.Gotham)
    sb.Position = UDim2.fromOffset(48, 27)
    sb.Size = UDim2.new(1, -54, 0, 12)

    local tabsHolder = mk("ScrollingFrame", {
        Parent = side, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 54),
        Size = UDim2.new(1, -16, 1, -112), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 0,
    })
    vlist(tabsHolder, 4)

    local prof = mk("Frame", {
        Parent = side, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 40),
        BackgroundColor3 = T.card, BackgroundTransparency = 0.3, BorderSizePixel = 0,
    })
    corner(prof, 10)
    local av = mk("ImageLabel", {
        Parent = prof, Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = T.card2, BorderSizePixel = 0, Image = thumb(LP.UserId),
    })
    corner(av, 14)
    local pn = lbl(prof, LP.DisplayName, 11, T.text, Enum.Font.GothamBold)
    pn.Position = UDim2.fromOffset(40, 5)
    pn.Size = UDim2.new(1, -44, 0, 15)
    local pu = lbl(prof, "@" .. LP.Name, 9, T.sub, Enum.Font.Gotham)
    pu.Position = UDim2.fromOffset(40, 21)
    pu.Size = UDim2.new(1, -44, 0, 12)

    local content = mk("Frame", {
        Parent = win, BackgroundTransparency = 1, Position = UDim2.fromOffset(150, 8), Size = UDim2.new(1, -158, 1, -16),
    })
    local head = mk("Frame", { Parent = content, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36) })
    local title = lbl(head, "Efeitos", 17, T.text, Enum.Font.GothamBlack)
    title.Position = UDim2.fromOffset(4, 0)
    title.Size = UDim2.new(1, -44, 1, 0)
    local close = mk("TextButton", {
        Parent = head, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = T.card2, BackgroundTransparency = 0.2, Text = "×", Font = Enum.Font.GothamBold, TextSize = 20,
        TextColor3 = T.text, AutoButtonColor = false, BorderSizePixel = 0,
    })
    corner(close, 10)
    close.MouseButton1Click:Connect(function() Menu.show(false) end)
    local pages = mk("Frame", {
        Parent = content, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 1, -42),
    })
    Menu.drag(head, win)
    Menu.drag(side, win)

    local defs = {
        { id = "fx",    name = "Efeitos",    ico = "F", build = buildFX },
        { id = "move",  name = "Movimento",  ico = "M", build = buildMove },
        { id = "body",  name = "Corpo",      ico = "B", build = buildBody },
        { id = "cam",   name = "Câmera",     ico = "V", build = buildCam },
        { id = "world", name = "Mundo",      ico = "W", build = buildWorld },
        { id = "tp",    name = "Teleporte",  ico = "T", build = buildTp },
        { id = "util",  name = "Utilidades", ico = "U", build = buildUtil },
        { id = "esp",   name = "ESP",        ico = "E", build = buildESP },
        { id = "hud",   name = "HUD",        ico = "H", build = buildHUD },
        { id = "keys",  name = "Atalhos",    ico = "K", build = buildKeys },
        { id = "aim",   name = "Combate",    ico = "A", build = buildAim },
        { id = "cmds",  name = "Comandos",   ico = "+", build = buildCmds },
        { id = "prof",  name = "Perfis",     ico = "P", build = buildProf },
        { id = "cfg",   name = "Config",     ico = "C", build = buildCfg },
    }
    local tabBtns, current = {}, "fx"
    local function selectTab(id)
        current = id
        Menu.cur = id
        for _, d in ipairs(defs) do
            local on = (d.id == id)
            d.page.Visible = on
            local b = tabBtns[d.id]
            tw(b.root, 0.15, { BackgroundTransparency = on and 0.8 or 1 })
            b.ico.BackgroundColor3 = on and T.accent or T.card2
            b.txt.TextColor3 = on and T.text or T.sub
            if on then title.Text = d.name end
        end
    end
    for i, d in ipairs(defs) do
        local b = mk("TextButton", {
            Parent = tabsHolder, AutoButtonColor = false, Text = "", Size = UDim2.new(1, 0, 0, 36),
            BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = i,
        })
        corner(b, 10)
        bindAccent(b, "BackgroundColor3")
        local ico = mk("Frame", { Parent = b, Position = UDim2.fromOffset(6, 7), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = T.card2, BorderSizePixel = 0 })
        corner(ico, 7)
        mk("TextLabel", {
            Parent = ico, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = d.ico,
            Font = Enum.Font.GothamBlack, TextSize = (#d.ico > 1) and 9 or 11, TextColor3 = Color3.new(1, 1, 1),
        })
        local tx = lbl(b, d.name, 12, T.sub, Enum.Font.GothamBold)
        tx.Position = UDim2.fromOffset(36, 0)
        tx.Size = UDim2.new(1, -40, 1, 0)
        d.page = newPage(pages)
        local okb, errb = pcall(d.build, d.page)
        if not okb then G.__NexusLastError = tostring(errb) end
        tabBtns[d.id] = { root = b, ico = ico, txt = tx }
        b.MouseButton1Click:Connect(function() selectTab(d.id) end)
    end
    onTheme(function() selectTab(current) end)
    selectTab(Menu.startTab or "fx")
end

--------------------------------------------------------------------- loop principal
local acc = { esp = 0, music = 0 }
keep(RunService.Heartbeat:Connect(function(dt)
    if not alive then return end
    try(HUD.tick, dt)
    try(FX.step, dt)
    try(Move.step, dt)
    try(CamUtil.step, dt)
    try(Xtra.step, dt)
    acc.esp = acc.esp + dt
    if acc.esp >= 0.06 then
        acc.esp = 0
        try(ESP.step)
    end
    acc.music = acc.music + dt
    if acc.music >= 0.1 then
        acc.music = 0
        try(Music.step)
    end
end))

--------------------------------------------------------------------- descarregar
Unload = function()
    if not alive then return end
    pcall(saveNow)
    pcall(Tools.persist)
    alive = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for i = #cleanups, 1, -1 do pcall(cleanups[i]) end
    G.__NexusVisualsUnload = nil
end
onClean(function()
    ESP.clear()
    FX.destroy()
end)

--------------------------------------------------------------------- boot
HUD.build()
Music.init()
Xtra.init()
Menu.build()
applyScale()
onTheme(function()
    ESP.recolor()
end)
Menu.show(true)
HUD.notify("Nexus Universal v4 · " .. EFX.grand() .. " efeitos + corpo, mundo, rotas e perfis", "good")

G.__NexusVisualsUnload = Unload
