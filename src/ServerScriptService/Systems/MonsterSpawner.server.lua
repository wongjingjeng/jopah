-- Spawns simple placeholder monsters near a random player each night, has
-- them chase/attack the nearest player, and clears them out at dawn.
-- Swap createMonster()'s placeholder rig for a real model/animation later.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage.Modules.GameConfig)

local gameState = ReplicatedStorage:WaitForChild("GameState")
local isNight = gameState:WaitForChild("IsNight")
local nightNumber = gameState:WaitForChild("NightNumber")

local monstersFolder = Workspace:FindFirstChild("Monsters")
if not monstersFolder then
	monstersFolder = Instance.new("Folder")
	monstersFolder.Name = "Monsters"
	monstersFolder.Parent = Workspace
end

local function randomPointAroundPlayer(rootPart)
	local angle = math.random() * math.pi * 2
	local distance = math.random(GameConfig.MONSTER_SPAWN_MIN_DISTANCE, GameConfig.MONSTER_SPAWN_MAX_DISTANCE)
	local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
	return rootPart.Position + offset
end

local function createMonster()
	local model = Instance.new("Model")
	model.Name = "Monster"

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Transparency = 1
	root.CanCollide = false
	root.Parent = model

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(3, 5, 2)
	body.Color = Color3.fromRGB(35, 22, 22)
	body.Material = Enum.Material.Slate
	body.CFrame = root.CFrame * CFrame.new(0, body.Size.Y / 2, 0)
	body.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = body
	weld.Parent = root

	local humanoid = Instance.new("Humanoid")
	humanoid.WalkSpeed = GameConfig.MONSTER_WALK_SPEED
	humanoid.MaxHealth = GameConfig.MONSTER_HEALTH
	humanoid.Health = GameConfig.MONSTER_HEALTH
	humanoid.Parent = model

	model.PrimaryPart = root
	CollectionService:AddTag(model, "Monster")

	return model, root, humanoid
end

local function findNearestTarget(fromPosition)
	local nearest, nearestDistance = nil, GameConfig.MONSTER_AGGRO_RANGE
	for _, plr in Players:GetPlayers() do
		local character = plr.Character
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if hrp and humanoid and humanoid.Health > 0 then
			local distance = (hrp.Position - fromPosition).Magnitude
			if distance < nearestDistance then
				nearest, nearestDistance = hrp, distance
			end
		end
	end
	return nearest
end

local function runMonsterAI(model, root, humanoid)
	local lastAttack = 0
	while model.Parent and humanoid.Health > 0 do
		if not isNight.Value then
			break
		end

		local targetRoot = findNearestTarget(root.Position)
		if targetRoot then
			humanoid:MoveTo(targetRoot.Position)
			local distance = (targetRoot.Position - root.Position).Magnitude
			if distance <= GameConfig.MONSTER_ATTACK_RANGE and os.clock() - lastAttack >= GameConfig.MONSTER_ATTACK_COOLDOWN then
				lastAttack = os.clock()
				local targetHumanoid = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
				if targetHumanoid then
					targetHumanoid:TakeDamage(GameConfig.MONSTER_ATTACK_DAMAGE)
				end
			end
		else
			humanoid:MoveTo(root.Position + Vector3.new(math.random(-15, 15), 0, math.random(-15, 15)))
		end

		task.wait(0.5)
	end
	model:Destroy()
end

local function spawnMonster()
	local players = Players:GetPlayers()
	if #players == 0 then
		return
	end

	local anchorPlayer = players[math.random(1, #players)]
	local hrp = anchorPlayer.Character and anchorPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end

	local model, root, humanoid = createMonster()
	model.Parent = monstersFolder
	root.CFrame = CFrame.new(randomPointAroundPlayer(hrp) + Vector3.new(0, 5, 0))

	task.spawn(runMonsterAI, model, root, humanoid)
end

local function monsterCountForNight(night)
	local extra = math.min(
		math.floor(night / GameConfig.MONSTER_NIGHT_SCALING),
		GameConfig.MAX_MONSTERS_EXTRA_PER_NIGHT
	)
	return GameConfig.MIN_MONSTERS_PER_NIGHT + extra
end

local function clearMonsters()
	for _, monster in monstersFolder:GetChildren() do
		monster:Destroy()
	end
end

local function onNightStarted()
	local count = monsterCountForNight(nightNumber.Value)
	for i = 1, count do
		task.delay((i - 1) * math.random(3, 8), spawnMonster)
	end
end

isNight.Changed:Connect(function()
	if isNight.Value then
		onNightStarted()
	else
		clearMonsters()
	end
end)

if isNight.Value then
	onNightStarted()
end
