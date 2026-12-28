-- TWKS anti-detect build v3
-- v3: Chams/Corpse/Ore -> Drawing (no BillboardGui/Highlight), aimbot smoothing,
-- randomized noclip interval, pcall SecureMode, health via event cache

pcall(function() getgenv().SecureMode = true end)

local cloneref = cloneref or function(o) return o end
local Players    = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local Workspace  = cloneref(game:GetService("Workspace"))
local Lighting   = cloneref(game:GetService("Lighting"))
local UIS        = cloneref(game:GetService("UserInputService"))
local CoreGui    = cloneref(game:GetService("CoreGui"))

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
if not Camera then
    repeat task.wait() until Workspace.CurrentCamera
    Camera = Workspace.CurrentCamera
end

local lifetimeConnections = {}
local unloaded = false
local function keepConnection(c)
    lifetimeConnections[#lifetimeConnections + 1] = c
    return c
end

local function randName(prefix)
    local chars = "abcdefghijklmnopqrstuvwxyz0123456789"
    local s = {}
    for i = 1, 8 do s[i] = chars:sub(math.random(1, #chars), math.random(1, #chars)) end
    return (prefix or "x") .. "_" .. table.concat(s)
end

-- ===== Drawing wrapper =====
local DrawRegistry = {objs = {}, count = 0}
local MAX_DRAWINGS = 6000
local function dnew(class, props)
    if DrawRegistry.count >= MAX_DRAWINGS then return nil end
    local ok, d = pcall(function() return Drawing.new(class) end)
    if not ok or not d then return nil end
    DrawRegistry.objs[d] = true
    DrawRegistry.count = DrawRegistry.count + 1
    if props then for k, v in pairs(props) do d[k] = v end end
    return d
end
local function dremove(d)
    if not d then return end
    if DrawRegistry.objs[d] then
        DrawRegistry.objs[d] = nil
        DrawRegistry.count = DrawRegistry.count - 1
    end
    pcall(function() d:Remove() end)
end
local function dremoveAll()
    for d in pairs(DrawRegistry.objs) do pcall(function() d:Remove() end) end
    DrawRegistry.objs = {}
    DrawRegistry.count = 0
end

local function sc(d, c) if d.Color ~= c then d.Color = c end end
local function st(d, t) if d.Transparency ~= t then d.Transparency = t end end
local function sk(d, t) if d.Thickness ~= t then d.Thickness = t end end
local function sv(d, v) if d.Visible ~= v then d.Visible = v end end
local function sf(d, a, b) if d.From ~= a then d.From = a end; if d.To ~= b then d.To = b end end
local function spos(d, p) if d.Position ~= p then d.Position = p end end
local function ssz(d, s) if d.Size ~= s then d.Size = s end end
local function stxt(d, t) if d.Text ~= t then d.Text = t end end

local clampi, floor, abs, min, max = math.clamp, math.floor, math.abs, math.min, math.max
local sqrt = math.sqrt
local Insert, Remove, Clear = table.insert, table.remove, table.clear
local function new(class, props, parent)
    local o = Instance.new(class)
    if parent then o.Parent = parent end
    if props then for k, v in next, props do o[k] = v end end
    return o
end
local function safe(fn, ...) pcall(fn, ...) end

-- ===== Cached player list =====
local playersCache = {}
local function refreshPlayersCache() playersCache = Players:GetPlayers() end
refreshPlayersCache()

-- ===== Bush optimization =====
local function hideBushPart(obj)
    if obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("Texture") then
        if obj.Transparency ~= 1 then obj.Transparency = 1 end
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") then
        if obj.Enabled then obj.Enabled = false end
    end
end
local function hideBushTree(root)
    if root:IsA("BasePart") or root:IsA("Decal") or root:IsA("Texture")
        or root:IsA("ParticleEmitter") or root:IsA("Beam") or root:IsA("Trail") then
        hideBushPart(root)
    end
    task.spawn(function()
        local descendants = root:GetDescendants()
        for i = 1, #descendants do
            hideBushPart(descendants[i])
            if i % 100 == 0 then task.wait(0.05 + math.random() * 0.05) end
        end
    end)
end
task.spawn(function()
    local descendants = Workspace:GetDescendants()
    for i = 1, #descendants do
        if unloaded then return end
        if descendants[i].Name == "Bush" then hideBushTree(descendants[i]) end
        if i % 100 == 0 then task.wait(0.05 + math.random() * 0.05) end
    end
end)
local bushAddedConn = Workspace.DescendantAdded:Connect(function(obj)
    if unloaded then return end
    if obj.Name == "Bush" then hideBushTree(obj); return end
    local ancestor = obj.Parent
    while ancestor and ancestor ~= Workspace do
        if ancestor.Name == "Bush" then hideBushPart(obj); return end
        ancestor = ancestor.Parent
    end
end)

-- ===== HideBody =====
local HideBody = {enabled = false}
local bodyParts = {}
local function isBodyPart(v)
    local n = v.Name:lower()
    local pn = v.Parent and v.Parent.Name:lower() or ""
    return n:find("leg",1,true) or n:find("foot",1,true) or n:find("arm",1,true)
        or n:find("hand",1,true) or n:find("torso",1,true) or n:find("head",1,true)
        or n:find("huy72727282",1,true) or pn:find("legs",1,true) or pn:find("huy72727282",1,true)
end
local function cacheBodyParts()
    local list = {}
    local ch = LP.Character
    if not ch then bodyParts = list return end
    for _, v in ipairs(ch:GetDescendants()) do
        if (v:IsA("BasePart") or v:IsA("MeshPart")) and isBodyPart(v) and not (v.Parent and v.Parent:IsA("Tool")) then
            list[#list+1] = v
        end
    end
    bodyParts = list
end
local function setBodyTransparency(t)
    for i = 1, #bodyParts do
        local v = bodyParts[i]
        if v and v.Parent then
            if v.Transparency ~= t then v.Transparency = t end
        end
    end
end
if LP.Character then cacheBodyParts() end
keepConnection(LP.CharacterAdded:Connect(function() task.wait(0.2); cacheBodyParts() end))

-- ===== Character cache (event-driven + health event) =====
local charCache = {}
local charConns = {}
local function disconnectCharConns(p)
    local list = charConns[p]
    if not list then return end
    for _, cn in ipairs(list) do pcall(function() cn:Disconnect() end) end
    charConns[p] = nil
end
local function rebuildChar(p)
    disconnectCharConns(p)
    local c = p.Character
    if not c then charCache[p] = nil; return end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    local hum = c:FindFirstChildOfClass("Humanoid")
    local hd  = c:FindFirstChild("Head")
    local part = hd or hrp
    local body = {}
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("BasePart") then body[d.Name] = d end
    end
    charCache[p] = {ch=c, hrp=hrp, hum=hum, head=hd, part=part, body=body, hp = hum and hum.Health or 0}
    local conns = {}
    local addConn = c.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") and charCache[p] and charCache[p].ch == c then
            charCache[p].body[d.Name] = d
        end
    end)
    local remConn = c.DescendantRemoving:Connect(function(d)
        if d:IsA("BasePart") and charCache[p] and charCache[p].ch == c then
            if charCache[p].body[d.Name] == d then charCache[p].body[d.Name] = nil end
        end
    end)
    conns[#conns+1] = addConn
    conns[#conns+1] = remConn
    if hum then
        local hc = hum.HealthChanged:Connect(function(h)
            if charCache[p] and charCache[p].ch == c then charCache[p].hp = h end
        end)
        conns[#conns+1] = hc
        charCache[p].hp = hum.Health
    end
    charConns[p] = conns
end
local function onChar(p) rebuildChar(p) end
for _, p in ipairs(playersCache) do
    if p ~= LP then
        keepConnection(p.CharacterAdded:Connect(function() task.wait(0.3); onChar(p) end))
        if p.Character then onChar(p) end
    end
end
keepConnection(Players.PlayerAdded:Connect(function(p)
    refreshPlayersCache()
    keepConnection(p.CharacterAdded:Connect(function() task.wait(0.3); onChar(p) end))
end))
keepConnection(Players.PlayerRemoving:Connect(function(p)
    refreshPlayersCache()
    charCache[p] = nil
    disconnectCharConns(p)
end))

-- ===== GUI =====
local parentGui
if gethui then
    local ok, h = pcall(gethui)
    if ok and h then parentGui = h end
end
if not parentGui then
    local ok, pg = pcall(function() return LP:WaitForChild("PlayerGui", 5) end)
    parentGui = (ok and pg) or CoreGui
end
local isMobile = UIS.TouchEnabled
local LOGO = "rbxassetid://134863926401932"
local C = {
    bg=Color3.fromRGB(0,0,0), panel=Color3.fromRGB(10,10,10), elem=Color3.fromRGB(18,18,18),
    hover=Color3.fromRGB(28,28,28), accent=Color3.fromRGB(255,255,255),
    text=Color3.fromRGB(255,255,255), dim=Color3.fromRGB(120,120,120), stroke=Color3.fromRGB(30,30,30),
}
local Gui = new("ScreenGui", {Name=randName("s"), ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=parentGui})
if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end
local vp = Camera.ViewportSize
local isSmall = isMobile or vp.X < 700
local W = isSmall and min(600, vp.X-16) or 600
local H = isSmall and min(440, vp.Y-16) or 400
local Main = new("Frame", {Parent=Gui, Size=UDim2.fromOffset(W,H), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=C.bg, BorderSizePixel=0, ClipsDescendants=true})
new("UICorner", {CornerRadius=UDim.new(0,12)}, Main)
new("UIStroke", {Color=C.stroke, Thickness=1}, Main)
local TopBar = new("Frame", {Parent=Main, Size=UDim2.new(1,0,0,40), BackgroundColor3=C.bg, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,12)}, TopBar)
new("Frame", {Parent=TopBar, Size=UDim2.new(1,0,0,12), Position=UDim2.new(0,0,1,-12), BackgroundColor3=C.bg, BorderSizePixel=0})
new("ImageLabel", {Parent=TopBar, Size=UDim2.fromOffset(28,28), Position=UDim2.new(0,12,0.5,-14), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("TextLabel", {Parent=TopBar, BackgroundTransparency=1, Position=UDim2.new(0,48,0,0), Size=UDim2.new(0,200,1,0), Font=Enum.Font.GothamBold, Text="CLOUD", TextColor3=C.text, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left})
local CloseBtn = new("TextButton", {Parent=TopBar, Size=UDim2.fromOffset(40,40), Position=UDim2.new(1,-40,0,0), BackgroundColor3=C.bg, Text="×", TextColor3=C.dim, Font=Enum.Font.Gotham, TextSize=22, BorderSizePixel=0, AutoButtonColor=false})
CloseBtn.MouseEnter:Connect(function() CloseBtn.TextColor3 = C.accent end)
CloseBtn.MouseLeave:Connect(function() CloseBtn.TextColor3 = C.dim end)
local Body = new("Frame", {Parent=Main, Size=UDim2.new(1,0,1,-40), Position=UDim2.new(0,0,0,40), BackgroundTransparency=1, BorderSizePixel=0})
local sidebarW = isMobile and 110 or 150
local Sidebar = new("Frame", {Parent=Body, Size=UDim2.new(0,sidebarW,1,0), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,10)}, Sidebar)
new("UIPadding", {PaddingTop=UDim.new(0,12), PaddingBottom=UDim.new(0,12), PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, Sidebar)
local SideList = new("Frame", {Parent=Sidebar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1})
new("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, SideList)
local Right = new("Frame", {Parent=Body, Size=UDim2.new(1,-(sidebarW+16),1,-16), Position=UDim2.new(0,sidebarW+8,0,8), BackgroundTransparency=1, BorderSizePixel=0})
local SubBar = new("Frame", {Parent=Right, Size=UDim2.new(1,0,0,32), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,8)}, SubBar)
new("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder}, SubBar)
new("UIPadding", {PaddingLeft=UDim.new(0,4), PaddingRight=UDim.new(0,4), PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4)}, SubBar)
local PageHost = new("Frame", {Parent=Right, Size=UDim2.new(1,0,1,-40), Position=UDim2.new(0,0,0,40), BackgroundTransparency=1, BorderSizePixel=0})
local tabs = {}
local activeTab, activeSub
local function setSubVisible(tabName, subName)
    local t = tabs[tabName]; if not t then return end
    for n, p in pairs(t.pages) do p.Visible = (n == subName) end
    for n, b in pairs(t.subBtns) do
        local on = (n == subName); b.BackgroundColor3 = on and C.hover or C.panel; b.TextColor3 = on and C.accent or C.dim
    end
    activeSub = subName
end
local function selectTab(name)
    activeTab = name
    for n, t in pairs(tabs) do
        local on = (n == name)
        t.btn.BackgroundColor3 = on and C.hover or C.panel; t.btn.TextColor3 = on and C.accent or C.dim
        t.page.Visible = on
        if t.subHolder then t.subHolder.Visible = on and #t.subList > 0 end
    end
    local t = tabs[name]
    if t and #t.subList > 0 then
        SubBar.Visible = true; PageHost.Position = UDim2.new(0,0,0,40); PageHost.Size = UDim2.new(1,0,1,-40)
        setSubVisible(name, t.subList[1])
    else
        SubBar.Visible = false; PageHost.Position = UDim2.new(0,0,0,0); PageHost.Size = UDim2.new(1,0,1,0)
    end
end
local function makeTab(name, subs)
    local btn = new("TextButton", {Parent=SideList, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.panel, Text=name, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutoButtonColor=false})
    new("UICorner", {CornerRadius=UDim.new(0,6)}, btn)
    new("UIPadding", {PaddingLeft=UDim.new(0,12)}, btn)
    local page = new("Frame", {Parent=PageHost, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
    local tab = {btn=btn, page=page, pages={}, subBtns={}, subList={}, subHolder=nil}
    if subs and #subs > 0 then
        local holder = new("Frame", {Parent=SubBar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
        new("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder}, holder)
        tab.subHolder = holder
        for _, sn in ipairs(subs) do
            local sb = new("TextButton", {Parent=holder, Size=UDim2.new(0,80,1,0), BackgroundColor3=C.panel, Text=sn, Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, BorderSizePixel=0, AutoButtonColor=false})
            new("UICorner", {CornerRadius=UDim.new(0,6)}, sb)
            local p = new("ScrollingFrame", {Parent=page, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=C.stroke, CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollingDirection=Enum.ScrollingDirection.Y})
            new("UIListLayout", {Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder}, p)
            new("UIPadding", {PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,10)}, p)
            p.Visible = false
            tab.pages[sn] = p; tab.subBtns[sn] = sb; tab.subList[#tab.subList+1] = sn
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
    new("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, h)
    new("TextLabel", {Parent=h, Size=UDim2.new(1,0,0,18), BackgroundTransparency=1, Text=title, Font=Enum.Font.GothamBold, TextSize=12, TextColor3=C.accent, TextXAlignment=Enum.TextXAlignment.Left})
    return h
end
local function makeToggle(parent, text, default, cb)
    local state = default or false
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,6)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-50,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local sw = new("Frame", {Parent=f, Size=UDim2.fromOffset(36,18), Position=UDim2.new(1,-36,0.5,-9), BackgroundColor3=state and C.accent or C.hover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0)}, sw)
    local knob = new("Frame", {Parent=sw, Size=UDim2.fromOffset(14,14), Position=state and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7), BackgroundColor3=state and C.bg or C.dim, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0)}, knob)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local function apply(v)
        state = v
        sw.BackgroundColor3 = v and C.accent or C.hover
        knob.Position = v and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7)
        knob.BackgroundColor3 = v and C.bg or C.dim
    end
    btn.MouseButton1Click:Connect(function() apply(not state); if cb then pcall(cb, state) end end)
    return {set=apply}
end
local function makeSlider(parent, text, mn, mx, default, cb)
    local range = mx - mn
    local val = default or mn
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,44), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,6)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-50,0,16), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,50,0,16), Position=UDim2.new(1,-50,0,0), BackgroundTransparency=1, Text=tostring(val), Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right})
    local bar = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,4), Position=UDim2.new(0,0,0,28), BackgroundColor3=C.hover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,2)}, bar)
    local fill = new("Frame", {Parent=bar, Size=UDim2.new((val-mn)/range,0,1,0), BackgroundColor3=C.accent, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,2)}, fill)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local drag = false
    local function set(v)
        val = v; fill.Size = UDim2.new((v-mn)/range,0,1,0); vL.Text = tostring(v)
    end
    local function upd(x)
        local rel = clampi((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        local nv = floor((mn + range*rel)*100 + 0.5)/100
        if nv ~= val then set(nv); if cb then pcall(cb, val) end end
    end
    btn.InputBegan:Connect(function(i)
        local t = i.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then drag = true; upd(i.Position.X) end
    end)
    keepConnection(UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
    end))
    keepConnection(UIS.InputEnded:Connect(function(i)
        local t = i.UserInputType
        if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag = false end
    end))
    return {set=set}
end
local function makeButton(parent, text, cb)
    local b = new("TextButton", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, AutoButtonColor=false})
    new("UICorner", {CornerRadius=UDim.new(0,6)}, b)
    b.MouseEnter:Connect(function() b.BackgroundColor3 = C.hover end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = C.elem end)
    b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return b
