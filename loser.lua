local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LP = Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local parentGui = (gethui and gethui()) or game:GetService("CoreGui")

local function new(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    return o
end

local colors = {
    bg = Color3.fromRGB(15,15,15),
    panel = Color3.fromRGB(22,22,22),
    elem = Color3.fromRGB(30,30,30),
    elemHover = Color3.fromRGB(42,42,42),
    accent = Color3.fromRGB(255,255,255),
    text = Color3.fromRGB(240,240,240),
    textDim = Color3.fromRGB(150,150,150),
    stroke = Color3.fromRGB(45,45,45)
}

local Gui = new("ScreenGui", {Name="CloudUI", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=parentGui})
if syn and syn.protect_gui then syn.protect_gui(Gui) end

local Main = new("Frame", {
    Parent=Gui, Size=UDim2.fromOffset(620,400), Position=UDim2.new(0.5,0,0.5,0),
    AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=colors.bg,
    BorderSizePixel=0, ClipsDescendants=true
})
new("UICorner", {CornerRadius=UDim.new(0,12), Parent=Main})
new("UIStroke", {Color=colors.stroke, Thickness=1, Parent=Main})

local TopBar = new("Frame", {
    Parent=Main, Size=UDim2.new(1,0,0,38), BackgroundColor3=colors.bg, BorderSizePixel=0
})
new("UICorner", {CornerRadius=UDim.new(0,12), Parent=TopBar})
new("Frame", {Parent=TopBar, Size=UDim2.new(1,0,0,12), Position=UDim2.new(0,0,1,-12), BackgroundColor3=colors.bg, BorderSizePixel=0})

local Title = new("TextLabel", {
    Parent=TopBar, BackgroundTransparency=1, Position=UDim2.new(0,16,0,0),
    Size=UDim2.new(0,200,1,0), Font=Enum.Font.GothamBold, Text="Cloud",
    TextColor3=colors.text, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left
})

local CloseBtn = new("TextButton", {
    Parent=TopBar, Size=UDim2.fromOffset(30,30), Position=UDim2.new(1,-38,0.5,-15),
    BackgroundColor3=colors.elem, Text="×", TextColor3=colors.text,
    Font=Enum.Font.GothamBold, TextSize=16, BorderSizePixel=0, AutoButtonColor=false
})
new("UICorner", {CornerRadius=UDim.new(0,8), Parent=CloseBtn})

local Sidebar = new("Frame", {
    Parent=Main, Size=UDim2.new(0,150,1,-38), Position=UDim2.new(0,0,0,38),
    BackgroundColor3=colors.panel, BorderSizePixel=0
})
new("UICorner", {CornerRadius=UDim.new(0,12), Parent=Sidebar})
new("Frame", {Parent=Sidebar, Size=UDim2.new(0,12,1,0), Position=UDim2.new(1,-12,0,0), BackgroundColor3=colors.panel, BorderSizePixel=0})

local SidebarList = new("Frame", {
    Parent=Sidebar, Size=UDim2.new(1,-16,1,-16), Position=UDim2.new(0,8,0,8),
    BackgroundTransparency=1
})
new("UIListLayout", {Parent=SidebarList, Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder})

local Content = new("Frame", {
    Parent=Main, Size=UDim2.new(1,-150,1,-38), Position=UDim2.new(0,150,0,38),
    BackgroundColor3=colors.bg, BorderSizePixel=0
})

local SubTabsBar = new("Frame", {
    Parent=Content, Size=UDim2.new(1,-24,0,32), Position=UDim2.new(0,12,0,12),
    BackgroundColor3=colors.panel, BorderSizePixel=0
})
new("UICorner", {CornerRadius=UDim.new(0,8), Parent=SubTabsBar})
local SubList = new("Frame", {Parent=SubTabsBar, Size=UDim2.new(1,-8,1,0), Position=UDim2.new(0,4,0,0), BackgroundTransparency=1})
new("UIListLayout", {Parent=SubList, FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder})

local PageContainer = new("Frame", {
    Parent=Content, Size=UDim2.new(1,-24,1,-56), Position=UDim2.new(0,12,0,52),
    BackgroundTransparency=1
})
local Scroll = new("ScrollingFrame", {
    Parent=PageContainer, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
    BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=colors.stroke,
    CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y,
    ScrollingDirection=Enum.ScrollingDirection.Y
})
new("UIListLayout", {Parent=Scroll, Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder})
new("UIPadding", {Parent=Scroll, PaddingRight=UDim.new(0,6)})

local tabs = {}
local activeTab = nil
local subTabs = {}
local activeSub = nil

local function setSubVisible(tabName, subName)
    local t = tabs[tabName]
    if not t then return end
    for n, p in pairs(t.pages) do p.Visible = (n == subName) end
    for n, b in pairs(t.subBtns) do
        local on = n == subName
        b.BackgroundColor3 = on and colors.elemHover or colors.panel
        b.TextColor3 = on and colors.accent or colors.textDim
    end
    activeSub = subName
end

local function selectTab(name)
    activeTab = name
    for n, b in pairs(tabs) do
        local on = n == name
        b.btn.BackgroundColor3 = on and colors.elemHover or colors.panel
        b.btn.TextColor3 = on and colors.accent or colors.textDim
    end
    for n, t in pairs(tabs) do
        t.page.Visible = (n == name)
        t.subbar.Visible = (n == name) and (#t.subList > 0)
    end
    local t = tabs[name]
    if t and #t.subList > 0 then
        setSubVisible(name, t.subList[1])
    end
end

local function makeTab(name, subs)
    local btn = new("TextButton", {
        Parent=SidebarList, Size=UDim2.new(1,0,0,32), BackgroundColor3=colors.panel,
        Text=name, Font=Enum.Font.GothamMedium, TextSize=13, TextColor3=colors.textDim,
        TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutoButtonColor=false
    })
    new("UICorner", {CornerRadius=UDim.new(0,8), Parent=btn})
    new("UIPadding", {Parent=btn, PaddingLeft=UDim.new(0,10)})

    local page = new("Frame", {Parent=PageContainer, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
    local subbar = new("Frame", {Parent=SubTabsBar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})

    local tab = {btn=btn, page=page, subbar=subbar, pages={}, subBtns={}, subList={}}
    tabs[name] = tab

    btn.MouseButton1Click:Connect(function() selectTab(name) end)

    if subs then
        for _, subName in ipairs(subs) do
            local sb = new("TextButton", {
                Parent=SubList, Size=UDim2.new(1/#subs,-4,1,-8), BackgroundColor3=colors.panel,
                Text=subName, Font=Enum.Font.GothamMedium, TextSize=12, TextColor3=colors.textDim,
                BorderSizePixel=0, AutoButtonColor=false
            })
            new("UICorner", {CornerRadius=UDim.new(0,6), Parent=sb})
            local p = new("ScrollingFrame", {
                Parent=page, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
                BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=colors.stroke,
                CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y
            })
            new("UIListLayout", {Parent=p, Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder})
            p.Visible = false
            tab.pages[subName] = p
            tab.subBtns[subName] = sb
            table.insert(tab.subList, subName)
            sb.MouseButton1Click:Connect(function() setSubVisible(name, subName) end)
        end
    end

    return tab
end

local currentPages = {}

local function getPage()
    local t = tabs[activeTab]
    if not t then return nil end
    if #t.subList > 0 then return t.pages[activeSub] end
    return t.page
end

local function makeSection(title, parentPage)
    local holder = new("Frame", {
        Parent=parentPage or getPage(), Size=UDim2.new(1,0,0,0),
        BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y
    })
    new("UIListLayout", {Parent=holder, Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder})
    local lbl = new("TextLabel", {
        Parent=holder, Size=UDim2.new(1,0,0,20), BackgroundTransparency=1,
        Text=title, Font=Enum.Font.GothamBold, TextSize=13, TextColor3=colors.accent,
        TextXAlignment=Enum.TextXAlignment.Left
    })
    return holder
end

local function divider(parentHolder)
    local d = new("Frame", {Parent=parentHolder, Size=UDim2.new(1,0,0,1), BackgroundColor3=colors.stroke, BorderSizePixel=0})
    return d
end

local function makeToggle(parentHolder, text, default, callback)
    local state = default or false
    local f = new("Frame", {Parent=parentHolder, Size=UDim2.new(1,0,0,32), BackgroundColor3=colors.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,8), Parent=f})
    new("UIPadding", {Parent=f, PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10)})
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-50,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.GothamMedium, TextSize=12, TextColor3=colors.text, TextXAlignment=Enum.TextXAlignment.Left})
    local sw = new("Frame", {Parent=f, Size=UDim2.fromOffset(36,18), Position=UDim2.new(1,-36,0.5,-9), BackgroundColor3=state and colors.accent or colors.elemHover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,9), Parent=sw})
    local knob = new("Frame", {Parent=sw, Size=UDim2.fromOffset(14,14), Position=state and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7), BackgroundColor3=colors.bg, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,7), Parent=knob})
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    btn.MouseButton1Click:Connect(function()
        state = not state
        sw.BackgroundColor3 = state and colors.accent or colors.elemHover
        knob.Position = state and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7)
        if callback then pcall(callback, state) end
    end)
    return {set=function(v) state=v; sw.BackgroundColor3=v and colors.accent or colors.elemHover; knob.Position=v and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7) end}
