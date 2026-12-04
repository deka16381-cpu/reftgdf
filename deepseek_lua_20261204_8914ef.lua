-- face.lua | Cloud | Delta Executor
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Camera = Workspace.CurrentCamera
local LP = Players.LocalPlayer
local UIS = game:GetService("UserInputService")

local HideBody = {enabled = false}
local bodyParts = {}

local function cacheBodyParts()
    bodyParts = {}
    local ch = LP.Character
    if not ch then return end
    for _, v in ipairs(ch:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("MeshPart") then
            local name = string.lower(v.Name)
            local parentName = v.Parent and string.lower(v.Parent.Name) or ""
            local isBodyPart = name:match("leg") or name:match("foot") or name:match("arm") or name:match("hand") or name:match("torso") or name:match("head") or parentName:match("legs")
            local isWeapon = v.Parent and v.Parent:IsA("Tool")
            if isBodyPart and not isWeapon then
                table.insert(bodyParts, v)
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
            v.Transparency = 0
        end
    end
end

RunService.RenderStepped:Connect(function()
    if HideBody.enabled then applyBodyVisibility() end
end)

LP.CharacterAdded:Connect(function()
    task.wait(0.2)
    cacheBodyParts()
    if HideBody.enabled then applyBodyVisibility() end
end)

if LP.Character then cacheBodyParts() end

local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local isMobile = UIS.TouchEnabled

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

local Gui = new("ScreenGui", {Name="CloudUI", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=parentGui})
if syn and syn.protect_gui then syn.protect_gui(Gui) end

local vp = Camera.ViewportSize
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
new("UICorner", {CornerRadius=UDim.new(0,12), Parent=Main})
new("UIStroke", {Color=C.stroke, Thickness=1, Parent=Main})

local TopBar = new("Frame", {Parent=Main, Size=UDim2.new(1,0,0,40), BackgroundColor3=C.bg, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,12), Parent=TopBar})
new("Frame", {Parent=TopBar, Size=UDim2.new(1,0,0,12), Position=UDim2.new(0,0,1,-12), BackgroundColor3=C.bg, BorderSizePixel=0})

local LogoTop = new("ImageLabel", {
    Parent=TopBar, Size=UDim2.fromOffset(28,28),
    Position=UDim2.new(0,12,0.5,-14),
    BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit
})
new("UICorner", {CornerRadius=UDim.new(1,0), Parent=LogoTop})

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

local sidebarW = isMobile and 110 or 150
local Sidebar = new("Frame", {Parent=Body, Size=UDim2.new(0,sidebarW,1,0), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,10), Parent=Sidebar})
new("UIPadding", {Parent=Sidebar, PaddingTop=UDim.new(0,12), PaddingBottom=UDim.new(0,12), PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)})

local SideList = new("Frame", {Parent=Sidebar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1})
new("UIListLayout", {Parent=SideList, Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder})

local Right = new("Frame", {
    Parent=Body, Size=UDim2.new(1,-(sidebarW+16),1,-16), Position=UDim2.new(0,sidebarW+8,0,8),
    BackgroundTransparency=1, BorderSizePixel=0
})

local SubBar = new("Frame", {Parent=Right, Size=UDim2.new(1,0,0,32), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,8), Parent=SubBar})
new("UIListLayout", {Parent=SubBar, FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder})
new("UIPadding", {Parent=SubBar, PaddingLeft=UDim.new(0,4), PaddingRight=UDim.new(0,4), PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4)})

local PageHost = new("Frame", {Parent=Right, Size=UDim2.new(1,0,1,-40), Position=UDim2.new(0,0,0,40), BackgroundTransparency=1, BorderSizePixel=0})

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
        TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutoButtonColor=false
    })
    new("UICorner", {CornerRadius=UDim.new(0,6), Parent=btn})
    new("UIPadding", {Parent=btn, PaddingLeft=UDim.new(0,12)})

    local page = new("Frame", {Parent=PageHost, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
    local tab = {btn=btn, page=page, pages={}, subBtns={}, subList={}, subHolder=nil}

    if subs and #subs > 0 then
        local holder = new("Frame", {Parent=SubBar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
        new("UIListLayout", {Parent=holder, FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder})
        tab.subHolder = holder

        for _, sn in ipairs(subs) do
            local sb = new("TextButton", {
                Parent=holder, Size=UDim2.new(0, 80, 1, 0), BackgroundColor3=C.panel,
                Text=sn, Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim,
                BorderSizePixel=0, AutoButtonColor=false
            })
            new("UICorner", {CornerRadius=UDim.new(0,6), Parent=sb})
            local p = new("ScrollingFrame", {
                Parent=page, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
                BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=C.stroke,
                CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y,
                ScrollingDirection=Enum.ScrollingDirection.Y
            })
            new("UIListLayout", {Parent=p, Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder})
            new("UIPadding", {Parent=p, PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,10)})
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
        if cb then pcall(cb, state) end
    end)
    return {set=function(v) state=v; sw.BackgroundColor3=v and C.accent or C.hover; knob.Position=v and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7); knob.BackgroundColor3=v and C.bg or C.dim end}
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
        if cb then pcall(cb, val) end
    end
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true; upd(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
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
    b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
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
            cur = opt; vL.Text = tostring(opt)
            exp = false; lst.Visible = false; f.Size = UDim2.new(1,0,0,34)
            if cb then pcall(cb, opt) end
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
                if cb then pcall(cb, box.BackgroundColor3) end
            end)
        end
        local ob = new("TextButton", {Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,1,-32), BackgroundColor3=C.accent, Text="OK", TextColor3=C.bg, Font=Enum.Font.GothamBold, TextSize=12, BorderSizePixel=0, AutoButtonColor=false})
        new("UICorner", {CornerRadius=UDim.new(0,6), Parent=ob})
        ob.MouseButton1Click:Connect(function() g:Destroy(); picking = false end)
    end)
    return {set=function(v) box.BackgroundColor3 = v end}
end

local Misc = {noGrass = false, antiFog = false}
local function safe(fn, ...) pcall(fn, ...) end

local function noGrassAndShaders()
    local Terrain = Workspace:FindFirstChildOfClass("Terrain")
    if Terrain and sethiddenproperty then safe(sethiddenproperty, Terrain, "Decoration", false) end
    safe(function() Lighting.GlobalShadows = false end)
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") then safe(function() v.CastShadow = false end) end
    end
end

