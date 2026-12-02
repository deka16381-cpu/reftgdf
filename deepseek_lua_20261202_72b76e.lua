-- Cloud UI | optimized build
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local function safe(fn, ...)
    local ok, err = pcall(fn, ...)
    return ok, err
end

local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local isMobile = UIS.TouchEnabled

local function new(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    return o
end

local C = {
    bg = Color3.fromRGB(0,0,0), panel = Color3.fromRGB(10,10,10),
    elem = Color3.fromRGB(18,18,18), hover = Color3.fromRGB(28,28,28),
    accent = Color3.fromRGB(255,255,255), text = Color3.fromRGB(255,255,255),
    dim = Color3.fromRGB(120,120,120), stroke = Color3.fromRGB(30,30,30)
}

local LOGO = "rbxassetid://103534451144540"
local Gui = new("ScreenGui", {Name="CloudUI", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=parentGui})
if syn and syn.protect_gui then safe(syn.protect_gui, syn, Gui) end

-- Быстрый кэш игроков
local playerCache = {}
local function refreshPlayers()
    table.clear(playerCache)
    for _, p in ipairs(Players:GetPlayers()) do playerCache[#playerCache+1] = p end
end
refreshPlayers()
Players.PlayerAdded:Connect(function(p) playerCache[#playerCache+1] = p end)
Players.PlayerRemoving:Connect(function(p)
    for i = #playerCache, 1, -1 do if playerCache[i] == p then table.remove(playerCache, i) break end end
end)

-- HideBody с флагом изменений
local HideBody = {enabled=false}
local bodyParts = {}
local bodyDirty = false

local function cacheBodyParts()
    bodyParts = {}
    local ch = LP.Character; if not ch then return end
    for _, v in ipairs(ch:GetDescendants()) do
        if v:IsA("BasePart") then
            local n = string.lower(v.Name)
            if n:match("leg") or n:match("foot") or n:match("arm") or n:match("hand") or n:match("torso") or n:match("head") then
                if not (v.Parent and v.Parent:IsA("Tool")) then bodyParts[#bodyParts+1] = v end
            end
        end
    end
    bodyDirty = true
end

local function applyBody()
    for _, v in ipairs(bodyParts) do
        if v.Parent then v.LocalTransparencyModifier = 1; v.Transparency = 1 end
    end
end

local function restoreBody()
    for _, v in ipairs(bodyParts) do
        if v.Parent then v.LocalTransparencyModifier = 0; v.Transparency = 0 end
    end
end

LP.CharacterAdded:Connect(function()
    task.wait(0.2)
    cacheBodyParts()
    if HideBody.enabled then applyBody() end
end)
if LP.Character then cacheBodyParts() end

-- UI
local vp = Camera.ViewportSize
local W, H = 600, 400
if isMobile or vp.X < 700 then
    W = math.min(600, vp.X - 16)
    H = math.min(440, vp.Y - 16)
end

local Main = new("Frame", {Parent=Gui, Size=UDim2.fromOffset(W,H), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=C.bg, BorderSizePixel=0, ClipsDescendants=true})
new("UICorner", {CornerRadius=UDim.new(0,12), Parent=Main})
new("UIStroke", {Color=C.stroke, Thickness=1, Parent=Main})

local TopBar = new("Frame", {Parent=Main, Size=UDim2.new(1,0,0,40), BackgroundColor3=C.bg, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,12), Parent=TopBar})
new("Frame", {Parent=TopBar, Size=UDim2.new(1,0,0,12), Position=UDim2.new(0,0,1,-12), BackgroundColor3=C.bg, BorderSizePixel=0})

new("ImageLabel", {Parent=TopBar, Size=UDim2.fromOffset(28,28), Position=UDim2.new(0,12,0.5,-14), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("TextLabel", {Parent=TopBar, BackgroundTransparency=1, Position=UDim2.new(0,48,0,0), Size=UDim2.new(0,200,1,0), Font=Enum.Font.GothamBold, Text="CLOUD", TextColor3=C.text, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left})

local CloseBtn = new("TextButton", {Parent=TopBar, Size=UDim2.fromOffset(40,40), Position=UDim2.new(1,-40,0,0), BackgroundColor3=C.bg, Text="×", TextColor3=C.dim, Font=Enum.Font.Gotham, TextSize=22, BorderSizePixel=0, AutoButtonColor=false})
CloseBtn.MouseEnter:Connect(function() CloseBtn.TextColor3 = C.accent end)
CloseBtn.MouseLeave:Connect(function() CloseBtn.TextColor3 = C.dim end)

local Body = new("Frame", {Parent=Main, Size=UDim2.new(1,0,1,-40), Position=UDim2.new(0,0,0,40), BackgroundTransparency=1, BorderSizePixel=0})
local sidebarW = isMobile and 110 or 150
local Sidebar = new("Frame", {Parent=Body, Size=UDim2.new(0,sidebarW,1,0), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,10), Parent=Sidebar})
new("UIPadding", {Parent=Sidebar, PaddingTop=UDim.new(0,12), PaddingBottom=UDim.new(0,12), PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)})

local SideList = new("Frame", {Parent=Sidebar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1})
new("UIListLayout", {Parent=SideList, Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder})

local Right = new("Frame", {Parent=Body, Size=UDim2.new(1,-(sidebarW+16),1,-16), Position=UDim2.new(0,sidebarW+8,0,8), BackgroundTransparency=1, BorderSizePixel=0})
local SubBar = new("Frame", {Parent=Right, Size=UDim2.new(1,0,0,32), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,8), Parent=SubBar})
new("UIListLayout", {Parent=SubBar, FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder})
new("UIPadding", {Parent=SubBar, PaddingLeft=UDim.new(0,4), PaddingRight=UDim.new(0,4), PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4)})
local PageHost = new("Frame", {Parent=Right, Size=UDim2.new(1,0,1,-40), Position=UDim2.new(0,0,0,40), BackgroundTransparency=1, BorderSizePixel=0})

local tabs, activeTab, activeSub = {}, nil, nil

local function setSub(tn, sn)
    local t = tabs[tn]; if not t then return end
    for n, p in pairs(t.pages) do p.Visible = (n == sn) end
    for n, b in pairs(t.subBtns) do
        local on = n == sn
        b.BackgroundColor3 = on and C.hover or C.panel
        b.TextColor3 = on and C.accent or C.dim
    end
    activeSub = sn
end

local function selectTab(n)
    activeTab = n
    for k, t in pairs(tabs) do
        local on = k == n
        t.btn.BackgroundColor3 = on and C.hover or C.panel
        t.btn.TextColor3 = on and C.accent or C.dim
        t.page.Visible = on
        if t.subHolder then t.subHolder.Visible = on and #t.subList > 0 end
    end
    local t = tabs[n]
    if t and #t.subList > 0 then
        SubBar.Visible = true
        PageHost.Position = UDim2.new(0,0,0,40)
        PageHost.Size = UDim2.new(1,0,1,-40)
        setSub(n, t.subList[1])
    else
        SubBar.Visible = false
        PageHost.Position = UDim2.new(0,0,0,0)
        PageHost.Size = UDim2.new(1,0,1,0)
    end
end

local function makeTab(name, subs)
    local btn = new("TextButton", {Parent=SideList, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.panel, Text=name, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutoButtonColor=false})
    new("UICorner", {CornerRadius=UDim.new(0,6), Parent=btn})
    new("UIPadding", {Parent=btn, PaddingLeft=UDim.new(0,12)})
    local page = new("Frame", {Parent=PageHost, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
    local tab = {btn=btn, page=page, pages={}, subBtns={}, subList={}, subHolder=nil}
    if subs and #subs > 0 then
        local h = new("Frame", {Parent=SubBar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
        new("UIListLayout", {Parent=h, FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder})
        tab.subHolder = h
        for _, sn in ipairs(subs) do
            local sb = new("TextButton", {Parent=h, Size=UDim2.new(0,80,1,0), BackgroundColor3=C.panel, Text=sn, Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, BorderSizePixel=0, AutoButtonColor=false})
            new("UICorner", {CornerRadius=UDim.new(0,6), Parent=sb})
            local p = new("ScrollingFrame", {Parent=page, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=C.stroke, CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollingDirection=Enum.ScrollingDirection.Y})
            new("UIListLayout", {Parent=p, Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder})
            new("UIPadding", {Parent=p, PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,10)})
            p.Visible = false
            tab.pages[sn] = p; tab.subBtns[sn] = sb; tab.subList[#tab.subList+1] = sn
            sb.MouseButton1Click:Connect(function() setSub(name, sn) end)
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
    local h = new("Frame", {Parent=pp or getPage(), Size=UDim2.new(1,0,0,0), BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y})
    new("UIListLayout", {Parent=h, Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder})
    new("TextLabel", {Parent=h, Size=UDim2.new(1,0,0,18), BackgroundTransparency=1, Text=title, Font=Enum.Font.GothamBold, TextSize=12, TextColor3=C.accent, TextXAlignment=Enum.TextXAlignment.Left})
    return h
end

local function makeToggle(parent, text, default, cb)
    local state = default or false
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,6), Parent=f})
    new("UIPadding", {Parent=f, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)})
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-50,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local sw = new("Frame", {Parent=f, Size=UDim2.fromOffset(36,18), Position=UDim2.new(1,-36,0.5,-9), BackgroundColor3=state and C.accent or C.hover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0), Parent=sw})
    local knob = new("Frame", {Parent=sw, Size=UDim2.fromOffset(14,14), Position=state and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7), BackgroundColor3=state and C.bg or C.dim, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0), Parent=knob})
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    btn.MouseButton1Click:Connect(function()
        state = not state
        sw.BackgroundColor3 = state and C.accent or C.hover
        knob.Position = state and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7)
        knob.BackgroundColor3 = state and C.bg or C.dim
        if cb then safe(cb, state) end
    end)
    return {set=function(v)
        state=v
        sw.BackgroundColor3 = v and C.accent or C.hover
        knob.Position = v and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7)
        knob.BackgroundColor3 = v and C.bg or C.dim
    end}
