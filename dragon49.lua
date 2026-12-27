--// DRAGON HUB  v1.0  (UI เขียนเอง ไม่ใช้ไลบรารี)
--// หลักการออกแบบ: ใช้สีแดงเฉพาะจุดที่มีความหมาย (เมนูที่เลือก / สวิตช์ที่เปิด / ช่องที่กำลังพิมพ์)
--//   ที่เหลือเป็นโทนดำ-เทาเรียบ ๆ, ฟังก์ชันจัดเป็นกลุ่มในแผงเดียวคั่นด้วยเส้นบาง ๆ แทนการ์ดแยกทีละใบ

local LOGO_URL  = "https://raw.githubusercontent.com/dragon2012y-create/effective-funicular/refs/heads/main/file_00000000a6049211a704ea35deee5948.png"
local LOGO_FILE = "DragonHub_logo_square.png"
local GUI_NAME  = "DragonHubSquare"

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Stats        = game:GetService("Stats")
local LocalPlayer  = Players.LocalPlayer

-- รันซ้ำ = ลบตัวเก่าก่อน
if getgenv and getgenv().DragonSquareUnload then pcall(getgenv().DragonSquareUnload) end
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
pcall(function()
    local old = parentGui:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

----------------------------------------------------------------
-- สี / ฟอนต์ / ตัวช่วยสร้าง UI
----------------------------------------------------------------
local C = {
    bg     = Color3.fromRGB(10, 10, 13),
    side   = Color3.fromRGB(8, 8, 10),
    panel  = Color3.fromRGB(17, 17, 21),
    panel2 = Color3.fromRGB(24, 24, 29),
    line   = Color3.fromRGB(33, 33, 40),
    lineHi = Color3.fromRGB(56, 56, 66),
    red    = Color3.fromRGB(232, 52, 60),
    redDim = Color3.fromRGB(38, 17, 20),
    text   = Color3.fromRGB(236, 236, 242),
    sub    = Color3.fromRGB(150, 150, 162),
    mute   = Color3.fromRGB(96, 96, 108),
    green  = Color3.fromRGB(86, 200, 125),
}
local BOLD, MED = Enum.Font.GothamBold, Enum.Font.GothamMedium
local EASE, DIR = Enum.EasingStyle, Enum.EasingDirection
local LEFT, CENTER, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right

local conns = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(conns, c)
    return c
end

local function new(class, props, kids)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    for _, ch in ipairs(kids or {}) do ch.Parent = o end
    if parent then o.Parent = parent end
    return o
end

local function stroke(color, thick)
    return new("UIStroke", { Color = color, Thickness = thick or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or EASE.Quint, dir or DIR.Out), props)
    tw:Play()
    return tw
end

local function text(parent, txt, x, y, w, h, size, color, font, align)
    return new("TextLabel", {
        Text = txt, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
        BackgroundTransparency = 1, TextColor3 = color or C.text, Font = font or MED,
        TextSize = size or 15, TextXAlignment = align or LEFT, TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = parent,
    })
end

local function rect(parent, x, y, w, h, color, z)
    return new("Frame", {
        Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
        BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z or 1, Parent = parent,
    })
end

-- ปุ่มแบน: เปลี่ยนสีตอนชี้/กด (ไม่มีเด้ง)
local function flatFx(btn, normal, hover, press)
    connect(btn.MouseEnter, function() tween(btn, 0.12, { BackgroundColor3 = hover }) end)
    connect(btn.MouseLeave, function() tween(btn, 0.18, { BackgroundColor3 = normal }) end)
    connect(btn.MouseButton1Down, function() tween(btn, 0.06, { BackgroundColor3 = press }) end)
    connect(btn.MouseButton1Up, function() tween(btn, 0.12, { BackgroundColor3 = hover }) end)
end

-- โหลดรูปจากลิงก์ -> เซฟเป็นไฟล์ -> ใช้ซ้ำ (ต้องมี writefile / getcustomasset)
local function getImage(url, file)
    local ok, asset = pcall(function()
        if not (isfile and isfile(file)) then writefile(file, game:HttpGet(url)) end
        return (getcustomasset or getsynasset)(file)
    end)
    if ok and asset and asset ~= "" then return asset end
    return nil
end

----------------------------------------------------------------
-- ไอคอนเส้นบาง (วาดด้วย Frame เปลี่ยนสีได้)
----------------------------------------------------------------
local function drawIcon(parent, kind, px, x, y, color)
    local ic = { parts = {} }
    local box = new("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(px, px), Parent = parent,
    })
    local k = px / 24
    local th = math.max(1.5, px / 13)
    local function add(f) table.insert(ic.parts, f) return f end
    local function line(cx, cy, len, rot)
        add(new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx * k, cy * k),
            Size = UDim2.fromOffset(len * k, th), Rotation = rot or 0, BackgroundColor3 = color, BorderSizePixel = 0, Parent = box,
        }))
    end
    local function sq(cx, cy, s)
        add(new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx * k, cy * k),
            Size = UDim2.fromOffset(s * k, s * k), BackgroundColor3 = color, BorderSizePixel = 0, Parent = box,
        }))
    end
    if kind == "sliders" then
        line(12, 6, 18); line(12, 12, 18); line(12, 18, 18)
        sq(8, 6, 5); sq(16, 12, 5); sq(10, 18, 5)
    elseif kind == "gear" then
        local ring = new("Frame", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(5 * k, 5 * k), Size = UDim2.fromOffset(14 * k, 14 * k), Parent = box,
        }, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
        local st = stroke(color, th); st.Parent = ring
        local hub = new("Frame", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(9.5 * k, 9.5 * k), Size = UDim2.fromOffset(5 * k, 5 * k), Parent = box,
        }, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
        local st2 = stroke(color, th); st2.Parent = hub
        ic.strokes = { st, st2 }
        for i = 0, 7 do
            local a = math.rad(i * 45)
            add(new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset((12 + 9.3 * math.sin(a)) * k, (12 - 9.3 * math.cos(a)) * k),
                Size = UDim2.fromOffset(3 * k, 4 * k), Rotation = i * 45, BackgroundColor3 = color, BorderSizePixel = 0, Parent = box,
            }))
        end
    end
    function ic.fade(c, t)
        for _, f in ipairs(ic.parts) do tween(f, t or 0.2, { BackgroundColor3 = c }) end
        for _, s in ipairs(ic.strokes or {}) do tween(s, t or 0.2, { Color = c }) end
    end
    return ic
