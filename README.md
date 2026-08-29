# 99 Nights in the Forest (fan-made scaffold)

A Roblox/Luau project scaffold inspired by *99 Nights in the Forest*,
built to sync into Roblox Studio with [Rojo](https://rojo.space/).

## What's implemented

This first pass covers the **core survival loop**:

- **Day/Night cycle** (`DayNightCycle.server.lua`) — smoothly animates
  `Lighting.ClockTime` between day and night, and tracks the current night
  number (up to 99) plus `IsNight` in `ReplicatedStorage.GameState`.
- **Hunger/Stamina** (`SurvivalStats.server.lua`) — each player gets a
  `SurvivalStats` folder with `Hunger`/`Stamina` values. Hunger drains
  constantly and damages the player at zero; stamina drains while sprinting
  (Left Shift) and regenerates otherwise.
- **Night monsters** (`MonsterSpawner.server.lua`) — spawns a scaling number
  of placeholder monsters near players once night falls. Monsters chase the
  nearest player in range and attack on contact; they're cleared out at dawn.
- **HUD** (`SurvivalHUD.client.lua`) — shows the current night/day and
  hunger/stamina bars.
- **Sprint input** (`SprintController.client.lua`) — sends sprint
  start/stop requests to the server over a `RemoteEvent`.

## Project layout

```
default.project.json          Rojo project definition
src/
  ReplicatedStorage/Modules/  Shared config + remote event helper
  ServerScriptService/Systems/  Day/night, survival stats, monster spawner
  StarterPlayer/StarterPlayerScripts/  HUD + sprint input
```

## Building with Rojo

1. Install [Rojo](https://rojo.space/docs/v7/getting-started/installation/)
   (Studio plugin + CLI, or the VS Code extension).
2. From the repo root: `rojo serve` and connect from the Rojo Studio plugin,
   or `rojo build -o game.rbxlx` to produce a place file.
3. Play-test in Studio — hold **Left Shift** to sprint, watch hunger drain,
   and survive once night falls.

## What's not built yet

The monster is a placeholder block rig (swap in a real rigged model +
animations). Not yet implemented: crafting, resource gathering, building/
shelter placement, an inventory UI, and multiplayer-specific balancing.
These are natural next systems to layer on top of this loop.