end

local function makeSlider(parentHolder, text, min, max, default, callback)
    local val = default or min
    local f = new("Frame", {Parent=parentHolder, Size=UDim2.new(1,0,0,42), BackgroundColor3=colors.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,8), Parent=f})
    new("UIPadding", {Parent=f, PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10), PaddingTop=UDim.new(0,4)})
    local lbl = new("TextLabel", {Parent=f, Size=UDim2.new(1,-60,0,18), BackgroundTransparency=1, Text=text, Font=Enum.Font.GothamMedium, TextSize=12, TextColor3=colors.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vLbl = new("TextLabel", {Parent=f, Size=UDim2.new(0,50,0,18), Position=UDim2.new(1,-50,0,0), BackgroundTransparency=1, Text=tostring(val), Font=Enum.Font.GothamMedium, TextSize=12, TextColor3=colors.textDim, TextXAlignment=Enum.TextXAlignment.Right})
    local bar = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,6), Position=UDim2.new(0,0,0,26), BackgroundColor3=colors.elemHover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,3), Parent=bar})
    local fill = new("Frame", {Parent=bar, Size=UDim2.new((val-min)/(max-min),0,1,0), BackgroundColor3=colors.accent, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,3), Parent=fill})
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local dragging = false
    local function update(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        val = math.floor((min + (max-min)*rel) * 100 + 0.5)/100
        fill.Size = UDim2.new(rel,0,1,0)
        vLbl.Text = tostring(val)
        if callback then pcall(callback, val) end
    end
    btn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    UIS.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then update(i.Position.X) end end)
    return {set=function(v) val=v; fill.Size=UDim2.new((v-min)/(max-min),0,1,0); vLbl.Text=tostring(v) end}