end

----------------------------------------------------------------
-- หน้าต่างหลัก
----------------------------------------------------------------
local W, H = 640, 410
local SBW, HEAD, FOOT = 176, 68, 30

local Gui = new("ScreenGui", {
    Name = GUI_NAME, ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end
Gui.Parent = parentGui

local Win = new("Frame", {
    Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.bg, BorderSizePixel = 0, Visible = false, Parent = Gui,
}, { stroke(C.line, 1) })

-- สเกลพอดีจอ + ซูมนิดๆ ตอนเปิด/ปิด (ไม่ใช้ CanvasGroup ตัวหนังสือจะได้ไม่เบลอ)
local scaleObj = new("UIScale", { Parent = Win })
local userScale, baseScale = 1, 1
local popV = Instance.new("NumberValue")
popV.Value = 1
local function applyScale() scaleObj.Scale = baseScale * popV.Value end
connect(popV.Changed, applyScale)
local function fitScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local s = math.min((vp.X - 20) / W, (vp.Y - 20) / H, 1.3)
    baseScale = math.max(0.4, s * userScale)
    applyScale()
end
fitScale()
if workspace.CurrentCamera then
    connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fitScale)
end

-- แผ่นสีพื้นที่เฟดเข้า/ออก (แทนการเฟดทั้งบาน)
local Cover = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg, BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 100, Visible = false, Parent = Win,
})