local function antiFogLight()
    Lighting.FogEnd = 1e9; Lighting.FogStart = 0; Lighting.TimeOfDay = "12:00:00"
    Lighting.Brightness = 5; Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    Lighting.Ambient = Color3.fromRGB(255, 255, 255); Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 1; Lighting.EnvironmentSpecularScale = 1
    for _, v in pairs(Lighting:GetChildren()) do
        if v:IsA("Atmosphere") then v.Density = 0; v.Haze = 0; v.Glare = 0; v.Offset = 0 end
    end
end

local miscConn
local function applyAntiFog()
    if not Misc.antiFog then
        if miscConn then miscConn:Disconnect(); miscConn = nil end
        return
    end
    antiFogLight()
    if not miscConn then miscConn = RunService.RenderStepped:Connect(antiFogLight) end
end

local Stretch = {enabled=false, ratio=0.65}
local stretchConn = nil

local function applyStretch()
    if stretchConn then stretchConn:Disconnect(); stretchConn = nil end
    if not Stretch.enabled then return end
    stretchConn = RunService.RenderStepped:Connect(function()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        cam.CFrame = cam.CFrame * CFrame.new(0,0,0, 1,0,0, 0,Stretch.ratio,0, 0,0,1)
    end)
end

local function setStretchRatio(r)
    Stretch.ratio = math.clamp(r, 0.2, 2.0)
    if Stretch.enabled then applyStretch() end
end

local Aimbot = {
    enabled=false, fov=120, part="Head", team=true, wall=false, showFov=true,
    color=Color3.fromRGB(255,255,255), alpha=0.6, thick=1
}
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = Aimbot.thick; fovCircle.Color = Aimbot.color; fovCircle.Transparency = Aimbot.alpha
fovCircle.Filled = false; fovCircle.Visible = false; fovCircle.NumSides = 60

local function aimVisible(part)
    local p = RaycastParams.new()
    p.FilterType = Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances = {LP.Character, Camera}
    local r = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, p)
    if not r then return true end
    return r.Instance:IsDescendantOf(part.Parent)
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
        if not vis then continue end
        local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
        if d < bd then bd = d; best = part end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    fovCircle.Visible = Aimbot.showFov
    if Aimbot.showFov then
        local v = Camera.ViewportSize
        fovCircle.Position = Vector2.new(v.X/2, v.Y/2)
        fovCircle.Radius = Aimbot.fov; fovCircle.Color = Aimbot.color
        fovCircle.Transparency = Aimbot.alpha; fovCircle.Thickness = Aimbot.thick
    end
    if not Aimbot.enabled then return end
    if UIS:GetFocusedTextBox() then return end
    local t = aimTarget()
    if t then Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Position) end
end)

local CM = {White=Color3.fromRGB(255,255,255), Red=Color3.fromRGB(255,50,50), Green=Color3.fromRGB(50,255,50), Cyan=Color3.fromRGB(0,255,255), Purple=Color3.fromRGB(180,0,255), Custom=Color3.fromRGB(255,255,255)}

local E2 = {
    enabled=false, showBox=true, mode="White", custom=Color3.fromRGB(255,255,255),
    thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5,
    corner=0.25, maxDist=2500
}
local e2Draw = {}

local function e2Add(p)
    if p == LP or e2Draw[p] then return end
    local d = {Line={}, Outline={}, Fill={}}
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

local E3 = {enabled=false, mode="White", custom=Color3.new(1,1,1), thick=1, outline=true, outlineThick=2, depth=true, vis=false, maxDist=2500, pad=0.05, smooth=0.5, ignoreAcc=true, ignoreTools=true}
local e3Cache = {}
local e3Edges = {{1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8}}
local CORE = {["Head"]=true,["Torso"]=true,["UpperTorso"]=true,["LowerTorso"]=true,["Left Arm"]=true,["Right Arm"]=true,["Left Leg"]=true,["Right Leg"]=true,["LeftUpperArm"]=true,["LeftLowerArm"]=true,["LeftHand"]=true,["RightUpperArm"]=true,["RightLowerArm"]=true,["RightHand"]=true,["LeftUpperLeg"]=true,["LeftLowerLeg"]=true,["LeftFoot"]=true,["RightUpperLeg"]=true,["RightLowerLeg"]=true,["RightFoot"]=true}

local function e3Add(p)
    if p == LP or e3Cache[p] then return end
    local t = {inner={}, outer={}, s=nil, parts=nil, ch=nil}
    for i=1,12 do
        t.inner[i] = Drawing.new("Line"); t.inner[i].Visible=false; t.inner[i].Transparency=1
        t.outer[i] = Drawing.new("Line"); t.outer[i].Visible=false; t.outer[i].Transparency=1; t.outer[i].Color=Color3.new()
    end
    e3Cache[p] = t
end

local function e3Remove(p)
    local t = e3Cache[p]; if not t then return end
    for i=1,12 do pcall(function() t.inner[i]:Remove() end); pcall(function() t.outer[i]:Remove() end) end
    e3Cache[p] = nil
end

local function e3Parts(ch)
    local parts = {}
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 0.95 then
            local skip = false
            if E3.ignoreAcc and d:FindFirstAncestorOfClass("Accessory") then skip = true end
            if E3.ignoreTools and d:FindFirstAncestorOfClass("Tool") then skip = true end
            if not skip and not CORE[d.Name] and (E3.ignoreAcc or E3.ignoreTools) then skip = true end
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
    return {cx=(mnX+mxX)/2, cz=(mnZ+mxZ)/2, hw=(mxX-mnX)/2+E3.pad, hd=(mxZ-mnZ)/2+E3.pad, top=mxY+E3.pad, bot=mnY-E3.pad}
end

local function e3Corners(b)
    local o, ti, bi = {}, 1, 5
    for _, s in ipairs({{-1,-1},{1,-1},{1,1},{-1,1}}) do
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
    return {cx=a.cx+(b.cx-a.cx)*t, cz=a.cz+(b.cz-a.cz)*t, hw=a.hw+(b.hw-a.hw)*t, hd=a.hd+(b.hd-a.hd)*t, top=a.top+(b.top-a.top)*t, bot=a.bot+(b.bot-a.bot)*t}
end

local function e3Hide(t)
    for i=1,12 do t.inner[i].Visible=false; t.outer[i].Visible=false end
end

local Ch = {enabled=false, fill=Color3.fromRGB(30,30,30), outline=Color3.new(1,1,1), fillA=0.5, outlineA=0, maxDist=2500}
local Ln = {enabled=false, color=Color3.new(1,1,1), thick=1, maxDist=2500}
local chHl, chLn = {}, {}