end

local function makeButton(parentHolder, text, callback)
    local b = new("TextButton", {Parent=parentHolder, Size=UDim2.new(1,0,0,30), BackgroundColor3=colors.elem, Text=text, Font=Enum.Font.GothamMedium, TextSize=12, TextColor3=colors.text, BorderSizePixel=0, AutoButtonColor=false})
    new("UICorner", {CornerRadius=UDim.new(0,8), Parent=b})
    b.MouseEnter:Connect(function() b.BackgroundColor3 = colors.elemHover end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = colors.elem end)
    b.MouseButton1Click:Connect(function() if callback then pcall(callback) end end)
    return b
end

local function makeDropdown(parentHolder, text, options, default, callback)
    local current = default or options[1]
    local f = new("Frame", {Parent=parentHolder, Size=UDim2.new(1,0,0,32), BackgroundColor3=colors.elem, BorderSizePixel=0, ClipsDescendants=true})
    new("UICorner", {CornerRadius=UDim.new(0,8), Parent=f})
    new("UIPadding", {Parent=f, PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10)})
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-100,0,32), BackgroundTransparency=1, Text=text, Font=Enum.Font.GothamMedium, TextSize=12, TextColor3=colors.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vLbl = new("TextLabel", {Parent=f, Size=UDim2.new(0,100,0,32), Position=UDim2.new(1,-100,0,0), BackgroundTransparency=1, Text=tostring(current), Font=Enum.Font.GothamMedium, TextSize=12, TextColor3=colors.textDim, TextXAlignment=Enum.TextXAlignment.Right})
    local list = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,#options*24), Position=UDim2.new(0,0,0,32), BackgroundColor3=colors.elem, BorderSizePixel=0, Visible=false})
    new("UIListLayout", {Parent=list, SortOrder=Enum.SortOrder.LayoutOrder})
    local expanded = false
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,0,32), BackgroundTransparency=1, Text=""})
    btn.MouseButton1Click:Connect(function()
        expanded = not expanded
        list.Visible = expanded
        f.Size = UDim2.new(1,0,0, expanded and 32 + #options*24 or 32)
    end)
    for i, opt in ipairs(options) do
        local ob = new("TextButton", {Parent=list, Size=UDim2.new(1,0,0,24), BackgroundColor3=colors.elem, Text=tostring(opt), Font=Enum.Font.Gotham, TextSize=12, TextColor3=colors.text, BorderSizePixel=0, AutoButtonColor=false})
        ob.MouseEnter:Connect(function() ob.BackgroundColor3 = colors.elemHover end)
        ob.MouseLeave:Connect(function() ob.BackgroundColor3 = colors.elem end)
        ob.MouseButton1Click:Connect(function()
            current = opt
            vLbl.Text = tostring(opt)
            expanded = false
            list.Visible = false
            f.Size = UDim2.new(1,0,0,32)
            if callback then pcall(callback, opt) end
        end)
    end
    return {set=function(v) current=v; vLbl.Text=tostring(v) end}
end

local function makeColor(parentHolder, text, default, callback)
    local col = default or Color3.new(1,1,1)
    local f = new("Frame", {Parent=parentHolder, Size=UDim2.new(1,0,0,32), BackgroundColor3=colors.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,8), Parent=f})
    new("UIPadding", {Parent=f, PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10)})
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-36,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.GothamMedium, TextSize=12, TextColor3=colors.text, TextXAlignment=Enum.TextXAlignment.Left})
    local box = new("Frame", {Parent=f, Size=UDim2.fromOffset(24,18), Position=UDim2.new(1,-24,0.5,-9), BackgroundColor3=col, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,4), Parent=box})
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local picking = false
    btn.MouseButton1Click:Connect(function()
        if picking then return end
        picking = true
        local gui = new("ScreenGui", {Parent=(gethui and gethui()) or game:GetService("CoreGui"), ResetOnSpawn=false})
        local frame = new("Frame", {Parent=gui, Size=UDim2.fromOffset(200,140), Position=UDim2.new(0.5,-100,0.5,-70), BackgroundColor3=colors.panel, BorderSizePixel=0})
        new("UICorner", {CornerRadius=UDim.new(0,10), Parent=frame})
        new("UIStroke", {Color=colors.stroke, Parent=frame})
        new("TextLabel", {Parent=frame, Size=UDim2.new(1,0,0,26), BackgroundTransparency=1, Text="R", TextColor3=colors.text, Font=Enum.Font.GothamBold, TextSize=12})
        local val = {r=col.R, g=col.G, b=col.B}
        for i, ch in ipairs({"r","g","b"}) do
            local tf = new("Frame", {Parent=frame, Size=UDim2.new(1,-20,0,24), Position=UDim2.new(0,10,0,26+i*26), BackgroundColor3=colors.elem, BorderSizePixel=0})
            new("UICorner", {CornerRadius=UDim.new(0,6), Parent=tf})
            new("TextLabel", {Parent=tf, Size=UDim2.new(0,20,1,0), BackgroundTransparency=1, Text=ch:upper(), TextColor3=colors.text, Font=Enum.Font.GothamBold, TextSize=12})
            local tb = new("TextBox", {Parent=tf, Size=UDim2.new(1,-24,1,0), Position=UDim2.new(0,24,0,0), BackgroundTransparency=1, Text=tostring(math.floor(val[ch]*255)), TextColor3=colors.text, Font=Enum.Font.Gotham, TextSize=12, ClearTextOnFocus=false})
            tb.FocusLost:Connect(function()
                local n = tonumber(tb.Text) or 0
                val[ch] = math.clamp(n,0,255)/255
                box.BackgroundColor3 = Color3.new(val.r,val.g,val.b)
                if callback then pcall(callback, box.BackgroundColor3) end
            end)
        end
        local ob = new("TextButton", {Parent=frame, Size=UDim2.new(1,-20,0,24), Position=UDim2.new(0,10,1,-32), BackgroundColor3=colors.accent, Text="OK", TextColor3=colors.bg, Font=Enum.Font.GothamBold, TextSize=12, BorderSizePixel=0, AutoButtonColor=false})
        new("UICorner", {CornerRadius=UDim.new(0,6), Parent=ob})
        ob.MouseButton1Click:Connect(function() gui:Destroy(); picking = false end)
    end)
    return {set=function(v) box.BackgroundColor3 = v end}