-- ลายเซ็นแบรนด์: เส้นแดงสั้น ๆ มุมซ้ายบน
rect(Win, 0, 0, 56, 2, C.red, 5)

----------------------------------------------------------------
-- ลากย้ายแบบไหลลื่น
----------------------------------------------------------------
local locked = false
local function makeDraggable(handle, target, onTap)
    local dragging, moved, startPos, origin, goal = false, false, nil, nil, nil
    connect(handle.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, startPos, origin, goal = true, false, i.Position, target.Position, nil
            local ch
            ch = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if ch then ch:Disconnect() end
                    if not moved and onTap then onTap() end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(i)
        if dragging and not locked
            and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startPos
            if d.Magnitude > 6 then moved = true end
            if moved then
                goal = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
            end
        end
    end)
    connect(RunService.RenderStepped, function(dt)
        if not goal then return end
        local nxt = target.Position:Lerp(goal, 1 - math.exp(-dt * 24))
        if math.abs(nxt.X.Offset - goal.X.Offset) + math.abs(nxt.Y.Offset - goal.Y.Offset) < 0.5 then
            nxt = goal
            if not dragging then goal = nil end
        end
        target.Position = nxt
    end)
end

----------------------------------------------------------------
-- แถบข้าง: แบรนด์ / เมนู / ข้อมูลผู้เล่น
----------------------------------------------------------------
local Side = new("Frame", {
    Size = UDim2.fromOffset(SBW, H), BackgroundColor3 = C.side, BorderSizePixel = 0, Parent = Win,
})
rect(Side, SBW - 1, 0, 1, H, C.line)

local logoImgs = {}
local function makeLogo(parent, size, x, y, borderColor)
    local box = new("Frame", {
        Size = UDim2.fromOffset(size, size), Position = UDim2.fromOffset(x, y),
        BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = parent,
    }, { stroke(borderColor or C.lineHi, 1) })
    text(box, "D", 0, 0, size, size, math.floor(size * 0.55), C.red, BOLD, CENTER)   -- ตัวสำรองถ้าโหลดรูปไม่ได้
    local img = new("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = "", Parent = box,
    })
    table.insert(logoImgs, img)
    return box
end

makeLogo(Side, 38, 16, 15)
new("TextLabel", {
    Text = 'DRAGON <font color="rgb(232,52,60)">HUB</font>', RichText = true,
    Position = UDim2.fromOffset(64, 14), Size = UDim2.fromOffset(106, 22), BackgroundTransparency = 1,
    TextColor3 = C.text, Font = BOLD, TextSize = 17, TextXAlignment = LEFT, Parent = Side,
})
text(Side, "v1.0", 64, 35, 100, 16, 12, C.mute, MED)
rect(Side, 0, HEAD, SBW, 1, C.line)

local TopDrag = new("Frame", { Size = UDim2.fromOffset(W, HEAD), BackgroundTransparency = 1, ZIndex = 2, Parent = Win })
makeDraggable(TopDrag, Win)

text(Side, "เมนู", 18, 84, 100, 16, 12, C.mute, BOLD)

-- ไฮไลต์เมนูที่เลือก (เลื่อนไปมา)
local navPill = new("Frame", {
    Visible = false, Position = UDim2.fromOffset(8, 106), Size = UDim2.fromOffset(SBW - 16, 40),
    BackgroundColor3 = C.redDim, BorderSizePixel = 0, Parent = Side,
})
rect(navPill, 0, 0, 2, 40, C.red)

local pages, navs, currentPage, firstShow = {}, {}, nil, true
local headTitle, headSub   -- ประกาศก่อน ใช้ใน showPage