end
local function makeDropdown(parent, text, opts, default, cb)
    local cur = default or opts[1]; local expanded = false
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, ClipsDescendants=true})
    new("UICorner", {CornerRadius=UDim.new(0,6)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-100,0,34), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,100,0,34), Position=UDim2.new(1,-100,0,0), BackgroundTransparency=1, Text=tostring(cur), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right})
    local lst = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,#opts*26), Position=UDim2.new(0,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, Visible=false})
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder}, lst)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,0,34), BackgroundTransparency=1, Text=""})
    btn.MouseButton1Click:Connect(function()
        expanded = not expanded; lst.Visible = expanded
        f.Size = UDim2.new(1,0,0, expanded and (34 + #opts*26) or 34)
    end)
    for _, opt in ipairs(opts) do
        local ob = new("TextButton", {Parent=lst, Size=UDim2.new(1,0,0,26), BackgroundColor3=C.elem, Text=tostring(opt), Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.text, BorderSizePixel=0, AutoButtonColor=false})
        new("UIPadding", {PaddingLeft=UDim.new(0,12)}, ob)
        ob.MouseEnter:Connect(function() ob.BackgroundColor3 = C.hover end)
        ob.MouseLeave:Connect(function() ob.BackgroundColor3 = C.elem end)
        ob.MouseButton1Click:Connect(function()
            cur = opt; vL.Text = tostring(opt)
            expanded = false; lst.Visible = false; f.Size = UDim2.new(1,0,0,34)
            if cb then pcall(cb, opt) end
        end)
    end
    return {set=function(v) cur = v; vL.Text = tostring(v) end}
end
local function makeColor(parent, text, default, cb)
    local col = default or Color3.new(1,1,1)
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,6)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-34,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local box = new("Frame", {Parent=f, Size=UDim2.fromOffset(18,18), Position=UDim2.new(1,-18,0.5,-9), BackgroundColor3=col, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,4)}, box)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local picking = false
    btn.MouseButton1Click:Connect(function()
        if picking then return end
        picking = true
        local g = new("ScreenGui", {Parent=parentGui, ResetOnSpawn=false})
        local fr = new("Frame", {Parent=g, Size=UDim2.fromOffset(200,140), Position=UDim2.new(0.5,-100,0.5,-70), BackgroundColor3=C.panel, BorderSizePixel=0})
        new("UICorner", {CornerRadius=UDim.new(0,10)}, fr)
        new("UIStroke", {Color=C.stroke}, fr)
        new("TextLabel", {Parent=fr, Size=UDim2.new(1,0,0,24), BackgroundTransparency=1, Text="RGB", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12})
        local v = {r=col.R, g=col.G, b=col.B}
        for i, ch in ipairs({"r","g","b"}) do
            local tf = new("Frame", {Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,0,26+i*28), BackgroundColor3=C.elem, BorderSizePixel=0})
            new("UICorner", {CornerRadius=UDim.new(0,6)}, tf)
            new("TextLabel", {Parent=tf, Size=UDim2.new(0,20,1,0), BackgroundTransparency=1, Text=ch:upper(), TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12})
            local tb = new("TextBox", {Parent=tf, Size=UDim2.new(1,-24,1,0), Position=UDim2.new(0,24,0,0), BackgroundTransparency=1, Text=tostring(floor(v[ch]*255)), TextColor3=C.text, Font=Enum.Font.Gotham, TextSize=12, ClearTextOnFocus=false})
            tb.FocusLost:Connect(function()
                local n = tonumber(tb.Text) or 0
                v[ch] = clampi(n,0,255)/255
                box.BackgroundColor3 = Color3.new(v.r,v.g,v.b)
                if cb then pcall(cb, box.BackgroundColor3) end
            end)
        end
        local ob = new("TextButton", {Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,1,-32), BackgroundColor3=C.accent, Text="OK", TextColor3=C.bg, Font=Enum.Font.GothamBold, TextSize=12, BorderSizePixel=0, AutoButtonColor=false})
        new("UICorner", {CornerRadius=UDim.new(0,6)}, ob)
        ob.MouseButton1Click:Connect(function() g:Destroy(); picking = false end)
    end)
    return {set=function(v) box.BackgroundColor3 = v end}
