-- deepseek_lua_fixed_v3.lua
-- Ore ESP, 2D ESP, 3D ESP, Chams&Lines, Bot ESP, Aimbot (Arsenal6, OilRig)
-- Full fix pass + OpenBtn order fix.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end)

local function warnErr(tag, err) warn("[Cloud] " .. tag .. ": " .. tostring(err)) end
local conns = {}
local function addConn(c) table.insert(conns, c); return c end
local pickers = {}

local HideBody = { enabled = false }
local bodyParts = {}
local bodyOrigTransparency = {}

local function cacheBodyParts()
    bodyParts = {}
    bodyOrigTransparency = {}
    local ch = LP.Character
    if not ch then return end
    for _, v in ipairs(ch:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("MeshPart") then
            local name = string.lower(v.Name)
            local parentName = v.Parent and string.lower(v.Parent.Name) or ""
            local isBodyPart = name:match("leg") or name:match("foot") or name:match("arm") or name:match("hand") or name:match("torso") or name:match("head") or parentName:match("legs")
            local isWeapon = v:FindFirstAncestorOfClass("Tool") or v:FindFirstAncestorOfClass("Accessory")
            if isBodyPart and not isWeapon then
                table.insert(bodyParts, v)
                bodyOrigTransparency[v] = v.Transparency
            end
        end
    end
end

local function applyBodyVisibility()
    if not HideBody.enabled then return end
    for _, v in ipairs(bodyParts) do
        if v and v.Parent then
            v.LocalTransparencyModifier = 1
            v.Transparency = 1
        end
    end
end

local function restoreBodyVisibility()
    for _, v in ipairs(bodyParts) do
        if v and v.Parent then
            v.LocalTransparencyModifier = 0
            v.Transparency = bodyOrigTransparency[v] or 0
        end
    end
end

addConn(RunService.RenderStepped:Connect(function()
    if HideBody.enabled then applyBodyVisibility() end
end))

addConn(LP.CharacterAdded:Connect(function()
    local ch = LP.Character
    if ch then ch:WaitForChild("HumanoidRootPart", 10) end
    cacheBodyParts()
    if HideBody.enabled then applyBodyVisibility() end
end))

if LP.Character then cacheBodyParts() end

local parentGui
do
    local ok, hui = pcall(function() return gethui and gethui() end)
    parentGui = ok and hui or CoreGui
end
local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled

local LOGO = "rbxassetid://103534451144540"

local function new(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    return o
end

local C = {
    bg      = Color3.fromRGB(0, 0, 0),
    panel   = Color3.fromRGB(10, 10, 10),
    elem    = Color3.fromRGB(18, 18, 18),
    hover   = Color3.fromRGB(28, 28, 28),
    accent  = Color3.fromRGB(255, 255, 255),
    text    = Color3.fromRGB(255, 255, 255),
    dim     = Color3.fromRGB(120, 120, 120),
    stroke  = Color3.fromRGB(30, 30, 30)
}

local Gui = new("ScreenGui", { Name="CloudUI", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=parentGui })
if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end

local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
local W, H = 600, 400
if isMobile or vp.X < 700 then
    W = math.min(600, vp.X - 16)
    H = math.min(440, vp.Y - 16)
end

local Main = new("Frame", {
    Parent=Gui, Size=UDim2.fromOffset(W, H),
    Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5),
    BackgroundColor3=C.bg, BorderSizePixel=0, ClipsDescendants=true
})
new("UICorner", { CornerRadius=UDim.new(0,12), Parent=Main })
new("UIStroke", { Color=C.stroke, Thickness=1, Parent=Main })

local TopBar = new("Frame", {
    Parent=Main, Size=UDim2.new(1,0,0,40), BackgroundColor3=C.bg, BorderSizePixel=0
})
new("UICorner", { CornerRadius=UDim.new(0,12), Parent=TopBar })

local LogoTop = new("ImageLabel", {
    Parent=TopBar, Size=UDim2.fromOffset(28,28),
    AnchorPoint=Vector2.new(0,0.5),
    Position=UDim2.new(0,12,0.5,0),
    BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit
})
new("UICorner", { CornerRadius=UDim.new(1,0), Parent=LogoTop })

new("TextLabel", {
    Parent=TopBar, BackgroundTransparency=1, Position=UDim2.new(0,48,0,0),
    Size=UDim2.new(0,200,1,0), Font=Enum.Font.GothamBold, Text="CLOUD",
    TextColor3=C.text, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left
})

local CloseBtn = new("TextButton", {
    Parent=TopBar, Size=UDim2.fromOffset(40,40), Position=UDim2.new(1,-40,0,0),
    BackgroundColor3=C.bg, Text="×", TextColor3=C.dim,
    Font=Enum.Font.Gotham, TextSize=22, BorderSizePixel=0, AutoButtonColor=false
})
CloseBtn.MouseEnter:Connect(function() CloseBtn.TextColor3 = C.accent end)
CloseBtn.MouseLeave:Connect(function() CloseBtn.TextColor3 = C.dim end)

local Body = new("Frame", {
    Parent=Main, Size=UDim2.new(1,0,1,-40), Position=UDim2.new(0,0,0,40),
    BackgroundTransparency=1, BorderSizePixel=0
})
new("UIPadding", { Parent=Body, PaddingTop=UDim.new(0,8), PaddingBottom=UDim.new(0,8), PaddingLeft=UDim.new(0,8), PaddingRight=UDim.new(0,8) })

local sidebarW = isMobile and 110 or 150
local Sidebar = new("Frame", {
    Parent=Body, Size=UDim2.new(0,sidebarW,1,0), BackgroundColor3=C.panel, BorderSizePixel=0
})
new("UICorner", { CornerRadius=UDim.new(0,10), Parent=Sidebar })
new("UIPadding", { Parent=Sidebar, PaddingTop=UDim.new(0,12), PaddingBottom=UDim.new(0,12), PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12) })

local SideList = new("Frame", { Parent=Sidebar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1 })
new("UIListLayout", { Parent=SideList, Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder })

local Right = new("Frame", {
    Parent=Body, Size=UDim2.new(1,-(sidebarW+8),1,0), Position=UDim2.new(0,sidebarW+8,0,0),
    BackgroundTransparency=1, BorderSizePixel=0
})

local SubBar = new("Frame", {
    Parent=Right, Size=UDim2.new(1,0,0,32), BackgroundColor3=C.panel, BorderSizePixel=0
})
new("UICorner", { CornerRadius=UDim.new(0,8), Parent=SubBar })
new("UIListLayout", { Parent=SubBar, FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder })
new("UIPadding", { Parent=SubBar, PaddingLeft=UDim.new(0,4), PaddingRight=UDim.new(0,4), PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4) })

local PageHost = new("Frame", {
    Parent=Right, Size=UDim2.new(1,0,1,-40), Position=UDim2.new(0,0,0,40),
    BackgroundTransparency=1, BorderSizePixel=0
})

local tabs = {}
local activeTab, activeSub

local function setSubVisible(tabName, subName)
    local t = tabs[tabName]; if not t then return end
    for n, p in pairs(t.pages) do p.Visible = (n == subName) end
    for n, b in pairs(t.subBtns) do
        local on = n == subName
        b.BackgroundColor3 = on and C.hover or C.panel
        b.TextColor3 = on and C.accent or C.dim
    end
    activeSub = subName
end

local function selectTab(name)
    activeTab = name
    for n, t in pairs(tabs) do
        local on = n == name
        t.btn.BackgroundColor3 = on and C.hover or C.panel
        t.btn.TextColor3 = on and C.accent or C.dim
        t.page.Visible = on
        if t.subHolder then t.subHolder.Visible = on and #t.subList > 0 end
    end
    local t = tabs[name]
    if t and #t.subList > 0 then
        SubBar.Visible = true
        PageHost.Position = UDim2.new(0,0,0,40)
        PageHost.Size = UDim2.new(1,0,1,-40)
        setSubVisible(name, t.subList[1])
    else
        SubBar.Visible = false
        PageHost.Position = UDim2.new(0,0,0,0)
        PageHost.Size = UDim2.new(1,0,1,0)
    end
end

