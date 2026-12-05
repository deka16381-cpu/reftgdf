-- TWKS | Delta Mobile Aimbot — CEILING BUILD + LIGHT MENU
-- LocalScript → StarterPlayerScripts | Delta | RU comments
-- + Меню: toggle, FOV, smooth, priority (head/upper/torso), preview, hide
-- Всё остальное — потолочная логика без изменений.

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera           = workspace.CurrentCamera
local LP               = Players.LocalPlayer

-- ================= CONFIG =================
local FOV_RADIUS    = 200
local FOV_HOLD      = 120
local TEAM_CHECK    = true
local WALL_CHECK    = false
local AIM_ON_TOUCH  = true
local AIM_KEY_PC    = Enum.UserInputType.MouseButton2
local MAX_DIST      = 600
local MAX_DIST_SQ   = MAX_DIST * MAX_DIST
local SMOOTH        = 0.25
local POS_HZ        = 20
local PING_HZ       = 0.5
local USE_P2SS      = true
local TARGET_PRIORITY = 1  -- 1=head, 2=upper, 3=torso

-- ================= STATE =================
local aimEnabled, aiming = true, false
local currentFov = FOV_RADIUS
local fovCircle, fovDirty = nil, true
local viewport = Camera.ViewportSize
local myPing = 0
local lastPos, lastPing = 0, 0
local targets = {}
local menuVisible = true

-- ================= UI =================
local sg = Instance.new("ScreenGui")
sg.Name = "TWKS_Aim"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true
sg.DisplayOrder = 999; sg.Parent = LP:WaitForChild("PlayerGui")

-- ===== МЕНЮ =====
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(200, 196)
main.Position = UDim2.new(0, 16, 0.5, -98)
main.BackgroundColor3 = Color3.fromRGB(0,0,0)
main.BorderSizePixel = 0; main.Active = true; main.ClipsDescendants = true
main.Parent = sg
Instance.new("UICorner", main).CornerRadius = UDim.new(0,18)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255,255,255); stroke.Thickness = 1
stroke.Transparency = 0.7; stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,22); title.Position = UDim2.fromOffset(0,8)
title.BackgroundTransparency = 1; title.Text = "TWKS ACC"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold; title.TextSize = 11; title.Parent = main

-- Хедер-кнопка скрытия
local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.fromOffset(18,18)
hideBtn.Position = UDim2.new(1,-26,0,9)
hideBtn.BackgroundColor3 = Color3.fromRGB(30,30,30)
hideBtn.Text = "−"
hideBtn.TextColor3 = Color3.fromRGB(255,255,255)
hideBtn.Font = Enum.Font.GothamBold; hideBtn.TextSize = 12
hideBtn.BorderSizePixel = 0; hideBtn.Parent = main
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0,6)

-- Ряд: AIM ON/OFF
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1,-24,0,28); toggle.Position = UDim2.new(0,12,0,32)
toggle.BackgroundColor3 = Color3.fromRGB(255,255,255); toggle.Text = "AIM: ON"
toggle.TextColor3 = Color3.fromRGB(0,0,0)
toggle.Font = Enum.Font.GothamBold; toggle.TextSize = 12
toggle.BorderSizePixel = 0; toggle.Parent = main
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0,10)

-- FOV row
local fovLabel = Instance.new("TextLabel")
fovLabel.Size = UDim2.new(1,-24,0,16); fovLabel.Position = UDim2.new(0,12,0,64)
fovLabel.BackgroundTransparency = 1; fovLabel.Text = "FOV "..FOV_RADIUS
fovLabel.TextColor3 = Color3.fromRGB(255,255,255)
fovLabel.Font = Enum.Font.Gotham; fovLabel.TextSize = 10
fovLabel.TextXAlignment = Enum.TextXAlignment.Left; fovLabel.Parent = main

local fovMinus = Instance.new("TextButton")
fovMinus.Size = UDim2.fromOffset(28,20); fovMinus.Position = UDim2.new(1,-62,0,62)
fovMinus.BackgroundColor3 = Color3.fromRGB(30,30,30); fovMinus.Text = "−"
fovMinus.TextColor3 = Color3.fromRGB(255,255,255)
fovMinus.Font = Enum.Font.GothamBold; fovMinus.TextSize = 13
fovMinus.BorderSizePixel = 0; fovMinus.Parent = main
Instance.new("UICorner", fovMinus).CornerRadius = UDim.new(0,6)

