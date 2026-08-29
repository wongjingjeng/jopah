-- Minimal HUD: night counter + day/night label, and hunger/stamina bars.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Modules.GameConfig)

local player = Players.LocalPlayer
local gameState = ReplicatedStorage:WaitForChild("GameState")
local nightNumber = gameState:WaitForChild("NightNumber")
local isNight = gameState:WaitForChild("IsNight")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SurvivalHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local function createBar(name, color, yOffset, labelText)
	local container = Instance.new("Frame")
	container.Name = name .. "Container"
	container.Size = UDim2.new(0, 220, 0, 24)
	container.Position = UDim2.new(0, 20, 1, yOffset)
	container.AnchorPoint = Vector2.new(0, 1)
	container.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	container.BackgroundTransparency = 0.3
	container.BorderSizePixel = 0
	container.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = container

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = container

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 6)
	fillCorner.Parent = fill

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 1, 0)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.5
	label.Text = labelText
	label.Parent = container

	return fill
end

local hungerFill = createBar("Hunger", Color3.fromRGB(210, 160, 60), -80, "Hunger")
local staminaFill = createBar("Stamina", Color3.fromRGB(60, 180, 90), -50, "Stamina")

local nightLabel = Instance.new("TextLabel")
nightLabel.Name = "NightLabel"
nightLabel.Size = UDim2.new(0, 260, 0, 40)
nightLabel.Position = UDim2.new(0.5, 0, 0, 20)
nightLabel.AnchorPoint = Vector2.new(0.5, 0)
nightLabel.BackgroundTransparency = 1
nightLabel.Font = Enum.Font.GothamBold
nightLabel.TextSize = 26
nightLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
nightLabel.TextStrokeTransparency = 0.4
nightLabel.Parent = screenGui

local function updateNightLabel()
	local phase = isNight.Value and "Night" or "Day"
	nightLabel.Text = string.format("%s %d", phase, math.max(nightNumber.Value, 1))
	nightLabel.TextColor3 = isNight.Value and Color3.fromRGB(160, 170, 255) or Color3.fromRGB(255, 220, 150)
end

nightNumber.Changed:Connect(updateNightLabel)
isNight.Changed:Connect(updateNightLabel)
updateNightLabel()

local function bindStats()
	local stats = player:WaitForChild("SurvivalStats", 5)
	if not stats then
		return
	end

	local hunger = stats:WaitForChild("Hunger")
	local stamina = stats:WaitForChild("Stamina")

	local function updateHunger()
		hungerFill.Size = UDim2.new(hunger.Value / GameConfig.MAX_HUNGER, 0, 1, 0)
	end
	local function updateStamina()
		staminaFill.Size = UDim2.new(stamina.Value / GameConfig.MAX_STAMINA, 0, 1, 0)
	end

	hunger.Changed:Connect(updateHunger)
	stamina.Changed:Connect(updateStamina)
	updateHunger()
	updateStamina()
end

bindStats()
player.CharacterAdded:Connect(bindStats)