local function chSetup(p)
    if p == LP or chHl[p] then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = Ch.fill; hl.OutlineColor = Ch.outline
    hl.FillTransparency = Ch.fillA; hl.OutlineTransparency = Ch.outlineA
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = p.Character; hl.Parent = game:GetService("CoreGui"); hl.Enabled = false
    chHl[p] = hl
    local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
    chLn[p] = l
    p.CharacterAdded:Connect(function(c) hl.Adornee = c; local t = e3Cache[p]; if t then t.parts = nil end end)
end

local function chRemove(p)
    if chHl[p] then chHl[p]:Destroy(); chHl[p]=nil end
    if chLn[p] then chLn[p]:Remove(); chLn[p]=nil end
end

local O = {
    enabled=false, sulfur=true, metal=true, stone=true,
    showLines=true, lineColor=Color3.new(1,1,1), lineThick=1,
    showTags=true, tagColor=Color3.new(1,1,1),
    tagBg=Color3.fromRGB(10,10,10), tagBgA=0.35, tagSize=12,
    auto=true, interval=60, maxDist=2500
}
local oCache = {}
local oLast = 0
local ORE = {SulfurOre=true, MetalOre=true, StoneRock=true}

local function oreClear()
    for _, v in ipairs(oCache) do
        if v.Line then v.Line:Remove() end
        if v.Tag then v.Tag:Remove() end
        if v.TagBg then v.TagBg:Remove() end
    end
    table.clear(oCache)
end

local function oreScan()
    oreClear()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and ORE[obj.Name] then
            local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if part then
                local line = Drawing.new("Line")
                line.Visible = false; line.Transparency = 1
                local tag = Drawing.new("Text")
                tag.Visible = false; tag.Center = true; tag.Outline = true
                tag.OutlineColor = Color3.new(0,0,0)
                local bg = Drawing.new("Square")
                bg.Visible = false; bg.Filled = true
                table.insert(oCache, {Model=obj, Part=part, Line=line, Tag=tag, TagBg=bg})
            end
        end
    end
    oLast = tick()
end

for _, p in ipairs(Players:GetPlayers()) do e2Add(p); e3Add(p); chSetup(p) end
Players.PlayerAdded:Connect(function(p) e2Add(p); e3Add(p); chSetup(p) end)
Players.PlayerRemoving:Connect(function(p) e2Remove(p); e3Remove(p); chRemove(p) end)

local renderFrame = 0
RunService.RenderStepped:Connect(function(dt)
    renderFrame = renderFrame + 1

    do
        if E2.enabled and E2.showBox then
            local color = E2.mode == "Custom" and E2.custom or (CM[E2.mode] or Color3.new(1,1,1))
            local cam = Workspace.CurrentCamera
            if cam then
                for pl, d in pairs(e2Draw) do
                    local ok = pcall(function()
                        local ch = pl.Character
                        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                        local hd = ch and ch:FindFirstChild("Head")
                        if not (hrp and hum and hd and hum.Health > 0) then
                            for i=1,4 do d.Fill[i].Visible=false end
                            for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
                            return
                        end
                        local dist = (hrp.Position - cam.CFrame.Position).Magnitude
                        if dist > E2.maxDist then
                            for i=1,4 do d.Fill[i].Visible=false end
                            for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
                            return
                        end
                        local headPos = hd.Position + Vector3.new(0, 0.6, 0)
                        local footPos = hrp.Position - Vector3.new(0, 2.8, 0)
                        local hsp, hOn = cam:WorldToViewportPoint(headPos)
                        local fsp, fOn = cam:WorldToViewportPoint(footPos)
                        if not (hOn and fOn) then
                            for i=1,4 do d.Fill[i].Visible=false end
                            for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
                            return
                        end
                        local topY = math.min(hsp.Y, fsp.Y)
                        local botY = math.max(hsp.Y, fsp.Y)
                        local h = botY - topY
                        if h < 4 then
                            for i=1,4 do d.Fill[i].Visible=false end
                            for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
                            return
                        end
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
                            for i=idx,4 do d.Fill[i].Visible = false end
                        else
                            for i=1,4 do d.Fill[i].Visible = false end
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
                                d.Outline[i].Color = Color3.new(0,0,0)
                                d.Outline[i].Thickness = E2.outlineThick
                                d.Outline[i].Visible = true
                            else
                                d.Outline[i].Visible = false
                            end
                        end
                    end)
                    if not ok then
                        for i=1,8 do
                            if d.Line[i] then d.Line[i].Visible=false end
                            if d.Outline[i] then d.Outline[i].Visible=false end
                        end
                        for i=1,4 do if d.Fill[i] then d.Fill[i].Visible=false end end
                    end
                end
            end
        else
            for _, d in pairs(e2Draw) do
                for i=1,8 do
                    if d.Line[i] then d.Line[i].Visible=false end
                    if d.Outline[i] then d.Outline[i].Visible=false end
                end
                for i=1,4 do if d.Fill[i] then d.Fill[i].Visible=false end end
            end
        end
    end

    if renderFrame % 2 == 0 then
        local c3 = E3.mode == "Custom" and E3.custom or (CM[E3.mode] or Color3.new())
        local fps = 1 / math.max(dt, 1/240)
        local base = math.clamp(fps/60, 0.5, 1.5)
        local f = math.clamp(base * (1 - E3.smooth*0.9), 0.6, 1)
        for pl, t in pairs(e3Cache) do
            local ch = pl.Character
            local ok = E3.enabled and ch and ch:FindFirstChild("HumanoidRootPart") and ch:FindFirstChildOfClass("Humanoid")
            if ok then
                if t.ch ~= ch then t.ch = ch; t.parts = e3Parts(ch) end
                if not t.parts then t.parts = e3Parts(ch) end
                local hrp = ch.HumanoidRootPart
                local vis = true
                local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                if dist > E3.maxDist then vis = false end
                if E3.vis and vis then
                    local p = RaycastParams.new()
                    p.FilterType = Enum.RaycastFilterType.Exclude
                    p.FilterDescendantsInstances = {ch, Camera}
                    local r = Workspace:Raycast(Camera.CFrame.Position, hrp.Position - Camera.CFrame.Position, p)
                    if r then vis = false end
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
                                else t.inner[i].Visible=false; t.outer[i].Visible=false end
                            end
                        else e3Hide(t) end
                    else e3Hide(t); t.s=nil end
                else e3Hide(t); t.s=nil end
            else e3Hide(t); t.s=nil end
        end
    end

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
                l.From = Vector2.new(ox,oy); l.To = Vector2.new(sp.X, sp.Y)
                l.Color = Ln.color; l.Thickness = Ln.thick; l.Visible = true
            else l.Visible = false end
        elseif l then l.Visible = false end
    end

    if O.enabled then
        if O.auto and tick() - oLast >= O.interval then oreScan() end
        local vp3 = Camera.ViewportSize
        local cbx, cby = vp3.X/2, vp3.Y
        for i = #oCache, 1, -1 do
            local d = oCache[i]
            local m, p = d.Model, d.Part
            if not m.Parent or not p.Parent then
                if d.Line then d.Line:Remove() end
                if d.Tag then d.Tag:Remove() end
                if d.TagBg then d.TagBg:Remove() end
                table.remove(oCache, i)
            else
                local name = m.Name
                local pass = (name == "SulfurOre" and O.sulfur)
                          or (name == "MetalOre" and O.metal)
                          or (name == "StoneRock" and O.stone)
                local dist = (p.Position - Camera.CFrame.Position).Magnitude
                local inRange = dist <= O.maxDist
                local sp, on = Camera:WorldToViewportPoint(p.Position)
                local visible = pass and inRange and on
                if d.Line then
                    if visible and O.showLines then
                        d.Line.From = Vector2.new(cbx, cby)
                        d.Line.To = Vector2.new(sp.X, sp.Y)
                        d.Line.Color = O.lineColor
                        d.Line.Thickness = O.lineThick
                        d.Line.Visible = true
                    else
                        d.Line.Visible = false
                    end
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
    else
        for _, d in ipairs(oCache) do
            if d.Line then d.Line.Visible = false end
            if d.Tag then d.Tag.Visible = false end
            if d.TagBg then d.TagBg.Visible = false end
        end
    end
end)