local function addTab(key, name, kind, y)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, y), Size = UDim2.fromOffset(SBW - 16, 40), ZIndex = 2, Parent = Side,
    })
    local ic = drawIcon(b, kind, 20, 16, 10, C.sub)
    local lb = text(b, name, 46, 0, SBW - 64, 40, 16, C.sub, BOLD)
    connect(b.MouseEnter, function() if currentPage ~= key then tween(lb, 0.12, { TextColor3 = C.text }) end end)
    connect(b.MouseLeave, function() if currentPage ~= key then tween(lb, 0.18, { TextColor3 = C.sub }) end end)
    navs[key] = { btn = b, icon = ic, label = lb, y = y, name = name }
    return b
end

-- ข้อมูลผู้เล่นมุมล่างซ้าย
rect(Side, 0, H - 72, SBW, 1, C.line)
local avatar = new("ImageLabel", {
    Position = UDim2.fromOffset(16, H - 58), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = C.panel2,
    BorderSizePixel = 0, Image = "", Parent = Side,
}, { stroke(C.line, 1) })
task.spawn(function()
    local ok, img = pcall(function()
        return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and img then avatar.Image = img end
end)
text(Side, LocalPlayer.DisplayName, 58, H - 59, SBW - 70, 18, 14, C.text, BOLD)
rect(Side, 58, H - 36, 6, 6, C.green)
text(Side, "ออนไลน์", 70, H - 41, SBW - 82, 16, 12, C.sub, MED)

----------------------------------------------------------------
-- ส่วนหัว (ชื่อหน้า + ปุ่มย่อ/ปิด) และส่วนท้าย (FPS/Ping + ปุ่มลัด)
----------------------------------------------------------------
headTitle = text(Win, "", SBW + 22, 13, 300, 28, 22, C.text, BOLD)
headSub = text(Win, "", SBW + 22, 42, 340, 18, 13, C.sub, MED)
rect(Win, SBW, HEAD, W - SBW, 1, C.line)

local shown = false
local setShown

local function iconBtn(x, hoverColor, draw)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = C.bg, BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, 19), Size = UDim2.fromOffset(30, 30), ZIndex = 3, Parent = Win,
    })
    flatFx(b, C.bg, hoverColor, hoverColor)
    draw(b)
    return b
end
local minBtn = iconBtn(W - 80, C.panel2, function(b)
    rect(b, 9, 14, 12, 2, C.text, 4)
end)
local closeBtn = iconBtn(W - 44, Color3.fromRGB(150, 28, 34), function(b)
    for _, rot in ipairs({ 45, -45 }) do
        new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(15, 15), Size = UDim2.fromOffset(16, 2),
            Rotation = rot, BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 4, Parent = b,
        })
    end
end)

rect(Win, SBW, H - FOOT, W - SBW, 1, C.line)
local stat = text(Win, "FPS --   PING --", SBW + 22, H - FOOT + 1, 240, FOOT - 1, 12, C.mute, MED)
local keyChip = new("Frame", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0, H - FOOT / 2 + 0.5), Size = UDim2.fromOffset(58, 18),
    BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = Win,
}, { stroke(C.line, 1) })
text(keyChip, "RCTRL", 0, 0, 58, 18, 11, C.sub, BOLD, CENTER)
text(Win, "ซ่อน / แสดง", W - 16 - 58 - 8 - 90, H - FOOT + 1, 90, FOOT - 1, 12, C.mute, MED, RIGHT)

----------------------------------------------------------------
-- เนื้อหา: หน้า / กลุ่ม / แถว
----------------------------------------------------------------
local Content = new("Frame", {
    Position = UDim2.fromOffset(SBW, HEAD + 1), Size = UDim2.fromOffset(W - SBW, H - HEAD - 1 - FOOT),
    BackgroundTransparency = 1, ClipsDescendants = true, Parent = Win,
})
local PageCover = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg, BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 50, Visible = false, Parent = Content,
})
local pageToken = 0