end

local function makeSlider(parent, text, mn, mx, default, cb)
    local val = default or mn
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,44), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,6), Parent=f})
    new("UIPadding", {Parent=f, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6)})
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-50,0,16), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,50,0,16), Position=UDim2.new(1,-50,0,0), BackgroundTransparency=1, Text=tostring(val), Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right})
    local bar = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,4), Position=UDim2.new(0,0,0,28), BackgroundColor3=C.hover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,2), Parent=bar})
    local fill = new("Frame", {Parent=bar, Size=UDim2.new((val-mn)/(mx-mn),0,1,0), BackgroundColor3=C.accent, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,2), Parent=fill})
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local drag = false
    local function upd(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        val = math.floor((mn + (mx-mn)*rel)*100 + 0.5)/100
        fill.Size = UDim2.new(rel,0,1,0)
        vL.Text = tostring(val)
        if cb then safe(cb, val) end
    end
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true; upd(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            upd(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
    end)
    return {set=function(v) val=v; fill.Size=UDim2.new((v-mn)/(mx-mn),0,1,0); vL.Text=tostring(v) end}
end

local function makeButton(parent, text, cb)
    local b = new("TextButton", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, AutoButtonColor=false})
    new("UICorner", {CornerRadius=UDim.new(0,6), Parent=b})
    b.MouseEnter:Connect(function() b.BackgroundColor3 = C.hover end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = C.elem end)
    b.MouseButton1Click:Connect(function() if cb then safe(cb) end end)
    return b
end

local function makeDropdown(parent, text, opts, default, cb)
    local cur = default or opts[1]
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, ClipsDescendants=true})
    new("UICorner", {CornerRadius=UDim.new(0,6), Parent=f})
    new("UIPadding", {Parent=f, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)})
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-100,0,34), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,100,0,34), Position=UDim2.new(1,-100,0,0), BackgroundTransparency=1, Text=tostring(cur), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right})
    local lst = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,#opts*26), Position=UDim2.new(0,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, Visible=false})
    new("UIListLayout", {Parent=lst, SortOrder=Enum.SortOrder.LayoutOrder})
    local exp = false
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,0,34), BackgroundTransparency=1, Text=""})
    btn.MouseButton1Click:Connect(function()
        exp = not exp
        lst.Visible = exp
        f.Size = UDim2.new(1,0,0, exp and 34 + #opts*26 or 34)
    end)
    for _, opt in ipairs(opts) do
        local ob = new("TextButton", {Parent=lst, Size=UDim2.new(1,0,0,26), BackgroundColor3=C.elem, Text=tostring(opt), Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.text, BorderSizePixel=0, AutoButtonColor=false})
        new("UIPadding", {Parent=ob, PaddingLeft=UDim.new(0,12)})
        ob.MouseEnter:Connect(function() ob.BackgroundColor3 = C.hover end)
        ob.MouseLeave:Connect(function() ob.BackgroundColor3 = C.elem end)
        ob.MouseButton1Click:Connect(function()
            cur = opt
            vL.Text = tostring(opt)
            exp = false; lst.Visible = false; f.Size = UDim2.new(1,0,0,34)
            if cb then safe(cb, opt) end
        end)
    end
    return {set=function(v) cur=v; vL.Text=tostring(v) end}
end

local function makeColor(parent, text, default, cb)
    local col = default or Color3.new(1,1,1)
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,6), Parent=f})
    new("UIPadding", {Parent=f, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)})
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-34,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local box = new("Frame", {Parent=f, Size=UDim2.fromOffset(18,18), Position=UDim2.new(1,-18,0.5,-9), BackgroundColor3=col, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,4), Parent=box})
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local picking = false
    btn.MouseButton1Click:Connect(function()
        if picking then return end
        picking = true
        local g = new("ScreenGui", {Parent=parentGui, ResetOnSpawn=false})
        local fr = new("Frame", {Parent=g, Size=UDim2.fromOffset(200,140), Position=UDim2.new(0.5,-100,0.5,-70), BackgroundColor3=C.panel, BorderSizePixel=0})
        new("UICorner", {CornerRadius=UDim.new(0,10), Parent=fr})
        new("UIStroke", {Color=C.stroke, Parent=fr})
        new("TextLabel", {Parent=fr, Size=UDim2.new(1,0,0,24), BackgroundTransparency=1, Text="RGB", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12})
        local v = {r=col.R, g=col.G, b=col.B}
        for i, ch in ipairs({"r","g","b"}) do
            local tf = new("Frame", {Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,0,26+i*28), BackgroundColor3=C.elem, BorderSizePixel=0})
            new("UICorner", {CornerRadius=UDim.new(0,6), Parent=tf})
            new("TextLabel", {Parent=tf, Size=UDim2.new(0,20,1,0), BackgroundTransparency=1, Text=ch:upper(), TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12})
            local tb = new("TextBox", {Parent=tf, Size=UDim2.new(1,-24,1,0), Position=UDim2.new(0,24,0,0), BackgroundTransparency=1, Text=tostring(math.floor(v[ch]*255)), TextColor3=C.text, Font=Enum.Font.Gotham, TextSize=12, ClearTextOnFocus=false})
            tb.FocusLost:Connect(function()
                local n = tonumber(tb.Text) or 0
                v[ch] = math.clamp(n,0,255)/255
                box.BackgroundColor3 = Color3.new(v.r,v.g,v.b)
                if cb then safe(cb, box.BackgroundColor3) end
            end)
        end
        local ob = new("TextButton", {Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,1,-32), BackgroundColor3=C.accent, Text="OK", TextColor3=C.bg, Font=Enum.Font.GothamBold, TextSize=12, BorderSizePixel=0, AutoButtonColor=false})
        new("UICorner", {CornerRadius=UDim.new(0,6), Parent=ob})
        ob.MouseButton1Click:Connect(function() g:Destroy(); picking = false end)
    end)
    return {set=function(v) box.BackgroundColor3 = v end}