makeTab("Combat", {"Aimbot"})
makeTab("Visuals", {"2D", "3D", "Chams&Lines", "Ore_ESP"})
makeTab("Misc")
makeTab("Preview")
makeTab("Settings")

local aS = makeSection("Aimbot", tabs["Combat"].pages["Aimbot"])
makeToggle(aS, "Enabled", false, function(v) Aimbot.enabled = v end)
makeSlider(aS, "FOV", 10, 800, 120, function(v) Aimbot.fov = v end)
makeDropdown(aS, "Target Part", {"Head","HumanoidRootPart","UpperTorso"}, "Head", function(v) Aimbot.part = v end)
makeToggle(aS, "Team Check", true, function(v) Aimbot.team = v end)
makeToggle(aS, "Wall Check", false, function(v) Aimbot.wall = v end)
makeToggle(aS, "Show FOV", true, function(v) Aimbot.showFov = v end)
makeColor(aS, "FOV Color", Color3.fromRGB(255,255,255), function(v) Aimbot.color = v end)
makeSlider(aS, "FOV Transparency", 0, 1, 0.6, function(v) Aimbot.alpha = v end)
makeSlider(aS, "FOV Thickness", 1, 6, 1, function(v) Aimbot.thick = v end)

local v2 = makeSection("2D ESP", tabs["Visuals"].pages["2D"])
makeToggle(v2, "Enabled", false, function(v) E2.enabled = v end)
makeToggle(v2, "Show Box", true, function(v) E2.showBox = v end)
makeToggle(v2, "Outline", true, function(v) E2.outline = v end)
makeToggle(v2, "Fill", false, function(v) E2.fill = v end)
makeDropdown(v2, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E2.mode = v end)
makeColor(v2, "Custom Color", Color3.fromRGB(255,255,255), function(v) E2.custom = v end)
makeSlider(v2, "Line Thickness", 1, 6, 1, function(v) E2.thick = v end)
makeSlider(v2, "Corner Length", 0, 1, 0.25, function(v) E2.corner = v end)
makeSlider(v2, "Outline Thickness", 1, 8, 2, function(v) E2.outlineThick = v end)
makeSlider(v2, "Fill Transparency", 0, 1, 0.5, function(v) E2.fillAlpha = v end)
makeSlider(v2, "Max Distance", 200, 2500, 2500, function(v) E2.maxDist = v end)

local v3 = makeSection("3D ESP", tabs["Visuals"].pages["3D"])
makeToggle(v3, "Enabled", false, function(v) E3.enabled = v end)
makeDropdown(v3, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E3.mode = v end)
makeColor(v3, "Custom Color", Color3.new(1,1,1), function(v) E3.custom = v end)
makeSlider(v3, "Line Thickness", 1, 6, 1, function(v) E3.thick = v end)
makeToggle(v3, "Outline", true, function(v) E3.outline = v end)
makeSlider(v3, "Outline Thickness", 1, 8, 2, function(v) E3.outlineThick = v end)
makeToggle(v3, "Depth Lines", true, function(v) E3.depth = v end)
makeToggle(v3, "Visibility Check", false, function(v) E3.vis = v end)
makeSlider(v3, "Max Distance", 200, 2500, 2500, function(v) E3.maxDist = v end)
makeSlider(v3, "Padding", 0, 0.5, 0.05, function(v) E3.pad = v end)
makeSlider(v3, "Smooth", 0, 1, 0.5, function(v) E3.smooth = v end)
makeToggle(v3, "Ignore Accessories", true, function(v) E3.ignoreAcc = v end)
makeToggle(v3, "Ignore Tools", true, function(v) E3.ignoreTools = v end)

local pcl = tabs["Visuals"].pages["Chams&Lines"]
local cs = makeSection("Player Chams", pcl)
makeToggle(cs, "Enabled", false, function(v) Ch.enabled = v end)
makeColor(cs, "Fill Color", Color3.fromRGB(30,30,30), function(v) Ch.fill = v end)
makeColor(cs, "Outline Color", Color3.new(1,1,1), function(v) Ch.outline = v end)
makeSlider(cs, "Fill Transparency", 0, 1, 0.5, function(v) Ch.fillA = v end)
makeSlider(cs, "Outline Transparency", 0, 1, 0, function(v) Ch.outlineA = v end)
makeSlider(cs, "Max Distance", 200, 2500, 2500, function(v) Ch.maxDist = v end)