local function newPage(key, title, sub)
    local sc = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.lineHi, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = Content,
    }, {
        new("UIListLayout", { Padding = UDim.new(0, 18), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", {
            PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 22),
            PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 18),
        }),
    })
    pages[key] = { scroll = sc, title = title, sub = sub, n = 0 }
    return pages[key]
end

local function showPage(key)
    local changed = (key ~= currentPage)
    currentPage = key
    for k, pg in pairs(pages) do pg.scroll.Visible = (k == key) end
    for k, n in pairs(navs) do
        local sel = (k == key)
        tween(n.label, 0.2, { TextColor3 = sel and C.text or C.sub })
        n.icon.fade(sel and C.red or C.sub, 0.2)
    end
    local n = navs[key]
    if n then
        navPill.Visible = true
        local target = UDim2.fromOffset(8, n.y)
        if firstShow then navPill.Position = target else tween(navPill, 0.35, { Position = target }) end
    end
    headTitle.Text = pages[key].title
    headSub.Text = pages[key].sub
    if changed and not firstShow then
        pageToken = pageToken + 1
        local my = pageToken
        PageCover.Visible = true
        PageCover.BackgroundTransparency = 0
        pages[key].scroll.Position = UDim2.fromOffset(0, 10)
        tween(pages[key].scroll, 0.4, { Position = UDim2.new() })
        tween(PageCover, 0.28, { BackgroundTransparency = 1 }).Completed:Connect(function()
            if my == pageToken then PageCover.Visible = false end
        end)
    end
    firstShow = false
end