end

-- ===== Misc / Noclip (randomized interval) =====
local Misc = {noGrass=false, antiFog=false, fullbright=false}
local Noclip = {enabled=false}
local noclipOriginal = {}
local nextNoclipUpdate = 0
local function setNoclip(enabled)
    Noclip.enabled = enabled
    if not enabled then
        for part, original in pairs(noclipOriginal) do
            if part and part.Parent then pcall(function() part.CanCollide = original end) end
        end
        table.clear(noclipOriginal)
    end
end
local function applyNoclip()
    local character = LP.Character
    if not Noclip.enabled or not character then return end
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if noclipOriginal[part] == nil then noclipOriginal[part] = part.CanCollide end
            if part.CanCollide then part.CanCollide = false end
        end
    end
end

-- ===== FreeCam =====
local FreeCam = {
    enabled = false, speed = 42, sensitivity = 0.22,
    position = Vector3.zero, yaw = 0, pitch = 0, held = {},
    savedType = nil, savedSubject = nil, savedCFrame = nil, savedFov = nil,
    touchLookId = nil, touchLookPos = nil,
}
local freeCamStepName = "CloudFreeCamStep_" .. tostring(math.random(10000,99999))
local freeCamOverlay
local function freeCamSetHeld(key, down) FreeCam.held[key] = down end
local function freeCamStop()
    if not FreeCam.enabled then return end
    FreeCam.enabled = false
    pcall(function() RunService:UnbindFromRenderStep(freeCamStepName) end)
    if freeCamOverlay then freeCamOverlay:Destroy(); freeCamOverlay = nil end
    table.clear(FreeCam.held)
    FreeCam.touchLookId, FreeCam.touchLookPos = nil, nil
    local cam = Workspace.CurrentCamera
    if cam then
        cam.CameraType = FreeCam.savedType or Enum.CameraType.Custom
        cam.CameraSubject = FreeCam.savedSubject
        if FreeCam.savedCFrame then cam.CFrame = FreeCam.savedCFrame end
        if FreeCam.savedFov then cam.FieldOfView = FreeCam.savedFov end
    end
end
local function freeCamStart()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    FreeCam.savedType = cam.CameraType
    FreeCam.savedSubject = cam.CameraSubject
    FreeCam.savedCFrame = cam.CFrame
    FreeCam.savedFov = cam.FieldOfView
    FreeCam.position = cam.CFrame.Position
    local look = cam.CFrame.LookVector
    FreeCam.yaw = math.atan2(-look.X, -look.Z)
    FreeCam.pitch = math.asin(math.clamp(look.Y, -1, 1))
    FreeCam.enabled = true
    cam.CameraType = Enum.CameraType.Scriptable
    freeCamOverlay = new("Frame", {
        Parent = Gui, Name = randName("fc"),
        Size = UDim2.fromOffset(168, 150),
        Position = UDim2.new(1, -184, 1, -174),
        BackgroundTransparency = 1, Visible = true, ZIndex = 50,
    })
    local function holdButton(label, key, x, y)
        local b = new("TextButton", {
            Parent = freeCamOverlay, Size = UDim2.fromOffset(48, 42),
            Position = UDim2.fromOffset(x, y), BackgroundColor3 = C.panel,
            BackgroundTransparency = 0.12, Text = label, TextColor3 = C.text,
            Font = Enum.Font.GothamBold, TextSize = 14, BorderSizePixel = 0,
            AutoButtonColor = false, ZIndex = 51,
        })
        new("UICorner", {CornerRadius = UDim.new(0, 9)}, b)
        new("UIStroke", {Color = C.accent, Transparency = 0.25}, b)
        b.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                freeCamSetHeld(key, true)
            end
        end)
        b.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                freeCamSetHeld(key, false)
            end
        end)
    end
    holdButton("▲", "forward", 60, 0); holdButton("▼", "back", 60, 96)
    holdButton("◀", "left", 8, 48); holdButton("▶", "right", 112, 48)
    holdButton("+", "up", 112, 0); holdButton("-", "down", 112, 96)
    RunService:BindToRenderStep(freeCamStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
        if not FreeCam.enabled then return end
        local currentCam = Workspace.CurrentCamera
        if not currentCam then return end
        currentCam.CameraType = Enum.CameraType.Scriptable
        local move = Vector3.zero
        if FreeCam.held.forward or UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.Up) then move += Vector3.new(0,0,-1) end
        if FreeCam.held.back or UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.Down) then move += Vector3.new(0,0,1) end
        if FreeCam.held.left or UIS:IsKeyDown(Enum.KeyCode.A) then move += Vector3.new(-1,0,0) end
        if FreeCam.held.right or UIS:IsKeyDown(Enum.KeyCode.D) then move += Vector3.new(1,0,0) end
        if FreeCam.held.up or UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0,1,0) end
        if FreeCam.held.down or UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q) then move += Vector3.new(0,-1,0) end
        local fast = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 2.5 or 1
        local rotation = CFrame.fromOrientation(FreeCam.pitch, FreeCam.yaw, 0)
        if move.Magnitude > 0 then
            FreeCam.position += rotation:VectorToWorldSpace(move.Unit) * FreeCam.speed * fast * dt
        end
        currentCam.CFrame = CFrame.new(FreeCam.position) * rotation
    end)
end
local function setFreeCam(enabled) if enabled then if not FreeCam.enabled then freeCamStart() end else freeCamStop() end end
keepConnection(UIS.InputChanged:Connect(function(input, processed)
    if not FreeCam.enabled then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        FreeCam.yaw -= input.Delta.X * FreeCam.sensitivity * 0.01
        FreeCam.pitch = math.clamp(FreeCam.pitch - input.Delta.Y * FreeCam.sensitivity * 0.01, -1.50, 1.50)
    elseif input.UserInputType == Enum.UserInputType.Touch and FreeCam.touchLookId == input then
        local pos = input.Position; local delta = pos - FreeCam.touchLookPos; FreeCam.touchLookPos = pos
        FreeCam.yaw -= delta.X * FreeCam.sensitivity * 0.01
        FreeCam.pitch = math.clamp(FreeCam.pitch - delta.Y * FreeCam.sensitivity * 0.01, -1.50, 1.50)
    end
end))
keepConnection(UIS.InputBegan:Connect(function(input, processed)
    if not FreeCam.enabled or processed then return end
    if input.UserInputType == Enum.UserInputType.Touch then
        local pos = input.Position
        local overPad = freeCamOverlay and pos.X >= freeCamOverlay.AbsolutePosition.X
            and pos.Y >= freeCamOverlay.AbsolutePosition.Y
            and pos.X <= freeCamOverlay.AbsolutePosition.X + freeCamOverlay.AbsoluteSize.X
            and pos.Y <= freeCamOverlay.AbsolutePosition.Y + freeCamOverlay.AbsoluteSize.Y
        if not overPad then FreeCam.touchLookId = input; FreeCam.touchLookPos = pos end
    end
end))
keepConnection(UIS.InputEnded:Connect(function(input)
    if FreeCam.touchLookId == input then FreeCam.touchLookId, FreeCam.touchLookPos = nil, nil end
end))
keepConnection(LP.CharacterAdded:Connect(function() table.clear(noclipOriginal) end))

-- ===== Lighting =====
local function noGrassAndShaders()
    local Terrain = Workspace:FindFirstChildOfClass("Terrain")
    if Terrain and sethiddenproperty then safe(sethiddenproperty, Terrain, "Decoration", false) end
    Lighting.GlobalShadows = false
    task.spawn(function()
        local parts = Workspace:GetDescendants()
        for i = 1, #parts do
            if unloaded then return end
            local v = parts[i]
            if v:IsA("BasePart") and v.CastShadow then v.CastShadow = false end
            if i % 100 == 0 then task.wait(0.05 + math.random() * 0.05) end
        end
    end)
end
local function applyAntiFog()
    if Lighting.FogStart ~= 0 then Lighting.FogStart = 0 end
    if Lighting.FogEnd < 1000000 then Lighting.FogEnd = 1000000 end
    for _, effect in ipairs(Lighting:GetDescendants()) do
        if effect:IsA("Atmosphere") then
            if effect.Density ~= 0 then effect.Density = 0 end
            if effect.Haze ~= 0 then effect.Haze = 0 end
            if effect.Glare ~= 0 then effect.Glare = 0 end
        end
    end
end
local function applyFullbright()
    if Lighting.Brightness ~= 3 then Lighting.Brightness = 3 end
    if Lighting.ClockTime ~= 14 then Lighting.ClockTime = 14 end
    local ambient = Color3.fromRGB(190, 190, 190)
    local outdoor = Color3.fromRGB(220, 220, 220)
    if Lighting.Ambient ~= ambient then Lighting.Ambient = ambient end
    if Lighting.OutdoorAmbient ~= outdoor then Lighting.OutdoorAmbient = outdoor end
    if Lighting.GlobalShadows then Lighting.GlobalShadows = false end
    if Lighting.EnvironmentDiffuseScale ~= 1 then Lighting.EnvironmentDiffuseScale = 1 end
    if Lighting.EnvironmentSpecularScale ~= 1 then Lighting.EnvironmentSpecularScale = 1 end
end
local function enforceLighting()
    if Misc.antiFog then applyAntiFog() end
    if Misc.fullbright then applyFullbright() end
end
task.spawn(function()
    while not unloaded do
        task.wait(0.4 + math.random() * 0.2)
        if Misc.antiFog or Misc.fullbright then enforceLighting() end
    end
end)

-- ===== Stretch =====
local Stretch = {enabled=false, ratio=0.65}
local STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,0.65,0, 0,0,1)
local function applyStretch() STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,Stretch.ratio,0, 0,0,1) end
local function setStretchRatio(r) Stretch.ratio = clampi(r, 0.2, 2.0); if Stretch.enabled then applyStretch() end end

