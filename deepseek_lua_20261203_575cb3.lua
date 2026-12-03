-- TWKS optimized build: декомпозиция, кэш, ранняя валидация, меньше лишних аллокаций
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ===== утилиты =====
local clampi = math.clamp
local floor = math.floor
local abs = math.abs
local min = math.min
local max = math.max
local tick = tick
local Insert, Remove, Clear = table.insert, table.remove, table.clear

local function new(class, props, parent)
	local o = Instance.new(class)
	if parent then o.Parent = parent end
	if props then for k, v in next, props do o[k] = v end end
	return o
end

local function pcallc(fn, ...) local ok, r = pcall(fn, ...); return ok and r end
local function safe(fn, ...) pcall(fn, ...) end

-- ===== HideBody =====
local HideBody = {enabled = false}
local bodyParts = {}

local function isBodyPart(v)
	local n = v.Name:lower()
	local pn = v.Parent and v.Parent.Name:lower() or ""
	return n:find("leg", 1, true) or n:find("foot", 1, true) or n:find("arm", 1, true)
		or n:find("hand", 1, true) or n:find("torso", 1, true) or n:find("head", 1, true)
		or n:find("huy72727282", 1, true)
		or pn:find("legs", 1, true) or pn:find("huy72727282", 1, true)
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
			v.LocalTransparencyModifier = t
			v.Transparency = t
		end
	end
end

RunService.RenderStepped:Connect(function()
	if HideBody.enabled then setBodyTransparency(1) end
end)

LP.CharacterAdded:Connect(function()
	task.wait(0.2)
	cacheBodyParts()
	if HideBody.enabled then setBodyTransparency(1) end
end)
if LP.Character then cacheBodyParts() end

-- ===== GUI инфраструктура =====
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local isMobile = UIS.TouchEnabled
local LOGO = "rbxassetid://103534451144540"

local C = {
	bg = Color3.fromRGB(0,0,0), panel = Color3.fromRGB(10,10,10), elem = Color3.fromRGB(18,18,18),
	hover = Color3.fromRGB(28,28,28), accent = Color3.fromRGB(255,255,255),
	text = Color3.fromRGB(255,255,255), dim = Color3.fromRGB(120,120,120), stroke = Color3.fromRGB(30,30,30),
}

local Gui = new("ScreenGui", {Name="CloudUI", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=parentGui})
if syn and syn.protect_gui then syn.protect_gui(Gui) end

local vp = Camera.ViewportSize
local W = (isMobile or vp.X < 700) and min(600, vp.X-16) or 600
local H = (isMobile or vp.X < 700) and min(440, vp.Y-16) or 400

local Main = new("Frame", {
	Parent=Gui, Size=UDim2.fromOffset(W,H), Position=UDim2.new(0.5,0,0.5,0),
	AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=C.bg, BorderSizePixel=0, ClipsDescendants=true,
})
new("UICorner", {CornerRadius=UDim.new(0,12)}, Main)
new("UIStroke", {Color=C.stroke, Thickness=1}, Main)

local TopBar = new("Frame", {Parent=Main, Size=UDim2.new(1,0,0,40), BackgroundColor3=C.bg, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,12)}, TopBar)
new("Frame", {Parent=TopBar, Size=UDim2.new(1,0,0,12), Position=UDim2.new(0,0,1,-12), BackgroundColor3=C.bg, BorderSizePixel=0})