end

-- Gameplay logic (упрощённое, без повторяющихся сканов)
local Misc = {noGrass=false, antiFog=false}
local fogConn
local function antiFogLight()
    Lighting.FogEnd = 1e9; Lighting.FogStart = 0; Lighting.TimeOfDay = "12:00:00"
    Lighting.Brightness = 5; Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
    Lighting.Ambient = Color3.fromRGB(255,255,255); Lighting.GlobalShadows = false
end
local function applyAntiFog()
    if not Misc.antiFog then
        if fogConn then fogConn:Disconnect(); fogConn = nil end
        return
    end
    antiFogLight()
    if not fogConn then fogConn = RunService.RenderStepped:Connect(antiFogLight) end
end

local Stretch = {enabled=false, ratio=0.65}
local stretchConn
local function applyStretch()
    if stretchConn then stretchConn:Disconnect(); stretchConn = nil end
    if not Stretch.enabled then return end
    stretchConn = RunService.RenderStepped:Connect(function()
        local cam = Workspace.CurrentCamera
        if cam then cam.CFrame = cam.CFrame * CFrame.new(0,0,0, 1,0,0, 0,Stretch.ratio,0, 0,0,1) end
    end)
end

-- Aimbot
local Aimbot = {enabled=false, fov=120, part="Head", team=true, wall=false, showFov=true, color=Color3.new(1,1,1), alpha=0.6, thick=1}
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = Aimbot.thick; fovCircle.Color = Aimbot.color; fovCircle.Transparency = Aimbot.alpha
fovCircle.Filled = false; fovCircle.NumSides = 60