-- ===== Aimbot (with smoothing) =====
local Aimbot = {enabled=false, fov=120, part="Head", team=true, wall=false, showFov=true, color=Color3.fromRGB(255,255,255), alpha=0.6, thick=1, smooth=0}
local fovCircle = dnew("Circle")
if fovCircle then
    fovCircle.Thickness = 1; fovCircle.Color = Aimbot.color; fovCircle.Transparency = 0.6
    fovCircle.Filled = false; fovCircle.Visible = false; fovCircle.NumSides = 60
end
local aimRay = RaycastParams.new()
aimRay.FilterType = Enum.RaycastFilterType.Exclude
aimRay.FilterDescendantsInstances = {Camera}
local aimVisCache = {}
local function aimVisible(part)
    local now = os.clock()
    local c = aimVisCache[part]
    if c and now - c.t < 0.1 then return c.v end
    local r = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, aimRay)
    local v = not r or r.Instance:IsDescendantOf(part.Parent)
    aimVisCache[part] = {t = now, v = v}
    return v
end
local function aimTarget()
    local vp2 = Camera.ViewportSize
    local cX, cY = vp2.X*0.5, vp2.Y*0.5
    local best, bd = nil, Aimbot.fov
    for _, p in ipairs(playersCache) do
        if p == LP then continue end
        if Aimbot.team and p.Team and p.Team == LP.Team then continue end
        local cache = charCache[p]
        local hum = cache and cache.hum
        local part = cache and (cache.ch:FindFirstChild(Aimbot.part) or cache.hrp)
        if not hum or cache.hp <= 0 or not part then continue end
        if Aimbot.wall and not aimVisible(part) then continue end
        local sp, on = Camera:WorldToViewportPoint(part.Position)
        if not on then continue end
        local dx, dy = sp.X - cX, sp.Y - cY
        local d2 = dx*dx + dy*dy
        if d2 < bd*bd then bd = sqrt(d2); best = part end
    end
    return best
end

-- ===== Bots =====
local BotAim = {enabled=false, maxDist=1000, fov=120, showFov=true, wall=false}
local BotESP = {enabled=false, maxDist=1000, mode="White", custom=Color3.fromRGB(255,255,255), thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5, corner=0.25, lines=false}
local BOT_NAMES = {Scientist=true}
local botFovCircle = dnew("Circle")
if botFovCircle then
    botFovCircle.Thickness = 1; botFovCircle.Color = Color3.fromRGB(255,255,255)
    botFovCircle.Transparency = 0.6; botFovCircle.Filled = false
    botFovCircle.Visible = false; botFovCircle.NumSides = 60