local LogoTop = new("ImageLabel", {Parent=TopBar, Size=UDim2.fromOffset(28,28), Position=UDim2.new(0,12,0.5,-14), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("UICorner", {CornerRadius=UDim.new(1,0)}, LogoTop)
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
		local on = (n == subName)
		b.BackgroundColor3 = on and C.hover or C.panel
		b.TextColor3 = on and C.accent or C.dim
	end
	activeSub = subName
end

local function selectTab(name)
	activeTab = name
	for n, t in pairs(tabs) do
		local on = (n == name)
		t.btn.BackgroundColor3 = on and C.hover or C.panel
		t.btn.TextColor3 = on and C.accent or C.dim
		t.page.Visible = on
		if t.subHolder then t.subHolder.Visible = on and #t.subList > 0 end
	end
	local t = tabs[name]
	if t and #t.subList > 0 then
		SubBar.Visible = true
		PageHost.Position = UDim2.new(0,0,0,40); PageHost.Size = UDim2.new(1,0,1,-40)
		setSubVisible(name, t.subList[1])
	else
		SubBar.Visible = false
		PageHost.Position = UDim2.new(0,0,0,0); PageHost.Size = UDim2.new(1,0,1,0)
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

-- ===== элементы =====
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
	btn.MouseButton1Click:Connect(function()
		apply(not state)
		if cb then pcall(cb, state) end
	end)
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
		val = v
		fill.Size = UDim2.new((v-mn)/range,0,1,0)
		vL.Text = tostring(v)
	end
	local function upd(x)
		local rel = clampi((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
		local nv = floor((mn + range*rel)*100 + 0.5)/100
		if nv ~= val then
			set(nv)
			if cb then pcall(cb, val) end
		end
	end
	btn.InputBegan:Connect(function(i)
		local t = i.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			drag = true; upd(i.Position.X)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			upd(i.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		local t = i.UserInputType
		if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag = false end
	end)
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
	local cur = default or opts[1]
	local expanded = false
	local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, ClipsDescendants=true})
	new("UICorner", {CornerRadius=UDim.new(0,6)}, f)
	new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
	new("TextLabel", {Parent=f, Size=UDim2.new(1,-100,0,34), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
	local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,100,0,34), Position=UDim2.new(1,-100,0,0), BackgroundTransparency=1, Text=tostring(cur), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right})
	local lst = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,#opts*26), Position=UDim2.new(0,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, Visible=false})
	new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder}, lst)
	local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,0,34), BackgroundTransparency=1, Text=""})
	btn.MouseButton1Click:Connect(function()
		expanded = not expanded
		lst.Visible = expanded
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

-- ===== Misc / World =====
local Misc = {noGrass = false, antiFog = false}

local function noGrassAndShaders()
	local Terrain = Workspace:FindFirstChildOfClass("Terrain")
	if Terrain and sethiddenproperty then safe(sethiddenproperty, Terrain, "Decoration", false) end
	Lighting.GlobalShadows = false
	local parts = Workspace:GetDescendants()
	for i = 1, #parts do
		local v = parts[i]
		if v:IsA("BasePart") and v.CastShadow then v.CastShadow = false end
	end
end

local function antiFogLight()
	Lighting.FogEnd = 1e9; Lighting.FogStart = 0; Lighting.TimeOfDay = "12:00:00"
	Lighting.Brightness = 5
	Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
	Lighting.Ambient = Color3.fromRGB(255,255,255)
	Lighting.GlobalShadows = false
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	for _, v in ipairs(Lighting:GetChildren()) do
		if v:IsA("Atmosphere") then
			v.Density = 0; v.Haze = 0; v.Glare = 0; v.Offset = 0
		end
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
local stretchConn
local STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,0.65,0, 0,0,1)

local function applyStretch()
	if stretchConn then stretchConn:Disconnect(); stretchConn = nil end
	if not Stretch.enabled then return end
	STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,Stretch.ratio,0, 0,0,1)
	stretchConn = RunService.RenderStepped:Connect(function()
		local cam = Workspace.CurrentCamera
		if cam then cam.CFrame = cam.CFrame * STRETCH_CF end
	end)
end

local function setStretchRatio(r)
	Stretch.ratio = clampi(r, 0.2, 2.0)
	if Stretch.enabled then applyStretch() end
end

-- ===== Aimbot =====
local Aimbot = {enabled=false, fov=120, part="Head", team=true, wall=false, showFov=true, color=Color3.fromRGB(255,255,255), alpha=0.6, thick=1}
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1; fovCircle.Color = Aimbot.color; fovCircle.Transparency = 0.6
fovCircle.Filled = false; fovCircle.Visible = false; fovCircle.NumSides = 60

local aimRay = RaycastParams.new()
aimRay.FilterType = Enum.RaycastFilterType.Exclude
aimRay.FilterDescendantsInstances = {Camera}

local function aimVisible(part)
	local ch = LP.Character
	aimRay.FilterDescendantsInstances = ch and {ch, Camera} or {Camera}
	local r = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, aimRay)
	return not r or r.Instance:IsDescendantOf(part.Parent)
end

local function aimTarget()
	local vp2 = Camera.ViewportSize
	local cX, cY = vp2.X*0.5, vp2.Y*0.5
	local best, bd = nil, Aimbot.fov
	for _, p in ipairs(Players:GetPlayers()) do
		if p == LP then continue end
		if Aimbot.team and p.Team and p.Team == LP.Team then continue end
		local ch = p.Character; if not ch then continue end
		local hum = ch:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then continue end
		local part = ch:FindFirstChild(Aimbot.part) or ch:FindFirstChild("HumanoidRootPart")
		if not part then continue end
		if Aimbot.wall and not aimVisible(part) then continue end
		local sp, on = Camera:WorldToViewportPoint(part.Position)
		if not on then continue end
		local dx, dy = sp.X - cX, sp.Y - cY
		local d = dx*dx + dy*dy
		local bd2 = bd*bd
		if d < bd2 then bd = math.sqrt(d); best = part end
	end
	return best
end