local function aimVisible(part)
    local p = RaycastParams.new()
    p.FilterType = Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances = {LP.Character, Camera}
    local r = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, p)
    return (not r) or r.Instance:IsDescendantOf(part.Parent)
end

local function aimTarget()
    local vp2 = Camera.ViewportSize
    local c = Vector2.new(vp2.X/2, vp2.Y/2)
    local best, bd = nil, Aimbot.fov
    for _, p in ipairs(playerCache) do
        if p ~= LP then
            local ch = p.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local teamOK = not Aimbot.team or p.Team == nil or p.Team ~= LP.Team
                if teamOK then
                    local part = ch:FindFirstChild(Aimbot.part) or ch:FindFirstChild("HumanoidRootPart")
                    if part and (not Aimbot.wall or aimVisible(part)) then
                        local sp, vis = Camera:WorldToViewportPoint(part.Position)
                        if vis then
                            local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
                            if d < bd then bd = d; best = part end
                        end
                    end
                end
            end
        end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    fovCircle.Visible = Aimbot.showFov
    if Aimbot.showFov then
        local v = Camera.ViewportSize
        fovCircle.Position = Vector2.new(v.X/2, v.Y/2)
        fovCircle.Radius = Aimbot.fov
        fovCircle.Color = Aimbot.color
        fovCircle.Transparency = Aimbot.alpha
        fovCircle.Thickness = Aimbot.thick
    end
    if Aimbot.enabled and not UIS:GetFocusedTextBox() then
        local t = aimTarget()
        if t then Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Position) end
    end
end)

-- Silent Aim (упрощённый: убран fire-comp и лишние буферы, оставлен ping/smooth)
local Silent = {enabled=false, fovBase=250, fovMove=350, team=true, hitbox="Head", fallback="UpperTorso", useFallback=true, smooth=4, yComp=true, ping=true, los=true, manual=0.15}
local vBuf, mBuf, pBuf = {}, {}, {}
local snap = {}

local function push(tbl, k, v, m)
    tbl[k] = tbl[k] or {}
    table.insert(tbl[k], v)
    while #tbl[k] > m do table.remove(tbl[k], 1) end
end
local function avg(tbl, k)
    local b = tbl[k]; if not b or #b == 0 then return nil end
    local s = Vector3.zero
    for _, v in ipairs(b) do s = s + v end
    return s / #b
end
local function pingAvg()
    local ok, p = pcall(function() return LP:GetNetworkPing()*1000 end)
    if not ok or not p or p <= 0 then return 0 end
    push(pBuf, "p", p, 30)
    local b = pBuf["p"]; local s = 0
    for _, v in ipairs(b) do s = s + v end
    return s / #b
end
local function alive(p)
    local c = p.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end
local function losCheck(from, target)
    local p = RaycastParams.new()
    p.FilterType = Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances = {LP.Character, Camera}
    p.IgnoreWater = true
    local r = Workspace:Raycast(from, target.Position - from, p)
    return (not r) or r.Instance == target or r.Instance:IsDescendantOf(target.Parent)
end
local function curFov()
    if not Silent.dynamic then return Silent.fovBase end
    local c = LP.Character; if not c then return Silent.fovBase end
    local h = c:FindFirstChildOfClass("Humanoid")
    if h and h.MoveDirection.Magnitude > 0.1 then return Silent.fovMove end
    return Silent.fovBase
end
local function silentTarget()
    local fov = curFov()
    local best, bd = nil, fov
    local vp2 = Camera.ViewportSize
    local center = Vector2.new(vp2.X/2, vp2.Y/2)
    local origin = Camera.CFrame.Position
    for _, pl in ipairs(playerCache) do
        if pl ~= LP and (not Silent.team or pl.Team ~= LP.Team) and alive(pl) then
            local hp = pl.Character:FindFirstChild(Silent.hitbox)
            if not hp and Silent.useFallback then hp = pl.Character:FindFirstChild(Silent.fallback) end
            if hp then
                local use = hp
                if Silent.los and not losCheck(origin, hp) then
                    if Silent.useFallback and hp.Name == Silent.hitbox then
                        local fb = pl.Character:FindFirstChild(Silent.fallback)
                        if fb and losCheck(origin, fb) then use = fb else use = nil end
                    else use = nil end
                end
                if use then
                    local sp, on = Camera:WorldToViewportPoint(use.Position)
                    if on then
                        local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if d < bd then bd = d; best = use end
                    end
                end
            end
        end
    end
    return best
end
local function predict(part)
    local k = part.Parent and part.Parent.Name or tostring(part)
    local s = snap[k]
    local base = s and s.pos + s.vel * math.min(tick()-s.time, 0.5) or part.Position
    local v = avg(vBuf, k) or part.AssemblyLinearVelocity
    local p = base + v * ((Silent.ping and pingAvg()/1000 or 0) + Silent.manual)
    if Silent.yComp then p = Vector3.new(p.X, p.Y + 0.5*196.2*0.04, p.Z) end
    return p
end
local function updSnap(part)
    local k = part.Parent and part.Parent.Name or tostring(part)
    snap[k] = {pos=part.Position, vel=part.AssemblyLinearVelocity, time=tick()}