local fovPlus = Instance.new("TextButton")
fovPlus.Size = UDim2.fromOffset(28,20); fovPlus.Position = UDim2.new(1,-32,0,62)
fovPlus.BackgroundColor3 = Color3.fromRGB(30,30,30); fovPlus.Text = "+"
fovPlus.TextColor3 = Color3.fromRGB(255,255,255)
fovPlus.Font = Enum.Font.GothamBold; fovPlus.TextSize = 13
fovPlus.BorderSizePixel = 0; fovPlus.Parent = main
Instance.new("UICorner", fovPlus).CornerRadius = UDim.new(0,6)

-- SMOOTH row
local smoothLabel = Instance.new("TextLabel")
smoothLabel.Size = UDim2.new(1,-24,0,16); smoothLabel.Position = UDim2.new(0,12,0,86)
smoothLabel.BackgroundTransparency = 1
smoothLabel.Text = "SMOOTH "..string.format("%.2f", SMOOTH)
smoothLabel.TextColor3 = Color3.fromRGB(255,255,255)
smoothLabel.Font = Enum.Font.Gotham; smoothLabel.TextSize = 10
smoothLabel.TextXAlignment = Enum.TextXAlignment.Left; smoothLabel.Parent = main

local smoothMinus = Instance.new("TextButton")
smoothMinus.Size = UDim2.fromOffset(28,20); smoothMinus.Position = UDim2.new(1,-62,0,84)
smoothMinus.BackgroundColor3 = Color3.fromRGB(30,30,30); smoothMinus.Text = "−"
smoothMinus.TextColor3 = Color3.fromRGB(255,255,255)
smoothMinus.Font = Enum.Font.GothamBold; smoothMinus.TextSize = 13
smoothMinus.BorderSizePixel = 0; smoothMinus.Parent = main
Instance.new("UICorner", smoothMinus).CornerRadius = UDim.new(0,6)

local smoothPlus = Instance.new("TextButton")
smoothPlus.Size = UDim2.fromOffset(28,20); smoothPlus.Position = UDim2.new(1,-32,0,84)
smoothPlus.BackgroundColor3 = Color3.fromRGB(30,30,30); smoothPlus.Text = "+"
smoothPlus.TextColor3 = Color3.fromRGB(255,255,255)
smoothPlus.Font = Enum.Font.GothamBold; smoothPlus.TextSize = 13
smoothPlus.BorderSizePixel = 0; smoothPlus.Parent = main
Instance.new("UICorner", smoothPlus).CornerRadius = UDim.new(0,6)

-- PRIORITY row
local prioBtn = Instance.new("TextButton")
prioBtn.Size = UDim2.new(1,-24,0,24); prioBtn.Position = UDim2.new(0,12,0,108)
prioBtn.BackgroundColor3 = Color3.fromRGB(30,30,30)
prioBtn.Text = "TARGET: HEAD"
prioBtn.TextColor3 = Color3.fromRGB(255,255,255)
prioBtn.Font = Enum.Font.GothamBold; prioBtn.TextSize = 11
prioBtn.BorderSizePixel = 0; prioBtn.Parent = main
Instance.new("UICorner", prioBtn).CornerRadius = UDim.new(0,8)

-- TEAM / WALL toggles
local teamBtn = Instance.new("TextButton")
teamBtn.Size = UDim2.new((1-36)/2,0,0,22); teamBtn.Position = UDim2.new(0,12,0,138)
teamBtn.BackgroundColor3 = TEAM_CHECK and Color3.fromRGB(255,255,255) or Color3.fromRGB(30,30,30)
teamBtn.Text = TEAM_CHECK and "TEAM: ON" or "TEAM: OFF"
teamBtn.TextColor3 = TEAM_CHECK and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)
teamBtn.Font = Enum.Font.GothamBold; teamBtn.TextSize = 10
teamBtn.BorderSizePixel = 0; teamBtn.Parent = main
Instance.new("UICorner", teamBtn).CornerRadius = UDim.new(0,8)

local wallBtn = Instance.new("TextButton")
wallBtn.Size = UDim2.new((1-36)/2,0,0,22); wallBtn.Position = UDim2.new(1-12-((1-36)/2),0,0,138)
wallBtn.BackgroundColor3 = WALL_CHECK and Color3.fromRGB(255,255,255) or Color3.fromRGB(30,30,30)
wallBtn.Text = WALL_CHECK and "WALL: ON" or "WALL: OFF"
wallBtn.TextColor3 = WALL_CHECK and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)
wallBtn.Font = Enum.Font.GothamBold; wallBtn.TextSize = 10
wallBtn.BorderSizePixel = 0; wallBtn.Parent = main
Instance.new("UICorner", wallBtn).CornerRadius = UDim.new(0,8)

