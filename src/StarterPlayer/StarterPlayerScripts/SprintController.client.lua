-- Hold Left Shift (or the left thumbstick click on gamepad) to request a
-- sprint; the server validates stamina and applies the speed boost.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Remotes = require(ReplicatedStorage.Modules.Remotes)
local sprintRequest = Remotes.wait("SprintRequest")

local SPRINT_KEYS = {
	[Enum.KeyCode.LeftShift] = true,
	[Enum.KeyCode.ButtonL3] = true,
}

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or not SPRINT_KEYS[input.KeyCode] then
		return
	end
	sprintRequest:FireServer(true)
end)

UserInputService.InputEnded:Connect(function(input)
	if not SPRINT_KEYS[input.KeyCode] then
		return
	end
	sprintRequest:FireServer(false)
end)