end
local function silentBuffers()
    for _, pl in ipairs(playerCache) do
        if pl ~= LP then
            local c = pl.Character
            if c then
                local part = c:FindFirstChild(Silent.hitbox)
                if part then
                    push(vBuf, c.Name, part.AssemblyLinearVelocity, Silent.smooth)
                    updSnap(part)
                end
            end
        end
    end
end

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local m = getnamecallmethod()
    if not Silent.enabled then return oldNamecall(self, ...) end
    if m == "Fire" or m == "Raycast" then
        local t = silentTarget()
        if t then
            local a = {...}
            local pr = predict(t)
            if m == "Fire" then a[1] = pr
            elseif typeof(a[1]) == "Vector3" then a[1] = pr end
            return oldNamecall(self, unpack(a))
        end
    end
    return oldNamecall(self, ...)
end)

local bufFrame = 0
RunService.RenderStepped:Connect(function()
    bufFrame = bufFrame + 1
    if bufFrame % 2 == 0 then silentBuffers() end
end)

-- ESPs (упрощено)
local CM = {White=Color3.new(1,1,1), Red=Color3.fromRGB(255,50,50), Green=Color3.fromRGB(50,255,50), Cyan=Color3.new(0,1,1), Purple=Color3.fromRGB(180,0,255), Custom=Color3.new(1,1,1)}
local E2 = {enabled=false, showBox=true, mode="White", custom=Color3.new(1,1,1), thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5, corner=0.25}
local e2Draw = {}
local function e2Add(p)
    if p == LP or e2Draw[p] then return end
    local d = {Fill=Drawing.new("Square"), Line={}, Outline={}}
    for i=1,8 do
        d.Line[i] = Drawing.new("Line"); d.Line[i].Visible=false
        d.Outline[i] = Drawing.new("Line"); d.Outline[i].Visible=false; d.Outline[i].Color=Color3.new()
    end
    d.Fill.Filled = true; d.Fill.Visible = false
    e2Draw[p] = d
end
local function e2Remove(p)
    local d = e2Draw[p]; if not d then return end
    d.Fill:Remove()
    for i=1,8 do d.Line[i]:Remove(); d.Outline[i]:Remove() end
    e2Draw[p] = nil
end
for _, p in ipairs(playerCache) do e2Add(p) end
Players.PlayerAdded:Connect(e2Add)
Players.PlayerRemoving:Connect(e2Remove)

local E3 = {enabled=false, mode="White", custom=Color3.new(1,1,1), thick=1, outline=true, outlineThick=2, depth=true, vis=false, maxDist=500, pad=0.05, smooth=0.5}
local e3Cache = {}
local e3Edges = {{1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8}}
local CORE = {Head=true, Torso=true, UpperTorso=true, LowerTorso=true}
local function e3Add(p)
    if p == LP or e3Cache[p] then return end
    local t = {inner={}, outer={}, s=nil, parts=nil, ch=nil}
    for i=1,12 do
        t.inner[i] = Drawing.new("Line"); t.inner[i].Visible=false
        t.outer[i] = Drawing.new("Line"); t.outer[i].Visible=false; t.outer[i].Color=Color3.new()
    end
    e3Cache[p] = t
end
local function e3Remove(p)
    local t = e3Cache[p]; if not t then return end
    for i=1,12 do safe(function() t.inner[i]:Remove() end); safe(function() t.outer[i]:Remove() end) end
    e3Cache[p] = nil
