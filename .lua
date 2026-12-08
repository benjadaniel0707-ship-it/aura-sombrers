-- AURA SOMBREROS v3
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer

local IDS = {
    Colombia  = 3499972183,
    Mexico    = 4094878701,
    Argentina = 3438342658,
}

-- Ajustes
local enabled = false
local speed, radius, height, copies = 2, 6, 0, 3
local MIN_R, MAX_R = 2, 40
local hats = {}
local templates = {}
local conn

-- ================= GUI (se crea primero) =================
local playerGui = lp:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("AuraSombreros")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AuraSombreros"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local FULL_H = 340
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(260, FULL_H)
frame.Position = UDim2.new(0.5, -130, 0.25, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(90, 160, 255)
stroke.Thickness = 2

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -70, 0, 32)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "🎩 AURA SOMBREROS"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = true

local body = Instance.new("Frame", frame)
body.Size = UDim2.new(1, 0, 1, -32)
body.Position = UDim2.fromOffset(0, 32)
body.BackgroundTransparency = 1

local function mkBtn(parent, text, pos, size, color)
    local b = Instance.new("TextButton", parent)
    b.Text = text
    b.Position = pos
    b.Size = size
    b.BackgroundColor3 = color or Color3.fromRGB(60, 60, 90)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

-- Estado
local status = Instance.new("TextLabel", body)
status.Size = UDim2.new(1, -20, 0, 18)
status.Position = UDim2.fromOffset(10, 290)
status.BackgroundTransparency = 1
status.Text = "Cargando sombreros..."
status.TextColor3 = Color3.fromRGB(255, 220, 120)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left

-- Hats
local function clearHats()
    for _, h in ipairs(hats) do h:Destroy() end
    table.clear(hats)
end

local function buildHats()
    clearHats()
    for _, tpl in pairs(templates) do
        for _ = 1, copies do
            local c = tpl:Clone()
            c.Parent = workspace
            table.insert(hats, c)
        end
    end
end

local function start()
    buildHats()
    if conn then conn:Disconnect() end
    conn = RunService.RenderStepped:Connect(function()
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local n = #hats
        if n == 0 then return end
        local t = tick() * speed
        for i, h in ipairs(hats) do
            local a = t + (i - 1) * (math.pi * 2 / n)
            local pos = root.Position + Vector3.new(math.cos(a) * radius, height + math.sin(t * 2 + i) * 0.5, math.sin(a) * radius)
            h.CFrame = CFrame.new(pos) * CFrame.Angles(0, -a, 0)
        end
    end)
end

local function stop()
    if conn then conn:Disconnect() conn = nil end
    clearHats()
end

-- Botones de ventana
local minBtn = mkBtn(frame, "-", UDim2.new(1, -62, 0, 5), UDim2.fromOffset(24, 22))
local closeBtn = mkBtn(frame, "X", UDim2.new(1, -32, 0, 5), UDim2.fromOffset(24, 22), Color3.fromRGB(170, 50, 50))
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    minBtn.Text = minimized and "+" or "-"
    frame.Size = minimized and UDim2.fromOffset(260, 32) or UDim2.fromOffset(260, FULL_H)
end)
closeBtn.MouseButton1Click:Connect(function()
    stop()
    gui:Destroy()
end)

-- ON / STOP
local toggle = mkBtn(body, "AURA: OFF", UDim2.fromOffset(10, 8), UDim2.new(0.5, -15, 0, 34), Color3.fromRGB(170, 50, 50))
local function setEnabled(v)
    enabled = v
    toggle.Text = enabled and "AURA: ON" or "AURA: OFF"
    toggle.BackgroundColor3 = enabled and Color3.fromRGB(40, 150, 70) or Color3.fromRGB(170, 50, 50)
    if enabled then start() else stop() end
end
toggle.MouseButton1Click:Connect(function() setEnabled(not enabled) end)

local stopBtn = mkBtn(body, "⏹ STOP", UDim2.new(0.5, 5, 0, 8), UDim2.new(0.5, -15, 0, 34), Color3.fromRGB(200, 120, 20))
stopBtn.MouseButton1Click:Connect(function() setEnabled(false) end)

-- Barra de distancia
local distLbl = Instance.new("TextLabel", body)
distLbl.Size = UDim2.new(1, -20, 0, 20)
distLbl.Position = UDim2.fromOffset(10, 52)
distLbl.BackgroundTransparency = 1
distLbl.TextColor3 = Color3.new(1, 1, 1)
distLbl.Font = Enum.Font.Gotham
distLbl.TextSize = 13
distLbl.TextXAlignment = Enum.TextXAlignment.Left