end

makeTab("Combat", {"Aimbot", "Silent Aim", "Weapon"})
makeTab("Visuals", {"2D", "3D", "Chams&Lines", "Ore_ESP"})
makeTab("Settings")

-- ===== Combat =====
local aPage = tabs["Combat"].pages["Aimbot"]
local aSec = makeSection("Aimbot", aPage)
makeToggle(aSec, "Enabled", false, function(v) _G.AimbotEnabled = v end)
makeSlider(aSec, "FOV", 10, 800, 120, function(v) _G.AimbotFOV = v end)
makeDropdown(aSec, "Target Part", {"Head","HumanoidRootPart","UpperTorso"}, "Head", function(v) _G.AimbotPart = v end)
makeToggle(aSec, "Team Check", true, function(v) _G.AimbotTeam = v end)
makeToggle(aSec, "Wall Check", false, function(v) _G.AimbotWall = v end)
makeToggle(aSec, "Show FOV", true, function(v) _G.AimbotShowFOV = v end)
makeColor(aSec, "FOV Color", Color3.new(1,1,1), function(v) _G.AimbotFOVColor = v end)
makeSlider(aSec, "FOV Transparency", 0, 1, 0.5, function(v) _G.AimbotFOVAlpha = v end)
makeSlider(aSec, "FOV Thickness", 1, 6, 1, function(v) _G.AimbotFOVThick = v end)

