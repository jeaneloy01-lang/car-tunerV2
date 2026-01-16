-- 🚗 CAR TUNER V2 – GUI + FREIO POR BOTÃO (MECÂNICA BRASILEIRA)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- =========================
-- 🎛️ GUI CAR TUNER
-- =========================
local gui = Instance.new("ScreenGui", player.PlayerGui)
gui.Name = "CarTunerGUI"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 250, 0, 200)
frame.Position = UDim2.new(0.3, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "Car Tuner 🚗"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(50,50,50)

local accelBox = Instance.new("TextBox", frame)
accelBox.Size = UDim2.new(0.8, 0, 0, 30)
accelBox.Position = UDim2.new(0.1, 0, 0, 45)
accelBox.PlaceholderText = "Aceleração (ex: 8000)"
accelBox.BackgroundColor3 = Color3.fromRGB(45,45,45)
accelBox.TextColor3 = Color3.new(1,1,1)

local brakeBox = Instance.new("TextBox", frame)
brakeBox.Size = UDim2.new(0.8, 0, 0, 30)
brakeBox.Position = UDim2.new(0.1, 0, 0, 85)
brakeBox.PlaceholderText = "Força do Freio"
brakeBox.BackgroundColor3 = Color3.fromRGB(45,45,45)
brakeBox.TextColor3 = Color3.new(1,1,1)

local applyBtn = Instance.new("TextButton", frame)
applyBtn.Size = UDim2.new(0.6, 0, 0, 30)
applyBtn.Position = UDim2.new(0.2, 0, 0, 130)
applyBtn.Text = "Aplicar"
applyBtn.BackgroundColor3 = Color3.fromRGB(70,70,70)
applyBtn.TextColor3 = Color3.new(1,1,1)

local targetAccel = 8000
local targetBrake = 30000

applyBtn.MouseButton1Click:Connect(function()
	targetAccel = tonumber(accelBox.Text) or targetAccel
	targetBrake = tonumber(brakeBox.Text) or targetBrake
end)

-- =========================
-- 🔍 PEGA O VEHICLE SEAT
-- =========================
local function getSeat()
	if not player.Character then return nil end
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("VehicleSeat")
		and v.Occupant
		and v.Occupant.Parent == player.Character then
			return v
		end
	end
	return nil
end

-- =========================
-- 🚀 ACELERAÇÃO
-- =========================
RunService.RenderStepped:Connect(function()
	local seat = getSeat()
	if not seat then return end

	for _, v in pairs(seat.Parent:GetDescendants()) do
		if v:IsA("NumberValue")
		and (v.Name:lower():find("power") or v.Name:lower():find("torque")) then
			v.Value = targetAccel
		end
	end
end)

-- =========================
-- 🛑 FREIO PELO BOTÃO DO JOGO
-- =========================
task.wait(1)

local brakeButton
for _, v in pairs(player.PlayerGui:GetDescendants()) do
	if v:IsA("TextButton") and v.Name == "Brake" then
		brakeButton = v
		break
	end
end

local braking = false

local function applyBrake(state)
	local seat = getSeat()
	if not seat then return end

	if state then
		seat.Throttle = 0
		seat.BrakeTorque = targetBrake
	else
		seat.BrakeTorque = 0
	end
end

if brakeButton then
	brakeButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			braking = true
			applyBrake(true)
		end
	end)

	brakeButton.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			braking = false
			applyBrake(false)
		end
	end)
end

-- =========================
-- 🧯 FAILSAFE (NUNCA TRAVA)
-- =========================
RunService.Heartbeat:Connect(function()
	if not braking then
		local seat = getSeat()
		if seat then
			seat.BrakeTorque = 0
		end
	end
end)