-- INFO (ping, targets)
local info = Instance.new("TextLabel")
info.Size = UDim2.new(1,-24,0,16); info.Position = UDim2.new(0,12,0,164)
info.BackgroundTransparency = 1; info.Text = "ping 0ms · 0 tgt"
info.TextColor3 = Color3.fromRGB(180,180,180)
info.Font = Enum.Font.Gotham; info.TextSize = 9
info.TextXAlignment = Enum.TextXAlignment.Left; info.Parent = main

-- FAB для возврата меню
local fab = Instance.new("TextButton")
fab.Size = UDim2.fromOffset(36,36)
fab.Position = UDim2.new(0,16,0.5,-18)
fab.BackgroundColor3 = Color3.fromRGB(0,0,0)
fab.Text = "T"
fab.TextColor3 = Color3.fromRGB(255,255,255)
fab.Font = Enum.Font.GothamBold; fab.TextSize = 14
fab.BorderSizePixel = 0; fab.Visible = false; fab.Parent = sg
Instance.new("UICorner", fab).CornerRadius = UDim.new(1,0)
local fs = Instance.new("UIStroke")
fs.Color = Color3.fromRGB(255,255,255); fs.Thickness = 1
fs.Transparency = 0.5; fs.Parent = fab

-- AIM hold button (mobile)
local holdBtn = Instance.new("TextButton")
holdBtn.Size = UDim2.fromOffset(72,72); holdBtn.Position = UDim2.new(1,-96,1,-96)
holdBtn.BackgroundColor3 = Color3.fromRGB(0,0,0); holdBtn.Text = "AIM"
holdBtn.TextColor3 = Color3.fromRGB(255,255,255)
holdBtn.Font = Enum.Font.GothamBold; holdBtn.TextSize = 14
holdBtn.BorderSizePixel = 0; holdBtn.Visible = UserInputService.TouchEnabled
holdBtn.Parent = sg
Instance.new("UICorner", holdBtn).CornerRadius = UDim.new(1,0)
local hs = Instance.new("UIStroke")
hs.Color = Color3.fromRGB(255,255,255); hs.Thickness = 1
hs.Transparency = 0.5; hs.Parent = holdBtn

local okC, circle = pcall(function() return Drawing.new("Circle") end)
if okC then
    fovCircle = circle
    fovCircle.Visible = false; fovCircle.Thickness = 1.5
    fovCircle.Color = Color3.fromRGB(255,255,255)
    fovCircle.Transparency = 0.5; fovCircle.Radius = FOV_RADIUS
end

-- ================= TARGETS =================
local function buildTarget(pl)
    local ch = pl.Character
    if not ch then return nil end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    local root = ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
    if not (hum and root) then return nil end
    return {
        pl = pl, char = ch, hum = hum, root = root,
        head = ch:FindFirstChild("Head"),
        upper = ch:FindFirstChild("UpperTorso"),
        torso = ch:FindFirstChild("Torso"),
        vel = Vector3.zero, pos = root.Position,
        ping = 0, alive = true,
    }
end

local function addPlayer(pl)
    if pl == LP then return end
    for i = 1, #targets do if targets[i].pl == pl then return end end
    local t = buildTarget(pl); if t then targets[#targets+1] = t end
end

local function rebuild()
    targets = {}
    local ps = Players:GetPlayers()
    for i = 1, #ps do addPlayer(ps[i]) end
end
rebuild()

Players.PlayerAdded:Connect(function(pl)
    pl.CharacterAdded:Connect(function() addPlayer(pl) end)
    addPlayer(pl)
end)
Players.PlayerRemoving:Connect(function(pl)
    for i = #targets, 1, -1 do
        if targets[i].pl == pl then targets[i] = targets[#targets]; targets[#targets] = nil end
    end
end)
for _, pl in ipairs(Players:GetPlayers()) do
    if pl ~= LP then pl.CharacterAdded:Connect(function() addPlayer(pl) end) end
end

Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    viewport = Camera.ViewportSize
end)

-- ================= DRAG =================
do
    local dragging, dragStart, startPos
    main.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = main.Position
        end
    end)
    main.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X, startPos.Y.Scale, startPos.Y.Offset+d.Y)
        end
    end)
end

-- ================= HOOKS =================
local function updateToggle()
    toggle.Text = aimEnabled and "AIM: ON" or "AIM: OFF"
    toggle.BackgroundColor3 = aimEnabled and Color3.fromRGB(255,255,255) or Color3.fromRGB(30,30,30)
    toggle.TextColor3 = aimEnabled and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)
    fovDirty = true
end
toggle.MouseButton1Click:Connect(function() aimEnabled = not aimEnabled; updateToggle() end)