local ls = makeSection("Player ESP Lines", pcl)
makeToggle(ls, "Enabled", false, function(v) Ln.enabled = v end)
makeColor(ls, "Line Color", Color3.new(1,1,1), function(v) Ln.color = v end)
makeSlider(ls, "Line Thickness", 1, 6, 1, function(v) Ln.thick = v end)
makeSlider(ls, "Max Distance", 200, 2500, 2500, function(v) Ln.maxDist = v end)

local os = makeSection("Ore ESP", tabs["Visuals"].pages["Ore_ESP"])
makeToggle(os, "Enabled", false, function(v) O.enabled = v; if v and #oCache == 0 then oreScan() end end)
makeToggle(os, "Sulfur Ore", true, function(v) O.sulfur = v end)
makeToggle(os, "Metal Ore", true, function(v) O.metal = v end)
makeToggle(os, "Stone Rock", true, function(v) O.stone = v end)
makeToggle(os, "Show Lines", true, function(v) O.showLines = v end)
makeColor(os, "Line Color", Color3.new(1,1,1), function(v) O.lineColor = v end)
makeSlider(os, "Line Thickness", 1, 6, 1, function(v) O.lineThick = v end)
makeToggle(os, "Show Nametags", true, function(v) O.showTags = v end)
makeColor(os, "Tag Color", Color3.new(1,1,1), function(v) O.tagColor = v end)
makeColor(os, "Tag BG Color", Color3.fromRGB(10,10,10), function(v) O.tagBg = v end)
makeSlider(os, "Tag BG Transparency", 0, 1, 0.35, function(v) O.tagBgA = v end)
makeSlider(os, "Tag Size", 10, 20, 12, function(v) O.tagSize = v end)
makeToggle(os, "Auto Refresh", true, function(v) O.auto = v end)
makeSlider(os, "Scan Interval", 10, 300, 60, function(v) O.interval = v end)
makeSlider(os, "Max Distance", 200, 2500, 2500, function(v) O.maxDist = v end)
makeButton(os, "Refresh Now", function() oreScan() end)

local mS = makeSection("Misc", tabs["Misc"].page)
makeToggle(mS, "No Grass & Shadows", false, function(v)
    Misc.noGrass = v
    if v then noGrassAndShaders() end
end)
makeToggle(mS, "Anti Fog & Light", false, function(v)
    Misc.antiFog = v
    applyAntiFog()
end)

makeToggle(mS, "Hide My Body", false, function(v)
    HideBody.enabled = v
    if v then
        cacheBodyParts()
        applyBodyVisibility()
    else
        restoreBodyVisibility()
    end
end)

makeToggle(mS, "Stretch Screen", false, function(v)
    Stretch.enabled = v
    applyStretch()
end)

local ratioFrame = new("Frame", {Parent=mS, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,6), Parent=ratioFrame})
new("UIPadding", {Parent=ratioFrame, PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)})
new("TextLabel", {Parent=ratioFrame, Size=UDim2.new(0.6,-6,1,0), BackgroundTransparency=1, Text="Stretch Ratio", Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})

local ratioBox = new("TextBox", {Parent=ratioFrame, Size=UDim2.new(0.4,-12,1,-10), Position=UDim2.new(0.6,6,0,5), BackgroundColor3=C.panel, Text=string.format("%.2f", Stretch.ratio), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, ClearTextOnFocus=false})
new("UICorner", {CornerRadius=UDim.new(0,4), Parent=ratioBox})
new("UIStroke", {Color=C.stroke, Parent=ratioBox})

ratioBox.FocusLost:Connect(function()
    local v = tonumber(ratioBox.Text)
    if v then
        setStretchRatio(v)
        ratioBox.Text = string.format("%.2f", Stretch.ratio)
    else
        ratioBox.Text = string.format("%.2f", Stretch.ratio)
    end
end)

local fcS = makeSection("Freecam", tabs["Misc"].page)

local Freecam = {
    enabled = false,
    speed = 50,
    sens = 0.4,
    showJoy = false,
    pitch = 0,
    yaw = 0,
    joyVec = Vector2.new(0, 0),
    fcUp = false,
    fcDown = false,
    fcKeys = {},
    conn = nil,
    savedCFrame = nil,
    savedType = nil,
    savedSubject = nil,
    dragging = false
}

local fcamGui = new("ScreenGui", {Name="FreecamUI", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=parentGui, Enabled=false})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(fcamGui) end end)

local joyFrame = new("Frame", {
    Parent=fcamGui, Size=UDim2.fromOffset(140,140),
    Position=UDim2.new(0,20,1,-160),
    BackgroundColor3=C.elem, BackgroundTransparency=0.3,
    BorderSizePixel=0, Visible=false
})
new("UICorner", {CornerRadius=UDim.new(1,0), Parent=joyFrame})
new("UIStroke", {Color=C.stroke, Parent=joyFrame})

local joyKnob = new("Frame", {
    Parent=joyFrame, Size=UDim2.fromOffset(60,60),
    Position=UDim2.new(0.5,-30,0.5,-30),
    BackgroundColor3=C.hover, BorderSizePixel=0
})
new("UICorner", {CornerRadius=UDim.new(1,0), Parent=joyKnob})
new("UIStroke", {Color=C.stroke, Parent=joyKnob})

local joyCenter = Vector2.new(70,70)
local joyRadius = 40

local function joyReset()
    joyKnob.Position = UDim2.new(0.5,-30,0.5,-30)
    Freecam.joyVec = Vector2.new(0,0)
end

local function joyUpdate(input)
    local rel = input.Position - joyFrame.AbsolutePosition - joyCenter
    local mag = rel.Magnitude
    if mag > joyRadius then rel = rel.Unit * joyRadius end
    joyKnob.Position = UDim2.new(0.5, rel.X - 30, 0.5, rel.Y - 30)
    Freecam.joyVec = rel / joyRadius
end

joyFrame.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        Freecam.dragging = true
        joyUpdate(i)
    end
end)

UIS.InputChanged:Connect(function(i)
    if Freecam.dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        joyUpdate(i)
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        if Freecam.dragging then
            Freecam.dragging = false
            joyReset()
        end
    end
end)