local sPage = tabs["Combat"].pages["Silent Aim"]
local sSec = makeSection("Silent Aim", sPage)
makeToggle(sSec, "Enabled", false, function(v) _G.SilentEnabled = v end)
makeSlider(sSec, "Base FOV", 10, 800, 250, function(v) _G.SilentFOVBase = v end)
makeSlider(sSec, "Moving FOV", 10, 800, 350, function(v) _G.SilentFOVMove = v end)
makeToggle(sSec, "Dynamic FOV", true, function(v) _G.SilentDyn = v end)
makeToggle(sSec, "Team Check", true, function(v) _G.SilentTeam = v end)
makeDropdown(sSec, "Hitbox", {"Head","UpperTorso","HumanoidRootPart","Torso"}, "Head", function(v) _G.SilentHitbox = v end)
makeDropdown(sSec, "Fallback Hitbox", {"UpperTorso","Head","HumanoidRootPart"}, "UpperTorso", function(v) _G.SilentFallback = v end)
makeToggle(sSec, "Use Fallback", true, function(v) _G.SilentUseFallback = v end)
makeSlider(sSec, "Smooth Frames", 1, 20, 4, function(v) _G.SilentSmooth = v end)
makeToggle(sSec, "Y Compensation", true, function(v) _G.SilentYComp = v end)
makeToggle(sSec, "Adaptive Ping", true, function(v) _G.SilentPing = v end)
makeToggle(sSec, "Line Of Sight", true, function(v) _G.SilentLOS = v end)
makeToggle(sSec, "Tool Trigger", true, function(v) _G.SilentTool = v end)
makeToggle(sSec, "Move Direction", true, function(v) _G.SilentMoveDir = v end)
makeToggle(sSec, "Fire Delay Comp", true, function(v) _G.SilentFireDelay = v end)
makeSlider(sSec, "Manual Comp", 0, 1, 0.15, function(v) _G.SilentManualComp = v end)

