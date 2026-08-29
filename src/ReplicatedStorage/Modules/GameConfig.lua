-- Tunable constants for the core survival loop.
return {
	-- Day/Night cycle
	DAY_LENGTH_SECONDS = 300, -- 5 minutes of daylight
	NIGHT_LENGTH_SECONDS = 240, -- 4 minutes of night
	DAY_CLOCK_TIME = 8, -- 8 AM
	NIGHT_CLOCK_TIME = 21, -- 9 PM
	TOTAL_NIGHTS_TO_WIN = 99,

	-- Survival stats
	MAX_HUNGER = 100,
	MAX_STAMINA = 100,
	HUNGER_DRAIN_PER_SECOND = 100 / (60 * 8), -- fully drains over ~8 minutes
	STARVING_HEALTH_DRAIN_PER_SECOND = 2,
	STAMINA_DRAIN_PER_SECOND = 20, -- while sprinting
	STAMINA_REGEN_PER_SECOND = 12, -- while not sprinting
	MIN_STAMINA_TO_SPRINT = 5,
	WALK_SPEED = 16,
	SPRINT_SPEED = 24,

	-- Monsters (placeholder rig; swap in real models/animations later)
	MIN_MONSTERS_PER_NIGHT = 1,
	MAX_MONSTERS_EXTRA_PER_NIGHT = 6,
	MONSTER_NIGHT_SCALING = 10, -- +1 monster every N nights, up to the cap above
	MONSTER_SPAWN_MIN_DISTANCE = 60,
	MONSTER_SPAWN_MAX_DISTANCE = 120,
	MONSTER_WALK_SPEED = 14,
	MONSTER_AGGRO_RANGE = 45,
	MONSTER_ATTACK_RANGE = 6,
	MONSTER_ATTACK_DAMAGE = 15,
	MONSTER_ATTACK_COOLDOWN = 1.5,
	MONSTER_HEALTH = 100,
}