-- ===== Silent Aim =====
local Silent = {enabled=false, fovBase=250, fovMove=350, team=true, hitbox="Head", fallback="UpperTorso", useFallback=true, smooth=4, yComp=true, ping=true, los=true, tool=true, dynamic=true, moveDir=true, fireComp=true, manual=0.15}

local vBuf, mBuf, pBuf, fdBuf = {}, {}, {}, {}
local snap = {}
local lastAct, pending = 0, nil

local function push(tbl, k, v, m)
	local arr = tbl[k]
	if not arr then arr = {}; tbl[k] = arr end
	arr[#arr+1] = v
	while #arr > m do Remove(arr, 1) end
end

local function avg(tbl, k)
	local b = tbl[k]; if not b or #b == 0 then return nil end
	local s = Vector3.zero
	for i = 1, #b do s = s + b[i] end
	return s / #b
end

local function pingAvg()
	if not Silent.ping then return 0 end
	local ok, p = pcall(function() return LP:GetNetworkPing()*1000 end)
	if not ok or not p or p <= 0 then return 0 end
	push(pBuf, "p", p, 30)
	local b = pBuf["p"]; local s = 0
	for i = 1, #b do s = s + b[i] end
	return s / #b
end

local function fdAvg()
	local n = #fdBuf; if n == 0 then return 0 end
	local s = 0
	for i = 1, n do s = s + fdBuf[i] end
	return s / n
end

local losRay = RaycastParams.new()
losRay.FilterType = Enum.RaycastFilterType.Exclude
losRay.IgnoreWater = true

local function losCheck(from, target)
	local ch = LP.Character
	losRay.FilterDescendantsInstances = ch and {ch, Camera} or {Camera}
	local r = Workspace:Raycast(from, target.Position - from, losRay)
	if not r then return true end
	local inst = r.Instance
	return inst == target or inst:IsDescendantOf(target.Parent)
end

local function curFov()
	if not Silent.dynamic then return Silent.fovBase end
	local c = LP.Character
	if not c then return Silent.fovBase end
	local h = c:FindFirstChildOfClass("Humanoid")
	if h and h.MoveDirection.Magnitude > 0.1 then return Silent.fovMove end
	return Silent.fovBase
end

local function alive(pl)
	local c = pl.Character
	if not c then return false end
	local h = c:FindFirstChildOfClass("Humanoid")
	return h and h.Health > 0
end

local function silentTarget()
	local fov = curFov()
	local best, bd = nil, fov
	local mc = LP.Character
	if not mc or not mc:FindFirstChild("HumanoidRootPart") then return nil end
	local origin = Camera.CFrame.Position
	local vp2 = Camera.ViewportSize
	local cX, cY = vp2.X*0.5, vp2.Y*0.5
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl == LP then continue end
		if Silent.team and pl.Team and pl.Team == LP.Team then continue end
		if not alive(pl) then continue end
		local ch = pl.Character
		local hp = ch:FindFirstChild(Silent.hitbox)
		if not hp and Silent.useFallback then hp = ch:FindFirstChild(Silent.fallback) end
		if not hp then continue end
		if Silent.los and not losCheck(origin, hp) then
			if Silent.useFallback and hp.Name == Silent.hitbox then
				local fb = ch:FindFirstChild(Silent.fallback)
				if fb and losCheck(origin, fb) then hp = fb else continue end
			else continue end
		end
		local sp, on = Camera:WorldToViewportPoint(hp.Position)
		if not on then continue end
		local dx, dy = sp.X - cX, sp.Y - cY
		local d2 = dx*dx + dy*dy
		if d2 < bd*bd then bd = math.sqrt(d2); best = hp end
	end
	return best
end

local function ttTarget()
	local p = (Silent.ping and pingAvg() or 0) / 1000
	local f = Silent.fireComp and fdAvg() or 0
	return p + Silent.manual + f
end

local function extrap(part, s)
	local dt = tick() - s.time
	if dt > 0.5 then return part.Position end
	return s.pos + s.vel * dt
end

local function blendVel(part, sv)
	local v = sv
	if Silent.moveDir then
		local c = part.Parent
		if c then
			local h = c:FindFirstChildOfClass("Humanoid")
			if h and h.MoveDirection.Magnitude > 0.1 then
				local sp = v.Magnitude
				local dv = h.MoveDirection * sp
				local ad = avg(mBuf, c.Name)
				if ad then dv = ad.Unit * sp end
				v = (v + dv) * 0.5
			end
		end
	end
	return v
end

local function predict(part)
	local c = part.Parent
	local k = c and c.Name or tostring(part)
	local s = snap[k]
	local sv = s and s.vel or part.AssemblyLinearVelocity
	local v = blendVel(part, sv)
	local t = ttTarget()
	local base = s and extrap(part, s) or part.Position
	local px, py, pz = base.X + v.X*t, base.Y + v.Y*t, base.Z + v.Z*t
	if Silent.yComp then py = py + 0.5*196.2*t*t end
	return Vector3.new(px, py, pz)
end

local function updSnap(part)
	local c = part.Parent
	local k = c and c.Name or tostring(part)
	snap[k] = {pos=part.Position, vel=part.AssemblyLinearVelocity, time=tick()}
end

local function silentBuffers()
	local players = Players:GetPlayers()
	for i = 1, #players do
		local pl = players[i]
		if pl ~= LP then
			local c = pl.Character
			if c then
				local part = c:FindFirstChild(Silent.hitbox)
				if part then
					local k = c.Name
					push(vBuf, k, part.AssemblyLinearVelocity, Silent.smooth)
					local h = c:FindFirstChildOfClass("Humanoid")
					if h and h.MoveDirection.Magnitude > 0.1 then push(mBuf, k, h.MoveDirection, Silent.smooth) end
					updSnap(part)
				end
			end
		end
	end
	local c = LP.Character
	if c and Silent.tool then
		local tool = c:FindFirstChildOfClass("Tool")
		if tool and not tool:GetAttribute("_cloud") then
			tool:SetAttribute("_cloud", true)
			tool.Activated:Connect(function() lastAct = tick(); pending = lastAct end)
		end
	end
end

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
	if not Silent.enabled then return oldNamecall(self, ...) end
	local m = getnamecallmethod()
	if m == "Fire" or m == "FindPartOnRay" or m == "FindPartOnRayWithIgnoreList" or m == "Raycast" then
		local t = silentTarget()
		if t then
			if Silent.fireComp and pending and lastAct > 0 then
				local d = tick() - pending
				if d > 0 and d < 0.5 then
					fdBuf[#fdBuf+1] = d
					while #fdBuf > 10 do Remove(fdBuf, 1) end
				end
				pending = nil
			end
			local a = {...}
			local pr = predict(t)
			if m == "Fire" then
				a[1] = pr
			elseif m == "Raycast" then
				if typeof(a[1]) == "Vector3" then a[1] = pr end
			else
				a[1] = Ray.new(Camera.CFrame.Position, (pr - Camera.CFrame.Position).Unit * 1000)
			end
			return oldNamecall(self, unpack(a))
		end
	end
	return oldNamecall(self, ...)
end)

-- ===== 2D ESP / 3D ESP / Chams / Ore =====
local CM = {White=Color3.fromRGB(255,255,255), Red=Color3.fromRGB(255,50,50), Green=Color3.fromRGB(50,255,50), Cyan=Color3.fromRGB(0,255,255), Purple=Color3.fromRGB(180,0,255), Custom=Color3.fromRGB(255,255,255)}

local E2 = {enabled=false, showBox=true, mode="White", custom=Color3.fromRGB(255,255,255), thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5, corner=0.25}
local e2Draw = {}

local function e2Add(p)
	if p == LP or e2Draw[p] then return end
	local d = {Fill=Drawing.new("Square"), Line={}, Outline={}}
	d.Fill.Filled = true; d.Fill.Visible = false; d.Fill.Transparency = 0.5
	for i=1,8 do
		local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
		local o = Drawing.new("Line"); o.Visible=false; o.Transparency=1; o.Color=Color3.new()
		d.Line[i] = l; d.Outline[i] = o
	end
	e2Draw[p] = d
end

local function e2Remove(p)
	local d = e2Draw[p]; if not d then return end
	d.Fill:Remove()
	for i=1,8 do d.Line[i]:Remove(); d.Outline[i]:Remove() end
	e2Draw[p] = nil
end

local function e2Hide(d)
	d.Fill.Visible = false
	for i=1,8 do d.Line[i].Visible = false; d.Outline[i].Visible = false end
end

local E3 = {enabled=false, mode="White", custom=Color3.new(1,1,1), thick=1, outline=true, outlineThick=2, depth=true, vis=false, maxDist=500, pad=0.05, smooth=0.5, ignoreAcc=true, ignoreTools=true}
local e3Cache = {}
local e3Edges = {{1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8}}
local CORE = {["Head"]=true,["Torso"]=true,["UpperTorso"]=true,["LowerTorso"]=true,["Left Arm"]=true,["Right Arm"]=true,["Left Leg"]=true,["Right Leg"]=true,["LeftUpperArm"]=true,["LeftLowerArm"]=true,["LeftHand"]=true,["RightUpperArm"]=true,["RightLowerArm"]=true,["RightHand"]=true,["LeftUpperLeg"]=true,["LeftLowerLeg"]=true,["LeftFoot"]=true,["RightUpperLeg"]=true,["RightLowerLeg"]=true,["RightFoot"]=true}

local function e3Add(p)
	if p == LP or e3Cache[p] then return end
	local t = {inner={}, outer={}, s=nil, parts=nil, ch=nil}
	for i=1,12 do
		local a = Drawing.new("Line"); a.Visible=false; a.Transparency=1
		local b = Drawing.new("Line"); b.Visible=false; b.Transparency=1; b.Color=Color3.new()
		t.inner[i] = a; t.outer[i] = b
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

local function e3Hide(t)
	for i=1,12 do t.inner[i].Visible = false; t.outer[i].Visible = false end
end

local function e3Parts(ch)
	local parts = {}
	for _, d in ipairs(ch:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 0.95 then
			local skip = false
			if E3.ignoreAcc and d:FindFirstAncestorOfClass("Accessory") then skip = true end
			if not skip and E3.ignoreTools and d:FindFirstAncestorOfClass("Tool") then skip = true end
			if not skip and not CORE[d.Name] and (E3.ignoreAcc or E3.ignoreTools) then skip = true end
			if not skip then parts[#parts+1] = d end
		end
	end
	return parts
end

local function e3Bounds(parts, pad)
	if #parts == 0 then return nil end
	local mnX, mxX, mnY, mxY, mnZ, mxZ
	local first = true
	for i = 1, #parts do
		local d = parts[i]
		if d.Parent then
			local sz, ps = d.Size, d.Position
			local x1,x2 = ps.X - sz.X*0.5, ps.X + sz.X*0.5
			local y1,y2 = ps.Y - sz.Y*0.5, ps.Y + sz.Y*0.5
			local z1,z2 = ps.Z - sz.Z*0.5, ps.Z + sz.Z*0.5
			if first then
				mnX,mxX,mnY,mxY,mnZ,mxZ = x1,x2,y1,y2,z1,z2; first = false
			else
				if x1<mnX then mnX=x1 end; if x2>mxX then mxX=x2 end
				if y1<mnY then mnY=y1 end; if y2>mxY then mxY=y2 end
				if z1<mnZ then mnZ=z1 end; if z2>mxZ then mxZ=z2 end
			end
		end
	end
	if first then return nil end
	return {cx=(mnX+mxX)*0.5, cz=(mnZ+mxZ)*0.5, hw=(mxX-mnX)*0.5+pad, hd=(mxZ-mnZ)*0.5+pad, top=mxY+pad, bot=mnY-pad}
end

local function e3Corners(b)
	local o = {}
	local sgn = {{-1,-1},{1,-1},{1,1},{-1,1}}
	for i = 1, 4 do
		local s = sgn[i]
		local x = b.cx + s[1]*b.hw
		local z = b.cz + s[2]*b.hd
		local a, oa = Camera:WorldToViewportPoint(Vector3.new(x, b.top, z))
		if not oa then return nil end
		o[i] = Vector2.new(a.X, a.Y)
		local c, oc = Camera:WorldToViewportPoint(Vector3.new(x, b.bot, z))
		if not oc then return nil end
		o[i+4] = Vector2.new(c.X, c.Y)
	end
	return o
end

local function e3Lerp(a, b, t)
	return {
		cx=a.cx+(b.cx-a.cx)*t, cz=a.cz+(b.cz-a.cz)*t,
		hw=a.hw+(b.hw-a.hw)*t, hd=a.hd+(b.hd-a.hd)*t,
		top=a.top+(b.top-a.top)*t, bot=a.bot+(b.bot-a.bot)*t,
	}
end

-- Chams / Lines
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
	local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
	chLn[p] = l
	p.CharacterAdded:Connect(function(c)
		hl.Adornee = c
		local t = e3Cache[p]
		if t then t.parts = nil end
	end)
end

local function chRemove(p)
	local h = chHl[p]; if h then h:Destroy(); chHl[p]=nil end
	local l = chLn[p]; if l then l:Remove(); chLn[p]=nil end
end

-- Ore ESP
local O = {enabled=false, sulfur=true, metal=true, stone=true, fill=Color3.new(1,1,1), outline=Color3.new(0,0,0), fillA=0.5, outlineA=0, showLines=true, lineColor=Color3.new(0,0,0), lineThick=1, auto=true, interval=60}
local oCache = {}
local oLast = 0
local ORE = {SulfurOre=true, MetalOre=true, StoneRock=true}

local function oreClear()
	for i = #oCache, 1, -1 do
		local v = oCache[i]
		if v.Highlight and v.Highlight.Parent then v.Highlight:Destroy() end
		if v.Line then v.Line:Remove() end
	end
	Clear(oCache)
end

local function oreScan()
	oreClear()
	for _, obj in pairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and ORE[obj.Name] then
			local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
			if part then
				local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
				local hl = Instance.new("Highlight")
				hl.Name = "ChamsHighlight"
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

local function oreApply()
	for i = 1, #oCache do
		local d = oCache[i]
		local name = d.Model.Name
		local pass = (name == "SulfurOre" and O.sulfur) or (name == "MetalOre" and O.metal) or (name == "StoneRock" and O.stone)
		local on = O.enabled and pass
		if d.Highlight then d.Highlight.Enabled = on end
		if d.Line then d.Line.Visible = on and O.showLines end
	end
end

-- ===== Рендер-цикл =====
local renderFrame = 0
local renderConn = RunService.RenderStepped:Connect(function(dt)
	renderFrame = renderFrame + 1

	-- Aimbot FOV
	fovCircle.Visible = Aimbot.showFov
	if Aimbot.showFov then
		local v = Camera.ViewportSize
		fovCircle.Position = Vector2.new(v.X*0.5, v.Y*0.5)
		fovCircle.Radius = Aimbot.fov; fovCircle.Color = Aimbot.color
		fovCircle.Transparency = Aimbot.alpha; fovCircle.Thickness = Aimbot.thick
	end
	if Aimbot.enabled and not UIS:GetFocusedTextBox() then
		local t = aimTarget()
		if t then Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Position) end
	end

	-- Silent buffers (каждый 2-й кадр)
	if renderFrame % 2 == 0 then silentBuffers() end

	-- 2D ESP
	if E2.enabled and E2.showBox then
		local color = (E2.mode == "Custom" and E2.custom) or CM[E2.mode] or Color3.new()
		for pl, d in pairs(e2Draw) do
			local ch = pl.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local hd = ch and ch:FindFirstChild("Head")
			if hrp and hum and hd and hum.Health > 0 then
				local hp, oh = Camera:WorldToViewportPoint(hd.Position + Vector3.new(0,0.5,0))
				local rp, orr = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,2.5,0))
				if oh or orr then
					local h = abs(rp.Y - hp.Y)
					local w = h * 0.55
					local x = (hp.X + rp.X)*0.5 - w*0.5
					local y = min(hp.Y, rp.Y)
					local cX = w * E2.corner
					local cY = h * E2.corner
					if E2.fill then
						d.Fill.Size = Vector2.new(w,h); d.Fill.Position = Vector2.new(x,y)
						d.Fill.Color = color; d.Fill.Transparency = E2.fillAlpha; d.Fill.Visible = true
					else d.Fill.Visible = false end
					local segs = {
						{x, y, x+cX, y}, {x, y, x, y+cY},
						{x+w, y, x+w-cX, y}, {x+w, y, x+w, y+cY},
						{x, y+h, x+cX, y+h}, {x, y+h, x, y+h-cY},
						{x+w, y+h, x+w-cX, y+h}, {x+w, y+h, x+w, y+h-cY},
					}
					for i=1,8 do
						local s = segs[i]
						local l, o = d.Line[i], d.Outline[i]
						l.From = Vector2.new(s[1],s[2]); l.To = Vector2.new(s[3],s[4])
						l.Color = color; l.Thickness = E2.thick; l.Visible = true
						if E2.outline then
							o.From = l.From; o.To = l.To; o.Thickness = E2.outlineThick; o.Visible = true
						else o.Visible = false end
					end
				else e2Hide(d) end
			else e2Hide(d) end
		end
	else
		for _, d in pairs(e2Draw) do e2Hide(d) end
	end

	-- 3D ESP (каждый 2-й кадр)
	if renderFrame % 2 == 0 then
		local c3 = (E3.mode == "Custom" and E3.custom) or CM[E3.mode] or Color3.new()
		local fps = 1 / max(dt, 1/240)
		local base = clampi(fps/60, 0.5, 1.5)
		local f = clampi(base * (1 - E3.smooth*0.9), 0.6, 1)
		local camPos = Camera.CFrame.Position
		for pl, t in pairs(e3Cache) do
			local ch = pl.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if E3.enabled and ch and hrp and hum and hum.Health > 0 then
				if t.ch ~= ch then t.ch = ch; t.parts = e3Parts(ch) end
				if not t.parts then t.parts = e3Parts(ch) end
				local vis = true
				if E3.vis then
					local dist = (hrp.Position - camPos).Magnitude
					if dist > E3.maxDist then vis = false
					else
						local p = RaycastParams.new()
						p.FilterType = Enum.RaycastFilterType.Exclude
						p.FilterDescendantsInstances = {ch, Camera}
						if Workspace:Raycast(camPos, hrp.Position - camPos, p) then vis = false end
					end
				end
				if vis then
					local raw = e3Bounds(t.parts, E3.pad)
					if raw then
						t.s = t.s and e3Lerp(t.s, raw, f) or raw
						local cr = e3Corners(t.s)
						if cr then
							for i, e in ipairs(e3Edges) do
								local a, b = cr[e[1]], cr[e[2]]
								local show = not (i > 8 and not E3.depth)
								if show then
									local inn, out = t.inner[i], t.outer[i]
									inn.From = a; inn.To = b; inn.Thickness = E3.thick; inn.Color = c3; inn.Visible = true
									if E3.outline then
										out.From = a; out.To = b; out.Thickness = E3.outlineThick; out.Visible = true
									else out.Visible = false end
								else
									t.inner[i].Visible = false; t.outer[i].Visible = false
								end
							end
						else e3Hide(t) end
					else e3Hide(t); t.s = nil end
				else e3Hide(t); t.s = nil end
			else e3Hide(t); t.s = nil end
		end
	end

	-- Chams / Lines
	local vp2 = Camera.ViewportSize
	local ox, oy = vp2.X*0.5, vp2.Y
	local camPos = Camera.CFrame.Position
	for pl, hl in pairs(chHl) do
		local ch = pl.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local valid = ch and hrp and hum and hum.Health > 0
		if Ch.enabled and valid then
			if hl.Adornee ~= ch then hl.Adornee = ch end
			hl.FillColor = Ch.fill; hl.OutlineColor = Ch.outline
			hl.FillTransparency = Ch.fillA; hl.OutlineTransparency = Ch.outlineA
			hl.Enabled = true
		else hl.Enabled = false end
		local l = chLn[pl]
		if l and Ln.enabled and valid then
			if (hrp.Position - camPos).Magnitude <= Ln.maxDist then
				local sp, on = Camera:WorldToViewportPoint(hrp.Position)
				if on then
					l.From = Vector2.new(ox,oy); l.To = Vector2.new(sp.X, sp.Y)
					l.Color = Ln.color; l.Thickness = Ln.thick; l.Visible = true
				else l.Visible = false end
			else l.Visible = false end
		elseif l then l.Visible = false end
	end

	-- Ore ESP
	if O.enabled then
		if O.auto and tick() - oLast >= O.interval then oreScan() end
		local vp3 = Camera.ViewportSize
		local cbx, cby = vp3.X*0.5, vp3.Y
		for i = #oCache, 1, -1 do
			local d = oCache[i]
			local m, p = d.Model, d.Part
			if not m.Parent or not p.Parent then
				if d.Line then d.Line:Remove() end
				if d.Highlight then d.Highlight:Destroy() end
				Remove(oCache, i)
			else
				local name = m.Name
				local pass = (name == "SulfurOre" and O.sulfur) or (name == "MetalOre" and O.metal) or (name == "StoneRock" and O.stone)
				if d.Highlight then
					d.Highlight.Enabled = pass
					d.Highlight.FillColor = O.fill; d.Highlight.OutlineColor = O.outline
					d.Highlight.FillTransparency = O.fillA; d.Highlight.OutlineTransparency = O.outlineA
				end
				if O.showLines and pass then
					local sp, on = Camera:WorldToViewportPoint(p.Position)
					if on then
						d.Line.From = Vector2.new(cbx, cby); d.Line.To = Vector2.new(sp.X, sp.Y)
						d.Line.Color = O.lineColor; d.Line.Thickness = O.lineThick; d.Line.Visible = true
					else d.Line.Visible = false end
				else d.Line.Visible = false end
			end
		end
	else
		for i = 1, #oCache do
			local d = oCache[i]
			if d.Highlight then d.Highlight.Enabled = false end
			if d.Line then d.Line.Visible = false end
		end
	end
end)

