# Expedition Systems

## Mission Types

The main mission type is `LiberationMission`.

For liberation, the player is not choosing one route and ignoring the rest. The territory must be fully cleared. A liberation mission contains a set of required rooms or zones. The territory is liberated only when all required rooms are cleared in a single expedition.

Future mission types can behave differently:

- `InfiltrationMission`: stealth, theft, castle entry, assassination, branching routes;
- `HuntMission`: tracking a specific elite or monster;
- `DefenseMission`: defending liberated land or the base;
- `StoryMission`: special scripted events around traitors, rulers, or clan history.

Branching paths are appropriate for infiltration and special missions, but basic liberation means full territorial cleansing.

## Expedition Structure

Liberation missions are completed in one run, closer to a roguelite expedition.

The player chooses a territory, prepares equipment and abilities, enters the expedition, clears all required rooms, and returns with the result.

Initial expedition shape:

```text
Territory selected
-> Expedition setup
-> Room 1
-> Room 2
-> Room 3
-> Final room
-> Mission result
-> Base menu
```

Rooms are not necessarily literal indoor rooms. They can be combat spaces or local zones:

- field;
- forest edge;
- ruins;
- enemy nest;
- resource point;
- corrupted shrine;
- mine entrance;
- camp.

The first prototype should use a small required sequence, such as three rooms, while the architecture allows larger territory templates later.

## Procedural Level Generation

The first combat prototype no longer uses several connected rooms. It uses one large generated arena.

The early mental model is an open survival field:

- one large rectangular playable area;
- a border around the edges so the player cannot leave the level;
- placeholder trees placed by noise;
- open space near the player spawn;
- later biome dressing, enemies, resources, and objectives.

This better fits the early survival-action field direction than a corridor dungeon.

For liberation missions, a field or arena is cleared when all required enemies or objectives are completed.

Final rooms are not required to contain a major boss. A final room can contain:

- a stronger combat encounter;
- an elite enemy;
- a boss;
- a corruption source;
- a resource objective;
- a story event.

Specific room types and templates can still exist later for castles, infiltration, or special missions. The current main field architecture only needs to support generated arenas, obstacles, enemies, chests, and a clear condition.

## First Arena Noise Level Implementation

The first generated combat level is implemented in `game/scripts/rooms/test_level_generator.gd` and attached to `LevelRoot` in `game/scenes/expedition/TestExpedition.tscn`.

Current prototype behavior:

- generates one large rectangular arena;
- creates one large `ArenaFloor` with collision;
- creates four edge `Border` bodies with collision;
- uses `FastNoiseLite` Perlin noise to place placeholder trees;
- trees are tall rectangular `StaticBody3D` obstacles with collision;
- keeps a `spawn_safe_radius` around the center so the player starts in open space;
- keeps generation deterministic through `noise_seed` for easier debugging.

This generator is a prototype scaffold, not the final biome system. Later versions can add different obstacle types, biome-specific noise settings, clear paths, spawn points, chests, resources, enemy wave definitions, and visual dressing.

## Lighting And Shadows

`TestExpedition.tscn` uses a `DirectionalLight3D` with shadows enabled.

Current lighting rules:

- `DirectionalLight3D.shadow_enabled = true`;
- generated arena meshes explicitly use `GeometryInstance3D.SHADOW_CASTING_SETTING_ON`;
- the player placeholder mesh casts shadows;
- the environment has low ambient light so shadows remain visible without making the scene unreadable.

When adding new 3D placeholder objects, props, enemies, or VFX meshes, make sure their visible `MeshInstance3D` nodes can cast shadows unless there is a specific reason not to.

## Expedition State

`ExpeditionRoot` should own the temporary state of the current run:

- selected territory;
- selected loadout;
- room sequence;
- current room index;
- cleared rooms;
- temporary loot;
- mission result;
- hero run state.

Permanent campaign state should only be changed when the expedition ends and its result is applied.

## First Enemy Waves

The first arena combat loop uses `game/scripts/enemy/enemy_spawner.gd`.

Current behavior:

- wave 1 spawns immediately when `TestExpedition` starts;
- wave 2 spawns as reinforcements after wave 1 is cleared;
- victory is reported after wave 2 is cleared;
- enemies are oval placeholder bodies;
- melee enemies chase into contact range;
- ranged enemies try to stay near `5` meters and shoot cube projectiles;
- enemies have `30` HP and deal `5` damage.

Enemy movement is implemented in `game/scripts/enemy/enemy_controller.gd`. It uses direct pursuit plus a small raycast steering avoidance prototype so enemies can try to slide around generated obstacles. This is a prototype AI layer and can later be replaced by Godot `NavigationAgent3D` once runtime navigation for generated arenas is introduced.