local function makeHoldBtn(text, posY, cbDown, cbUp)
    local b = new("TextButton", {
        Parent=fcamGui, Size=UDim2.fromOffset(60,60),
        Position=UDim2.new(1,-80,1,posY),
        BackgroundColor3=C.elem, BackgroundTransparency=0.3,
        Text=text, Font=Enum.Font.GothamBold, TextSize=20,
        TextColor3=C.text, BorderSizePixel=0, AutoButtonColor=false
    })
    new("UICorner", {CornerRadius=UDim.new(1,0), Parent=b})
    new("UIStroke", {Color=C.stroke, Parent=b})
    b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            if cbDown then cbDown() end
        end
    end)
    b.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            if cbUp then cbUp() end
        end
    end)
    return b
end

makeHoldBtn("▲", -220, function() Freecam.fcUp = true end, function() Freecam.fcUp = false end)
makeHoldBtn("▼", -150, function() Freecam.fcDown = true end, function() Freecam.fcDown = false end)
makeHoldBtn("✕", -290, function()
    if Freecam.enabled then
        Freecam.enabled = false
    end
end, nil)

local function saveCamera()
    if Camera then
        Freecam.savedCFrame = Camera.CFrame
        Freecam.savedType = Camera.CameraType
        Freecam.savedSubject = Camera.CameraSubject
    end
end

local function restoreCamera()
    if Camera then
        if Freecam.savedType then Camera.CameraType = Freecam.savedType end
        if Freecam.savedSubject then Camera.CameraSubject = Freecam.savedSubject end
        if Freecam.savedCFrame then Camera.CFrame = Freecam.savedCFrame end
    end
    Freecam.fcUp = false
    Freecam.fcDown = false
    Freecam.fcKeys = {}
    joyReset()
end

local function freecamStart()
    saveCamera()
    Camera.CameraType = Enum.CameraType.Scriptable
    Freecam.yaw = 0
    Freecam.pitch = 0
    fcamGui.Enabled = true
    joyFrame.Visible = Freecam.showJoy or isMobile
    UIS.MouseBehavior = Enum.MouseBehavior.LockCenter

    if Freecam.conn then Freecam.conn:Disconnect() end
    Freecam.conn = RunService.RenderStepped:Connect(function(dt)
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local speed = Freecam.speed * dt

        local look = Vector3.zero
        if Freecam.fcKeys[Enum.KeyCode.W] then look += Vector3.new(0,0,-1) end
        if Freecam.fcKeys[Enum.KeyCode.S] then look += Vector3.new(0,0,1) end
        if Freecam.fcKeys[Enum.KeyCode.A] then look += Vector3.new(-1,0,0) end
        if Freecam.fcKeys[Enum.KeyCode.D] then look += Vector3.new(1,0,0) end
        if Freecam.joyVec.Magnitude > 0.05 then
            look += Vector3.new(Freecam.joyVec.X, 0, Freecam.joyVec.Y)
        end

        if Freecam.fcUp or Freecam.fcKeys[Enum.KeyCode.Space] then look += Vector3.new(0,1,0) end
        if Freecam.fcDown or Freecam.fcKeys[Enum.KeyCode.LeftShift] then look += Vector3.new(0,-1,0) end

        if look.Magnitude > 0 then
            look = look.Unit * speed
            cam.CFrame = cam.CFrame * CFrame.new(look)
        end

        local rot = CFrame.Angles(0, Freecam.yaw, 0) * CFrame.Angles(Freecam.pitch, 0, 0)
        cam.CFrame = CFrame.new(cam.CFrame.Position) * rot
    end)
end

local function freecamStop()
    if Freecam.conn then Freecam.conn:Disconnect(); Freecam.conn = nil end
    fcamGui.Enabled = false
    joyFrame.Visible = false
    UIS.MouseBehavior = Enum.MouseBehavior.Default
    restoreCamera()
end

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.UserInputType == Enum.UserInputType.Keyboard then
        if i.KeyCode == Enum.KeyCode.F then
            Freecam.enabled = not Freecam.enabled
        end
        if Freecam.enabled then
            Freecam.fcKeys[i.KeyCode] = true
        end
    end
end)

UIS.InputChanged:Connect(function(i)
    if not Freecam.enabled then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement and UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then
        Freecam.yaw -= i.Delta.X * Freecam.sens * 0.01
        Freecam.pitch = math.clamp(Freecam.pitch - i.Delta.Y * Freecam.sens * 0.01, -1.2, 1.2)
    elseif i.UserInputType == Enum.UserInputType.Touch and not Freecam.dragging then
        Freecam.yaw -= i.Delta.X * Freecam.sens * 0.01
        Freecam.pitch = math.clamp(Freecam.pitch - i.Delta.Y * Freecam.sens * 0.01, -1.2, 1.2)
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Keyboard then
        Freecam.fcKeys[i.KeyCode] = false
    end
end)

makeToggle(fcS, "Enable Freecam", false, function(v)
    Freecam.enabled = v
    if v then freecamStart() else freecamStop() end
end)

makeSlider(fcS, "Speed", 5, 300, 50, function(v) Freecam.speed = v end)
makeSlider(fcS, "Sensitivity", 0.05, 2, 0.4, function(v) Freecam.sens = v end)
makeToggle(fcS, "Show Joystick", false, function(v)
    Freecam.showJoy = v
    if Freecam.enabled then joyFrame.Visible = v or isMobile end
end)

LP.CharacterAdded:Connect(function()
    if Freecam.enabled then
        task.wait(0.5)
        Freecam.enabled = false
        freecamStop()
    end
end)

-- ===== PREVIEW TAB =====
local pvPage = tabs["Preview"].page
local pvWrap = new("Frame", {Parent=pvPage, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1})
new("UIListLayout", {Parent=pvWrap, FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder})

-- Left: 3D character preview
local leftP = new("Frame", {Parent=pvWrap, Size=UDim2.new(0.45,-4,1,0), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,8), Parent=leftP})
new("UIStroke", {Color=C.stroke, Parent=leftP})
new("TextLabel", {Parent=leftP, Size=UDim2.new(1,-16,0,20), Position=UDim2.new(0,8,0,6), BackgroundTransparency=1, Text="ПЕРСОНАЖ 3D", Font=Enum.Font.GothamBold, TextSize=10, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left})

local VPF = new("ViewportFrame", {Parent=leftP, Size=UDim2.new(1,-16,1,-84), Position=UDim2.new(0,8,0,28), BackgroundColor3=Color3.fromRGB(6,6,6), BorderSizePixel=0, Ambient=Color3.fromRGB(180,180,180), LightColor=Color3.new(1,1,1)})
new("UICorner", {CornerRadius=UDim.new(0,6), Parent=VPF})
new("UIStroke", {Color=C.stroke, Parent=VPF})

