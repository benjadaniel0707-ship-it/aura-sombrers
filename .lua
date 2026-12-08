--[[
	TOUCH FLING · v2 (LocalScript / ejecutor)

	Mejoras sobre el original:
	- API moderna: AssemblyLinearVelocity, Activated, Stepped/PreSimulation
	- Toggle con botón o tecla F (configurable)
	- Arrastrable con mouse y touch
	- Se recupera solo después de respawn
	- Sin busy-wait, sin conexiones colgadas
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CONFIG = {
	Keybind         = Enum.KeyCode.F, -- tecla para activar/desactivar
	FlingPower      = 10000,          -- multiplicador horizontal
	VerticalKick    = 10000,          -- empuje vertical del primer frame
	VerticalJitter  = 0.1,            -- oscilación vertical por frame
}

local LocalPlayer = Players.LocalPlayer

-- Marcador original en ReplicatedStorage (se conserva el truco)
if not ReplicatedStorage:FindFirstChild("juisdfj0i32i0eidsuf0iok") then
	local detection = Instance.new("Decal")
	detection.Name = "juisdfj0i32i0eidsuf0iok"
	detection.Parent = ReplicatedStorage
end

--===================== UI =====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TouchFlingGui"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 100
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Name = "Main"
Frame.AnchorPoint = Vector2.new(0.5, 0.5)
Frame.Position = UDim2.new(0.5, 0, 0.35, 0)
Frame.Size = UDim2.new(0, 165, 0, 118)
Frame.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Parent = ScreenGui

local FrameCorner = Instance.new("UICorner")
FrameCorner.CornerRadius = UDim.new(0, 10)
FrameCorner.Parent = Frame

local FrameStroke = Instance.new("UIStroke")
FrameStroke.Color = Color3.fromRGB(70, 70, 75)
FrameStroke.Thickness = 1.5
FrameStroke.Parent = Frame

local TitleBar = Instance.new("TextLabel")
TitleBar.Name = "TitleBar"
TitleBar.BackgroundTransparency = 1
TitleBar.Position = UDim2.new(0, 10, 0, 0)
TitleBar.Size = UDim2.new(1, -40, 0, 30)
TitleBar.Font = Enum.Font.SourceSansSemibold
TitleBar.Text = "Touch Fling"
TitleBar.TextColor3 = Color3.fromRGB(235, 235, 235)
TitleBar.TextSize = 18
TitleBar.TextXAlignment = Enum.TextXAlignment.Left
TitleBar.Parent = Frame

local Dot = Instance.new("Frame")
Dot.Name = "Dot"
Dot.AnchorPoint = Vector2.new(0.5, 0.5)
Dot.Position = UDim2.new(0, 148, 0, 15)
Dot.Size = UDim2.new(0, 8, 0, 8)
Dot.BackgroundColor3 = Color3.fromRGB(120, 120, 125)
Dot.BorderSizePixel = 0
Dot.Parent = Frame

local DotCorner = Instance.new("UICorner")
DotCorner.CornerRadius = UDim.new(1, 0)
DotCorner.Parent = Dot

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "Close"
CloseBtn.AnchorPoint = Vector2.new(1, 0)
CloseBtn.Position = UDim2.new(1, -6, 0, 4)
CloseBtn.Size = UDim2.new(0, 20, 0, 20)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(180, 180, 185)
CloseBtn.TextSize = 20
CloseBtn.Parent = Frame

local Button = Instance.new("TextButton")
Button.Name = "Toggle"
Button.AnchorPoint = Vector2.new(0.5, 0)
Button.Position = UDim2.new(0.5, 0, 0, 36)
Button.Size = UDim2.new(1, -24, 0, 44)
Button.BackgroundColor3 = Color3.fromRGB(35, 35, 38)
Button.BorderSizePixel = 0
Button.AutoButtonColor = false
Button.Font = Enum.Font.SourceSansBold
Button.Text = "OFF"
Button.TextColor3 = Color3.fromRGB(240, 240, 240)
Button.TextSize = 26
Button.Parent = Frame

local ButtonCorner = Instance.new("UICorner")
ButtonCorner.CornerRadius = UDim.new(0, 8)
ButtonCorner.Parent = Button

local ButtonStroke = Instance.new("UIStroke")
ButtonStroke.Color = Color3.fromRGB(80, 80, 85)
ButtonStroke.Thickness = 1
ButtonStroke.Parent = Button

local Hint = Instance.new("TextLabel")
Hint.BackgroundTransparency = 1
Hint.AnchorPoint = Vector2.new(0.5, 0)
Hint.Position = UDim2.new(0.5, 0, 1, -22)
Hint.Size = UDim2.new(1, -20, 0, 18)
Hint.Font = Enum.Font.SourceSans
Hint.Text = "Tecla " .. CONFIG.Keybind.Name
Hint.TextColor3 = Color3.fromRGB(130, 130, 135)
Hint.TextSize = 12
Hint.Parent = Frame

-- Arrastre (mouse + touch), desde la barra de título
local dragging = false
local dragStart, startPos

local function beginDrag(input)
	dragging = true
	dragStart = input.Position
	startPos = Frame.Position
end

TitleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		beginDrag(input)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement
		and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local delta = input.Position - dragStart
	Frame.Position = UDim2.new(
		startPos.X.Scale, startPos.X.Offset + delta.X,
		startPos.Y.Scale, startPos.Y.Offset + delta.Y
	)
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

--===================== Lógica =====================
local enabled = false
local running = false

local function getHRP()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function flingLoop()
	if running then return end
	running = true

	local jitter = CONFIG.VerticalJitter

	while enabled do
		local hrp = getHRP()

		if hrp then
			local vel = hrp.AssemblyLinearVelocity
			hrp.AssemblyLinearVelocity = vel * CONFIG.FlingPower + Vector3.new(0, CONFIG.VerticalKick, 0)
			RunService.RenderStepped:Wait()

			hrp = getHRP()
			if hrp then
				hrp.AssemblyLinearVelocity = vel
				RunService.Stepped:Wait()

				hrp = getHRP()
				if hrp then
					hrp.AssemblyLinearVelocity = vel + Vector3.new(0, jitter, 0)
					jitter = -jitter
				end
			end
		else
			RunService.Heartbeat:Wait()
		end
	end

	running = false
end

local function setState(on)
	enabled = on
	Button.Text = on and "ON" or "OFF"
	Button.BackgroundColor3 = on and Color3.fromRGB(28, 110, 60) or Color3.fromRGB(35, 35, 38)
	ButtonStroke.Color = on and Color3.fromRGB(60, 200, 110) or Color3.fromRGB(80, 80, 85)
	Dot.BackgroundColor3 = on and Color3.fromRGB(70, 220, 120) or Color3.fromRGB(120, 120, 125)

	if on then
		task.spawn(flingLoop)
	end
end

Button.Activated:Connect(function()
	setState(not enabled)
end)

CloseBtn.Activated:Connect(function()
	enabled = false
	ScreenGui:Destroy()
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == CONFIG.Keybind then
		setState(not enabled)
	end
end)

-- Reenganche tras respawn
LocalPlayer.CharacterAdded:Connect(function()
	if not enabled then return end
	enabled = false
	task.wait(0.6)
	setState(true)
end)

setState(false)