end
local botTargets, botDrawings = {}, {}
local botTargetMap = {}
local function botTargetPart(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj:FindFirstChild("Head", true)
            or obj:FindFirstChild("HumanoidRootPart", true)
            or obj.PrimaryPart
            or obj:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end
local function botRemoveTarget(obj)
    local entry = botTargetMap[obj]
    if not entry then return end
    botTargetMap[obj] = nil
    for i = #botTargets, 1, -1 do
        if botTargets[i] == entry then Remove(botTargets, i); break end
    end
    local d = botDrawings[obj]
    if d then
        dremove(d.Fill)
        for i=1,8 do dremove(d.Line[i]); dremove(d.Outline[i]) end
        dremove(d.Tracer)
        botDrawings[obj] = nil
    end
end
local function botUpsertTarget(obj)
    if not obj or not obj.Parent or not BOT_NAMES[obj.Name]
        or not (obj:IsA("Model") or obj:IsA("BasePart")) then return end
    local part = botTargetPart(obj)
    if not part then return end
    local entry = botTargetMap[obj]
    if entry then entry.part = part
    else
        entry = {object=obj, part=part}
        botTargetMap[obj] = entry
        botTargets[#botTargets+1] = entry
    end
end
local function findScientistAncestor(obj)
    local current = obj
    while current and current ~= Workspace do
        if BOT_NAMES[current.Name] and (current:IsA("Model") or current:IsA("BasePart")) then
            return current
        end
        current = current.Parent
    end
    return nil
end
local botAddedConn = Workspace.DescendantAdded:Connect(function(obj)
    if unloaded then return end
    if BOT_NAMES[obj.Name] then botUpsertTarget(obj)
    else local a = findScientistAncestor(obj); if a then botUpsertTarget(a) end end
end)
local botRemovingConn = Workspace.DescendantRemoving:Connect(function(obj)
    if unloaded then return end
    if BOT_NAMES[obj.Name] then botRemoveTarget(obj)
    else
        local a = findScientistAncestor(obj)
        if a and botTargetMap[a] then
            task.defer(function() if a.Parent then botUpsertTarget(a) end end)
        end
    end
end)
task.spawn(function()
    local descendants = Workspace:GetDescendants()
    for i = 1, #descendants do
        if unloaded then return end
        if BOT_NAMES[descendants[i].Name] then botUpsertTarget(descendants[i]) end
        if i % 100 == 0 then task.wait(0.05 + math.random() * 0.05) end
    end
end)
local botAimRay = RaycastParams.new()
botAimRay.FilterType = Enum.RaycastFilterType.Exclude
local botVisCache = {}
local function botAimVisible(part, targetObject)
    local now = os.clock()
    local c = botVisCache[part]
    if c and now - c.t < 0.1 then return c.v end
    local hit = Workspace:Raycast(Camera.CFrame.Position, part.Position-Camera.CFrame.Position, botAimRay)
    local v = not hit or hit.Instance == part or hit.Instance:IsDescendantOf(targetObject)
    botVisCache[part] = {t = now, v = v}
    return v
end
local function botAimTarget(camPos)
    local vp = Camera.ViewportSize
    local cx, cy = vp.X*0.5, vp.Y*0.5
    local best, bestD = nil, BotAim.fov
    for _, entry in ipairs(botTargets) do
        local obj, part = entry.object, entry.part
        if obj.Parent and part.Parent then
            local worldDist = (part.Position-camPos).Magnitude
            if worldDist <= BotAim.maxDist and (not BotAim.wall or botAimVisible(part, obj)) then
                local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local dx, dy = screen.X-cx, screen.Y-cy
                    local d = sqrt(dx*dx+dy*dy)
                    if d < bestD then bestD, best = d, part end
                end
            end
        end
    end
    return best
end
local function botGetBounds(entry)
    local obj = entry.object
    if obj:IsA("Model") then
        local ok, cf, size = pcall(function() return obj:GetBoundingBox() end)
        if ok then return cf, size end
    end
    local part = entry.part
    if part and part.Parent then return part.CFrame, part.Size end
    return nil
end
local function botDrawFor(entry)
    local d = botDrawings[entry.object]
    if d then return d end
    d = {Fill=dnew("Square"), Line={}, Outline={}, Tracer=dnew("Line")}
    if not d.Fill or not d.Tracer then
        if d.Fill then dremove(d.Fill) end
        if d.Tracer then dremove(d.Tracer) end
        return nil
    end
    d.Fill.Filled = true; d.Fill.Visible = false; d.Fill.Transparency = 0.5
    for i=1,8 do
        d.Line[i] = dnew("Line"); d.Outline[i] = dnew("Line")
        if not d.Line[i] or not d.Outline[i] then return nil end
        d.Line[i].Visible=false; d.Line[i].Transparency=1
        d.Outline[i].Visible=false; d.Outline[i].Transparency=1; d.Outline[i].Color=Color3.new()
    end
    d.Tracer.Visible = false; d.Tracer.Transparency = 1
    botDrawings[entry.object] = d
    return d
end
local function botHideBox(d)
    sv(d.Fill, false)
    for i=1,8 do sv(d.Line[i], false); sv(d.Outline[i], false) end
end
local function botHideDrawing(d) botHideBox(d); sv(d.Tracer, false) end
local function botHideAll() for _, d in pairs(botDrawings) do botHideDrawing(d) end end

-- ===== 2D ESP =====
local CM = {White=Color3.fromRGB(255,255,255), Red=Color3.fromRGB(255,50,50), Green=Color3.fromRGB(50,255,50), Cyan=Color3.fromRGB(0,255,255), Purple=Color3.fromRGB(180,0,255), Custom=Color3.fromRGB(255,255,255)}
local E2 = {enabled=false, showBox=true, mode="White", custom=Color3.fromRGB(255,255,255), thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5, corner=0.25, maxDist=2500, tagName=true, tagHP=true, tagDistance=true}
local e2Draw = {}
local e2List = {}
local function e2Add(p)
    if p == LP or e2Draw[p] then return end
    local d = {Fill=dnew("Square"), Line={}, Outline={}, Tag=dnew("Text"), Player=p}
    if not d.Fill or not d.Tag then
        if d.Fill then dremove(d.Fill) end
        if d.Tag then dremove(d.Tag) end
        return
    end
    d.Fill.Filled = true; d.Fill.Visible = false; d.Fill.Transparency = 0.5
    d.Tag.Center = true; d.Tag.Outline = true; d.Tag.Size = 13; d.Tag.Visible = false
    for i=1,8 do
        d.Line[i] = dnew("Line"); d.Outline[i] = dnew("Line")
        if not d.Line[i] or not d.Outline[i] then return end
        d.Line[i].Visible=false; d.Line[i].Transparency=1
        d.Outline[i].Visible=false; d.Outline[i].Transparency=1; d.Outline[i].Color=Color3.new()
    end
    e2Draw[p] = d
    e2List[#e2List+1] = d
end
local function e2Remove(p)
    local d = e2Draw[p]; if not d then return end
    dremove(d.Fill); dremove(d.Tag)
    for i=1,8 do dremove(d.Line[i]); dremove(d.Outline[i]) end
    e2Draw[p] = nil
    for i = #e2List, 1, -1 do if e2List[i] == d then Remove(e2List, i); break end end
end
local function e2Hide(d)
    sv(d.Fill, false); sv(d.Tag, false)
    for i=1,8 do sv(d.Line[i], false); sv(d.Outline[i], false) end
end

-- ===== Skeleton =====
local Skeleton = {enabled=false, mode="White", custom=Color3.fromRGB(255,255,255), thick=1.5, maxDist=2500, outline=true, outlineThick=3}
local SKELETON_DEFAULT_COLOR = Color3.fromRGB(255,255,255)
local SKELETON_PAIRS = {
    {"Head","UpperTorso"}, {"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"}, {"LeftUpperArm","LeftLowerArm"}, {"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"}, {"RightUpperArm","RightLowerArm"}, {"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"}, {"LeftUpperLeg","LeftLowerLeg"}, {"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"}, {"RightUpperLeg","RightLowerLeg"}, {"RightLowerLeg","RightFoot"},
    {"Head","Torso"}, {"Torso","Left Arm"}, {"Torso","Right Arm"}, {"Torso","Left Leg"}, {"Torso","Right Leg"},
}
local skeletonDraw = {}
local function skeletonAdd(p)
    if p == LP or skeletonDraw[p] then return end
    local entry = {inner={}, outer={}}
    for i=1,#SKELETON_PAIRS do
        entry.inner[i] = dnew("Line"); entry.outer[i] = dnew("Line")
        if not entry.inner[i] or not entry.outer[i] then return end
        entry.inner[i].Visible=false; entry.inner[i].Transparency=1
        entry.outer[i].Visible=false; entry.outer[i].Transparency=1; entry.outer[i].Color=Color3.fromRGB(255,255,255)
    end
    skeletonDraw[p] = entry
end
local function skeletonHide(entry)
    for i=1,#SKELETON_PAIRS do sv(entry.inner[i], false); sv(entry.outer[i], false) end
end
local function skeletonRemove(p)
    local entry=skeletonDraw[p]; if not entry then return end
    for i=1,#SKELETON_PAIRS do dremove(entry.inner[i]); dremove(entry.outer[i]) end
    skeletonDraw[p]=nil
end

-- ===== Chams / Lines (Drawing-based, NO BillboardGui) =====
local Ch = {enabled=false, fill=Color3.fromRGB(30,30,30), outline=Color3.new(1,1,1), fillA=0.5, outlineA=0, maxDist=2500}
local Ln = {enabled=false, color=Color3.new(1,1,1), thick=1, maxDist=2500}
local chDraw, chLn = {}, {}
local function chSetup(p)
    if p == LP or chDraw[p] then return end
    local fill = dnew("Square"); local outline = dnew("Square")
    if not fill or not outline then
        if fill then dremove(fill) end
        if outline then dremove(outline) end
        return
    end
    fill.Filled = true; fill.Transparency = Ch.fillA; fill.Visible = false
    outline.Filled = false; outline.Thickness = 1; outline.Visible = false
    chDraw[p] = {Fill=fill, Outline=outline}
    local l = dnew("Line"); if l then l.Visible=false; l.Transparency=1 end
    chLn[p] = l
end
local function chRemove(p)
    local d = chDraw[p]
    if d then dremove(d.Fill); dremove(d.Outline); chDraw[p]=nil end
    local l = chLn[p]; if l then dremove(l); chLn[p]=nil end
end

-- ===== Corpse ESP (Drawing-based) =====
local CorpseESP = {
    chams = false, lines = false, maxDist = 150,
    fill = Color3.fromRGB(255, 170, 70), outline = Color3.fromRGB(255, 255, 255),
    fillA = 0.45, outlineA = 0, lineColor = Color3.fromRGB(255, 170, 70), lineThick = 1.5,
}
local corpseEntries, corpseList = {}, {}
local corpseAddConn, corpseRemoveConn
local function corpsePart(model)
    if not model or not model:IsA("Model") then return nil end
    return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end
local function corpseRemove(model)
    local entry = corpseEntries[model]
    if not entry then return end
    corpseEntries[model] = nil
    dremove(entry.Fill); dremove(entry.Outline); dremove(entry.Line)
    for i = #corpseList, 1, -1 do
        if corpseList[i] == entry then table.remove(corpseList, i); break end
    end
end
local function corpseAdd(model)
    if not model or not model.Parent or model.Name ~= "DeathBackpack"
        or not model:IsA("Model") or corpseEntries[model] then return end
    local part = corpsePart(model)
    if not part then return end
    local fill = dnew("Square"); local outline = dnew("Square"); local line = dnew("Line")
    if not fill or not outline or not line then
        if fill then dremove(fill) end
        if outline then dremove(outline) end
        if line then dremove(line) end
        return
    end
    fill.Filled = true; fill.Visible = false
    outline.Filled = false; outline.Thickness = 1; outline.Visible = false
    line.Visible = false; line.Transparency = 1
    local entry = {Model=model, Part=part, Fill=fill, Outline=outline, Line=line}
    corpseEntries[model] = entry
    corpseList[#corpseList + 1] = entry
end
local function corpseInit()
    if corpseAddConn then return end
    corpseAddConn = Workspace.DescendantAdded:Connect(function(obj)
        if obj:IsA("Model") and obj.Name == "DeathBackpack" then
            task.defer(function() corpseAdd(obj) end)
        end
    end)
    corpseRemoveConn = Workspace.DescendantRemoving:Connect(function(obj)
        if corpseEntries[obj] then corpseRemove(obj)
        else
            for model in pairs(corpseEntries) do
                if obj == model or obj:IsDescendantOf(model) then
                    task.defer(function()
                        if model.Parent then
                            local part = corpsePart(model)
                            if part then corpseEntries[model].Part = part else corpseRemove(model) end
                        else corpseRemove(model) end
                    end)
                    break
                end
            end
        end
    end)
    task.spawn(function()
        local descendants = Workspace:GetDescendants()
        for i = 1, #descendants do
            if unloaded or not corpseAddConn then return end
            if descendants[i]:IsA("Model") and descendants[i].Name == "DeathBackpack" then corpseAdd(descendants[i]) end
            if i % 100 == 0 then task.wait(0.05 + math.random() * 0.05) end
        end
    end)
end
local function corpseShutdown()
    if corpseAddConn then corpseAddConn:Disconnect(); corpseAddConn = nil end
    if corpseRemoveConn then corpseRemoveConn:Disconnect(); corpseRemoveConn = nil end
    for i = #corpseList, 1, -1 do corpseRemove(corpseList[i].Model) end
end

-- ===== Ore ESP (Drawing-based, NO BillboardGui) =====
local O = {
    enabled=false, sulfur=true, metal=true, stone=true, hemp=true,
    fill=Color3.new(1,1,1), outline=Color3.new(0,0,0), fillA=0.5, outlineA=0,
    showLines=true, lineColor=Color3.new(0,0,0), lineThick=1,
    auto=true, interval=60, maxDist=2500, iconSize=24,
}
local ORE = {
    SulfurOre = {name="Sulfur", color=Color3.fromRGB(255,255,0)},
    MetalOre  = {name="Metal",  color=Color3.fromRGB(180,180,180)},
    StoneRock = {name="Stone",  color=Color3.fromRGB(150,150,150)},
    Hemp = {name="Hemp", color=Color3.fromRGB(80,220,110)},
}
local oCache = {}
local oList = {}
local oAddConn, oRemoveConn
local function oreMakeEntry(model, part, info)
    local sq = dnew("Square"); local txt = dnew("Text"); local line = dnew("Line")
    if not sq or not txt or not line then
        if sq then dremove(sq) end
        if txt then dremove(txt) end
        if line then dremove(line) end
        return nil
    end
    sq.Filled = true; sq.Color = info.color; sq.Transparency = 0.3; sq.Visible = false
    txt.Text = info.name; txt.Color = info.color; txt.Outline = true
    txt.OutlineColor = Color3.new(0,0,0); txt.Size = 14; txt.Center = true; txt.Visible = false
    line.Visible = false; line.Transparency = 1
    return {Model=model, Part=part, Square=sq, Text=txt, Line=line, Type=info}
end
local function oreAddModel(model)
    if not model:IsA("Model") then return end
    local info = ORE[model.Name]
    if not info and string.lower(model.Name) == "hemp" then info = ORE.Hemp end
    if not info or oCache[model] then return end
    local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if not part then return end
    local entry = oreMakeEntry(model, part, info)
    if not entry then return end
    oCache[model] = entry; oList[#oList+1] = entry
end
local function oreRemoveModel(model)
    local entry = oCache[model]; if not entry then return end
    dremove(entry.Square); dremove(entry.Text); dremove(entry.Line)
    oCache[model] = nil
    for i = #oList, 1, -1 do if oList[i] == entry then Remove(oList, i); break end end
end
local function oreClear()
    for i = #oList, 1, -1 do
        local e = oList[i]
        dremove(e.Square); dremove(e.Text); dremove(e.Line)
    end
    Clear(oList); Clear(oCache)
end
local oreScanGeneration = 0
local function oreScan()
    oreScanGeneration = oreScanGeneration + 1
    local generation = oreScanGeneration
    oreClear()
    task.spawn(function()
        local descendants = Workspace:GetDescendants()
        for i = 1, #descendants do
            if unloaded or generation ~= oreScanGeneration then return end
            oreAddModel(descendants[i])
            if i % 100 == 0 then task.wait(0.05 + math.random() * 0.05) end
        end
    end)
end
local function oreInitEvents()
    if oAddConn then return end
    local function findOreAncestor(obj)
        local current = obj
        while current and current ~= Workspace do
            if current:IsA("Model") and ORE[current.Name] then return current end
            current = current.Parent
        end
        return nil
    end
    oAddConn = Workspace.DescendantAdded:Connect(function(obj)
        if unloaded then return end
        local model = (obj:IsA("Model") and ORE[obj.Name]) and obj or findOreAncestor(obj)
        if model then task.defer(function() if model.Parent then oreAddModel(model) end end) end
    end)
    oRemoveConn = Workspace.DescendantRemoving:Connect(function(obj)
        if unloaded then return end
        if obj:IsA("Model") and oCache[obj] then oreRemoveModel(obj)
        else
            local model = findOreAncestor(obj)
            local entry = model and oCache[model]
            if entry and entry.Part == obj then
                oreRemoveModel(model)
                task.defer(function() if model.Parent then oreAddModel(model) end end)
            end
        end
    end)
end
local function oreShutdownEvents()
    if oAddConn then oAddConn:Disconnect(); oAddConn = nil end
    if oRemoveConn then oRemoveConn:Disconnect(); oRemoveConn = nil end
end
local function oreApplyVisibility()
    -- handled in render loop
end

-- ===== Render loop (30Hz) =====
local renderFrame = 0
local lastRenderClock = 0
local RENDER_INTERVAL = 1/30
local hideBodyClock = 0
local e2WasEnabled = false
local skeletonWasEnabled = false
local botWasEnabled = false
local oreWasEnabled = false
local chamsWasActive = false
local corpseWasActive = false
local W2VP_LIMIT = 4000
local w2vpCount = 0
local function w2vp(pos)
    if w2vpCount >= W2VP_LIMIT then return Vector3.new(-1e6, -1e6, 0), false, 0 end
    w2vpCount = w2vpCount + 1
    return Camera:WorldToViewportPoint(pos)
end

local renderConn = RunService.Heartbeat:Connect(function(dt)
    if unloaded then return end
    local now = os.clock()
    if now - lastRenderClock < RENDER_INTERVAL then return end
    lastRenderClock = now
    renderFrame = renderFrame + 1
    w2vpCount = 0
    Camera = Workspace.CurrentCamera or Camera

    if Stretch.enabled then
        local cam = Camera
        if cam then
            local current = cam.CFrame
            local look = current.LookVector
            local up = current.UpVector
            if look.Magnitude > 1e-5 and up.Magnitude > 1e-5 then
                look = look.Unit
                local right = look:Cross(up)
                if right.Magnitude > 1e-5 then
                    right = right.Unit
                    local correctedUp = right:Cross(look).Unit
                    local baseCamera = CFrame.fromMatrix(current.Position, right, correctedUp, -look)
                    cam.CFrame = baseCamera * STRETCH_CF
                end
            end
        end
    end
    local camCF = Camera.CFrame
    local camPos = camCF.Position

    hideBodyClock = hideBodyClock + dt
    if HideBody.enabled and hideBodyClock >= 0.25 then
        hideBodyClock = 0
        setBodyTransparency(1)
    end

    if fovCircle then
        sv(fovCircle, Aimbot.showFov)
        if Aimbot.showFov then
            local v = Camera.ViewportSize
            fovCircle.Position = Vector2.new(v.X*0.5, v.Y*0.5)
            fovCircle.Radius = Aimbot.fov
            sc(fovCircle, Aimbot.color); st(fovCircle, Aimbot.alpha); sk(fovCircle, Aimbot.thick)
        end
    end

    if Noclip.enabled and now >= nextNoclipUpdate then
        nextNoclipUpdate = now + 0.3 + math.random() * 0.4
        applyNoclip()
    end

    local localCharacter = LP.Character
    local rayExclusions = localCharacter and {localCharacter, Camera} or {Camera}
    aimRay.FilterDescendantsInstances = rayExclusions
    botAimRay.FilterDescendantsInstances = rayExclusions

    if Aimbot.enabled and not UIS:GetFocusedTextBox() then
        local t = aimTarget()
        if t then
            local newCF = CFrame.new(camPos, t.Position)
            if (newCF.LookVector - camCF.LookVector).Magnitude > 0.002 then
                if Aimbot.smooth > 0 then
                    local alpha = clampi(1 - Aimbot.smooth, 0.05, 1)
                    Camera.CFrame = camCF:Lerp(newCF, alpha)
                else
                    Camera.CFrame = newCF
                end
            end
        end
    end

    if botFovCircle then
        sv(botFovCircle, BotAim.showFov)
        if BotAim.showFov then
            local v = Camera.ViewportSize
            botFovCircle.Position = Vector2.new(v.X*0.5, v.Y*0.5)
            botFovCircle.Radius = BotAim.fov
            sc(botFovCircle, Aimbot.color); st(botFovCircle, Aimbot.alpha); sk(botFovCircle, Aimbot.thick)
        end
    end
    if BotAim.enabled and not UIS:GetFocusedTextBox() then
        local t = botAimTarget(camPos)
        if t then
            local newCF = CFrame.new(camPos, t.Position)
            if (newCF.LookVector - camCF.LookVector).Magnitude > 0.002 then
                Camera.CFrame = newCF
            end
        end
    end

    -- Bot ESP
    if BotESP.enabled and renderFrame % 2 == 0 then
        local botColor = (BotESP.mode == "Custom" and BotESP.custom) or CM[BotESP.mode] or Color3.new(1,1,1)
        local viewport = Camera.ViewportSize
        for _, entry in ipairs(botTargets) do
            local obj, part = entry.object, entry.part
            local valid = obj and obj.Parent and part and part.Parent
            local dist = valid and (part.Position-camPos).Magnitude or math.huge
            local d = botDrawFor(entry)
            if d and valid and dist <= BotESP.maxDist then
                local anchor = w2vp(part.Position)
                if BotESP.lines and anchor.Z > 0 then
                    sf(d.Tracer, Vector2.new(viewport.X * 0.5, viewport.Y), Vector2.new(anchor.X, anchor.Y))
                    sc(d.Tracer, botColor); sk(d.Tracer, BotESP.thick); sv(d.Tracer, true)
                else sv(d.Tracer, false) end
                local cf, size = botGetBounds(entry)
                local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
                local projected = 0
                if cf and size then
                    for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
                        local corner = cf:PointToWorldSpace(Vector3.new(size.X*x*0.5, size.Y*y*0.5, size.Z*z*0.5))
                        local screen = w2vp(corner)
                        if screen.Z > 0 then
                            projected = projected + 1
                            minX, minY = min(minX, screen.X), min(minY, screen.Y)
                            maxX, maxY = max(maxX, screen.X), max(maxY, screen.Y)
                        end
                    end end end
                end
                if projected > 0 then
                    minX, minY = clampi(minX, 0, viewport.X), clampi(minY, 0, viewport.Y)
                    maxX, maxY = clampi(maxX, 0, viewport.X), clampi(maxY, 0, viewport.Y)
                end
                if projected > 0 and maxX > minX and maxY > minY then
                    local w, h = maxX-minX, maxY-minY
                    local cx, cy = max(2, w*BotESP.corner), max(2, h*BotESP.corner)
                    if BotESP.fill then
                        d.Fill.Size = Vector2.new(w,h); d.Fill.Position = Vector2.new(minX,minY)
                        sc(d.Fill, botColor); st(d.Fill, BotESP.fillAlpha); sv(d.Fill, true)
                    else sv(d.Fill, false) end
                    local segs = {
                        {minX,minY,minX+cx,minY},{minX,minY,minX,minY+cy},
                        {maxX,minY,maxX-cx,minY},{maxX,minY,maxX,minY+cy},
                        {minX,maxY,minX+cx,maxY},{minX,maxY,minX,maxY-cy},
                        {maxX,maxY,maxX-cx,maxY},{maxX,maxY,maxX,maxY-cy},
                    }
                    for j=1,8 do
                        local s, l, o = segs[j], d.Line[j], d.Outline[j]
                        sf(l, Vector2.new(s[1],s[2]), Vector2.new(s[3],s[4]))
                        sc(l, botColor); sk(l, BotESP.thick); sv(l, true)
                        if BotESP.outline then sf(o, l.From, l.To); sk(o, BotESP.outlineThick); sv(o, true)
                        else sv(o, false) end
                    end
                else botHideBox(d) end
            elseif d then botHideDrawing(d) end
        end
        botWasEnabled = true
    elseif botWasEnabled then botHideAll(); botWasEnabled = false end

    -- 2D ESP
    if E2.enabled then
        e2WasEnabled = true
        local color = (E2.mode == "Custom" and E2.custom) or CM[E2.mode] or Color3.new()
        for i = 1, #e2List do
            local d = e2List[i]; local pl = d.Player
            local cache = charCache[pl]
            if not cache or cache.ch ~= pl.Character then
                if not unloaded then rebuildChar(pl) end
                cache = charCache[pl]
            end
            local valid = cache and cache.ch == pl.Character and cache.hrp and cache.hrp.Parent
                and cache.hum and cache.hum.Parent and cache.head and cache.head.Parent and cache.hp > 0
            local dist = math.huge
            if valid then
                dist = (cache.hrp.Position - camPos).Magnitude
                if dist > E2.maxDist then valid = false end
            end
            if valid then
                if E2.showBox then
                    local hp = w2vp(cache.head.Position + Vector3.new(0,0.5,0))
                    local rp = w2vp(cache.hrp.Position - Vector3.new(0,2.5,0))
                    if hp.Z > 0 and rp.Z > 0 then
                        local h = abs(rp.Y - hp.Y); local w = h * 0.55
                        local x = (hp.X + rp.X)*0.5 - w*0.5; local y = min(hp.Y, rp.Y)
                        local cX, cY = w * E2.corner, h * E2.corner
                        if E2.fill then
                            d.Fill.Size = Vector2.new(w,h); d.Fill.Position = Vector2.new(x,y)
                            sc(d.Fill, color); st(d.Fill, E2.fillAlpha); sv(d.Fill, true)
                        else sv(d.Fill, false) end
                        local segs = {
                            {x,y,x+cX,y},{x,y,x,y+cY},{x+w,y,x+w-cX,y},{x+w,y,x+w,y+cY},
                            {x,y+h,x+cX,y+h},{x,y+h,x,y+h-cY},{x+w,y+h,x+w-cX,y+h},{x+w,y+h,x+w,y+h-cY},
                        }
                        for j=1,8 do
                            local s = segs[j]; local l, o = d.Line[j], d.Outline[j]
                            sf(l, Vector2.new(s[1],s[2]), Vector2.new(s[3],s[4]))
                            sc(l, color); sk(l, E2.thick); sv(l, true)
                            if E2.outline then sf(o, l.From, l.To); sk(o, E2.outlineThick); sv(o, true)
                            else sv(o, false) end
                        end
                    else
                        sv(d.Fill, false)
                        for j=1,8 do sv(d.Line[j], false); sv(d.Outline[j], false) end
                    end
                else
                    sv(d.Fill, false)
                    for j=1,8 do sv(d.Line[j], false); sv(d.Outline[j], false) end
                end
                local tagParts = {}
                if E2.tagName then tagParts[#tagParts+1] = pl.DisplayName or pl.Name end
                if E2.tagHP then tagParts[#tagParts+1] = "HP: " .. tostring(floor(cache.hp)) end
                if E2.tagDistance then tagParts[#tagParts+1] = tostring(floor(dist)) .. "m" end
                stxt(d.Tag, table.concat(tagParts, " | "))
                local tagPos = w2vp(cache.head.Position + Vector3.new(0, 1.2, 0))
                spos(d.Tag, Vector2.new(tagPos.X, tagPos.Y - 16))
                sc(d.Tag, color); sv(d.Tag, tagPos.Z > 0 and #tagParts > 0)
            else e2Hide(d) end
        end
    elseif e2WasEnabled then
        for i = 1, #e2List do e2Hide(e2List[i]) end
        e2WasEnabled = false
    end

    -- Skeleton
    if Skeleton.enabled and renderFrame % 2 == 0 then
        skeletonWasEnabled = true
        local skColor = SKELETON_DEFAULT_COLOR
        for pl, entry in pairs(skeletonDraw) do
            local cache = charCache[pl]
            if not cache or cache.ch ~= pl.Character then
                if not unloaded then rebuildChar(pl) end
                cache = charCache[pl]
            end
            local valid = cache and cache.ch == pl.Character and cache.body and cache.hrp and cache.hrp.Parent and cache.hp > 0
            if valid and (cache.hrp.Position-camPos).Magnitude <= Skeleton.maxDist then
                local body = cache.body
                for j, pair in ipairs(SKELETON_PAIRS) do
                    local aPart, bPart = body[pair[1]], body[pair[2]]
                    local inner, outer = entry.inner[j], entry.outer[j]
                    if aPart and bPart and aPart.Parent and bPart.Parent then
                        local a = w2vp(aPart.Position); local b = w2vp(bPart.Position)
                        if a.Z > 0 and b.Z > 0 then
                            sf(inner, Vector2.new(a.X,a.Y), Vector2.new(b.X,b.Y))
                            sc(inner, skColor); sk(inner, Skeleton.thick); sv(inner, true)
                            if Skeleton.outline then sf(outer, inner.From, inner.To); sc(outer, skColor); sk(outer, Skeleton.outlineThick); sv(outer, true)
                            else sv(outer, false) end
                        else sv(inner, false); sv(outer, false) end
                    else sv(inner, false); sv(outer, false) end
                end
            else skeletonHide(entry) end
        end
    elseif not Skeleton.enabled and skeletonWasEnabled then
        for _, entry in pairs(skeletonDraw) do skeletonHide(entry) end
        skeletonWasEnabled = false
    end

    -- Chams / Lines (Drawing 2D)
    local vp2 = Camera.ViewportSize
    local ox, oy = vp2.X*0.5, vp2.Y
    if Ch.enabled or Ln.enabled then
        chamsWasActive = true
        for pl, d in pairs(chDraw) do
            local cache = charCache[pl]
            local valid = cache and cache.hrp and cache.hum and cache.hp > 0
            if valid then
                local dist = (cache.hrp.Position - camPos).Magnitude
                if dist > Ch.maxDist then valid = false end
            end
            if Ch.enabled and valid and cache.head and cache.head.Parent then
                local hp = w2vp(cache.head.Position + Vector3.new(0, 0.5, 0))
                local rp = w2vp(cache.hrp.Position - Vector3.new(0, 2.5, 0))
                if hp.Z > 0 and rp.Z > 0 then
                    local h = abs(rp.Y - hp.Y); local w = h * 0.55
                    local x = (hp.X + rp.X)*0.5 - w*0.5; local y = min(hp.Y, rp.Y)
                    d.Fill.Size = Vector2.new(w, h); d.Fill.Position = Vector2.new(x, y)
                    sc(d.Fill, Ch.fill); st(d.Fill, Ch.fillA); sv(d.Fill, true)
                    if Ch.outlineA < 1 then
                        d.Outline.Size = Vector2.new(w, h); d.Outline.Position = Vector2.new(x, y)
                        sc(d.Outline, Ch.outline); st(d.Outline, Ch.outlineA); sk(d.Outline, 1); sv(d.Outline, true)
                    else sv(d.Outline, false) end
                else sv(d.Fill, false); sv(d.Outline, false) end
            else sv(d.Fill, false); sv(d.Outline, false) end
            local l = chLn[pl]
            if l and Ln.enabled and valid and (cache.hrp.Position - camPos).Magnitude <= Ln.maxDist then
                local sp, on = w2vp(cache.hrp.Position)
                if on then
                    sf(l, Vector2.new(ox,oy), Vector2.new(sp.X, sp.Y))
                    sc(l, Ln.color); sk(l, Ln.thick); sv(l, true)
                else sv(l, false) end
            elseif l then sv(l, false) end
        end
    elseif chamsWasActive then
        for _, d in pairs(chDraw) do sv(d.Fill, false); sv(d.Outline, false) end
        for _, l in pairs(chLn) do if l then sv(l, false) end end
        chamsWasActive = false
    end

    -- Corpse ESP (Drawing 2D)
    if CorpseESP.chams or CorpseESP.lines then
        corpseWasActive = true
        local viewport = Camera.ViewportSize
        local lineFrom = Vector2.new(viewport.X * 0.5, viewport.Y)
        for i = #corpseList, 1, -1 do
            local entry = corpseList[i]; local model = entry.Model
            if not model or not model.Parent then corpseRemove(model)
            else
                local part = entry.Part
                if not part or not part.Parent or not part:IsDescendantOf(model) then
                    part = corpsePart(model); entry.Part = part
                end
                if part then
                    local dist = (part.Position - camPos).Magnitude
                    local inRange = dist <= CorpseESP.maxDist
                    local on = inRange and (CorpseESP.chams or CorpseESP.lines)
                    if on then
                        local sp, ok = w2vp(part.Position)
                        if ok and sp.Z > 0 then
                            local size = clampi(600 / max(dist, 1), 30, 200)
                            if CorpseESP.chams then
                                entry.Fill.Size = Vector2.new(size, size)
                                entry.Fill.Position = Vector2.new(sp.X - size/2, sp.Y - size/2)
                                sc(entry.Fill, CorpseESP.fill); st(entry.Fill, CorpseESP.fillA); sv(entry.Fill, true)
                                if CorpseESP.outlineA < 1 then
                                    entry.Outline.Size = Vector2.new(size, size)
                                    entry.Outline.Position = Vector2.new(sp.X - size/2, sp.Y - size/2)
                                    sc(entry.Outline, CorpseESP.outline); st(entry.Outline, CorpseESP.outlineA)
                                    sk(entry.Outline, 1); sv(entry.Outline, true)
                                else sv(entry.Outline, false) end
                            else sv(entry.Fill, false); sv(entry.Outline, false) end
                            if CorpseESP.lines then
                                sf(entry.Line, lineFrom, Vector2.new(sp.X, sp.Y))
                                sc(entry.Line, CorpseESP.lineColor); sk(entry.Line, CorpseESP.lineThick); sv(entry.Line, true)
                            else sv(entry.Line, false) end
                        else
                            sv(entry.Fill, false); sv(entry.Outline, false); sv(entry.Line, false)
                        end
                    else
                        sv(entry.Fill, false); sv(entry.Outline, false); sv(entry.Line, false)
                    end
                else sv(entry.Fill, false); sv(entry.Outline, false); sv(entry.Line, false) end
            end
        end
    elseif corpseWasActive then
        for _, entry in ipairs(corpseList) do
            sv(entry.Fill, false); sv(entry.Outline, false); sv(entry.Line, false)
        end
        corpseWasActive = false
    end

    -- Ore (Drawing 2D)
    if O.enabled and renderFrame % 2 == 0 then
        oreWasEnabled = true
        local vp3 = Camera.ViewportSize
        local cbx, cby = vp3.X*0.5, vp3.Y
        for i = #oList, 1, -1 do
            local e = oList[i]; local m, p = e.Model, e.Part
            if not m.Parent or not p.Parent then
                dremove(e.Square); dremove(e.Text); dremove(e.Line)
                oCache[m] = nil; Remove(oList, i)
            else
                local info = e.Type
                local pass = (info == ORE.SulfurOre and O.sulfur)
                    or (info == ORE.MetalOre and O.metal)
                    or (info == ORE.StoneRock and O.stone)
                    or (info == ORE.Hemp and O.hemp)
                local dist = (p.Position - camPos).Magnitude
                local on = pass and dist <= O.maxDist
                if on then
                    local sp, ok = w2vp(p.Position)
                    if ok and sp.Z > 0 then
                        local s = clampi(600 / max(dist, 1), 12, 48)
                        e.Square.Size = Vector2.new(s, s)
                        e.Square.Position = Vector2.new(sp.X - s/2, sp.Y - s/2)
                        sc(e.Square, info.color); st(e.Square, 0.3); sv(e.Square, true)
                        e.Text.Position = Vector2.new(sp.X, sp.Y + s/2 + 4)
                        sc(e.Text, info.color); stxt(e.Text, info.name); sv(e.Text, true)
                        if O.showLines then
                            sf(e.Line, Vector2.new(cbx, cby), Vector2.new(sp.X, sp.Y))
                            sc(e.Line, O.lineColor); sk(e.Line, O.lineThick); sv(e.Line, true)
                        else sv(e.Line, false) end
                    else
                        sv(e.Square, false); sv(e.Text, false); sv(e.Line, false)
                    end
                else
                    sv(e.Square, false); sv(e.Text, false); sv(e.Line, false)
                end
            end
        end
    elseif not O.enabled and oreWasEnabled then
        for i = 1, #oList do
            local e = oList[i]
            sv(e.Square, false); sv(e.Text, false); sv(e.Line, false)
        end
        oreWasEnabled = false
    end
end)

-- ===== Player lifecycle =====
local function initPlayer(p)
    e2Add(p); skeletonAdd(p); chSetup(p)
    if p.Character then rebuildChar(p) end
end
for _, p in ipairs(playersCache) do initPlayer(p) end
keepConnection(Players.PlayerAdded:Connect(initPlayer))
keepConnection(Players.PlayerRemoving:Connect(function(p)
    e2Remove(p); skeletonRemove(p); chRemove(p)
    charCache[p] = nil; disconnectCharConns(p)
end))

-- ===== UI =====
makeTab("Combat", {"Aimbot"})
makeTab("Visuals", {"2D", "Skeleton", "Chams&Lines", "Death ESP", "Resources", "Bots"})
makeTab("Camera")
makeTab("Misc")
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
makeSlider(aS, "Smoothing", 0, 0.9, 0, function(v) Aimbot.smooth = v end)

local botAimSection = makeSection("Aimbot for Bots", tabs["Combat"].pages["Aimbot"])
makeToggle(botAimSection, "Enabled", false, function(v) BotAim.enabled = v end)
makeSlider(botAimSection, "Max Distance", 200, 1000, 1000, function(v) BotAim.maxDist = v end)
makeSlider(botAimSection, "FOV", 10, 800, 120, function(v) BotAim.fov = v end)
makeToggle(botAimSection, "Show FOV", true, function(v) BotAim.showFov = v end)
makeToggle(botAimSection, "Wall Check", false, function(v) BotAim.wall = v end)

local v2 = makeSection("2D ESP", tabs["Visuals"].pages["2D"])
makeToggle(v2, "Enabled", false, function(v) E2.enabled = v end)
makeToggle(v2, "Show Box", true, function(v) E2.showBox = v end)
local tagSection = makeSection("Player Nametags", tabs["Visuals"].pages["2D"])
makeToggle(tagSection, "Name", true, function(v) E2.tagName = v end)
makeToggle(tagSection, "HP", true, function(v) E2.tagHP = v end)
makeToggle(tagSection, "Distance", true, function(v) E2.tagDistance = v end)
makeToggle(v2, "Outline", true, function(v) E2.outline = v end)
makeToggle(v2, "Fill", false, function(v) E2.fill = v end)
makeDropdown(v2, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E2.mode = v end)
makeColor(v2, "Custom Color", Color3.fromRGB(255,255,255), function(v) E2.custom = v end)
makeSlider(v2, "Line Thickness", 1, 6, 1, function(v) E2.thick = v end)
makeSlider(v2, "Corner Length", 0, 1, 0.25, function(v) E2.corner = v end)
makeSlider(v2, "Outline Thickness", 1, 8, 2, function(v) E2.outlineThick = v end)
makeSlider(v2, "Fill Transparency", 0, 1, 0.5, function(v) E2.fillAlpha = v end)
makeSlider(v2, "Max Distance", 200, 2500, 2500, function(v) E2.maxDist = v end)

local skSection = makeSection("Player Skeleton", tabs["Visuals"].pages["Skeleton"])
makeToggle(skSection, "Enabled", false, function(v) Skeleton.enabled = v end)
makeDropdown(skSection, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) Skeleton.mode = v end)
makeColor(skSection, "Custom Color", Color3.fromRGB(255,255,255), function(v) Skeleton.custom = v end)
makeSlider(skSection, "Line Thickness", 1, 6, 1.5, function(v) Skeleton.thick = v end)
makeToggle(skSection, "Outline", true, function(v) Skeleton.outline = v end)
makeSlider(skSection, "Outline Thickness", 1, 8, 3, function(v) Skeleton.outlineThick = v end)
makeSlider(skSection, "Max Distance", 200, 2500, 2500, function(v) Skeleton.maxDist = v end)

local botVisualSection = makeSection("ESP for Bots", tabs["Visuals"].pages["Bots"])
makeToggle(botVisualSection, "Enabled", false, function(v) BotESP.enabled = v end)
makeToggle(botVisualSection, "Lines", false, function(v) BotESP.lines = v end)
makeSlider(botVisualSection, "Max Distance", 200, 1000, 1000, function(v) BotESP.maxDist = v end)
makeDropdown(botVisualSection, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) BotESP.mode = v end)
makeColor(botVisualSection, "Custom Color", Color3.fromRGB(255,255,255), function(v) BotESP.custom = v end)
makeSlider(botVisualSection, "Line Thickness", 1, 6, 1, function(v) BotESP.thick = v end)
makeToggle(botVisualSection, "Outline", true, function(v) BotESP.outline = v end)
makeSlider(botVisualSection, "Outline Thickness", 1, 8, 2, function(v) BotESP.outlineThick = v end)
makeToggle(botVisualSection, "Fill", false, function(v) BotESP.fill = v end)
makeSlider(botVisualSection, "Corner Length", 0, 1, 0.25, function(v) BotESP.corner = v end)
makeSlider(botVisualSection, "Fill Transparency", 0, 1, 0.5, function(v) BotESP.fillAlpha = v end)

local pcl = tabs["Visuals"].pages["Chams&Lines"]
local cs = makeSection("Player Chams (2D fill)", pcl)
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

local corpseSection = makeSection("DeathBackpack ESP (2D)", tabs["Visuals"].pages["Death ESP"])
makeToggle(corpseSection, "DeathBackpack Chams", false, function(v) CorpseESP.chams = v; if v then corpseInit() end end)
makeToggle(corpseSection, "DeathBackpack Lines", false, function(v) CorpseESP.lines = v; if v then corpseInit() end end)
makeColor(corpseSection, "Corpse Fill Color", CorpseESP.fill, function(v) CorpseESP.fill = v end)
makeColor(corpseSection, "Corpse Outline Color", CorpseESP.outline, function(v) CorpseESP.outline = v end)
makeSlider(corpseSection, "Corpse Fill Transparency", 0, 1, CorpseESP.fillA, function(v) CorpseESP.fillA = v end)
makeColor(corpseSection, "Corpse Line Color", CorpseESP.lineColor, function(v) CorpseESP.lineColor = v end)
makeSlider(corpseSection, "Corpse Line Thickness", 1, 6, 1.5, function(v) CorpseESP.lineThick = v end)
makeSlider(corpseSection, "Corpse Max Distance", 25, 150, 150, function(v) CorpseESP.maxDist = v end)

local os_ = makeSection("Resources (2D)", tabs["Visuals"].pages["Resources"])
makeToggle(os_, "Enabled", false, function(v)
    O.enabled = v
    if v then oreInitEvents(); if #oList == 0 then oreScan() end
    else oreShutdownEvents() end
end)
makeToggle(os_, "Sulfur Ore", true, function(v) O.sulfur = v end)
makeToggle(os_, "Metal Ore", true, function(v) O.metal = v end)
makeToggle(os_, "Stone", true, function(v) O.stone = v end)
makeToggle(os_, "Hemp", true, function(v) O.hemp = v end)
makeToggle(os_, "Show Lines", true, function(v) O.showLines = v end)
makeColor(os_, "Line Color", Color3.new(0,0,0), function(v) O.lineColor = v end)
makeSlider(os_, "Line Thickness", 1, 6, 1, function(v) O.lineThick = v end)
makeSlider(os_, "Icon Size", 8, 64, 24, function(v) O.iconSize = v end)
makeSlider(os_, "Max Distance", 200, 2500, 2500, function(v) O.maxDist = v end)
makeButton(os_, "Refresh Now", function() oreScan() end)

local cameraSection = makeSection("Camera", tabs["Camera"].page)
makeToggle(cameraSection, "Noclip", false, function(v) setNoclip(v) end)
makeToggle(cameraSection, "FreeCam", false, function(v) setFreeCam(v) end)
makeSlider(cameraSection, "FreeCam Speed", 5, 120, 42, function(v) FreeCam.speed = v end)
makeSlider(cameraSection, "Look Sensitivity", 5, 60, 22, function(v) FreeCam.sensitivity = v / 100 end)

local mS = makeSection("Misc", tabs["Misc"].page)
makeToggle(mS, "No Grass & Shadows", false, function(v) Misc.noGrass = v; if v then noGrassAndShaders() end end)
makeToggle(mS, "Anti Fog", false, function(v) Misc.antiFog = v; if v then applyAntiFog() end end)
makeToggle(mS, "Fullbright", false, function(v) Misc.fullbright = v; if v then applyFullbright() end end)
makeToggle(mS, "Hide My Body", false, function(v) HideBody.enabled = v; cacheBodyParts(); setBodyTransparency(v and 1 or 0) end)
makeToggle(mS, "Stretch Screen", false, function(v) Stretch.enabled = v; if v then applyStretch() end end)

local ratioFrame = new("Frame", {Parent=mS, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,6)}, ratioFrame)
new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, ratioFrame)
new("TextLabel", {Parent=ratioFrame, Size=UDim2.new(0.6,-6,1,0), BackgroundTransparency=1, Text="Stretch Ratio", Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
local ratioBox = new("TextBox", {Parent=ratioFrame, Size=UDim2.new(0.4,-12,1,-10), Position=UDim2.new(0.6,6,0,5), BackgroundColor3=C.panel, Text=string.format("%.2f", Stretch.ratio), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, ClearTextOnFocus=false})
new("UICorner", {CornerRadius=UDim.new(0,4)}, ratioBox)
new("UIStroke", {Color=C.stroke}, ratioBox)
ratioBox.FocusLost:Connect(function()
    local v = tonumber(ratioBox.Text)
    if v then setStretchRatio(v) end
    ratioBox.Text = string.format("%.2f", Stretch.ratio)
end)

local stS = makeSection("Menu", tabs["Settings"].page)
makeButton(stS, "Unload", function()
    unloaded = true
    if renderConn then renderConn:Disconnect(); renderConn = nil end
    for i = #lifetimeConnections, 1, -1 do
        local connection = lifetimeConnections[i]
        if connection then pcall(function() connection:Disconnect() end) end
        lifetimeConnections[i] = nil
    end
    if bushAddedConn then bushAddedConn:Disconnect(); bushAddedConn = nil end
    if botAddedConn then botAddedConn:Disconnect(); botAddedConn = nil end
    if botRemovingConn then botRemovingConn:Disconnect(); botRemovingConn = nil end
    oreShutdownEvents(); corpseShutdown(); setNoclip(false)
    oreScanGeneration = oreScanGeneration + 1
    oreClear()
    for pl in pairs(chDraw) do chRemove(pl) end
    for pl in pairs(e2Draw) do e2Remove(pl) end
    for pl in pairs(skeletonDraw) do skeletonRemove(pl) end
    for _, d in pairs(botDrawings) do
        dremove(d.Fill)
        for i=1,8 do dremove(d.Line[i]); dremove(d.Outline[i]) end
        dremove(d.Tracer)
    end
    dremove(fovCircle); dremove(botFovCircle)
    dremoveAll()
    Gui:Destroy()
end)

selectTab("Visuals")

local drag, dS, sP
TopBar.InputBegan:Connect(function(i)
    local t = i.UserInputType
    if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then drag = true; dS = i.Position; sP = Main.Position end
end)
keepConnection(UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dS
        Main.Position = UDim2.new(sP.X.Scale, sP.X.Offset + d.X, sP.Y.Scale, sP.Y.Offset + d.Y)
    end
end))
keepConnection(UIS.InputEnded:Connect(function(i)
    local t = i.UserInputType
    if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag = false end
end))
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

local OpenBtn = new("TextButton", {Parent=Gui, Size=UDim2.fromOffset(48,48), Position=UDim2.new(0,10,0,10), BackgroundColor3=C.bg, Text="", BorderSizePixel=0, AutoButtonColor=false, Visible=false})
new("UICorner", {CornerRadius=UDim.new(1,0)}, OpenBtn)
new("UIStroke", {Color=C.stroke}, OpenBtn)
new("ImageLabel", {Parent=OpenBtn, Size=UDim2.new(0.7,0,0.7,0), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)
if isMobile then OpenBtn.Visible = true end

local lastHotkeyTap = 0
keepConnection(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        local now = os.clock()
        if now - lastHotkeyTap < 0.4 then
            Main.Visible = not Main.Visible
            lastHotkeyTap = 0
        else
            lastHotkeyTap = now
        end
    end
end))