-- กลุ่ม = หัวข้อเล็ก + แผงเดียวที่รวมหลายแถว คั่นด้วยเส้นบาง
local function section(page, title)
    page.n = page.n + 1
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = page.n, Parent = page.scroll,
    }, { new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local head = new("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 1, Parent = holder })
    rect(head, 0, 5, 3, 7, C.red)
    text(head, title, 12, 0, 300, 16, 13, C.sub, BOLD)
    local panel = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.panel,
        BorderSizePixel = 0, LayoutOrder = 2, Parent = holder,
    }, { stroke(C.line, 1), new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
    return { panel = panel, count = 0 }
end

local function newRow(sec, h)
    sec.count = sec.count + 1
    local order = sec.count * 2
    if sec.count > 1 then
        new("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.line, BorderSizePixel = 0, LayoutOrder = order - 1, Parent = sec.panel })
    end
    return new("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = order, Parent = sec.panel })
end

local function rowTitle(row, title, desc, rightReserve)
    local width = -(32 + (rightReserve or 0))          -- เว้นที่ด้านขวาไว้ให้ตัวควบคุม
    local lab = new("TextLabel", {
        Text = title, BackgroundTransparency = 1, TextColor3 = C.text, Font = BOLD, TextSize = 16,
        TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
        Position = UDim2.fromOffset(16, desc and 8 or 0),
        Size = desc and UDim2.new(1, width, 0, 22) or UDim2.new(1, width, 1, 0),
    })
    if desc then
        new("TextLabel", {
            Text = desc, Position = UDim2.fromOffset(16, 29), Size = UDim2.new(1, width, 0, 16),
            BackgroundTransparency = 1, TextColor3 = C.sub, Font = MED, TextSize = 13, TextXAlignment = LEFT,
            TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
        })
    end
    return lab
end

-- สวิตช์ (สี่เหลี่ยม เปิด = แดง)
local function addToggle(sec, title, desc, default, cb)
    local row = newRow(sec, desc and 54 or 46)
    local lab = rowTitle(row, title, desc, 64)
    local track = new("TextButton", {
        Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(46, 24), BackgroundColor3 = C.panel2, BorderSizePixel = 0, Parent = row,
    })
    local ts = stroke(C.lineHi, 1)
    ts.Parent = track
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = C.sub, BorderSizePixel = 0, Parent = track,
    })
    local state = false
    local function set(v, silent)
        state = v
        tween(track, 0.2, { BackgroundColor3 = v and C.red or C.panel2 })
        tween(ts, 0.2, { Color = v and C.red or C.lineHi })
        tween(knob, 0.22, {
            Position = v and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
            BackgroundColor3 = v and Color3.new(1, 1, 1) or C.sub,
        })
        if not silent then cb(v) end
    end
    connect(track.Activated, function() set(not state) end)
    if default then set(true, true) cb(true) end
    return set
end

-- ช่องพิมพ์ตัวเลข (ค่าจะใช้ตอนออกจากช่อง ไม่ต้องกด Enter)
local function addNumber(sec, title, desc, default, cb)
    local row = newRow(sec, desc and 54 or 46)
    rowTitle(row, title, desc, 120)
    local current = default
    local box = new("TextBox", {
        Text = tostring(default), PlaceholderText = "ตัวเลข", PlaceholderColor3 = C.mute, ClearTextOnFocus = true,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(100, 30),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, TextColor3 = C.text, Font = BOLD, TextSize = 16, Parent = row,
    })
    local bs = stroke(C.line, 1)
    bs.Parent = box
    connect(box.MouseEnter, function() if not box:IsFocused() then tween(bs, 0.12, { Color = C.lineHi }) end end)
    connect(box.MouseLeave, function() if not box:IsFocused() then tween(bs, 0.18, { Color = C.line }) end end)
    connect(box.Focused, function() tween(bs, 0.12, { Color = C.red }) end)
    connect(box.FocusLost, function()
        tween(bs, 0.18, { Color = C.line })
        local n = tonumber(box.Text)
        if n and n == n and n >= 0 then
            current = math.min(n, 1e5)
            cb(current)
        end
        box.Text = tostring(current)
    end)
    return box
end

-- สไลเดอร์ (ค่ามีผลตอนปล่อยนิ้ว)
local function addSlider(sec, title, min, max, default, fmt, onRelease)
    local row = newRow(sec, 62)
    new("TextLabel", {
        Text = title, Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -110, 0, 24), BackgroundTransparency = 1,
        TextColor3 = C.text, Font = BOLD, TextSize = 16, TextXAlignment = LEFT, Parent = row,
    })
    local chip = new("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 8), Size = UDim2.fromOffset(62, 24),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, Parent = row,
    }, { stroke(C.line, 1) })
    local val = text(chip, fmt(default), 0, 0, 62, 24, 13, C.text, BOLD, CENTER)
    local track = new("Frame", {
        Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 0, 4), BackgroundColor3 = C.line, BorderSizePixel = 0, Parent = row,
    })
    local frac = (default - min) / (max - min)
    local fill = new("Frame", { Size = UDim2.fromScale(frac, 1), BackgroundColor3 = C.red, BorderSizePixel = 0, Parent = track })
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(frac, 0, 0.5, 0), Size = UDim2.fromOffset(10, 18),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = track,
    })
    local hit = new("TextButton", {
        Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 28), Parent = row,
    })
    local dragging, value = false, default
    local function setFromX(x)
        local f = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        value = math.floor((min + f * (max - min)) * 100 + 0.5) / 100
        fill.Size = UDim2.fromScale(f, 1)
        knob.Position = UDim2.new(f, 0, 0.5, 0)
        val.Text = fmt(value)
    end
    connect(hit.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            tween(knob, 0.12, { Size = UDim2.fromOffset(12, 22) })
            setFromX(i.Position.X)
        end
    end)
    connect(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            setFromX(i.Position.X)
        end
    end)
    connect(UIS.InputEnded, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            tween(knob, 0.15, { Size = UDim2.fromOffset(10, 18) })
            onRelease(value)
        end
    end)
end