local viewCam = new("Camera", {Parent=VPF, CFrame=CFrame.new(0,1.5,6)*CFrame.Angles(0,math.pi,0)*CFrame.Angles(-0.15,0,0), FieldOfView=40})
VPF.CurrentCamera = viewCam

local IconBar = new("Frame", {Parent=VPF, Size=UDim2.fromOffset(24,84), Position=UDim2.new(1,-30,0,8), BackgroundTransparency=1})
new("UIListLayout", {Parent=IconBar, Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder})
for i=1,3 do
    local ib = new("Frame", {Parent=IconBar, Size=UDim2.fromOffset(22,22), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,4), Parent=ib})
    new("UIStroke", {Color=C.stroke, Parent=ib})
end

local sBar = new("Frame", {Parent=VPF, Size=UDim2.new(0.5,0,0,3), Position=UDim2.new(0.25,0,1,-8), BackgroundColor3=C.hover, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(1,0), Parent=sBar})
new("Frame", {Parent=sBar, Size=UDim2.new(0.5,0,1,0), BackgroundColor3=C.accent, BorderSizePixel=0})

local RefBtn = new("TextButton", {Parent=leftP, Size=UDim2.fromOffset(80,24), Position=UDim2.new(0,8,1,-30), BackgroundColor3=C.elem, Text="Обновить", Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.text, AutoButtonColor=false})
new("UICorner", {CornerRadius=UDim.new(0,5), Parent=RefBtn})
RefBtn.MouseEnter:Connect(function() RefBtn.BackgroundColor3=C.hover end)
RefBtn.MouseLeave:Connect(function() RefBtn.BackgroundColor3=C.elem end)

local RotBtn = new("TextButton", {Parent=leftP, Size=UDim2.fromOffset(80,24), Position=UDim2.new(1,-88,1,-30), BackgroundColor3=C.accent, Text="Вращать", Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.bg, AutoButtonColor=false})
new("UICorner", {CornerRadius=UDim.new(0,5), Parent=RotBtn})

local pvModel, pvAngle = nil, 0
local pvRotState = true
local function pvClear() if pvModel then pvModel:Destroy(); pvModel=nil end end
local function pvBuild()
    pvClear()
    local ch = LP.Character; if not ch then return end
    local cl = ch:Clone()
    for _,v in ipairs(cl:GetDescendants()) do
        if v:IsA("Humanoid") or v:IsA("Script") or v:IsA("LocalScript") or v:IsA("Sound") or v.Name=="Animate" then v:Destroy()
        elseif v:IsA("BasePart") then v.Anchored=true; v.CanCollide=false end
    end
    local hrp = cl:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = CFrame.new(0,1.5,0) end
    pvModel = cl; pvModel.Parent = VPF
    pvModel:PivotTo(CFrame.new(0,0,0))
    pvAngle = 0
    if viewCam then viewCam.CFrame = CFrame.new(0,1.5,6)*CFrame.Angles(0,math.pi,0)*CFrame.Angles(-0.15,0,0) end
end
RefBtn.MouseButton1Click:Connect(pvBuild)
RotBtn.MouseButton1Click:Connect(function()
    pvRotState = not pvRotState
    RotBtn.BackgroundColor3 = pvRotState and C.accent or C.elem
    RotBtn.TextColor3 = pvRotState and C.bg or C.text
end)

RunService.RenderStepped:Connect(function(dt)
    if pvRotState and pvModel and viewCam then
        pvAngle += dt*0.5
        if not pvModel.PrimaryPart then pvModel.PrimaryPart = pvModel:FindFirstChild("HumanoidRootPart") or pvModel:FindFirstChildWhichIsA("BasePart") end
        viewCam.CFrame = CFrame.new(0,1.5,6)*CFrame.Angles(0,pvAngle,0)*CFrame.Angles(-0.15,0,0)
    end
end)

LP.CharacterAdded:Connect(function() task.wait(0.4); pvBuild() end)
task.defer(function() if LP.Character then pvBuild() else LP.CharacterAdded:Wait(); task.wait(0.4); pvBuild() end end)

-- Right: ESP preview
local rightP = new("Frame", {Parent=pvWrap, Size=UDim2.new(0.55,-4,1,0), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,8), Parent=rightP})
new("UIStroke", {Color=C.stroke, Parent=rightP})
new("TextLabel", {Parent=rightP, Size=UDim2.new(1,-16,0,20), Position=UDim2.new(0,8,0,6), BackgroundTransparency=1, Text="ПРЕВЬЮ ESP", Font=Enum.Font.GothamBold, TextSize=10, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left})

local Scene = new("Frame", {Parent=rightP, Size=UDim2.new(1,-16,1,-124), Position=UDim2.new(0,8,0,28), BackgroundColor3=Color3.fromRGB(4,4,4), BorderSizePixel=0, ClipsDescendants=true})
new("UICorner", {CornerRadius=UDim.new(0,6), Parent=Scene})
new("UIStroke", {Color=C.stroke, Parent=Scene})
new("Frame", {Parent=Scene, Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,1,-36), BackgroundColor3=C.hover, BorderSizePixel=0})

local function mkFake(px,py)
    local h = new("Frame", {Parent=Scene, Size=UDim2.fromOffset(36,76), Position=UDim2.fromOffset(px,py), BackgroundTransparency=1})
    local hd = new("Frame", {Parent=h, Size=UDim2.fromOffset(16,16), Position=UDim2.new(0.5,-8,0,0), BackgroundColor3=Color3.fromRGB(90,90,90), BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0), Parent=hd})
    local bd = new("Frame", {Parent=h, Size=UDim2.fromOffset(20,30), Position=UDim2.new(0.5,-10,0,18), BackgroundColor3=Color3.fromRGB(80,80,80), BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,4), Parent=bd})
    local lL = new("Frame", {Parent=h, Size=UDim2.fromOffset(7,26), Position=UDim2.new(0.5,-10,0,50), BackgroundColor3=Color3.fromRGB(70,70,70), BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,3), Parent=lL})
    local lR = new("Frame", {Parent=h, Size=UDim2.fromOffset(7,26), Position=UDim2.new(0.5,3,0,50), BackgroundColor3=Color3.fromRGB(70,70,70), BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,3), Parent=lR})
    return h
end

local fakes = {mkFake(30,40), mkFake(120,60), mkFake(200,30)}
local pvBox2, pvBox3, pvChams, pvLines = {}, {}, {}, {}