local function updateFovLabel() fovLabel.Text = "FOV "..FOV_RADIUS; fovDirty = true end
fovMinus.MouseButton1Click:Connect(function() FOV_RADIUS = math.max(40, FOV_RADIUS-10); updateFovLabel() end)
fovPlus.MouseButton1Click:Connect(function() FOV_RADIUS = math.min(600, FOV_RADIUS+10); updateFovLabel() end)

local function updateSmoothLabel()
    smoothLabel.Text = "SMOOTH "..string.format("%.2f", SMOOTH)
end
smoothMinus.MouseButton1Click:Connect(function()
    SMOOTH = math.max(0.05, SMOOTH - 0.05); updateSmoothLabel()
end)
smoothPlus.MouseButton1Click:Connect(function()
    SMOOTH = math.min(0.9, SMOOTH + 0.05); updateSmoothLabel()
end)

local function updatePrio()
    if TARGET_PRIORITY == 1 then prioBtn.Text = "TARGET: HEAD"
    elseif TARGET_PRIORITY == 2 then prioBtn.Text = "TARGET: UPPER"
    else prioBtn.Text = "TARGET: TORSO" end
end
prioBtn.MouseButton1Click:Connect(function()
    TARGET_PRIORITY = TARGET_PRIORITY % 3 + 1; updatePrio()
end)

teamBtn.MouseButton1Click:Connect(function()
    TEAM_CHECK = not TEAM_CHECK
    teamBtn.Text = TEAM_CHECK and "TEAM: ON" or "TEAM: OFF"
    teamBtn.BackgroundColor3 = TEAM_CHECK and Color3.fromRGB(255,255,255) or Color3.fromRGB(30,30,30)
    teamBtn.TextColor3 = TEAM_CHECK and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)
end)
wallBtn.MouseButton1Click:Connect(function()
    WALL_CHECK = not WALL_CHECK
    wallBtn.Text = WALL_CHECK and "WALL: ON" or "WALL: OFF"
    wallBtn.BackgroundColor3 = WALL_CHECK and Color3.fromRGB(255,255,255) or Color3.fromRGB(30,30,30)
    wallBtn.TextColor3 = WALL_CHECK and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)
end)

hideBtn.MouseButton1Click:Connect(function()
    menuVisible = false
    main.Visible = false
    fab.Visible = true
end)
fab.MouseButton1Click:Connect(function()
    menuVisible = true
    main.Visible = true
    fab.Visible = false
end)

holdBtn.MouseButton1Down:Connect(function()
    aiming = true; currentFov = FOV_HOLD; fovDirty = true
    holdBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
    holdBtn.TextColor3 = Color3.fromRGB(0,0,0)
end)
local function relHold()
    aiming = false; currentFov = FOV_RADIUS; fovDirty = true
    holdBtn.BackgroundColor3 = Color3.fromRGB(0,0,0)
    holdBtn.TextColor3 = Color3.fromRGB(255,255,255)
end
holdBtn.MouseButton1Up:Connect(relHold)
holdBtn.MouseButton1Leave:Connect(relHold)

UserInputService.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.UserInputType == AIM_KEY_PC then aiming = true; currentFov = FOV_HOLD; fovDirty = true end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == AIM_KEY_PC then aiming = false; currentFov = FOV_RADIUS; fovDirty = true end
end)

-- ================= RAYCAST =================
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local myChar = LP.Character
if myChar then rayParams.FilterDescendantsInstances = {myChar} end
LP.CharacterAdded:Connect(function(ch)
    myChar = ch
    rayParams.FilterDescendantsInstances = {ch}
end)

-- ================= UPDATES =================
local function updatePings(now)
    if now - lastPing < 1 / PING_HZ then return end
    lastPing = now
    myPing = LP:GetNetworkPing()
    for i = 1, #targets do
        local t = targets[i]
        local okp, p = pcall(function() return t.pl:GetNetworkPing() end)
        if okp then t.ping = p else t.ping = myPing end
    end
end

local V3 = Vector3.new
local function updatePositions(now)
    if now - lastPos < 1 / POS_HZ then return end
    lastPos = now
    for i = 1, #targets do
        local t = targets[i]
        local ch = t.pl.Character
        if ch ~= t.char or not ch then
            local nt = buildTarget(t.pl)
            if nt then targets[i] = nt; t = nt else t.alive = false; t.char = nil; continue end
        end
        local hum, root = t.hum, t.root
        local alive = hum.Health > 0
        t.alive = alive
        if alive then
            local v = root.AssemblyLinearVelocity
            local st = hum:GetState()
            if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping then
                v = V3(v.X, 0, v.Z)
            elseif st == Enum.HumanoidStateType.Dead or st == Enum.HumanoidStateType.Seated then
                v = V3(0, 0, 0)
            end
            t.vel = v
            t.pos = root.Position
        end
    end