local wPage = tabs["Combat"].pages["Weapon"]
local wSec = makeSection("Weapon Presets", wPage)
local wLbl = new("TextLabel", {Parent=wSec, Size=UDim2.new(1,0,0,24), BackgroundTransparency=1, Text="Current: default", TextColor3=colors.text, Font=Enum.Font.GothamMedium, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left})
makeDropdown(wSec, "Preset", {"default","rifle","sniper","shotgun"}, "default", function(v) wLbl.Text = "Current: "..v end)
makeSlider(wSec, "Manual Compensation", 0, 1, 0.15, function(v) _G.WeaponComp = v end)
makeButton(wSec, "Save Preset", function() end)
makeButton(wSec, "Reset Preset", function() end)

-- ===== Visuals =====
local p2 = tabs["Visuals"].pages["2D"]
local s2 = makeSection("2D ESP", p2)
local esp2dCfg = {enabled=false, color=Color3.new(1,1,1), thickness=2, outline=true, fill=false, fillAlpha=0.5, corner=0.25, outlineThickness=4}
makeToggle(s2, "Enabled", false, function(v) esp2dCfg.enabled = v end)
makeToggle(s2, "Show Box", true, function(v) esp2dCfg.show = v end)
makeToggle(s2, "Outline", true, function(v) esp2dCfg.outline = v end)
makeToggle(s2, "Fill", false, function(v) esp2dCfg.fill = v end)
makeColor(s2, "Box Color", Color3.new(1,1,1), function(v) esp2dCfg.color = v end)
makeDropdown(s2, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v)
    local m = {White=Color3.new(1,1,1),Red=Color3.new(1,0,0),Green=Color3.new(0,1,0),Cyan=Color3.new(0,1,1),Purple=Color3.new(0.6,0.2,0.9)}
    esp2dCfg.color = m[v] or esp2dCfg.color
end)
makeColor(s2, "Custom Color", Color3.fromRGB(255,150,0), function(v) esp2dCfg.custom = v end)
makeSlider(s2, "Line Thickness", 1, 6, 2, function(v) esp2dCfg.thickness = v end)
makeSlider(s2, "Corner Length", 0, 1, 0.25, function(v) esp2dCfg.corner = v end)
makeSlider(s2, "Outline Thickness", 1, 8, 4, function(v) esp2dCfg.outlineThickness = v end)
makeSlider(s2, "Fill Transparency", 0, 1, 0.5, function(v) esp2dCfg.fillAlpha = v end)

local p3 = tabs["Visuals"].pages["3D"]
local s3 = makeSection("3D ESP", p3)
local esp3dCfg = {enabled=false, color=Color3.new(1,1,1), thickness=2, outline=true, outlineThickness=4, depthLines=true, visCheck=false, maxDist=500, padding=0.05, smooth=0.5, ignoreAcc=true, ignoreTools=true}
makeToggle(s3, "Enabled", false, function(v) esp3dCfg.enabled = v end)
makeDropdown(s3, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v)
    local m = {White=Color3.new(1,1,1),Red=Color3.new(1,0,0),Green=Color3.new(0,1,0),Cyan=Color3.new(0,1,1),Purple=Color3.new(0.6,0.2,0.9)}
    esp3dCfg.color = m[v] or esp3dCfg.color
end)
makeColor(s3, "Custom Color", Color3.new(1,1,1), function(v) esp3dCfg.custom = v end)
makeSlider(s3, "Line Thickness", 1, 6, 2, function(v) esp3dCfg.thickness = v end)
makeToggle(s3, "Outline", true, function(v) esp3dCfg.outline = v end)
makeSlider(s3, "Outline Thickness", 1, 8, 4, function(v) esp3dCfg.outlineThickness = v end)
makeToggle(s3, "Depth Lines", true, function(v) esp3dCfg.depthLines = v end)
makeToggle(s3, "Visibility Check", false, function(v) esp3dCfg.visCheck = v end)
makeSlider(s3, "Max Distance", 50, 3000, 500, function(v) esp3dCfg.maxDist = v end)
makeSlider(s3, "Padding", 0, 0.5, 0.05, function(v) esp3dCfg.padding = v end)
makeSlider(s3, "Smooth", 0, 1, 0.5, function(v) esp3dCfg.smooth = v end)
makeToggle(s3, "Ignore Accessories", true, function(v) esp3dCfg.ignoreAcc = v end)
makeToggle(s3, "Ignore Tools", true, function(v) esp3dCfg.ignoreTools = v end)