for i,f in ipairs(fakes) do
    local b2 = new("Frame", {Parent=Scene, Size=UDim2.fromOffset(40,80), Position=f.Position-UDim2.fromOffset(2,2), BackgroundTransparency=1, Visible=false, ZIndex=5})
    for _, c in ipairs({
        {UDim2.fromOffset(0,0), UDim2.fromOffset(8,2)}, {UDim2.fromOffset(0,0), UDim2.fromOffset(2,8)},
        {UDim2.new(1,-8,0,0), UDim2.fromOffset(8,2)}, {UDim2.new(1,-2,0,0), UDim2.fromOffset(2,8)},
        {UDim2.new(0,0,1,-2), UDim2.fromOffset(8,2)}, {UDim2.new(0,0,1,-8), UDim2.fromOffset(2,8)},
        {UDim2.new(1,-8,1,-2), UDim2.fromOffset(8,2)}, {UDim2.new(1,-2,1,-8), UDim2.fromOffset(2,8)},
    }) do
        new("Frame", {Parent=b2, Size=c[2], Position=c[1], BackgroundColor3=CM.Red, BorderSizePixel=0})
    end
    pvBox2[i] = b2

    local b3 = new("Frame", {Parent=Scene, Size=UDim2.fromOffset(44,84), Position=f.Position-UDim2.fromOffset(4,4), BackgroundTransparency=1, Visible=false, ZIndex=4})
    new("Frame", {Parent=b3, Size=UDim2.new(1,6,0,1), Position=UDim2.new(0,3,0,-4), BackgroundColor3=Color3.fromRGB(0,200,255), BorderSizePixel=0})
    new("Frame", {Parent=b3, Size=UDim2.new(1,6,0,1), Position=UDim2.new(0,3,1,4), BackgroundColor3=Color3.fromRGB(0,200,255), BorderSizePixel=0})
    new("Frame", {Parent=b3, Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,0,0), BackgroundColor3=Color3.fromRGB(0,200,255), BorderSizePixel=0})
    new("Frame", {Parent=b3, Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,1,0), BackgroundColor3=Color3.fromRGB(0,200,255), BorderSizePixel=0})
    pvBox3[i] = b3

    local ch = new("Frame", {Parent=Scene, Size=UDim2.fromOffset(36,76), Position=f.Position, BackgroundColor3=Color3.fromRGB(255,40,40), BackgroundTransparency=0.5, BorderSizePixel=0, Visible=false, ZIndex=3})
    new("UICorner", {CornerRadius=UDim.new(0,4), Parent=ch})
    pvChams[i] = ch

    local ln = new("Frame", {Parent=Scene, Size=UDim2.fromOffset(2,0), Position=UDim2.new(0.5,0,1,0), AnchorPoint=Vector2.new(0.5,1), BackgroundColor3=CM.Green, BorderSizePixel=0, Visible=false, ZIndex=2})
    pvLines[i] = {fr=ln, tgt=f}
end

local function pvUpdateLines()
    local ss = Scene.AbsoluteSize
    if ss.Y <= 0 then return end
    for _, d in ipairs(pvLines) do
        local tx = d.tgt.AbsolutePosition.X + d.tgt.AbsoluteSize.X/2 - Scene.AbsolutePosition.X
        local ty = d.tgt.AbsolutePosition.Y + d.tgt.AbsoluteSize.Y - Scene.AbsolutePosition.Y
        local dx, dy = tx - ss.X/2, ty - ss.Y
        local len = math.sqrt(dx*dx+dy*dy)
        local ang = math.atan2(dx, -dy) * 180 / math.pi
        d.fr.Size = UDim2.fromOffset(2, len)
        d.fr.Rotation = -ang
    end
end

local function pvSync()
    for i=1,#fakes do
        pvBox2[i].Visible = E2.enabled
        pvBox3[i].Visible = E3.enabled
        pvChams[i].Visible = Ch.enabled
        pvLines[i].fr.Visible = Ln.enabled
    end
    task.defer(pvUpdateLines)
end

local chkHolder = new("Frame", {Parent=rightP, Size=UDim2.new(1,-16,0,92), Position=UDim2.new(0,8,1,-100), BackgroundTransparency=1})
new("UIListLayout", {Parent=chkHolder, Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder})

local function mkChk(text, getter, setter)
    local row = new("TextButton", {Parent=chkHolder, Size=UDim2.new(1,0,0,20), BackgroundColor3=C.elem, Text="", AutoButtonColor=false, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,4), Parent=row})
    local box = new("Frame", {Parent=row, Size=UDim2.fromOffset(14,14), Position=UDim2.new(0,6,0.5,-7), BackgroundColor3=getter() and C.accent or C.hover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,3), Parent=box})
    new("TextLabel", {Parent=row, Size=UDim2.new(1,-30,1,0), Position=UDim2.new(0,26,0,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    row.MouseButton1Click:Connect(function()
        setter(not getter())
        box.BackgroundColor3 = getter() and C.accent or C.hover
        pvSync()
    end)
end

mkChk("2D ESP", function() return E2.enabled end, function(v) E2.enabled=v end)
mkChk("3D ESP", function() return E3.enabled end, function(v) E3.enabled=v end)
mkChk("Chams", function() return Ch.enabled end, function(v) Ch.enabled=v end)
mkChk("Lines", function() return Ln.enabled end, function(v) Ln.enabled=v end)

Scene:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(pvUpdateLines) end)
pvSync()
-- ===== END PREVIEW =====

local stS = makeSection("Menu", tabs["Settings"].page)
makeButton(stS, "Unload", function() Gui:Destroy() end)

selectTab("Visuals")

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

local OpenBtn = new("TextButton", {
    Parent=Gui, Size=UDim2.fromOffset(48,48),
    Position=UDim2.new(0,10,0,10),
    BackgroundColor3=C.bg, Text="",
    BorderSizePixel=0, AutoButtonColor=false,
    Visible=false
})
new("UICorner", {CornerRadius=UDim.new(1,0), Parent=OpenBtn})
new("UIStroke", {Color=C.stroke, Parent=OpenBtn})
local OpenImg = new("ImageLabel", {
    Parent=OpenBtn, Size=UDim2.new(1,-8,1,-8),
    Position=UDim2.new(0,4,0,4),
    BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit
})
new("UICorner", {CornerRadius=UDim.new(1,0), Parent=OpenImg})
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)
if isMobile then OpenBtn.Visible = true end

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end)