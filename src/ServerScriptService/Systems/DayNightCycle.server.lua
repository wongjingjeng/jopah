-- Drives Lighting.ClockTime through day/night phases and tracks the current
-- night number (toward the 99-night goal) in ReplicatedStorage.GameState.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfig = require(ReplicatedStorage.Modules.GameConfig)

local gameState = ReplicatedStorage:FindFirstChild("GameState")
if not gameState then
	gameState = Instance.new("Folder")
	gameState.Name = "GameState"
	gameState.Parent = ReplicatedStorage
end

local nightNumber = Instance.new("IntValue")
nightNumber.Name = "NightNumber"
nightNumber.Value = 0
nightNumber.Parent = gameState

local isNight = Instance.new("BoolValue")
isNight.Name = "IsNight"
isNight.Value = false
isNight.Parent = gameState

local phaseTimeLeft = Instance.new("NumberValue")
phaseTimeLeft.Name = "PhaseTimeLeft"
phaseTimeLeft.Value = GameConfig.DAY_LENGTH_SECONDS
phaseTimeLeft.Parent = gameState

Lighting.ClockTime = GameConfig.DAY_CLOCK_TIME

local function runPhase(startClock, endClock, duration, night)
	isNight.Value = night
	phaseTimeLeft.Value = duration

	local elapsed = 0
	while elapsed < duration do
		local dt = RunService.Heartbeat:Wait()
		elapsed += dt
		phaseTimeLeft.Value = math.max(duration - elapsed, 0)

		local alpha = math.clamp(elapsed / duration, 0, 1)
		local clockTime
		if endClock < startClock then
			-- Phase wraps past midnight (e.g. 21:00 -> 08:00).
			clockTime = (startClock + (endClock + 24 - startClock) * alpha) % 24
		else
			clockTime = startClock + (endClock - startClock) * alpha
		end
		Lighting.ClockTime = clockTime
	end

	Lighting.ClockTime = endClock
end

while true do
	runPhase(GameConfig.DAY_CLOCK_TIME, GameConfig.NIGHT_CLOCK_TIME, GameConfig.DAY_LENGTH_SECONDS, false)

	nightNumber.Value = math.min(nightNumber.Value + 1, GameConfig.TOTAL_NIGHTS_TO_WIN)

	runPhase(GameConfig.NIGHT_CLOCK_TIME, GameConfig.DAY_CLOCK_TIME, GameConfig.NIGHT_LENGTH_SECONDS, true)
end
