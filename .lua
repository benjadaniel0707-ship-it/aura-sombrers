-- AURA SOMBREROS (FE) - usa tus propios accesorios
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer
 
-- Ajustes
local enabled = false
local speed, radius, height = 2, 6, 0
local MIN_R, MAX_R = 2, 40
local items = {}   -- {handle, target, a0, a1, ap, ao, weld = {Part0,Part1,C0,C1,Parent,Name}}
local conn

-- ================= GUI =================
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

local FULL_H = 320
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
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local status = Instance.new("TextLabel", body)
status.Size = UDim2.new(1, -20, 0, 36)
status.Position = UDim2.fromOffset(10, 236)
status.BackgroundTransparency = 1
status.Text = "Listo. Pulsa AURA: ON"
status.TextColor3 = Color3.fromRGB(180, 180, 200)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left

-- ================= LÓGICA FE =================
local function release()
    -- Devuelve los accesorios al avatar
    if conn then conn:Disconnect() conn = nil end
    for _, it in ipairs(items) do
        pcall(function()
            if it.ap then it.ap:Destroy() end
            if it.ao then it.ao:Destroy() end
            if it.a0 then it.a0:Destroy() end
            if it.target then it.target:Destroy() end
            local h = it.handle
            if h and h.Parent and it.weld and it.weld.Part1 and it.weld.Part1.Parent then
                local w = Instance.new("Weld")
                w.Name = it.weld.Name
                w.Part0 = it.weld.Part0
                w.Part1 = it.weld.Part1
                w.C0 = it.weld.C0
                w.C1 = it.weld.C1
                w.Parent = h
            end
        end)
    end
    table.clear(items)
end

local function start()
    release()
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then status.Text = "❌ No hay personaje"; return false end

    pcall(function() sethiddenproperty(lp, "SimulationRadius", 1e9) end)
    pcall(function() lp.MaximumSimulationRadius = 1e9 end)

    for _, acc in ipairs(char:GetChildren()) do
        if acc:IsA("Accessory") then
            local handle = acc:FindFirstChild("Handle")
            if handle then
                local weld = handle:FindFirstChildWhichIsA("Weld") or handle:FindFirstChildWhichIsA("WeldConstraint")
                local info
                if weld and weld:IsA("Weld") then
                    info = {Name = weld.Name, Part0 = weld.Part0, Part1 =