local track = Instance.new("Frame", body)
track.Size = UDim2.new(1, -30, 0, 10)
track.Position = UDim2.fromOffset(15, 82)
track.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
track.BorderSizePixel = 0
Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

local fill = Instance.new("Frame", track)
fill.BackgroundColor3 = Color3.fromRGB(90, 160, 255)
fill.BorderSizePixel = 0
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local knob = Instance.new("Frame", track)
knob.Size = UDim2.fromOffset(20, 20)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.BorderSizePixel = 0
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local function updateSlider()
    local p = (radius - MIN_R) / (MAX_R - MIN_R)
    fill.Size = UDim2.new(p, 0, 1, 0)
    knob.Position = UDim2.new(p, 0, 0.5, 0)
    distLbl.Text = "Distancia: " .. string.format("%.1f", radius)
end
updateSlider()

local sliding = false
local function setFromX(x)
    local p = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
    radius = math.floor((MIN_R + p * (MAX_R - MIN_R)) * 10 + 0.5) / 10
    updateSlider()
end
local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
track.InputBegan:Connect(function(i) if isPress(i) then sliding = true; setFromX(i.Position.X) end end)
knob.InputBegan:Connect(function(i) if isPress(i) then sliding = true end end)

-- Controles - / +
local function control(label, y, get, set, step, min, max, onChange)
    local lbl = Instance.new("TextLabel", body)
    lbl.Size = UDim2.new(1, -110, 0, 30)
    lbl.Position = UDim2.fromOffset(10, y)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local function refresh() lbl.Text = label .. ": " .. tostring(get()) end
    refresh()
    local minus = mkBtn(body, "-", UDim2.new(1, -90, 0, y), UDim2.fromOffset(36, 30))
    local plus = mkBtn(body, "+", UDim2.new(1, -48, 0, y), UDim2.fromOffset(36, 30))
    minus.MouseButton1Click:Connect(function()
        set(math.clamp(math.round((get() - step) * 10) / 10, min, max)); refresh()
        if onChange then onChange() end
    end)
    plus.MouseButton1Click:Connect(function()
        set(math.clamp(math.round((get() + step) * 10) / 10, min, max)); refresh()
        if onChange then onChange() end
    end)
end

control("Velocidad", 112, function() return speed end, function(v) speed = v end, 0.5, 0.5, 20)
control("Altura", 150, function() return height end, function(v) height = v end, 0.5, -3, 10)
control("Copias c/u", 188, function() return copies end, function(v) copies = v end, 1, 1, 10, function()
    if enabled then buildHats() end
end)

local hint = Instance.new("TextLabel", body)
hint.Size = UDim2.new(1, -20, 0, 40)
hint.Position = UDim2.fromOffset(10, 236)
hint.BackgroundTransparency = 1
hint.Text = "Colombia · México · Argentina\nGiran como aura a tu alrededor"
hint.TextColor3 = Color3.fromRGB(180, 180, 200)
hint.Font = Enum.Font.Gotham
hint.TextSize = 11

-- Arrastrar menú desde el título
local dragging, dragStart, startPos
title.InputBegan:Connect(function(i)
    if isPress(i) then dragging, dragStart, startPos = true, i.Position, frame.Position end
end)
UIS.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
        if sliding then
            setFromX(i.Position.X)
        elseif dragging then
            local d = i.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end
end)
UIS.InputEnded:Connect(function(i)
    if isPress(i) then dragging = false; sliding = false end
end)

-- ================= Cargar sombreros (después del GUI) =================
local function loadHat(id)
    local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    if not ok or not res or not res[1] then return nil end
    local obj = res[1]
    local handle = obj:IsA("Accessory") and obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
    if not handle then return nil end
    local part = handle:Clone()
    for _, d in ipairs(part:GetDescendants()) do
        if d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("Attachment") or d:IsA("Script") or d:IsA("LocalScript") then
            d:Destroy()
        end
    end
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
    obj:Destroy()
    return part
end

task.spawn(function()
    local loaded = 0
    for name, id in pairs(IDS) do
        local p = loadHat(id)
        if p then templates[name] = p; loaded += 1 end
    end
    if loaded > 0 then
        status.Text = "✅ " .. loaded .. "/3 sombreros listos"
        status.TextColor3 = Color3.fromRGB(120, 255, 150)
    else
        status.Text = "❌ No cargó ningún sombrero"
        status.TextColor3 = Color3.fromRGB(255, 110, 110)
    end
end)