-- Инициализация игроков
local function initPlayer(p)
	e2Add(p); e3Add(p); chSetup(p)
end
for _, p in ipairs(Players:GetPlayers()) do initPlayer(p) end
Players.PlayerAdded:Connect(initPlayer)
Players.PlayerRemoving:Connect(function(p) e2Remove(p); e3Remove(p); chRemove(p) end)

-- ===== UI сборка =====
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
makeColor(aS, "FOV Color", Color3.fromRGB(255,255,255), function(v) Aimbot.color = v end)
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
makeToggle(sS, "Tool Trigger", true, function(v) Silent.tool = v end)
makeToggle(sS, "Move Direction", true, function(v) Silent.moveDir = v end)
makeToggle(sS, "Fire Delay Comp", true, function(v) Silent.fireComp = v end)
makeSlider(sS, "Manual Comp", 0, 1, 0.15, function(v) Silent.manual = v end)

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

local v3 = makeSection("3D ESP", tabs["Visuals"].pages["3D"])
makeToggle(v3, "Enabled", false, function(v) E3.enabled = v end)
makeDropdown(v3, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E3.mode = v end)
makeColor(v3, "Custom Color", Color3.new(1,1,1), function(v) E3.custom = v end)
makeSlider(v3, "Line Thickness", 1, 6, 1, function(v) E3.thick = v end)
makeToggle(v3, "Outline", true, function(v) E3.outline = v end)
makeSlider(v3, "Outline Thickness", 1, 8, 2, function(v) E3.outlineThick = v end)
makeToggle(v3, "Depth Lines", true, function(v) E3.depth = v end)
makeToggle(v3, "Visibility Check", false, function(v) E3.vis = v end)
makeSlider(v3, "Max Distance", 50, 3000, 500, function(v) E3.maxDist = v end)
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