local pcl = tabs["Visuals"].pages["Chams&Lines"]
local sCh = makeSection("Player Chams", pcl)
local chamsCfg = {enabled=false, fill=Color3.fromRGB(30,30,30), outline=Color3.new(1,1,1), fillAlpha=0.5, outlineAlpha=0}
makeToggle(sCh, "Enabled", false, function(v) chamsCfg.enabled = v end)
makeColor(sCh, "Fill Color", Color3.fromRGB(30,30,30), function(v) chamsCfg.fill = v end)
makeColor(sCh, "Outline Color", Color3.new(1,1,1), function(v) chamsCfg.outline = v end)
makeSlider(sCh, "Fill Transparency", 0, 1, 0.5, function(v) chamsCfg.fillAlpha = v end)
makeSlider(sCh, "Outline Transparency", 0, 1, 0, function(v) chamsCfg.outlineAlpha = v end)

local sLn = makeSection("Player ESP Lines", pcl)
local linesCfg = {enabled=false, color=Color3.new(1,1,1), thickness=1, maxDist=1000, origin="Bottom Center"}
makeToggle(sLn, "Enabled", false, function(v) linesCfg.enabled = v end)
makeColor(sLn, "Line Color", Color3.new(1,1,1), function(v) linesCfg.color = v end)
makeSlider(sLn, "Line Thickness", 1, 6, 1, function(v) linesCfg.thickness = v end)
makeSlider(sLn, "Max Distance", 100, 5000, 1000, function(v) linesCfg.maxDist = v end)
makeDropdown(sLn, "Line Origin", {"Bottom Center","Center","Top Center"}, "Bottom Center", function(v) linesCfg.origin = v end)

local po = tabs["Visuals"].pages["Ore_ESP"]
local sOr = makeSection("Ore ESP", po)
local oreCfg = {enabled=false, sulfur=true, metal=true, stone=true, fill=Color3.new(1,1,1), outline=Color3.new(0,0,0), fillAlpha=0.5, outlineAlpha=0, showLines=true, lineColor=Color3.new(0,0,0), lineThickness=1, autoRefresh=true, interval=60}
makeToggle(sOr, "Enabled", false, function(v) oreCfg.enabled = v end)
makeToggle(sOr, "Sulfur Ore", true, function(v) oreCfg.sulfur = v end)
makeToggle(sOr, "Metal Ore", true, function(v) oreCfg.metal = v end)
makeToggle(sOr, "Stone Rock", true, function(v) oreCfg.stone = v end)
makeColor(sOr, "Chams Color", Color3.new(1,1,1), function(v) oreCfg.fill = v end)
makeColor(sOr, "Outline Color", Color3.new(0,0,0), function(v) oreCfg.outline = v end)
makeSlider(sOr, "Fill Transparency", 0, 1, 0.5, function(v) oreCfg.fillAlpha = v end)
makeSlider(sOr, "Outline Transparency", 0, 1, 0, function(v) oreCfg.outlineAlpha = v end)
makeToggle(sOr, "Show Lines", true, function(v) oreCfg.showLines = v end)
makeColor(sOr, "Line Color", Color3.new(0,0,0), function(v) oreCfg.lineColor = v end)
makeSlider(sOr, "Line Thickness", 1, 6, 1, function(v) oreCfg.lineThickness = v end)
makeToggle(sOr, "Auto Refresh", true, function(v) oreCfg.autoRefresh = v end)
makeSlider(sOr, "Scan Interval", 10, 300, 60, function(v) oreCfg.interval = v end)
makeButton(sOr, "Refresh Now", function() _G.OreRefresh = tick() end)

-- ===== Settings =====
local stPage = tabs["Settings"].page
local stSec = makeSection("Menu", stPage)
makeButton(stSec, "Unload", function() Gui:Destroy() end)

selectTab("Visuals")

-- drag
local dragging, dragStart, startPos
TopBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true; dragStart = i.Position; startPos = Main.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)

CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end)

_G.CloudCfg = {esp2d=esp2dCfg, esp3d=esp3dCfg, chams=chamsCfg, lines=linesCfg, ore=oreCfg}