local function makeTab(name, subs)
    local btn = new("TextButton", {
        Parent=SideList, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.panel,
        Text=name, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim,
        TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutoButtonColor=false,
        TextTruncate=Enum.TextTruncate.AtEnd
    })
    new("UICorner", { CornerRadius=UDim.new(0,6), Parent=btn })
    new("UIPadding", { Parent=btn, PaddingLeft=UDim.new(0,12) })

    local page = new("Frame", { Parent=PageHost, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false })
    local tab = { btn=btn, page=page, pages={}, subBtns={}, subList={}, subHolder=nil }

    if subs and #subs > 0 then
        local holder = new("Frame", { Parent=SubBar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false })
        new("UIListLayout", { Parent=holder, FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder })
        tab.subHolder = holder

        for _, sn in ipairs(subs) do
            local sb = new("TextButton", {
                Parent=holder, Size=UDim2.new(0, 80, 1, 0), BackgroundColor3=C.panel,
                Text=sn, Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim,
                BorderSizePixel=0, AutoButtonColor=false,
                TextTruncate=Enum.TextTruncate.AtEnd
            })
            new("UICorner", { CornerRadius=UDim.new(0,6), Parent=sb })
            local p = new("ScrollingFrame", {
                Parent=page, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
                BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=C.stroke,
                CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y,
                ScrollingDirection=Enum.ScrollingDirection.Y
            })
            new("UIListLayout", { Parent=p, Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder })
            new("UIPadding", { Parent=p, PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,10) })
            p.Visible = false
            tab.pages[sn] = p
            tab.subBtns[sn] = sb
            table.insert(tab.subList, sn)
            sb.MouseButton1Click:Connect(function() setSubVisible(name, sn) end)
        end
    end

    tabs[name] = tab
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    return tab
end

local function getPage()
    local t = tabs[activeTab]; if not t then return nil end
    if #t.subList > 0 then return t.pages[activeSub] end
    return t.page
end

local function makeSection(title, pp)
    local h = new("Frame", { Parent=pp or getPage(), Size=UDim2.new(1,0,0,0), BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y })
    new("UIListLayout", { Parent=h, Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder })
    new("TextLabel", { Parent=h, Size=UDim2.new(1,0,0,18), BackgroundTransparency=1, Text=title, Font=Enum.Font.GothamBold, TextSize=12, TextColor3=C.accent, TextXAlignment=Enum.TextXAlignment.Left })
    return h
end

local function makeToggle(parent, text, default, cb)
    local state = default or false
    local f = new("Frame", { Parent=parent, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0 })
    new("UICorner", { CornerRadius=UDim.new(0,6), Parent=f })
    new("UIPadding", { Parent=f, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12) })
    new("TextLabel", { Parent=f, Size=UDim2.new(1,-50,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd })

    local sw = new("Frame", { Parent=f, Size=UDim2.fromOffset(36,18), Position=UDim2.new(1,-36,0.5,-9), BackgroundColor3=state and C.accent or C.hover, BorderSizePixel=0 })
    new("UICorner", { CornerRadius=UDim.new(1,0), Parent=sw })
    local knob = new("Frame", { Parent=sw, Size=UDim2.fromOffset(14,14), Position=state and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7), BackgroundColor3=state and C.bg or C.dim, BorderSizePixel=0 })
    new("UICorner", { CornerRadius=UDim.new(1,0), Parent=knob })

    local btn = new("TextButton", { Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="" })
    local function apply(v)
        state = v
        sw.BackgroundColor3 = v and C.accent or C.hover
        knob.Position = v and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7)
        knob.BackgroundColor3 = v and C.bg or C.dim
    end
    btn.MouseButton1Click:Connect(function()
        apply(not state)
        if cb then local ok, err = pcall(cb, state); if not ok then warnErr("toggle", err) end end
    end)
    return { set=function(v) apply(v); if cb then local ok, err = pcall(cb, v); if not ok then warnErr("toggle.set", err) end end end }
end

local function makeSlider(parent, text, mn, mx, default, step, cb)
    if type(step) == "function" then cb = step; step = 0.01 end
    local val = default or mn
    local f = new("Frame", { Parent=parent, Size=UDim2.new(1,0,0,44), BackgroundColor3=C.elem, BorderSizePixel=0 })
    new("UICorner", { CornerRadius=UDim.new(0,6), Parent=f })
    new("UIPadding", { Parent=f, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6) })
    new("TextLabel", { Parent=f, Size=UDim2.new(1,-50,0,16), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd })
    local vL = new("TextLabel", { Parent=f, Size=UDim2.new(0,50,0,16), Position=UDim2.new(1,-50,0,0), BackgroundTransparency=1, Text=tostring(val), Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right })
    local bar = new("Frame", { Parent=f, Size=UDim2.new(1,0,0,4), Position=UDim2.new(0,0,0,28), BackgroundColor3=C.hover, BorderSizePixel=0 })
    new("UICorner", { CornerRadius=UDim.new(0,2), Parent=bar })
    local fill = new("Frame", { Parent=bar, Size=UDim2.new((val-mn)/(mx-mn),0,1,0), BackgroundColor3=C.accent, BorderSizePixel=0 })
    new("UICorner", { CornerRadius=UDim.new(0,2), Parent=fill })
    local btn = new("TextButton", { Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="" })
    local drag = false
    local activeTouch = nil
    local function upd(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1), 0, 1)
        local raw = mn + (mx-mn)*rel
        val = math.floor(raw/step + 0.5)*step
        if step >= 1 then val = math.floor(val) else val = math.floor(val*100 + 0.5)/100 end
        fill.Size = UDim2.new(math.max(rel, 0.001),0,1,0)
        vL.Text = tostring(val)
        if cb then local ok, err = pcall(cb, val); if not ok then warnErr("slider", err) end end
    end
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true; upd(i.Position.X)
        elseif i.UserInputType == Enum.UserInputType.Touch then
            drag = true; activeTouch = i; upd(i.Position.X)
        end
    end)
    local ic = UIS.InputChanged:Connect(function(i)
        if not drag then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement then upd(i.Position.X)
        elseif i.UserInputType == Enum.UserInputType.Touch and i == activeTouch then upd(i.Position.X) end
    end)
    local ie = UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false
        elseif i.UserInputType == Enum.UserInputType.Touch and i == activeTouch then drag = false; activeTouch = nil end
    end)
    addConn(ic); addConn(ie)
    return {
        set=function(v)
            val = v
            local rel = math.clamp((v-mn)/(mx-mn), 0, 1)
            fill.Size = UDim2.new(math.max(rel, 0.001),0,1,0)
            vL.Text = tostring(v)
            if cb then local ok, err = pcall(cb, v); if not ok then warnErr("slider.set", err) end end
        end
    }
end

local function makeButton(parent, text, cb)
    local b = new("TextButton", {
        Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem,
        Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text,
        BorderSizePixel=0, AutoButtonColor=false,
        TextTruncate=Enum.TextTruncate.AtEnd
    })
    new("UICorner", { CornerRadius=UDim.new(0,6), Parent=b })
    b.MouseEnter:Connect(function() b.BackgroundColor3 = C.hover end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = C.elem end)
    b.MouseButton1Click:Connect(function()
        if cb then local ok, err = pcall(cb); if not ok then warnErr("button", err) end end
    end)
    return b
end