end
local function e3Parts(ch)
    local parts = {}
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 0.95 and CORE[d.Name] then
            parts[#parts+1] = d
        end
    end
    return parts
end
local function e3Bounds(parts)
    local mnX,mxX,mnY,mxY,mnZ,mxZ, any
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
    return {cx=(mnX+mxX)/2, cz=(mnZ+mxZ)/2, hw=(mxX-mnX)/2+E3.pad, hd=(mxZ-mnZ)/2+E3.pad, top=mxY+E3.pad, bot=mnY-E3.pad}
end
local function e3Corners(b)
    local o = {}
    for i, s in ipairs({{-1,-1},{1,-1},{1,1},{-1,1}}) do
        local x = b.cx + s[1]*b.hw
        local z = b.cz + s[2]*b.hd
        local a, oa = Camera:WorldToViewportPoint(Vector3.new(x, b.top, z))
        if not oa then return nil end
        local c, oc = Camera:WorldToViewportPoint(Vector3.new(x, b.bot, z))
        if not oc then return nil end
        o[i] = Vector2.new(a.X,a.Y)
        o[i+4] = Vector2.new(c.X,c.Y)
    end
    return o
end
local function e3Hide(t)
    for i=1,12 do t.inner[i].Visible=false; t.outer[i].Visible=false end
end
for _, p in ipairs(playerCache) do e3Add(p) end
Players.PlayerAdded:Connect(e3Add)
Players.PlayerRemoving:Connect(e3Remove)

local Ch = {enabled=false, fill=Color3.fromRGB(30,30,30), outline=Color3.new(1,1,1), fillA=0.5, outlineA=0}
local Ln = {enabled=false, color=Color3.new(1,1,1), thick=1, maxDist=1000}
local chHl, chLn = {}, {}
local function chSetup(p)
    if p == LP or chHl[p] then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = Ch.fill; hl.OutlineColor = Ch.outline
    hl.FillTransparency = Ch.fillA; hl.OutlineTransparency = Ch.outlineA
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = p.Character; hl.Parent = parentGui; hl.Enabled = false
    chHl[p] = hl
    local l = Drawing.new("Line"); l.Visible=false
    chLn[p] = l
    p.CharacterAdded:Connect(function(c) hl.Adornee = c end)
end
local function chRemove(p)
    if chHl[p] then chHl[p]:Destroy(); chHl[p]=nil end
    if chLn[p] then chLn[p]:Remove(); chLn[p]=nil end
end
for _, p in ipairs(playerCache) do chSetup(p) end
Players.PlayerAdded:Connect(chSetup)
Players.PlayerRemoving:Connect(chRemove)

local O = {enabled=false, sulfur=true, metal=true, stone=true, fill=Color3.new(1,1,1), outline=Color3.new(0,0,0), fillA=0.5, outlineA=0, showLines=true, lineColor=Color3.new(0,0,0), lineThick=1, auto=true, interval=60}
local oCache = {}
local oLast = 0
local ORE = {SulfurOre=true, MetalOre=true, StoneRock=true}
local function oreScan()
    for _, v in ipairs(oCache) do
        if v.Highlight then v.Highlight:Destroy() end
        if v.Line then v.Line:Remove() end
    end
    table.clear(oCache)
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and ORE[obj.Name] then
            local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if part then
                local l = Drawing.new("Line"); l.Visible=false
                local hl = Instance.new("Highlight")
                hl.FillColor = O.fill; hl.OutlineColor = O.outline
                hl.FillTransparency = O.fillA; hl.OutlineTransparency = O.outlineA
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Adornee = obj; hl.Enabled = false; hl.Parent = obj
                oCache[#oCache+1] = {Model=obj, Part=part, Line=l, Highlight=hl}
            end
        end
    end
    oLast = tick()
end

local renderFrame = 0
RunService.RenderStepped:Connect(function(dt)
    renderFrame = renderFrame + 1

    -- 2D ESP
    if E2.enabled and E2.showBox then
        local color = E2.mode == "Custom" and E2.custom or (CM[E2.mode] or Color3.new())
        for pl, d in pairs(e2Draw) do
            local ch = pl.Character
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local hd = ch and ch:FindFirstChild("Head")
            if hrp and hum and hd and hum.Health > 0 then
                local hp, oh = Camera:WorldToViewportPoint(hd.Position + Vector3.new(0,0.5,0))
                local rp, orr = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,2.5,0))
                if oh or orr then
                    local h = math.abs(rp.Y - hp.Y)
                    local w = h * 0.55
                    local cx = (hp.X + rp.X) / 2
                    local x = cx - w/2
                    local y = math.min(hp.Y, rp.Y)
                    local cX = w * E2.corner
                    local cY = h * E2.corner
                    local cr = {
                        {Vector2.new(x,y), Vector2.new(x+cX,y)},
                        {Vector2.new(x,y), Vector2.new(x,y+cY)},
                        {Vector2.new(x+w,y), Vector2.new(x+w-cX,y)},
                        {Vector2.new(x+w,y), Vector2.new(x+w,y+cY)},
                        {Vector2.new(x,y+h), Vector2.new(x+cX,y+h)},
                        {Vector2.new(x,y+h), Vector2.new(x,y+h-cY)},
                        {Vector2.new(x+w,y+h), Vector2.new(x+w-cX,y+h)},
                        {Vector2.new(x+w,y+h), Vector2.new(x+w,y+h-cY)},
                    }
                    if E2.fill then
                        d.Fill.Size = Vector2.new(w,h); d.Fill.Position = Vector2.new(x,y)
                        d.Fill.Color = color; d.Fill.Transparency = E2.fillAlpha; d.Fill.Visible = true
                    else d.Fill.Visible = false end
                    for i=1,8 do
                        d.Line[i].From=cr[i][1]; d.Line[i].To=cr[i][2]
                        d.Line[i].Color=color; d.Line[i].Thickness=E2.thick; d.Line[i].Visible=true
                        if E2.outline then
                            d.Outline[i].From=cr[i][1]; d.Outline[i].To=cr[i][2]
                            d.Outline[i].Thickness=E2.outlineThick; d.Outline[i].Visible=true
                        else d.Outline[i].Visible=false end
                    end
                else
                    d.Fill.Visible = false
                    for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
                end
            else
                d.Fill.Visible = false
                for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
            end
        end
    end

    -- 3D ESP (только раз в 2 кадра)
    if renderFrame % 2 == 0 then
        local c3 = E3.mode == "Custom" and E3.custom or (CM[E3.mode] or Color3.new())
        for pl, t in pairs(e3Cache) do
            local ch = pl.Character
            local ok = E3.enabled and ch and ch:FindFirstChild("HumanoidRootPart") and ch:FindFirstChildOfClass("Humanoid")
            if ok then
                if t.ch ~= ch then t.ch = ch; t.parts = e3Parts(ch) end
                local raw = e3Bounds(t.parts)
                if raw then
                    t.s = t.s and {cx=t.s.cx+(raw.cx-t.s.cx)*0.5, cz=t.s.cz+(raw.cz-t.s.cz)*0.5, hw=t.s.hw+(raw.hw-t.s.hw)*0.5, hd=t.s.hd+(raw.hd-t.s.hd)*0.5, top=t.s.top+(raw.top-t.s.top)*0.5, bot=t.s.bot+(raw.bot-t.s.bot)*0.5} or raw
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
                            else t.inner[i].Visible=false; t.outer[i].Visible=false end
                        end
                    else e3Hide(t) end
                else e3Hide(t); t.s=nil end
            else e3Hide(t); t.s=nil end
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
        hl.Enabled = Ch.enabled and valid
        if hl.Enabled then
            if hl.Adornee ~= ch then hl.Adornee = ch end
            hl.FillColor = Ch.fill; hl.OutlineColor = Ch.outline
            hl.FillTransparency = Ch.fillA; hl.OutlineTransparency = Ch.outlineA
        end
        local l = chLn[pl]
        if l then
            if Ln.enabled and valid then
                local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                if dist <= Ln.maxDist then
                    local sp, on = Camera:WorldToViewportPoint(hrp.Position)
                    if on then
                        l.From = Vector2.new(ox,oy); l.To = Vector2.new(sp.X, sp.Y)
                        l.Color = Ln.color; l.Thickness = Ln.thick; l.Visible = true
                    else l.Visible = false end
                else l.Visible = false end
            else l.Visible = false end
        end
    end

    -- Ore ESP
    if O.enabled then
        if O.auto and tick() - oLast >= O.interval then oreScan() end
        local vp3 = Camera.ViewportSize
        local cb = Vector2.new(vp3.X/2, vp3.Y)
        for i=#oCache,1,-1 do
            local data = oCache[i]
            local m, p = data.Model, data.Part
            if not m.Parent or not p.Parent then
                data.Line:Remove(); data.Highlight:Destroy()
                table.remove(oCache, i)
            else
                local pass = (m.Name == "SulfurOre" and O.sulfur) or (m.Name == "MetalOre" and O.metal) or (m.Name == "StoneRock" and O.stone)
                data.Highlight.Enabled = pass
                data.Highlight.FillColor = O.fill; data.Highlight.OutlineColor = O.outline
                data.Highlight.FillTransparency = O.fillA; data.Highlight.OutlineTransparency = O.outlineA
                if O.showLines and pass then
                    local sp, on = Camera:WorldToViewportPoint(p.Position)
                    if on then
                        data.Line.From = cb; data.Line.To = Vector2.new(sp.X, sp.Y)
                        data.Line.Color = O.lineColor; data.Line.Thickness = O.lineThick; data.Line.Visible = true
                    else data.Line.Visible = false end
                else data.Line.Visible = false end
            end
        end
    else
        for _, data in ipairs(oCache) do
            data.Highlight.Enabled = false; data.Line.Visible = false
        end
    end
end)