end

-- ================= HOT PATH =================
local CFrame_lookAt = CFrame.lookAt
local p2ss = USE_P2SS and Camera.PointToScreenSpace or nil

local function projectPart(part, t, myPing, camPos, camLook, cosHalfFovSq, cx, cy, fovSq)
    local p = part.Position + t.vel * (myPing + t.ping) * 0.5
    local d = p - camPos
    local distSq = d:Dot(d)
    if distSq > MAX_DIST_SQ then return nil end
    local dot = d:Dot(camLook)
    if dot <= 0 then return nil end
    if dot * dot < cosHalfFovSq * distSq then return nil end

    local sx, sy, sz
    if p2ss then
        local ok, sp = pcall(p2ss, Camera, p)
        if ok then sx, sy = sp.X, sp.Y; sz = 1
        else
            local sp2, on = Camera:WorldToViewportPoint(p)
            if not on then return nil end
            sx, sy, sz = sp2.X, sp2.Y, sp2.Z
        end
    else
        local sp2, on = Camera:WorldToViewportPoint(p)
        if not on then return nil end
        sx, sy, sz = sp2.X, sp2.Y, sp2.Z
    end
    if sz <= 0 then return nil end
    local dx, dy = sx - cx, sy - cy
    local sd = dx*dx + dy*dy
    if sd > fovSq then return nil end
    return sd, p
end

local function getPart(t)
    if TARGET_PRIORITY == 1 then return t.head or t.upper or t.torso end
    if TARGET_PRIORITY == 2 then return t.upper or t.head or t.torso end
    return t.torso or t.upper or t.head
end

local function findBest(camPos, camLook, cosHalfFov, cx, cy, fov)
    local fovSq = fov * fov
    local cosHalfFovSq = cosHalfFov * cosHalfFov
    local bestSq, bestP, bestPart = math.huge, nil, nil

    for i = 1, #targets do
        local t = targets[i]
        if t.alive and t.char then
            if not (TEAM_CHECK and t.pl.Team and t.pl.Team == LP.Team) then
                local part = getPart(t)
                if part then
                    local sd, p = projectPart(part, t, myPing, camPos, camLook, cosHalfFovSq, cx, cy, fovSq)
                    if sd and sd < bestSq then
                        bestSq, bestP, bestPart = sd, p, part
                    end
                end
            end
        end
    end

    if not bestP then return nil end
    if WALL_CHECK and myChar then
        local hit = workspace:Raycast(camPos, bestP - camPos, rayParams)
        if hit and not hit.Instance:IsDescendantOf(bestPart.Parent) then return nil end
    end
    return CFrame_lookAt(camPos, bestP)
end

-- ================= LOOP =================
RunService.RenderStepped:Connect(function()
    local now = os.clock()
    updatePings(now)
    updatePositions(now)

    if fovCircle and fovDirty then
        fovDirty = false
        fovCircle.Visible = aimEnabled and (aiming or (AIM_ON_TOUCH and UserInputService.TouchEnabled))
        fovCircle.Position = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
        fovCircle.Radius = currentFov
    elseif fovCircle then
        local vis = aimEnabled and (aiming or (AIM_ON_TOUCH and UserInputService.TouchEnabled))
        if fovCircle.Visible ~= vis then fovCircle.Visible = vis end
    end

    if not aimEnabled then return end
    if not (aiming or (AIM_ON_TOUCH and UserInputService.TouchEnabled)) then return end
    if Camera.CameraType ~= Enum.CameraType.Custom then return end
    if #targets == 0 then return end

    local camCF = Camera.CFrame
    local camPos = camCF.Position
    local camLook = camCF.LookVector
    local fov = currentFov
    local cosHalfFov = math.cos(math.rad(fov * 0.5))
    local cx, cy = viewport.X * 0.5, viewport.Y * 0.5

    local targetCF = findBest(camPos, camLook, cosHalfFov, cx, cy, fov)
    if targetCF then
        Camera.CFrame = camCF:Lerp(targetCF, 1 - SMOOTH)
    end

    -- info обновляем не каждый кадр, а ~4 Hz
    if now - (info:GetAttribute("t") or 0) > 0.25 then
        info:SetAttribute("t", now)
        local n = 0
        for i = 1, #targets do if targets[i].alive then n = n + 1 end end
        info.Text = string.format("ping %dms · %d tgt", math.floor(myPing*1000), n)
    end
end)

updateToggle()
updateFovLabel()
updateSmoothLabel()
updatePrio()