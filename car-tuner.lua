local player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local gui = Instance.new("ScreenGui", player.PlayerGui)

-- Frame principal
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 250, 0, 200)
frame.Position = UDim2.new(0.3, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.Active = true
frame.Draggable = true

-- Título
local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "Car Tuner 🚗"
title.TextColor3 = Color3.new(1, 1, 1)
title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)

-- Caixa Aceleração
local accelBox = Instance.new("TextBox", frame)
accelBox.Size = UDim2.new(0.8, 0, 0, 30)
accelBox.Position = UDim2.new(0.1, 0, 0, 45)
accelBox.PlaceholderText = "Aceleração (ex: 8000)"
accelBox.BackgroundColor3 = Color3.fromRGB(45,45,45)
accelBox.TextColor3 = Color3.new(1,1,1)

-- Caixa Freio
local brakeBox = Instance.new("TextBox", frame)
brakeBox.Size = UDim2.new(0.8, 0, 0, 30)
brakeBox.Position = UDim2.new(0.1, 0, 0, 85)
brakeBox.PlaceholderText = "Força do Freio (ex: 30000)"
brakeBox.BackgroundColor3 = Color3.fromRGB(45,45,45)
brakeBox.TextColor3 = Color3.new(1,1,1)

-- Botão aplicar
local applyBtn = Instance.new("TextButton", frame)
applyBtn.Size = UDim2.new(0.6, 0, 0, 30)
applyBtn.Position = UDim2.new(0.2, 0, 0, 130)
applyBtn.Text = "Aplicar"
applyBtn.BackgroundColor3 = Color3.fromRGB(70,70,70)
applyBtn.TextColor3 = Color3.new(1,1,1)

-- Valores
local targetAccel = 8000
local targetBrake = 30000

applyBtn.MouseButton1Click:Connect(function()
	targetAccel = tonumber(accelBox.Text) or targetAccel
	targetBrake = tonumber(brakeBox.Text) or targetBrake
end)

-- Pega carro
local function getCar()
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or not hum.SeatPart then return end
	return hum.SeatPart.Parent, hum.SeatPart
end

-- Acha config do chassi (SÓ pro freio)
local function getConfig(car)
	for _,v in pairs(car:GetDescendants()) do
		if v:IsA("ModuleScript") then
			local ok, cfg = pcall(require, v)
			if ok and type(cfg) == "table" and cfg.BrakeForce then
				return cfg
			end
		end
	end
end

-- LOOP PRINCIPAL
RunService.RenderStepped:Connect(function()
	local car, seat = getCar()
	if not car then return end

	------------------------------------------------
	-- 🚀 ACELERAÇÃO (JEITO ANTIGO – FUNCIONA)
	------------------------------------------------
	for _,v in pairs(car:GetDescendants()) do
		if v:IsA("NumberValue")
		and (v.Name:lower():find("power") or v.Name:lower():find("torque")) then
			v.Value = targetAccel
		end
	end

	------------------------------------------------
	-- 🛑 FREIO (JEITO NOVO – CHASSI)
	------------------------------------------------
	local config = getConfig(car)
	if config then
		config.BrakeForce = targetBrake
		config.PBrakeForce = targetBrake * 2
		config.EBrakeForce = targetBrake * 0.8

		if config.BrakeBias then
			config.BrakeBias = 0.65
		end

		if config.ABSEnabled ~= nil then
			config.ABSEnabled = false
		end
	end

	------------------------------------------------
	-- 🛞 ADERÊNCIA
	------------------------------------------------
	for _,wheel in pairs(car:GetDescendants()) do
		if wheel:IsA("BasePart") and wheel.Name:lower():find("wheel") then
			wheel.CustomPhysicalProperties =
				PhysicalProperties.new(80, 8, 0)
		end
	end
end)