-- Build UI tabs
makeTab("Combat", {"Aimbot", "Silent Aim"})
makeTab("Visuals", {"2D", "3D", "Chams&Lines", "Ore_ESP"})
makeTab("Misc")
makeTab("Settings")

local aS = makeSection("Aimbot", tabs["Combat"].pages["Aimbot"])
makeToggle(aS, "Enabled", false, function(v) Aimbot.enabled = v end)
makeSlider(aS, "FOV", 10, 800, 120, function(v) Aimbot.fov = v end)
makeDropdown(aS, "Target Part", {"Head","HumanoidRootPart","UpperTorso"}, "Head", function(v) Aimbot.part = v end)
makeToggle(aS, "Team Check", true, function(v) Aimbot.team = v end)
makeToggle(aS, "Wall Check", false, function(v) Aimbot.wall = v end)
makeToggle(aS, "Show FOV", true, function(v) Aimbot.showFov = v end)
makeColor(aS, "FOV Color", Color3.new(1,1,1), function(v) Aimbot.color = v end)
makeSlider(aS, "FOV Transparency", 0, 1, 0.6, function(v) Aimbot.alpha = v end)
makeSlider(aS, "FOV Thickness", 1, 6, 1, function(v) Aimbot.thick = v end)

local sS = makeSection("Silent Aim", tabs["Combat"].pages["Silent Aim"])
makeToggle(sS, "Enabled", false, function(v) Silent.enabled = v end)
makeSlider(sS, "Base FOV", 10, 800, 250, function(v) Silent.fovBase = v end)
makeSlider(sS, "Moving FOV", 10, 800, 350, function(v) Silent.fovMove = v end)
makeToggle(sS, "Dynamic FOV", true, function(v) Silent.dynamic = v end)
makeToggle(sS, "Team Check", true, function(v) Silent.team = v end)
makeDropdown(sS, "Hitbox", {"Head","UpperTorso","HumanoidRootPart","Torso"}, "Head", function(v) Silent.hitbox = v end)
makeDropdown(sS, "Fallback Hitbox", {"UpperTorso","Head","HumanoidRootPart"}, "UpperTorso", function(v) Silent.fallback = v end)
makeToggle(sS, "Use Fallback", true, function(v) Silent.useFallback = v end)
makeSlider(sS, "Smooth Frames", 1, 20, 4, function(v) Silent.smooth = v end)
makeToggle(sS, "Y Compensation", true, function(v) Silent.yComp = v end)
makeToggle(sS, "Adaptive Ping", true, function(v) Silent.ping = v end)
makeToggle(sS, "Line Of Sight", true, function(v) Silent.los = v end)
makeSlider(sS, "Manual Comp", 0, 1, 0.15, function(v) Silent.manual = v end)

local v2 = makeSection("2D ESP", tabs["Visuals"].pages["2D"])
makeToggle(v2, "Enabled", false, function(v) E2.enabled = v end)
makeToggle(v2, "Show Box", true, function(v) E2.showBox = v end)
makeToggle(v2, "Outline", true, function(v) E2.outline = v end)
makeToggle(v2, "Fill", false, function(v) E2.fill = v end)
makeDropdown(v2, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E2.mode = v end)
makeColor(v2, "Custom Color", Color3.new(1,1,1), function(v) E2.custom = v end)
makeSlider(v2, "Line Thickness", 1, 6, 1, function(v) E2.thick = v end)
makeSlider(v2, "Corner Length", 0, 1, 0.25, function(v) E2.corner = v end)
makeSlider(v2, "Outline Thickness", 1, 8, 2, function(v) E2.outlineThick = v end)
makeSlider(v2, "Fill Transparency", 0, 1, 0.5, function(v) E2.fillAlpha = v end)

