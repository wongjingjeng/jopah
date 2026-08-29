-- Per-player Hunger/Stamina stats: hunger drains over time and damages the
-- player when empty; stamina drains while sprinting (client-requested) and
-- regenerates otherwise.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfig = require(ReplicatedStorage.Modules.GameConfig)
local Remotes = require(ReplicatedStorage.Modules.Remotes)

local sprintRequest = Remotes.get("SprintRequest")
local sprintingPlayers = {}

local function setupPlayer(player)
	local stats = Instance.new("Folder")
	stats.Name = "SurvivalStats"
	stats.Parent = player

	local hunger = Instance.new("NumberValue")
	hunger.Name = "Hunger"
	hunger.Value = GameConfig.MAX_HUNGER
	hunger.Parent = stats

	local stamina = Instance.new("NumberValue")
	stamina.Name = "Stamina"
	stamina.Value = GameConfig.MAX_STAMINA
	stamina.Parent = stats

	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.WalkSpeed = GameConfig.WALK_SPEED
		hunger.Value = GameConfig.MAX_HUNGER
		stamina.Value = GameConfig.MAX_STAMINA
		sprintingPlayers[player] = nil
	end)
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in Players:GetPlayers() do
	setupPlayer(player)
end

Players.PlayerRemoving:Connect(function(player)
	sprintingPlayers[player] = nil
end)

sprintRequest.OnServerEvent:Connect(function(player, wantsToSprint)
	sprintingPlayers[player] = wantsToSprint and true or nil
end)

RunService.Heartbeat:Connect(function(dt)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local stats = player:FindFirstChild("SurvivalStats")
		if not (character and stats) then
			continue
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			continue
		end

		local hunger = stats.Hunger
		local stamina = stats.Stamina

		hunger.Value = math.clamp(hunger.Value - GameConfig.HUNGER_DRAIN_PER_SECOND * dt, 0, GameConfig.MAX_HUNGER)
		if hunger.Value <= 0 then
			humanoid.Health = math.max(humanoid.Health - GameConfig.STARVING_HEALTH_DRAIN_PER_SECOND * dt, 0)
		end

		local isMoving = humanoid.MoveDirection.Magnitude > 0
		local wantsSprint = sprintingPlayers[player] == true

		if wantsSprint and isMoving and stamina.Value > GameConfig.MIN_STAMINA_TO_SPRINT then
			stamina.Value = math.clamp(stamina.Value - GameConfig.STAMINA_DRAIN_PER_SECOND * dt, 0, GameConfig.MAX_STAMINA)
			humanoid.WalkSpeed = GameConfig.SPRINT_SPEED
		else
			stamina.Value = math.clamp(stamina.Value + GameConfig.STAMINA_REGEN_PER_SECOND * dt, 0, GameConfig.MAX_STAMINA)
			humanoid.WalkSpeed = GameConfig.WALK_SPEED
		end
	end
end)
