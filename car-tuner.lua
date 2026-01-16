-- 🚗 CAR TUNER V2 – OTIMIZADO (SEM LAG)
-- Mecânica Brasileira 🇧🇷

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

------------------------------------------------
-- 🔍 VEHICLE SEAT
------------------------------------------------
local currentSeat

local function updateSeat()
	currentSeat = nil
	if not player.Character then return end

	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("VehicleSeat")
		and v.Occupant
		and v.Occupant.Parent == player.Character then
			currentSeat = v
			break
		end
	end
end

player.CharacterAdded:Connect(function()
	task.wait(1)
	updateSeat()
end)

RunService.Stepped:Connect(updateSeat)

------------------------------------------------
-- 🛑 FREIO (BOTÃO BRAKE)
------------------------------------------------
local BRAKE_FORCE = 1e6
local braking = false

local function applyBrake(state)
	if not currentSeat then return end

	if state then
		currentSeat.Throttle = 0
		currentSeat.BrakeTorque = BRAKE_FORCE
	else
		currentSeat.BrakeTorque = 0
	end
end

------------------------------------------------
-- 🎮 PEGA BOTÃO BRAKE (UMA VEZ)
------------------------------------------------
task.wait(2)

local brakeButton
for _, v in ipairs(player.PlayerGui:GetDescendants()) do
	if v:IsA("TextButton") and v.Name == "Brake" then
		brakeButton = v
		break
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

------------------------------------------------
-- 🛡️ SEGURANÇA (ANTI FREIO PRESO)
------------------------------------------------
RunService.Heartbeat:Connect(function()
	if not braking and currentSeat then
		currentSeat.BrakeTorque = 0
	end
end)