local v3 = makeSection("3D ESP", tabs["Visuals"].pages["3D"])
makeToggle(v3, "Enabled", false, function(v) E3.enabled = v end)
makeDropdown(v3, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E3.mode = v end)
makeColor(v3, "Custom Color", Color3.new(1,1,1), function(v) E3.custom = v end)
makeSlider(v3, "Line Thickness", 1, 6, 1, function(v) E3.thick = v end)
makeToggle(v3, "Outline", true, function(v) E3.outline = v end)
makeSlider(v3, "Outline Thickness", 1, 8, 2, function(v) E3.outlineThick = v end)
makeToggle(v3, "Depth Lines", true, function(v) E3.depth = v end)
makeSlider(v3, "Max Distance", 50, 3000, 500, function(v) E3.maxDist = v end)
makeSlider(v3, "Padding", 0, 0.5, 0.05, function(v) E3.pad = v end)

local pcl = tabs["Visuals"].pages["Chams&Lines"]
local cs = makeSection("Player Chams", pcl)
makeToggle(cs, "Enabled", false, function(v) Ch.enabled = v end)
makeColor(cs, "Fill Color", Color3.fromRGB(30,30,30), function(v) Ch.fill = v end)
makeColor(cs, "Outline Color", Color3.new(1,1,1), function(v) Ch.outline = v end)
makeSlider(cs, "Fill Transparency", 0, 1, 0.5, function(v) Ch.fillA = v end)
makeSlider(cs, "Outline Transparency", 0, 1, 0, function(v) Ch.outlineA = v end)

local ls = makeSection("Player ESP Lines", pcl)
makeToggle(ls, "Enabled", false, function(v) Ln.enabled = v end)
makeColor(ls, "Line Color", Color3.new(1,1,1), function(v) Ln.color = v end)
makeSlider(ls, "Line Thickness", 1, 6, 1, function(v) Ln.thick = v end)
makeSlider(ls, "Max Distance", 100, 5000, 1000, function(v) Ln.maxDist = v end)

local os = makeSection("Ore ESP", tabs["Visuals"].pages["Ore_ESP"])
makeToggle(os, "Enabled", false, function(v) O.enabled = v; if v and #oCache == 0 then oreScan() end end)
makeToggle(os, "Sulfur Ore", true, function(v) O.sulfur = v end)
makeToggle(os, "Metal Ore", true, function(v) O.metal = v end)
makeToggle(os, "Stone Rock", true, function(v) O.stone = v end)
makeColor(os, "Chams Color", Color3.new(1,1,1), function(v) O.fill = v end)
makeColor(os, "Outline Color", Color3.new(0,0,0), function(v) O.outline = v end)
makeSlider(os, "Fill Transparency", 0, 1, 0.5, function(v) O.fillA = v end)
makeSlider(os, "Outline Transparency", 0, 1, 0, function(v) O.outlineA = v end)
makeToggle(os, "Show Lines", true, function(v) O.showLines = v end)
makeColor(os, "Line Color", Color3.new(0,0,0), function(v) O.lineColor = v end)
makeSlider(os, "Line Thickness", 1, 6, 1, function(v) O.lineThick = v end)
makeToggle(os, "Auto Refresh", true, function(v) O.auto = v end)
makeSlider(os, "Scan Interval", 10, 300, 60, function(v) O.interval = v end)
makeButton(os, "Refresh Now", oreScan)

local mS = makeSection("Misc", tabs["Misc"].page)
makeToggle(mS, "No Grass & Shadows", false, function(v)
    Misc.noGrass = v
    if v then
        local Terrain = Workspace:FindFirstChildOfClass("Terrain")
        if Terrain and sethiddenproperty then safe(sethiddenproperty, Terrain, "Decoration", false) end
        Lighting.GlobalShadows = false
    end
end)
makeToggle(mS, "Anti Fog & Light", false, function(v) Misc.antiFog = v; applyAntiFog() end)
makeToggle(mS, "Hide My Body", false, function(v)
    HideBody.enabled = v
    if v then cacheBodyParts(); applyBody() else restoreBody() end
end)
makeToggle(mS, "Stretch Screen", false, function(v) Stretch.enabled = v; applyStretch() end)

local ratioFrame = new("Frame", {Parent=mS, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,6), Parent=ratioFrame})
new("UIPadding", {Parent=ratioFrame, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)})
new("TextLabel", {Parent=ratioFrame, Size=UDim2.new(0.6,-6,1,0), BackgroundTransparency=1, Text="Stretch Ratio", Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
local ratioBox = new("TextBox", {Parent=ratioFrame, Size=UDim2.new(0.4,-12,1,-10), Position=UDim2.new(0.6,6,0,5), BackgroundColor3=C.panel, Text=string.format("%.2f", Stretch.ratio), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, ClearTextOnFocus=false})
new("UICorner", {CornerRadius=UDim.new(0,4), Parent=ratioBox})
new("UIStroke", {Color=C.stroke, Parent=ratioBox})
ratioBox.FocusLost:Connect(function()
    local v = tonumber(ratioBox.Text)
    if v then Stretch.ratio = math.clamp(v, 0.2, 2.0); ratioBox.Text = string.format("%.2f", Stretch.ratio)
    else ratioBox.Text = string.format("%.2f", Stretch.ratio) end
end)

local stS = makeSection("Menu", tabs["Settings"].page)
makeButton(stS, "Unload", function() Gui:Destroy() end)

selectTab("Visuals")

-- Drag menu
local drag, dS, sP
TopBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag = true; dS = i.Position; sP = Main.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dS
        Main.Position = UDim2.new(sP.X.Scale, sP.X.Offset + d.X, sP.Y.Scale, sP.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end)