local function makeDropdown(parent, text, opts, default, cb)
    local cur = default or opts[1]
    local f = new("Frame", { Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, ZIndex=2 })
    new("UICorner", { CornerRadius=UDim.new(0,6), Parent=f })
    new("UIPadding", { Parent=f, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12) })
    new("TextLabel", { Parent=f, Size=UDim2.new(1,-100,0,34), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd })
    local vL = new("TextLabel", { Parent=f, Size=UDim2.new(0,100,0,34), Position=UDim2.new(1,-100,0,0), BackgroundTransparency=1, Text=tostring(cur), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right })
    local lst = new("ScrollingFrame", {
        Parent=f, Size=UDim2.new(1,0,0,math.min(#opts*26, 160)), Position=UDim2.new(0,0,0,34),
        BackgroundColor3=C.elem, BorderSizePixel=0, Visible=false,
        CanvasSize=UDim2.new(0,0,0,#opts*26), ScrollBarThickness=2,
        ScrollingDirection=Enum.ScrollingDirection.Y, ZIndex=3
    })
    new("UICorner", { CornerRadius=UDim.new(0,6), Parent=lst })
    new("UIListLayout", { Parent=lst, SortOrder=Enum.SortOrder.LayoutOrder })
    local exp = false
    local btn = new("TextButton", { Parent=f, Size=UDim2.new(1,0,0,34), BackgroundTransparency=1, Text="", ZIndex=4 })
    btn.MouseButton1Click:Connect(function()
        exp = not exp
        lst.Visible = exp
        f.Size = UDim2.new(1,0,0, exp and 34 + math.min(#opts*26, 160) or 34)
    end)
    for _, opt in ipairs(opts) do
        local ob = new("TextButton", { Parent=lst, Size=UDim2.new(1,0,0,26), BackgroundColor3=C.elem, Text=tostring(opt), Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.text, BorderSizePixel=0, AutoButtonColor=false, ZIndex=4 })
        new("UIPadding", { Parent=ob, PaddingLeft=UDim.new(0,12) })
        ob.MouseEnter:Connect(function() ob.BackgroundColor3 = C.hover end)
        ob.MouseLeave:Connect(function() ob.BackgroundColor3 = C.elem end)
        ob.MouseButton1Click:Connect(function()
            cur = opt
            vL.Text = tostring(opt)
            exp = false; lst.Visible = false; f.Size = UDim2.new(1,0,0,34)
            if cb then local ok, err = pcall(cb, opt); if not ok then warnErr("dropdown", err) end end
        end)
    end
    return { set=function(v) cur=v; vL.Text=tostring(v); if cb then local ok, err = pcall(cb, v); if not ok then warnErr("dropdown.set", err) end end end }
end

local function makeColor(parent, text, default, cb)
    local col = default or Color3.new(1,1,1)
    local f = new("Frame", { Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0 })
    new("UICorner", { CornerRadius=UDim.new(0,6), Parent=f })
    new("UIPadding", { Parent=f, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12) })
    new("TextLabel", { Parent=f, Size=UDim2.new(1,-34,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd })
    local box = new("Frame", { Parent=f, Size=UDim2.fromOffset(18,18), Position=UDim2.new(1,-18,0.5,-9), BackgroundColor3=col, BorderSizePixel=0 })
    new("UICorner", { CornerRadius=UDim.new(0,4), Parent=box })
    local btn = new("TextButton", { Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="" })
    local picking = false
    btn.MouseButton1Click:Connect(function()
        if picking then return end
        picking = true
        local g = new("ScreenGui", { Parent=parentGui, ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=100 })
        table.insert(pickers, g)
        local fr = new("Frame", { Parent=g, Size=UDim2.fromOffset(200,140), Position=UDim2.new(0.5,-100,0.5,-70), BackgroundColor3=C.panel, BorderSizePixel=0 })
        new("UICorner", { CornerRadius=UDim.new(0,10), Parent=fr })
        new("UIStroke", { Color=C.stroke, Parent=fr })
        new("TextLabel", { Parent=fr, Size=UDim2.new(1,0,0,24), BackgroundTransparency=1, Text="RGB", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12 })
        local v = { r=col.R, g=col.G, b=col.B }
        local function applyColor()
            box.BackgroundColor3 = Color3.new(v.r, v.g, v.b)
            if cb then local ok, err = pcall(cb, box.BackgroundColor3); if not ok then warnErr("color", err) end end
        end
        for i, ch in ipairs({"r","g","b"}) do
            local tf = new("Frame", { Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,0,26+i*28), BackgroundColor3=C.elem, BorderSizePixel=0 })
            new("UICorner", { CornerRadius=UDim.new(0,6), Parent=tf })
            new("TextLabel", { Parent=tf, Size=UDim2.new(0,20,1,0), BackgroundTransparency=1, Text=ch:upper(), TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12 })
            local tb = new("TextBox", { Parent=tf, Size=UDim2.new(1,-24,1,0), Position=UDim2.new(0,24,0,0), BackgroundTransparency=1, Text=tostring(math.floor(v[ch]*255)), TextColor3=C.text, Font=Enum.Font.Gotham, TextSize=12, ClearTextOnFocus=false })
            tb.FocusLost:Connect(function()
                local n = tonumber(tb.Text)
                if not n then tb.Text = tostring(math.floor(v[ch]*255)); return end
                n = math.clamp(n, 0, 255)
                v[ch] = n/255
                tb.Text = tostring(n)
                applyColor()
            end)
        end
        local ob = new("TextButton", { Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,1,-32), BackgroundColor3=C.accent, Text="OK", TextColor3=C.bg, Font=Enum.Font.GothamBold, TextSize=12, BorderSizePixel=0, AutoButtonColor=false })
        new("UICorner", { CornerRadius=UDim.new(0,6), Parent=ob })
        ob.MouseButton1Click:Connect(function()
            for idx, p in ipairs(pickers) do if p == g then table.remove(pickers, idx); break end end
            g:Destroy(); picking = false
        end)
    end)
    return { set=function(v) box.BackgroundColor3 = v; if cb then local ok, err = pcall(cb, v); if not ok then warnErr("color.set", err) end end end }
end

-- ===== Misc =====
local Misc = { noGrass = false, antiFog = false }
local origLighting = nil
local function captureLighting()
    if origLighting then return end
    origLighting = {
        TimeOfDay = Lighting.TimeOfDay,
        Brightness = Lighting.Brightness,
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Ambient = Lighting.Ambient,
        GlobalShadows = Lighting.GlobalShadows,
        EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
        EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
        Atmos = {}
    }
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("Atmosphere") then
            table.insert(origLighting.Atmos, { obj=v, Density=v.Density, Haze=v.Haze, Glare=v.Glare, Offset=v.Offset })
        end
    end
end

local function restoreLighting()
    if not origLighting then return end
    Lighting.TimeOfDay = origLighting.TimeOfDay
    Lighting.Brightness = origLighting.Brightness
    Lighting.FogEnd = origLighting.FogEnd
    Lighting.FogStart = origLighting.FogStart
    Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
    Lighting.Ambient = origLighting.Ambient
    Lighting.GlobalShadows = origLighting.GlobalShadows
    Lighting.EnvironmentDiffuseScale = origLighting.EnvironmentDiffuseScale
    Lighting.EnvironmentSpecularScale = origLighting.EnvironmentSpecularScale
    for _, a in ipairs(origLighting.Atmos) do
        if a.obj and a.obj.Parent then
            a.obj.Density = a.Density
            a.obj.Haze = a.Haze
            a.obj.Glare = a.Glare
            a.obj.Offset = a.Offset
        end
    end
end

local function noGrassAndShaders()
    captureLighting()
    local Terrain = Workspace:FindFirstChildOfClass("Terrain")
    if Terrain and sethiddenproperty then pcall(sethiddenproperty, Terrain, "Decoration", false) end
    pcall(function() Lighting.GlobalShadows = false end)
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") then pcall(function() v.CastShadow = false end) end
    end
end

local function antiFogLight()
    Lighting.FogEnd = 1e9; Lighting.FogStart = 0; Lighting.TimeOfDay = "12:00:00"
    Lighting.Brightness = 5; Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
    Lighting.Ambient = Color3.fromRGB(255,255,255); Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 1; Lighting.EnvironmentSpecularScale = 1
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("Atmosphere") then v.Density = 0; v.Haze = 0; v.Glare = 0; v.Offset = 0 end
    end
end

local miscConn
local function applyAntiFog()
    if not Misc.antiFog then
        if miscConn then miscConn:Disconnect(); miscConn = nil end
        restoreLighting()
        return
    end
    captureLighting()
    antiFogLight()
    if not miscConn then miscConn = RunService.Stepped:Connect(function() antiFogLight() end) end
end

local Stretch = { enabled=false, ratio=0.65, origFOV=nil }
local stretchConn = nil

local function applyStretch()
    if stretchConn then stretchConn:Disconnect(); stretchConn = nil end
    if not Stretch.enabled then
        if Stretch.origFOV and Camera then Camera.FieldOfView = Stretch.origFOV end
        return
    end
    if not Stretch.origFOV and Camera then Stretch.origFOV = Camera.FieldOfView end
    stretchConn = RunService.RenderStepped:Connect(function()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        cam.FieldOfView = 70 / math.clamp(Stretch.ratio, 0.2, 2.0)
    end)
    addConn(stretchConn)
end

local function setStretchRatio(r)
    Stretch.ratio = math.clamp(r, 0.2, 2.0)
    if Stretch.enabled then applyStretch() end
end

-- ===== Aimbot =====
local Aimbot = {
    enabled=false, fov=120, part="Head", team=true, wall=false, showFov=true,
    color=Color3.fromRGB(255,255,255), alpha=0.6, thick=1,
    targetBots=false, botPart="Head", smooth=0.35
}

local fovCircle = nil
do
    local ok, obj = pcall(function() return Drawing.new("Circle") end)
    if ok and obj then
        fovCircle = obj
        pcall(function() fovCircle.Thickness = Aimbot.thick end)
        pcall(function() fovCircle.Color = Aimbot.color end)
        pcall(function() fovCircle.Transparency = Aimbot.alpha end)
        pcall(function() fovCircle.Filled = false end)
        pcall(function() fovCircle.Visible = false end)
        pcall(function() fovCircle.NumSides = 60 end)
    end
end

local function aimVisible(part)
    local p = RaycastParams.new()
    p.FilterType = Enum.RaycastFilterType.Exclude
    local filter = { Camera }
    if LP.Character then table.insert(filter, LP.Character) end
    p.FilterDescendantsInstances = filter
    local r = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, p)
    if not r then return true end
    return r.Instance:IsDescendantOf(part.Parent)
end

local BOT_MODELS = { "arsenal6", "oilrig" }

local function isBotModel(model)
    if not model or model == LP.Character then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local name = string.lower(model.Name)
    for _, b in ipairs(BOT_MODELS) do
        if string.find(name, b, 1, true) then return true end
    end
    return false
end

local function aimTarget()
    local c = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local best, bd = nil, Aimbot.fov
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end
        if Aimbot.team and p.Team ~= nil and p.Team == LP.Team then continue end
        local ch = p.Character; if not ch then continue end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local part = ch:FindFirstChild(Aimbot.part) or ch:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not part then continue end
        if Aimbot.wall and not aimVisible(part) then continue end
        local sp, vis = Camera:WorldToViewportPoint(part.Position)
        if not vis or sp.Z <= 0 then continue end
        local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
        if d < bd then bd = d; best = part end
    end
    if Aimbot.targetBots then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and isBotModel(obj) then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                local part = obj:FindFirstChild(Aimbot.botPart) or obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                if not part or (hum and hum.Health <= 0) then continue end
                if Aimbot.wall and not aimVisible(part) then continue end
                local sp, vis = Camera:WorldToViewportPoint(part.Position)
                if not vis or sp.Z <= 0 then continue end
                local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
                if d < bd then bd = d; best = part end
            end
        end
    end
    return best
end

local originalCameraType = nil
addConn(RunService.RenderStepped:Connect(function()
    if not Camera then return end
    if fovCircle then
        local show = Aimbot.showFov and Aimbot.enabled
        fovCircle.Visible = show
        if show then
            local v = Camera.ViewportSize
            fovCircle.Position = Vector2.new(v.X/2, v.Y/2)
            pcall(function()
                fovCircle.Radius = Aimbot.fov
                fovCircle.Color = Aimbot.color
                fovCircle.Transparency = Aimbot.alpha
                fovCircle.Thickness = Aimbot.thick
            end)
        end
    end
    if Aimbot.enabled then
        if originalCameraType == nil then
            originalCameraType = Camera.CameraType
            Camera.CameraType = Enum.CameraType.Scriptable
        end
        if UIS:GetFocusedTextBox() then return end
        local t = aimTarget()
        if t then
            local target = CFrame.new(Camera.CFrame.Position, t.Position)
            local a = 1 - math.clamp(Aimbot.smooth, 0, 1)
            Camera.CFrame = Camera.CFrame:Lerp(target, a)
        end
    else
        if originalCameraType ~= nil and Camera then
            Camera.CameraType = originalCameraType
            originalCameraType = nil
        end
    end
end))

local CM = { White=Color3.fromRGB(255,255,255), Red=Color3.fromRGB(255,50,50), Green=Color3.fromRGB(50,255,50), Cyan=Color3.fromRGB(0,255,255), Purple=Color3.fromRGB(180,0,255) }

-- ===== 2D ESP =====
local E2 = {
    enabled=false, showBox=true, mode="White", custom=Color3.fromRGB(255,255,255),
    thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5,
    corner=0.25, maxDist=2500, vis=false
}
local e2Draw = {}

local function e2Add(p)
    if p == LP or e2Draw[p] then return end
    local d = { Line={}, Outline={}, Fill={} }
    for i=1,8 do
        d.Line[i] = Drawing.new("Line")
        d.Line[i].Visible=false; d.Line[i].Transparency=1; d.Line[i].Thickness=1
        d.Outline[i] = Drawing.new("Line")
        d.Outline[i].Visible=false; d.Outline[i].Transparency=1; d.Outline[i].Thickness=1
        d.Outline[i].Color=Color3.new(0,0,0)
    end
    for i=1,4 do
        d.Fill[i] = Drawing.new("Line")
        d.Fill[i].Visible=false; d.Fill[i].Transparency=1
    end
    e2Draw[p] = d
end

local function e2Remove(p)
    local d = e2Draw[p]; if not d then return end
    for i=1,8 do
        pcall(function() d.Line[i]:Remove() end)
        pcall(function() d.Outline[i]:Remove() end)
    end
    for i=1,4 do pcall(function() d.Fill[i]:Remove() end) end
    e2Draw[p] = nil
end

local function e2Hide(d)
    for i=1,4 do if d.Fill[i] then d.Fill[i].Visible=false end end
    for i=1,8 do
        if d.Line[i] then d.Line[i].Visible=false end
        if d.Outline[i] then d.Outline[i].Visible=false end
    end
end

-- ===== 3D ESP =====
local E3 = { enabled=false, mode="White", custom=Color3.new(1,1,1), thick=1, outline=true, outlineThick=2, depth=true, vis=false, maxDist=2500, pad=0.05, smooth=0.5, ignoreAcc=true, ignoreTools=true, minTransparency=0.95 }
local e3Cache = {}
local e3Edges = { {1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8} }
local CORE = {
    ["Head"]=true,["Torso"]=true,["UpperTorso"]=true,["LowerTorso"]=true,
    ["Left Arm"]=true,["Right Arm"]=true,["Left Leg"]=true,["Right Leg"]=true,
    ["LeftUpperArm"]=true,["LeftLowerArm"]=true,["LeftHand"]=true,
    ["RightUpperArm"]=true,["RightLowerArm"]=true,["RightHand"]=true,
    ["LeftUpperLeg"]=true,["LeftLowerLeg"]=true,["LeftFoot"]=true,
    ["RightUpperLeg"]=true,["RightLowerLeg"]=true,["RightFoot"]=true
}

local function e3Add(p)
    if p == LP or e3Cache[p] then return end
    local t = { inner={}, outer={}, s=nil, parts=nil, ch=nil }
    for i=1,12 do
        t.inner[i] = Drawing.new("Line"); t.inner[i].Visible=false; t.inner[i].Transparency=1
        t.outer[i] = Drawing.new("Line"); t.outer[i].Visible=false; t.outer[i].Transparency=1; t.outer[i].Color=Color3.new()
    end
    e3Cache[p] = t
end

local function e3Remove(p)
    local t = e3Cache[p]; if not t then return end
    for i=1,12 do
        pcall(function() t.inner[i]:Remove() end)
        pcall(function() t.outer[i]:Remove() end)
    end
    e3Cache[p] = nil
end

local function e3Parts(ch)
    local parts = {}
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < E3.minTransparency then
            local skip = false
            local ancAcc = d:FindFirstAncestorOfClass("Accessory")
            local ancTool = d:FindFirstAncestorOfClass("Tool")
            if E3.ignoreAcc and ancAcc then skip = true end
            if E3.ignoreTools and ancTool then skip = true end
            if not skip and not CORE[d.Name] then skip = true end
            if not skip then table.insert(parts, d) end
        end
    end
    return parts
end

local function e3Bounds(ch, parts)
    local hum = ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return nil end
    local mnX,mxX,mnY,mxY,mnZ,mxZ,any
    for _, d in ipairs(parts) do
        if d.Parent then
            local sz, ps = d.Size, d.Position
            local x1,x2 = ps.X-sz.X/2, ps.X+sz.X/2
            local y1,y2 = ps.Y-sz.Y/2, ps.Y+sz.Y/2
            local z1,z2 = ps.Z-sz.Z/2, ps.Z+sz.Z/2
            if not any then mnX,mxX,mnY,mxY,mnZ,mxZ=x1,x2,y1,y2,z1,z2; any=true
            else
                if x1<mnX then mnX=x1 end; if x2>mxX then mxX=x2 end
                if y1<mnY then mnY=y1 end; if y2>mxY then mxY=y2 end
                if z1<mnZ then mnZ=z1 end; if z2>mxZ then mxZ=z2 end
            end
        end
    end
    if not any then return nil end
    return { cx=(mnX+mxX)/2, cz=(mnZ+mxZ)/2, hw=(mxX-mnX)/2+E3.pad, hd=(mxZ-mnZ)/2+E3.pad, top=mxY+E3.pad, bot=mnY-E3.pad }
end

local function e3Corners(b)
    local o, ti, bi = {}, 1, 5
    for _, s in ipairs({ {-1,-1},{1,-1},{1,1},{-1,1} }) do
        local x = b.cx + s[1]*b.hw
        local z = b.cz + s[2]*b.hd
        local a, oa = Camera:WorldToViewportPoint(Vector3.new(x, b.top, z))
        if not oa then return nil end
        o[ti] = Vector2.new(a.X,a.Y); ti=ti+1
        local c, oc = Camera:WorldToViewportPoint(Vector3.new(x, b.bot, z))
        if not oc then return nil end
        o[bi] = Vector2.new(c.X,c.Y); bi=bi+1
    end
    return o
end

local function e3Lerp(a,b,t)
    if not a then return b end
    return { cx=a.cx+(b.cx-a.cx)*t, cz=a.cz+(b.cz-a.cz)*t, hw=a.hw+(b.hw-a.hw)*t, hd=a.hd+(b.hd-a.hd)*t, top=a.top+(b.top-a.top)*t, bot=a.bot+(b.bot-a.bot)*t }
end

local function e3Hide(t)
    for i=1,12 do t.inner[i].Visible=false; t.outer[i].Visible=false end
    t.s = nil
end

-- ===== Chams & Lines =====
local Ch = { enabled=false, fill=Color3.fromRGB(30,30,30), outline=Color3.new(1,1,1), fillA=0.5, outlineA=0, maxDist=2500 }
local Ln = { enabled=false, color=Color3.new(1,1,1), thick=1, maxDist=2500, lineFrom="bottom" }
local chHl, chLn = {}, {}

local function chSetup(p)
    if p == LP or chHl[p] then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = Ch.fill; hl.OutlineColor = Ch.outline
    hl.FillTransparency = Ch.fillA; hl.OutlineTransparency = Ch.outlineA
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = p.Character; hl.Enabled = false
    local ok = pcall(function() hl.Parent = CoreGui end)
    if not ok then pcall(function() hl.Parent = parentGui end) end
    chHl[p] = hl
    local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
    chLn[p] = l
    addConn(p.CharacterAdded:Connect(function(c)
        hl.Adornee = c
        local t = e3Cache[p]; if t then t.parts = nil; t.s = nil end
    end))
end

local function chRemove(p)
    if chHl[p] then pcall(function() chHl[p]:Destroy() end); chHl[p]=nil end
    if chLn[p] then pcall(function() chLn[p]:Remove() end); chLn[p]=nil end
end

-- ===== Ore ESP =====
local O = {
    enabled=false, sulfur=true, metal=true, stone=true,
    showLines=true, lineColor=Color3.new(1,1,1), lineThick=1,
    showTags=true, tagColor=Color3.new(1,1,1),
    tagBg=Color3.fromRGB(10,10,10), tagBgA=0.35, tagSize=12,
    auto=true, interval=60, maxDist=2500
}
local oCache = {}
local oLast = 0
local ORE = { SulfurOre=true, MetalOre=true, StoneRock=true }

local function oreClear()
    for _, v in ipairs(oCache) do
        if v.Line then pcall(function() v.Line:Remove() end) end
        if v.Tag then pcall(function() v.Tag:Remove() end) end
        if v.TagBg then pcall(function() v.TagBg:Remove() end) end
    end
    table.clear(oCache)
end

local function oreScan()
    oreClear()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and ORE[obj.Name] and not Players:GetPlayerFromCharacter(obj) then
            local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if part then
                local okLine, line = pcall(function() return Drawing.new("Line") end)
                local okTag, tag = pcall(function() return Drawing.new("Text") end)
                local okBg, bg = pcall(function() return Drawing.new("Square") end)
                if okLine and okTag and okBg then
                    line.Visible=false; line.Transparency=1
                    tag.Visible=false; tag.Center=true; tag.Outline=true; tag.OutlineColor=Color3.new(0,0,0)
                    bg.Visible=false; bg.Filled=true
                    table.insert(oCache, { Model=obj, Part=part, Line=line, Tag=tag, TagBg=bg })
                end
            end
        end
    end
    oLast = tick()
end

-- ===== Bot ESP =====
local Bots = {
    enabled=false, showBox=true, showLines=true, mode="White", custom=Color3.fromRGB(255,255,255),
    thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5, corner=0.25,
    lineFrom="bottom", maxDist=2500, vis=false
}
local botDraw = {}

local function botAdd(model)
    if botDraw[model] then return end
    local okC, conn = pcall(function() return Drawing.new("Line") end)
    if not okC then return end
    local d = { Line={}, Outline={}, Fill={}, Connect=conn }
    for i=1,8 do
        d.Line[i] = Drawing.new("Line"); d.Line[i].Visible=false; d.Line[i].Transparency=1; d.Line[i].Thickness=1
        d.Outline[i] = Drawing.new("Line"); d.Outline[i].Visible=false; d.Outline[i].Transparency=1; d.Outline[i].Thickness=1; d.Outline[i].Color=Color3.new()
    end
    for i=1,4 do
        d.Fill[i] = Drawing.new("Line"); d.Fill[i].Visible=false; d.Fill[i].Transparency=1
    end
    d.Connect.Visible=false; d.Connect.Transparency=1
    botDraw[model] = d
end

local function botRemove(model)
    local d = botDraw[model]; if not d then return end
    for i=1,8 do
        pcall(function() d.Line[i]:Remove() end)
        pcall(function() d.Outline[i]:Remove() end)
    end
    for i=1,4 do pcall(function() d.Fill[i]:Remove() end) end
    pcall(function() d.Connect:Remove() end)
    botDraw[model] = nil
end

local function botHide(d)
    for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
    for i=1,4 do d.Fill[i].Visible=false end
    d.Connect.Visible=false
end

local function getBotBounds(model)
    local ok, cf, size = pcall(function()
        local c, s = model:GetBoundingBox()
        return c, s
    end)
    if ok and cf and size then
        return cf.Position + Vector3.new(0, size.Y/2, 0), cf.Position - Vector3.new(0, size.Y/2, 0), cf.Position
    end
    local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if hrp then
        return hrp.Position + Vector3.new(0, 3, 0), hrp.Position - Vector3.new(0, 3, 0), hrp
    end
    return nil, nil, nil
end

local function botScan()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and isBotModel(obj) then botAdd(obj) end
    end
    local toRemove = {}
    for m in pairs(botDraw) do
        if not m.Parent or not m:IsDescendantOf(Workspace) then table.insert(toRemove, m) end
    end
    for _, m in ipairs(toRemove) do botRemove(m) end
end

task.spawn(function()
    while true do
        if Bots.enabled then
            local ok, err = pcall(botScan)
            if not ok then warnErr("botScan", err) end
        else
            for _, d in pairs(botDraw) do botHide(d) end
        end
        task.wait(1.5)
    end
end)

local botRenderConn = addConn(RunService.RenderStepped:Connect(function()
    if not Bots.enabled then return end
    local color = Bots.mode == "Custom" and Bots.custom or (CM[Bots.mode] or Color3.new(1,1,1))
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vpx = cam.ViewportSize.X
    local vpy = cam.ViewportSize.Y
    local cx0 = vpx / 2

    for model, d in pairs(botDraw) do
        local ok = pcall(function()
            if not model.Parent then botHide(d); return end
            local topPos, botPos, originPart = getBotBounds(model)
            if not topPos or not botPos then botHide(d); return end
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health <= 0 then botHide(d); return end
            local dist = (originPart.Position - cam.CFrame.Position).Magnitude
            if dist > Bots.maxDist then botHide(d); return end
            local hsp, hOn = cam:WorldToViewportPoint(topPos)
            local fsp, fOn = cam:WorldToViewportPoint(botPos)
            if not (hOn and fOn) then botHide(d); return end
            local topY = math.min(hsp.Y, fsp.Y)
            local botY = math.max(hsp.Y, fsp.Y)
            local h = botY - topY
            if h < 4 then h = 30; topY = hsp.Y - 15; botY = hsp.Y + 15 end
            local w = h * 0.55
            local cx = (hsp.X + fsp.X) / 2
            local x = cx - w / 2
            local y = topY
            local cX = math.min(w * 0.35, w * Bots.corner)
            local cY = math.min(h * 0.35, h * Bots.corner)
            local pts = {
                {Vector2.new(x, y),         Vector2.new(x + cX, y)},
                {Vector2.new(x, y),         Vector2.new(x, y + cY)},
                {Vector2.new(x + w, y),     Vector2.new(x + w - cX, y)},
                {Vector2.new(x + w, y),     Vector2.new(x + w, y + cY)},
                {Vector2.new(x, y + h),     Vector2.new(x + cX, y + h)},
                {Vector2.new(x, y + h),     Vector2.new(x, y + h - cY)},
                {Vector2.new(x + w, y + h), Vector2.new(x + w - cX, y + h)},
                {Vector2.new(x + w, y + h), Vector2.new(x + w, y + h - cY)},
            }
            if Bots.showBox then
                if Bots.fill then
                    local step = math.max(2, math.floor(h / 4))
                    local idx = 1
                    for yy = y + 2, y + h - 2, step do
                        if idx > 4 then break end
                        d.Fill[idx].From = Vector2.new(x + 1, yy)
                        d.Fill[idx].To = Vector2.new(x + w - 1, yy)
                        d.Fill[idx].Color = color
                        d.Fill[idx].Thickness = step
                        d.Fill[idx].Transparency = Bots.fillAlpha
                        d.Fill[idx].Visible = true
                        idx = idx + 1
                    end
                    for i = idx, 4 do d.Fill[i].Visible = false end
                else
                    for i = 1, 4 do d.Fill[i].Visible = false end
                end
                for i = 1, 8 do
                    d.Line[i].From = pts[i][1]
                    d.Line[i].To = pts[i][2]
                    d.Line[i].Color = color
                    d.Line[i].Thickness = Bots.thick
                    d.Line[i].Visible = true
                    if Bots.outline then
                        d.Outline[i].From = pts[i][1]
                        d.Outline[i].To = pts[i][2]
                        d.Outline[i].Color = Color3.new()
                        d.Outline[i].Thickness = Bots.outlineThick
                        d.Outline[i].Visible = true
                    else
                        d.Outline[i].Visible = false
                    end
                end
            else
                for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
                for i=1,4 do d.Fill[i].Visible=false end
            end
            if Bots.showLines then
                local fromPos
                if Bots.lineFrom == "bottom" then fromPos = Vector2.new(cx0, vpy)
                elseif Bots.lineFrom == "center" then fromPos = Vector2.new(cx0, vpy/2)
                else fromPos = Vector2.new(cx0, 0) end
                d.Connect.From = fromPos
                d.Connect.To = Vector2.new(cx, botY)
                d.Connect.Color = color
                d.Connect.Thickness = Bots.thick
                d.Connect.Visible = true
            else
                d.Connect.Visible = false
            end
        end)
        if not ok then botHide(d) end
    end
end))

addConn(Workspace.DescendantAdded:Connect(function(obj)
    if Bots.enabled and obj:IsA("Model") and isBotModel(obj) then
        task.wait(0.1)
        if obj.Parent then botAdd(obj) end
    end
end))
addConn(Workspace.DescendantRemoving:Connect(function(obj)
    if obj:IsA("Model") and botDraw[obj] then
        task.defer(function() botRemove(obj) end)
    end
end))

for _, p in ipairs(Players:GetPlayers()) do e2Add(p); e3Add(p); chSetup(p) end
addConn(Players.PlayerAdded:Connect(function(p) e2Add(p); e3Add(p); chSetup(p) end))
addConn(Players.PlayerRemoving:Connect(function(p)
    e2Remove(p); e3Remove(p); chRemove(p)
    if Bots.enabled then task.defer(botScan) end
end))

local renderFrame = 0
addConn(RunService.RenderStepped:Connect(function(dt)
    renderFrame = renderFrame + 1
    if not Camera then return end

    -- 2D ESP
    if E2.enabled and E2.showBox then
        local color = E2.mode == "Custom" and E2.custom or (CM[E2.mode] or Color3.new(1,1,1))
        for pl, d in pairs(e2Draw) do
            local ok = pcall(function()
                local ch = pl.Character
                local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                local hd = ch and ch:FindFirstChild("Head")
                if not (hrp and hum and hd and hum.Health > 0) then e2Hide(d); return end
                local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                if dist > E2.maxDist then e2Hide(d); return end
                if E2.vis then
                    local rp = RaycastParams.new()
                    rp.FilterType = Enum.RaycastFilterType.Exclude
                    rp.FilterDescendantsInstances = { ch, Camera }
                    if Workspace:Raycast(Camera.CFrame.Position, hrp.Position - Camera.CFrame.Position, rp) then e2Hide(d); return end
                end
                local headPos = hd.Position + Vector3.new(0, 0.6, 0)
                local footPos = hrp.Position - Vector3.new(0, 2.8, 0)
                local hsp, hOn = Camera:WorldToViewportPoint(headPos)
                local fsp, fOn = Camera:WorldToViewportPoint(footPos)
                if not (hOn and fOn) or hsp.Z <= 0 or fsp.Z <= 0 then e2Hide(d); return end
                local topY = math.min(hsp.Y, fsp.Y)
                local botY = math.max(hsp.Y, fsp.Y)
                local h = botY - topY
                if h < 4 then e2Hide(d); return end
                local w = h * 0.55
                local cx = (hsp.X + fsp.X) / 2
                local x = cx - w/2
                local y = topY
                local cX = math.min(w * 0.35, w * E2.corner)
                local cY = math.min(h * 0.35, h * E2.corner)
                local pts = {
                    {Vector2.new(x, y),         Vector2.new(x + cX, y)},
                    {Vector2.new(x, y),         Vector2.new(x, y + cY)},
                    {Vector2.new(x + w, y),     Vector2.new(x + w - cX, y)},
                    {Vector2.new(x + w, y),     Vector2.new(x + w, y + cY)},
                    {Vector2.new(x, y + h),     Vector2.new(x + cX, y + h)},
                    {Vector2.new(x, y + h),     Vector2.new(x, y + h - cY)},
                    {Vector2.new(x + w, y + h), Vector2.new(x + w - cX, y + h)},
                    {Vector2.new(x + w, y + h), Vector2.new(x + w, y + h - cY)},
                }
                if E2.fill then
                    local step = math.max(2, math.floor(h / 4))
                    local idx = 1
                    for yy = y + 2, y + h - 2, step do
                        if idx > 4 then break end
                        d.Fill[idx].From = Vector2.new(x + 1, yy)
                        d.Fill[idx].To = Vector2.new(x + w - 1, yy)
                        d.Fill[idx].Color = color
                        d.Fill[idx].Thickness = step
                        d.Fill[idx].Transparency = E2.fillAlpha
                        d.Fill[idx].Visible = true
                        idx = idx + 1
                    end
                    for i=idx,4 do d.Fill[i].Visible=false end
                else
                    for i=1,4 do d.Fill[i].Visible=false end
                end
                for i=1,8 do
                    d.Line[i].From = pts[i][1]
                    d.Line[i].To = pts[i][2]
                    d.Line[i].Color = color
                    d.Line[i].Thickness = E2.thick
                    d.Line[i].Visible = true
                    if E2.outline then
                        d.Outline[i].From = pts[i][1]
                        d.Outline[i].To = pts[i][2]
                        d.Outline[i].Color = Color3.new()
                        d.Outline[i].Thickness = E2.outlineThick
                        d.Outline[i].Visible = true
                    else
                        d.Outline[i].Visible = false
                    end
                end
            end)
            if not ok then e2Hide(d) end
        end
    elseif renderFrame % 30 == 0 then
        for _, d in pairs(e2Draw) do e2Hide(d) end
    end

    -- 3D ESP
    if renderFrame % 2 == 0 then
        local c3 = E3.mode == "Custom" and E3.custom or (CM[E3.mode] or Color3.new())
        local fps = 1 / math.max(dt, 1/240)
        local base = math.clamp(fps/60, 0.5, 1.5)
        local f = math.clamp(base * (1 - E3.smooth*0.9), 0.6, 1)
        for pl, t in pairs(e3Cache) do
            local ch = pl.Character
            local ok = E3.enabled and ch and ch:FindFirstChild("HumanoidRootPart") and ch:FindFirstChildOfClass("Humanoid")
            if ok then
                if t.ch ~= ch then t.ch = ch; t.parts = e3Parts(ch); t.s = nil end
                if not t.parts then t.parts = e3Parts(ch) end
                local hrp = ch.HumanoidRootPart
                local vis = true
                local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                if dist > E3.maxDist then vis = false end
                if E3.vis and vis then
                    local p = RaycastParams.new()
                    p.FilterType = Enum.RaycastFilterType.Exclude
                    p.FilterDescendantsInstances = { ch, Camera }
                    if Workspace:Raycast(Camera.CFrame.Position, hrp.Position - Camera.CFrame.Position, p) then vis = false end
                end
                if vis then
                    local raw = e3Bounds(ch, t.parts)
                    if raw then
                        t.s = t.s and e3Lerp(t.s, raw, f) or raw
                        local cr = e3Corners(t.s)
                        if cr then
                            for i, e in ipairs(e3Edges) do
                                local a, b = cr[e[1]], cr[e[2]]
                                local show = not (i > 8 and not E3.depth)
                                if show then
                                    if E3.outline then
                                        t.outer[i].From=a; t.outer[i].To=b; t.outer[i].Thickness=E3.outlineThick; t.outer[i].Visible=true
                                    else t.outer[i].Visible=false end
                                    t.inner[i].From=a; t.inner[i].To=b; t.inner[i].Thickness=E3.thick; t.inner[i].Color=c3; t.inner[i].Visible=true
                                else
                                    t.inner[i].Visible=false; t.outer[i].Visible=false
                                end
                            end
                        else e3Hide(t) end
                    else e3Hide(t) end
                else e3Hide(t) end
            else e3Hide(t) end
        end
    end

    -- Chams & Lines
    local vp2 = Camera.ViewportSize
    local ox, oy = vp2.X/2, vp2.Y
    for pl, hl in pairs(chHl) do
        local ch = pl.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local valid = ch and hrp and hum and hum.Health > 0
        local dist = valid and (hrp.Position - Camera.CFrame.Position).Magnitude or math.huge
        if Ch.enabled and valid and dist <= Ch.maxDist then
            if hl.Adornee ~= ch then hl.Adornee = ch end
            hl.FillColor = Ch.fill; hl.OutlineColor = Ch.outline
            hl.FillTransparency = Ch.fillA; hl.OutlineTransparency = Ch.outlineA
            hl.Enabled = true
        else hl.Enabled = false end
        local l = chLn[pl]
        if l and Ln.enabled and valid and dist <= Ln.maxDist then
            local sp, on = Camera:WorldToViewportPoint(hrp.Position)
            if on then
                local fromPos
                if Ln.lineFrom == "bottom" then fromPos = Vector2.new(ox, oy)
                elseif Ln.lineFrom == "center" then fromPos = Vector2.new(ox, oy/2)
                else fromPos = Vector2.new(ox, 0) end
                l.From = fromPos; l.To = Vector2.new(sp.X, sp.Y)
                l.Color = Ln.color; l.Thickness = Ln.thick; l.Visible = true
            else l.Visible = false end
        elseif l then l.Visible = false end
    end

    -- Ore ESP
    if O.enabled then
        if O.auto and tick() - oLast >= O.interval then oreScan() end
        local vp3 = Camera.ViewportSize
        local cbx, cby = vp3.X/2, vp3.Y
        for i = #oCache, 1, -1 do
            local d = oCache[i]
            local m, p = d.Model, d.Part
            if not m.Parent or not p.Parent then
                pcall(function() d.Line:Remove() end)
                pcall(function() d.Tag:Remove() end)
                pcall(function() d.TagBg:Remove() end)
                table.remove(oCache, i)
            else
                local name = m.Name
                local pass = (name == "SulfurOre" and O.sulfur)
                          or (name == "MetalOre" and O.metal)
                          or (name == "StoneRock" and O.stone)
                local dist = (p.Position - Camera.CFrame.Position).Magnitude
                local inRange = dist <= O.maxDist
                local sp, on = Camera:WorldToViewportPoint(p.Position)
                local visible = pass and inRange and on and sp.Z > 0
                if d.Line then
                    if visible and O.showLines then
                        d.Line.From = Vector2.new(cbx, cby)
                        d.Line.To = Vector2.new(sp.X, sp.Y)
                        d.Line.Color = O.lineColor
                        d.Line.Thickness = O.lineThick
                        d.Line.Visible = true
                    else d.Line.Visible = false end
                end
                if d.Tag and d.TagBg then
                    if visible and O.showTags then
                        local label = name == "SulfurOre" and "Sulfur"
                                    or name == "MetalOre" and "Metal"
                                    or "Stone"
                        local txt = string.format("%s [%dm]", label, math.floor(dist))
                        d.Tag.Text = txt
                        d.Tag.Size = O.tagSize
                        d.Tag.Color = O.tagColor
                        d.Tag.Position = Vector2.new(sp.X, sp.Y - 4)
                        d.Tag.Visible = true
                        local tw = (#txt * O.tagSize * 0.55) + 8
                        local th = O.tagSize + 4
                        d.TagBg.Size = Vector2.new(tw, th)
                        d.TagBg.Position = Vector2.new(sp.X - tw/2, sp.Y - 4 - th/2)
                        d.TagBg.Color = O.tagBg
                        d.TagBg.Transparency = O.tagBgA
                        d.TagBg.Visible = true
                    else
                        d.Tag.Visible = false
                        d.TagBg.Visible = false
                    end
                end
            end
        end
    elseif renderFrame % 30 == 0 then
        for _, d in ipairs(oCache) do
            if d.Line then d.Line.Visible = false end
            if d.Tag then d.Tag.Visible = false end
            if d.TagBg then d.TagBg.Visible = false end
        end
    end
end))

-- ===== UI construction =====
makeTab("Combat", {"Aimbot"})
makeTab("Visuals", {"2D", "3D", "Chams&Lines", "Ore_ESP"})
makeTab("Misc")
makeTab("Settings")

local aS = makeSection("Aimbot", tabs["Combat"].pages["Aimbot"])
makeToggle(aS, "Enabled", false, function(v) Aimbot.enabled = v end)
makeSlider(aS, "FOV", 10, 800, 120, 1, function(v) Aimbot.fov = v end)
makeDropdown(aS, "Target Part", {"Head","HumanoidRootPart","UpperTorso"}, "Head", function(v) Aimbot.part = v end)
makeToggle(aS, "Team Check", true, function(v) Aimbot.team = v end)
makeToggle(aS, "Wall Check", false, function(v) Aimbot.wall = v end)
makeToggle(aS, "Show FOV", true, function(v) Aimbot.showFov = v end)
makeColor(aS, "FOV Color", Color3.fromRGB(255,255,255), function(v) Aimbot.color = v end)
makeSlider(aS, "FOV Transparency", 0, 1, 0.6, 0.01, function(v) Aimbot.alpha = v end)
makeSlider(aS, "FOV Thickness", 1, 6, 1, 1, function(v) Aimbot.thick = v end)
makeSlider(aS, "Smoothing", 0, 1, 0.35, 0.01, function(v) Aimbot.smooth = v end)

local aBot = makeSection("Bot Aimbot", tabs["Combat"].pages["Aimbot"])
makeToggle(aBot, "Target Bots", false, function(v) Aimbot.targetBots = v end)
makeDropdown(aBot, "Bot Part", {"Head","HumanoidRootPart","UpperTorso","Torso"}, "Head", function(v) Aimbot.botPart = v end)

local v2 = makeSection("2D ESP", tabs["Visuals"].pages["2D"])
makeToggle(v2, "Enabled", false, function(v) E2.enabled = v end)
makeToggle(v2, "Show Box", true, function(v) E2.showBox = v end)
makeToggle(v2, "Visibility Check", false, function(v) E2.vis = v end)
makeToggle(v2, "Outline", true, function(v) E2.outline = v end)
makeToggle(v2, "Fill", false, function(v) E2.fill = v end)
makeDropdown(v2, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E2.mode = v end)
makeColor(v2, "Custom Color", Color3.fromRGB(255,255,255), function(v) E2.custom = v end)
makeSlider(v2, "Line Thickness", 1, 6, 1, 1, function(v) E2.thick = v end)
makeSlider(v2, "Corner Length", 0, 1, 0.25, 0.01, function(v) E2.corner = v end)
makeSlider(v2, "Outline Thickness", 1, 8, 2, 1, function(v) E2.outlineThick = v end)
makeSlider(v2, "Fill Transparency", 0, 1, 0.5, 0.01, function(v) E2.fillAlpha = v end)
makeSlider(v2, "Max Distance", 200, 2500, 2500, 10, function(v) E2.maxDist = v end)

local v2b = makeSection("Bot ESP", tabs["Visuals"].pages["2D"])
makeToggle(v2b, "Enabled", false, function(v)
    Bots.enabled = v
    if not v then
        for m in pairs(botDraw) do botHide(botDraw[m]) end
    end
end)
makeToggle(v2b, "Show Box", true, function(v) Bots.showBox = v end)
makeToggle(v2b, "Show Lines", true, function(v) Bots.showLines = v end)
makeToggle(v2b, "Outline", true, function(v) Bots.outline = v end)
makeToggle(v2b, "Fill", false, function(v) Bots.fill = v end)
makeDropdown(v2b, "Line Origin", {"bottom","center","top"}, "bottom", function(v) Bots.lineFrom = v end)
makeDropdown(v2b, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) Bots.mode = v end)
makeColor(v2b, "Custom Color", Color3.fromRGB(255,255,255), function(v) Bots.custom = v end)
makeSlider(v2b, "Line Thickness", 1, 6, 1, 1, function(v) Bots.thick = v end)
makeSlider(v2b, "Corner Length", 0, 1, 0.25, 0.01, function(v) Bots.corner = v end)
makeSlider(v2b, "Outline Thickness", 1, 8, 2, 1, function(v) Bots.outlineThick = v end)
makeSlider(v2b, "Fill Transparency", 0, 1, 0.5, 0.01, function(v) Bots.fillAlpha = v end)
makeSlider(v2b, "Max Distance", 200, 2500, 2500, 10, function(v) Bots.maxDist = v end)

local v3 = makeSection("3D ESP", tabs["Visuals"].pages["3D"])
makeToggle(v3, "Enabled", false, function(v) E3.enabled = v end)
makeDropdown(v3, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E3.mode = v end)
makeColor(v3, "Custom Color", Color3.new(1,1,1), function(v) E3.custom = v end)
makeSlider(v3, "Line Thickness", 1, 6, 1, 1, function(v) E3.thick = v end)
makeToggle(v3, "Outline", true, function(v) E3.outline = v end)
makeSlider(v3, "Outline Thickness", 1, 8, 2, 1, function(v) E3.outlineThick = v end)
makeToggle(v3, "Depth Lines", true, function(v) E3.depth = v end)
makeToggle(v3, "Visibility Check", false, function(v) E3.vis = v end)
makeSlider(v3, "Max Distance", 200, 2500, 2500, 10, function(v) E3.maxDist = v end)
makeSlider(v3, "Padding", 0, 0.5, 0.05, 0.01, function(v) E3.pad = v end)
makeSlider(v3, "Smooth", 0, 1, 0.5, 0.01, function(v) E3.smooth = v end)
makeToggle(v3, "Ignore Accessories", true, function(v) E3.ignoreAcc = v end)
makeToggle(v3, "Ignore Tools", true, function(v) E3.ignoreTools = v end)

local pcl = tabs["Visuals"].pages["Chams&Lines"]
local cs = makeSection("Player Chams", pcl)
makeToggle(cs, "Enabled", false, function(v) Ch.enabled = v end)
makeColor(cs, "Fill Color", Color3.fromRGB(30,30,30), function(v) Ch.fill = v end)
makeColor(cs, "Outline Color", Color3.new(1,1,1), function(v) Ch.outline = v end)
makeSlider(cs, "Fill Transparency", 0, 1, 0.5, 0.01, function(v) Ch.fillA = v end)
makeSlider(cs, "Outline Transparency", 0, 1, 0, 0.01, function(v) Ch.outlineA = v end)
makeSlider(cs, "Max Distance", 200, 2500, 2500, 10, function(v) Ch.maxDist = v end)

local ls = makeSection("Player ESP Lines", pcl)
makeToggle(ls, "Enabled", false, function(v) Ln.enabled = v end)
makeDropdown(ls, "Line Origin", {"bottom","center","top"}, "bottom", function(v) Ln.lineFrom = v end)
makeColor(ls, "Line Color", Color3.new(1,1,1), function(v) Ln.color = v end)
makeSlider(ls, "Line Thickness", 1, 6, 1, 1, function(v) Ln.thick = v end)
makeSlider(ls, "Max Distance", 200, 2500, 2500, 10, function(v) Ln.maxDist = v end)

local os = makeSection("Ore ESP", tabs["Visuals"].pages["Ore_ESP"])
makeToggle(os, "Enabled", false, function(v) O.enabled = v; if v and #oCache == 0 then oreScan() end end)
makeToggle(os, "Sulfur Ore", true, function(v) O.sulfur = v end)
makeToggle(os, "Metal Ore", true, function(v) O.metal = v end)
makeToggle(os, "Stone Rock", true, function(v) O.stone = v end)
makeToggle(os, "Show Lines", true, function(v) O.showLines = v end)
makeColor(os, "Line Color", Color3.new(1,1,1), function(v) O.lineColor = v end)
makeSlider(os, "Line Thickness", 1, 6, 1, 1, function(v) O.lineThick = v end)
makeToggle(os, "Show Nametags", true, function(v) O.showTags = v end)
makeColor(os, "Tag Color", Color3.new(1,1,1), function(v) O.tagColor = v end)
makeColor(os, "Tag BG Color", Color3.fromRGB(10,10,10), function(v) O.tagBg = v end)
makeSlider(os, "Tag BG Transparency", 0, 1, 0.35, 0.01, function(v) O.tagBgA = v end)
makeSlider(os, "Tag Size", 10, 20, 12, 1, function(v) O.tagSize = v end)
makeToggle(os, "Auto Refresh", true, function(v) O.auto = v end)
makeSlider(os, "Scan Interval (sec)", 10, 300, 60, 1, function(v) O.interval = v end)
makeSlider(os, "Max Distance", 200, 2500, 2500, 10, function(v) O.maxDist = v end)
makeButton(os, "Refresh Now", function() oreScan() end)

local mS = makeSection("Misc", tabs["Misc"].page)
makeToggle(mS, "No Grass & Shadows", false, function(v)
    Misc.noGrass = v
    if v then noGrassAndShaders() else restoreLighting() end
end)
makeToggle(mS, "Anti Fog & Light", false, function(v)
    Misc.antiFog = v
    applyAntiFog()
end)

makeToggle(mS, "Hide My Body", false, function(v)
    HideBody.enabled = v
    if v then cacheBodyParts(); applyBodyVisibility() else restoreBodyVisibility() end
end)

makeToggle(mS, "Stretch Screen", false, function(v)
    Stretch.enabled = v
    applyStretch()
end)

local ratioFrame = new("Frame", { Parent=mS, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0 })
new("UICorner", { CornerRadius=UDim.new(0,6), Parent=ratioFrame })
new("UIPadding", { Parent=ratioFrame, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12) })
new("TextLabel", { Parent=ratioFrame, Size=UDim2.new(0.6,-6,1,0), BackgroundTransparency=1, Text="Stretch Ratio", Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left })

local ratioBox = new("TextBox", { Parent=ratioFrame, Size=UDim2.new(0.4,-12,1,-10), Position=UDim2.new(0.6,6,0,5), BackgroundColor3=C.panel, Text=string.format("%.2f", Stretch.ratio), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, ClearTextOnFocus=false })
new("UICorner", { CornerRadius=UDim.new(0,4), Parent=ratioBox })
new("UIStroke", { Color=C.stroke, Parent=ratioBox })

ratioBox.FocusLost:Connect(function()
    local v = tonumber(ratioBox.Text)
    if v then setStretchRatio(v) end
    ratioBox.Text = string.format("%.2f", Stretch.ratio)
end)

local stS = makeSection("Menu", tabs["Settings"].page)
local function unloadAll()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
    for p in pairs(e2Draw) do e2Remove(p) end
    for p in pairs(e3Cache) do e3Remove(p) end
    for m in pairs(botDraw) do botRemove(m) end
    for p in pairs(chHl) do chRemove(p) end
    oreClear()
    if fovCircle then pcall(function() fovCircle:Remove() end) end
    if miscConn then pcall(function() miscConn:Disconnect() end) end
    if stretchConn then pcall(function() stretchConn:Disconnect() end) end
    for _, g in ipairs(pickers) do pcall(function() g:Destroy() end) end
    pickers = {}
    pcall(function() Gui:Destroy() end)
end
makeButton(stS, "Unload", unloadAll)

selectTab("Visuals")

-- Сначала создаём плавающую кнопку
local OpenBtn = new("TextButton", {
    Parent=Gui, Size=UDim2.fromOffset(48,48),
    Position=UDim2.new(0,10,0,10),
    BackgroundColor3=C.bg, Text="",
    BorderSizePixel=0, AutoButtonColor=false,
    Visible=false
})
new("UICorner", { CornerRadius=UDim.new(1,0), Parent=OpenBtn })
new("UIStroke", { Color=C.stroke, Parent=OpenBtn })
local OpenImg = new("ImageLabel", {
    Parent=OpenBtn, Size=UDim2.new(1,-8,1,-8),
    Position=UDim2.new(0,4,0,4),
    BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit
})
new("UICorner", { CornerRadius=UDim.new(1,0), Parent=OpenImg })

-- Теперь вешаем клики (кнопка уже существует)
CloseBtn.MouseButton1Click:Connect(function() 
    Main.Visible = false
    OpenBtn.Visible = true 
end)
OpenBtn.MouseButton1Click:Connect(function()
    Main.Visible = true
    OpenBtn.Visible = false
end)

-- Перетаскивание меню
local drag, dS, sP
TopBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag = true; dS = i.Position; sP = Main.Position
    end
end)
local dragMove = UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dS
        Main.Position = UDim2.new(sP.X.Scale, sP.X.Offset + d.X, sP.Y.Scale, sP.Y.Offset + d.Y)
    end
end)
local dragEnd = UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)
addConn(dragMove); addConn(dragEnd)

-- Хоткей RightShift
addConn(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
        OpenBtn.Visible = not Main.Visible
    end
end))