local ls = makeSection("Player ESP Lines", pcl)
makeToggle(ls, "Enabled", false, function(v) Ln.enabled = v end)
makeColor(ls, "Line Color", Color3.new(1,1,1), function(v) Ln.color = v end)
makeSlider(ls, "Line Thickness", 1, 6, 1, function(v) Ln.thick = v end)
makeSlider(ls, "Max Distance", 100, 5000, 1000, function(v) Ln.maxDist = v end)

local os = makeSection("Ore ESP", tabs["Visuals"].pages["Ore_ESP"])
makeToggle(os, "Enabled", false, function(v) O.enabled = v; if v and #oCache == 0 then oreScan() end end)
makeToggle(os, "Sulfur Ore", true, function(v) O.sulfur = v; oreApply() end)
makeToggle(os, "Metal Ore", true, function(v) O.metal = v; oreApply() end)
makeToggle(os, "Stone Rock", true, function(v) O.stone = v; oreApply() end)
makeColor(os, "Chams Color", Color3.new(1,1,1), function(v) O.fill = v end)
makeColor(os, "Outline Color", Color3.new(0,0,0), function(v) O.outline = v end)
makeSlider(os, "Fill Transparency", 0, 1, 0.5, function(v) O.fillA = v end)
makeSlider(os, "Outline Transparency", 0, 1, 0, function(v) O.outlineA = v end)
makeToggle(os, "Show Lines", true, function(v) O.showLines = v; oreApply() end)
makeColor(os, "Line Color", Color3.new(0,0,0), function(v) O.lineColor = v end)
makeSlider(os, "Line Thickness", 1, 6, 1, function(v) O.lineThick = v end)
makeToggle(os, "Auto Refresh", true, function(v) O.auto = v end)
makeSlider(os, "Scan Interval", 10, 300, 60, function(v) O.interval = v end)
makeButton(os, "Refresh Now", function() oreScan() end)

local mS = makeSection("Misc", tabs["Misc"].page)
makeToggle(mS, "No Grass & Shadows", false, function(v)
	Misc.noGrass = v
	if v then noGrassAndShaders() end
end)
makeToggle(mS, "Anti Fog & Light", false, function(v) Misc.antiFog = v; applyAntiFog() end)
makeToggle(mS, "Hide My Body", false, function(v)
	HideBody.enabled = v
	cacheBodyParts()
	setBodyTransparency(v and 1 or 0)
end)
makeToggle(mS, "Stretch Screen", false, function(v) Stretch.enabled = v; applyStretch() end)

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
	if renderConn then renderConn:Disconnect() end
	if stretchConn then stretchConn:Disconnect() end
	if miscConn then miscConn:Disconnect() end
	oreClear()
	for pl in pairs(chHl) do chRemove(pl) end
	for pl in pairs(e2Draw) do e2Remove(pl) end
	for pl in pairs(e3Cache) do e3Remove(pl) end
	fovCircle:Remove()
	Gui:Destroy()
end)

selectTab("Visuals")

-- Drag
local drag, dS, sP
TopBar.InputBegan:Connect(function(i)
	local t = i.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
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
	local t = i.UserInputType
	if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag = false end
end)

CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

local OpenBtn = new("TextButton", {Parent=Gui, Size=UDim2.fromOffset(48,48), Position=UDim2.new(0,10,0,10), BackgroundColor3=C.bg, Text="", BorderSizePixel=0, AutoButtonColor=false, Visible=false})
new("UICorner", {CornerRadius=UDim.new(1,0)}, OpenBtn)
new("UIStroke", {Color=C.stroke}, OpenBtn)
local OpenImg = new("ImageLabel", {Parent=OpenBtn, Size=UDim2.new(1,-8,1,-8), Position=UDim2.new(0,4,0,4), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("UICorner", {CornerRadius=UDim.new(1,0)}, OpenImg)
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)
if isMobile then OpenBtn.Visible = true end

UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end)