local function addButton(sec, label, cb, danger)
    local row = newRow(sec, 56)
    local b = new("TextButton", {
        Text = label, AutoButtonColor = false, Font = BOLD, TextSize = 16, TextColor3 = danger and C.red or C.text,
        BackgroundColor3 = C.panel2, BorderSizePixel = 0, Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -32, 0, 36), Parent = row,
    })
    local bs = stroke(C.line, 1)
    bs.Parent = b
    connect(b.MouseEnter, function()
        tween(b, 0.12, { BackgroundColor3 = danger and C.redDim or Color3.fromRGB(30, 30, 36) })
        tween(bs, 0.12, { Color = danger and C.red or C.lineHi })
    end)
    connect(b.MouseLeave, function()
        tween(b, 0.18, { BackgroundColor3 = C.panel2 })
        tween(bs, 0.18, { Color = C.line })
    end)
    connect(b.MouseButton1Down, function() tween(b, 0.06, { BackgroundColor3 = C.redDim }) end)
    connect(b.MouseButton1Up, function() tween(b, 0.12, { BackgroundColor3 = danger and C.redDim or Color3.fromRGB(30, 30, 36) }) end)
    connect(b.Activated, cb)
end

local function addInfo(sec, title, desc, chipText)
    local row = newRow(sec, desc and 54 or 46)
    rowTitle(row, title, desc, 130)
    local chip = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(110, 26),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, Parent = row,
    }, { stroke(C.line, 1) })
    text(chip, chipText, 0, 0, 110, 26, 13, C.sub, BOLD, CENTER)
end

----------------------------------------------------------------
-- ปุ่มโลโก้ลอย (ตอนซ่อน UI) + เปิด/ปิดหน้าต่าง
----------------------------------------------------------------
local Float = new("Frame", {
    Name = "Float", Position = UDim2.new(0, 20, 0.4, 0), Size = UDim2.fromOffset(52, 52),
    BackgroundTransparency = 1, Visible = false, Parent = Gui,
})
makeLogo(Float, 52, 0, 0, C.red)
local floatScale = new("UIScale", { Parent = Float })
local floatHit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = Float })

local showToken = 0
setShown = function(v)
    shown = v
    showToken = showToken + 1
    local my = showToken
    if v then
        Float.Visible = false
        Win.Visible = true
        Cover.Visible = true
        Cover.BackgroundTransparency = 0
        popV.Value = 0.95
        tween(popV, 0.4, { Value = 1 })
        tween(Cover, 0.3, { BackgroundTransparency = 1 }).Completed:Connect(function()
            if my == showToken then Cover.Visible = false end
        end)
    else
        Cover.Visible = true
        tween(Cover, 0.16, { BackgroundTransparency = 0 }, EASE.Quad, DIR.In)
        tween(popV, 0.16, { Value = 0.95 }, EASE.Quad, DIR.In)
        task.delay(0.17, function()
            if my ~= showToken then return end
            Win.Visible = false
            Cover.Visible = false
            popV.Value = 1
            Float.Visible = true
            floatScale.Scale = 0.6
            tween(floatScale, 0.3, { Scale = 1 })
        end)
    end
end

makeDraggable(floatHit, Float, function() setShown(true) end)
connect(minBtn.Activated, function() setShown(false) end)
connect(closeBtn.Activated, function() setShown(false) end)
connect(UIS.InputBegan, function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightControl then setShown(not shown) end
end)

-- FPS / Ping (อัปเดตทุกครึ่งวินาที เฉพาะตอนเมนูเปิดอยู่)
do
    local frames, acc = 0, 0
    connect(RunService.RenderStepped, function(dt)
        if not Win.Visible then return end
        frames = frames + 1
        acc = acc + dt
        if acc >= 0.5 then
            local fps = math.floor(frames / acc + 0.5)
            frames, acc = 0, 0
            local ping = "--"
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) .. "ms" end)
            stat.Text = ("FPS %d   PING %s"):format(fps, ping)
        end
    end)
end

----------------------------------------------------------------
-- ฟังก์ชันที่ใช้งานได้จริง
----------------------------------------------------------------
local S = { speed = false, speedVal = 32, noclip = false, inf = false, afk = true }
local origWalk = nil

local function getHum()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

connect(RunService.Heartbeat, function()
    local hum = getHum()
    if not hum then return end
    if S.speed then
        if not origWalk then origWalk = hum.WalkSpeed end
        if hum.WalkSpeed ~= S.speedVal then hum.WalkSpeed = S.speedVal end
    elseif origWalk then
        hum.WalkSpeed = origWalk
        origWalk = nil
    end
end)
connect(LocalPlayer.CharacterAdded, function() origWalk = nil end)

connect(RunService.Stepped, function()
    if not S.noclip then return end
    local ch = LocalPlayer.Character
    if not ch then return end
    for _, p in ipairs(ch:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
    end
end)

connect(UIS.JumpRequest, function()
    if not S.inf then return end
    local hum = getHum()
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

connect(LocalPlayer.Idled, function()
    if not S.afk then return end
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end)

----------------------------------------------------------------
-- สร้างหน้า
----------------------------------------------------------------
local pFunc = newPage("func", "ฟังก์ชัน", "ปรับการเคลื่อนไหวของตัวละคร")
local pSet  = newPage("settings", "ตั้งค่า", "หน้าต่างและระบบ")
addTab("func", "ฟังก์ชัน", "sliders", 106)
addTab("settings", "ตั้งค่า", "gear", 150)
for k, n in pairs(navs) do connect(n.btn.Activated, function() showPage(k) end) end

local sMove = section(pFunc, "การเคลื่อนที่")
addToggle(sMove, "วิ่งเร็ว", "วิ่งตามความเร็วที่ตั้งไว้ด้านล่าง", false, function(v) S.speed = v end)
addNumber(sMove, "ความเร็ว", "ปกติ 16 (ใส่เท่าไรก็ได้)", 32, function(n) S.speedVal = n end)
addToggle(sMove, "เดินทะลุ", "ผ่านกำแพงและวัตถุได้", false, function(v) S.noclip = v end)
addToggle(sMove, "กระโดดไม่จำกัด", "กดกระโดดซ้ำกลางอากาศได้", false, function(v) S.inf = v end)

local sSys = section(pFunc, "ระบบ")
addToggle(sSys, "กันเด้งออกเซิร์ฟ (AFK)", "ไม่ถูกเตะเมื่อยืนนิ่งนาน", true, function(v) S.afk = v end)

local sWin = section(pSet, "หน้าต่าง")
addToggle(sWin, "ล็อกตำแหน่ง", "กันเผลอลากหน้าต่างและปุ่มโลโก้", false, function(v) locked = v end)
addSlider(sWin, "ขนาด UI", 0.6, 1.3, 1, function(v) return string.format("%.2fx", v) end, function(v)
    userScale = v
    fitScale()
end)

local sKey = section(pSet, "ปุ่มลัด")
addInfo(sKey, "เปิด / ปิดเมนู", "มือถือ: แตะโลโก้ที่ลอยอยู่เพื่อเปิด", "RightControl")

local sDanger = section(pSet, "ระบบ")
local function unload()
    S.speed = false
    local hum = getHum()
    if hum and origWalk then hum.WalkSpeed = origWalk end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() popV:Destroy() end)
    pcall(function() Gui:Destroy() end)
    if getgenv then getgenv().DragonSquareUnload = nil end
end
addButton(sDanger, "ปิดสคริปต์ (ลบ UI)", unload, true)
if getgenv then getgenv().DragonSquareUnload = unload end

----------------------------------------------------------------
-- โหลดโลโก้จากลิงก์ (ไม่ได้ก็ใช้ตัว D สำรอง) แล้วเปิดเมนู
----------------------------------------------------------------
task.spawn(function()
    local asset = getImage(LOGO_URL, LOGO_FILE)
    if asset then
        for _, im in ipairs(logoImgs) do im.Image = asset end
    end
end)

showPage("func")
setShown(true)
