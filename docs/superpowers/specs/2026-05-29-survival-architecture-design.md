# Survival Magic Action - Architecture Direction

Date: 2026-05-29
Project: Survails Godot project
Status: Initial agreed direction

## Core Direction

The game will be a 3D isometric survival-action game with a low-poly fantasy style.

The player controls a hero viewed from an angled top-down camera, similar in readability to Diablo-like isometric games, but the gameplay direction leans more toward active survival combat than classic click-to-move ARPG control.

The main fantasy is:

- simple sword combat;
- expressive magic effects;
- waves or groups of enemies;
- strong visual feedback from spells, impacts, sword waves, lights, particles, and sound;
- low-poly models supplied or created by the developer when possible.

## Lore Foundation

The player belongs to a nearly destroyed clan or state that was sealed away in another dimension roughly 40 years ago.

The best warriors eventually managed to break the seal and return the remnants of their people to the world. Only a few dozen survivors remain. The player character is an heir of this clan, a grandchild of one of the heroes connected to that liberation.

During the clan's imprisonment, the continent was conquered or corrupted by monsters and hostile forces whose main drive is to kill and devour. Some rulers of other states helped the enemy seal the clan away and became collaborators or traitors.

The player's long-term goal is to reclaim the continent piece by piece, restore the clan's power, punish traitors, rescue useful people, and turn the surviving settlement into the heart of a returning power.

## Campaign Fantasy

The player begins with a tiny foothold: a few hectares of land where the clan's building or settlement has returned from the sealed dimension.

The settlement contains the remaining survivors. From there, the heir declares an intent to reclaim territory. Early targets should be practical and survival-focused, such as farmland for food, then mines for ore, forests for wood, magical sites, and other strategic locations.

The campaign should feel like a desperate reconquest:

- reclaim land;
- secure resources;
- rescue or recruit specialists;
- weaken monsters and collaborators;
- restore clan authority;
- expand from a tiny foothold toward the whole continent.

## High-Level Game Structure

The game is split into two major layers:

```text
Campaign Layer
- base menu
- continent map
- territory status
- resources
- time in days
- expedition preparation
- clan recovery
- politics and factions later

Combat/Expedition Layer
- generated room sequence
- player combat
- enemies
- abilities
- room rewards
- mission success or failure
```

The separation is important. Campaign systems should not be hardcoded into combat scenes, and combat logic should not directly own world-map state. Results from combat should be reported back as mission outcomes.

## Godot Scene Structure

The project should use a small set of clear root scenes instead of one large scene that owns everything.

Initial scene flow:

```text
Boot.tscn
-> BaseMenu.tscn
   -> WorldMap.tscn
   -> LoadoutMenu.tscn
   -> ExpeditionRoot.tscn
      -> CombatRoom.tscn
      -> MissionResult.tscn
   -> BaseMenu.tscn
```

Scene responsibilities:

`Boot.tscn`

- first scene loaded by Godot;
- initializes global state;
- loads or creates campaign state;
- routes the player to `BaseMenu.tscn`.

`BaseMenu.tscn`

- main base interface;
- shows current day, resources, hero status, and important events;
- provides access to map, loadout, and expedition preparation;
- should stay UI-focused, not become a gameplay simulation scene.

`WorldMap.tscn`

- displays territory nodes;
- allows selecting available territories;
- reads campaign state to show occupied, available, liberated, or threatened nodes;
- does not own combat logic.

`LoadoutMenu.tscn`

- lets the player choose equipment, abilities, and consumables before a mission;
- can be simple at first;
- should output a loadout configuration used by the expedition.

`ExpeditionRoot.tscn`

- owns the current expedition session;
- receives selected territory and loadout;
- creates or loads the mission room sequence;
- tracks current room, cleared rooms, temporary loot, and mission result;
- transitions between combat rooms and the result screen.

`CombatRoom.tscn`

- contains a single generated or template-based 3D room;
- owns room-local enemies, props, exits, hazards, and combat events;
- reports success, failure, and rewards back to `ExpeditionRoot.tscn`;
- should not directly modify permanent campaign state.

`MissionResult.tscn`

- displays success, retreat, death, recovery time, loot, and territory changes;
- applies final expedition outcome through campaign-level systems;
- returns the player to `BaseMenu.tscn`.

This scene split keeps base, campaign map, expedition flow, and combat room logic isolated enough to replace or expand each part later.

## Base Direction

The base should start as a menu, not as a walkable 3D hub.

The base menu should eventually contain:

- current campaign day;
- settlement resources;
- hero status;
- clan status;
- world map access;
- equipment and loadout;
- expedition preparation;
- events and story messages;
- future building and specialist systems.

The first version can be simple:

```text
BaseMenu
-> WorldMapMenu
-> LoadoutMenu
-> StartExpedition
```

This keeps production focused on campaign structure and combat feel before building a full settlement scene.

## Continent Map Direction

The campaign map should use territory nodes.

Each node represents a territory that can be occupied, available, contested, liberated, or threatened. The player expands outward from the initial foothold by clearing available neighboring nodes.

Each territory node should eventually define:

- stable id;
- display name;
- biome;
- resource value;
- threat level;
- status;
- neighboring nodes;
- mission type;
- rewards;
- story flags if needed.

The main territory status flow:

```text
occupied -> available -> in expedition -> liberated
```

Later systems can add:

```text
liberated -> threatened -> occupied again
```

if enemy pressure becomes high enough.

## Mission Types

The main mission type is `LiberationMission`.

For liberation, the player is not choosing one route and ignoring the rest. The territory must be fully cleared. A liberation mission should contain a set of required rooms or zones. The territory is liberated only when all required rooms are cleared in a single expedition.

Future mission types can behave differently:

- `InfiltrationMission`: stealth, theft, castle entry, assassination, branching routes;
- `HuntMission`: tracking a specific elite or monster;
- `DefenseMission`: defending liberated land or the base;
- `StoryMission`: special scripted events around traitors, rulers, or clan history.

Branching paths are appropriate for infiltration and special missions, but basic liberation should mean full territorial cleansing.

## Expedition Structure

Liberation missions should be completed in one run, closer to a roguelite expedition.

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

## Death And Soul Recovery

The clan does not die from ordinary physical death while soul energy remains.

When the hero is killed, the body is destroyed, but the soul returns to the clan's core, ancestral building, or recovery shrine. The hero reforms over time, similar to a phoenix-like restoration. This makes death real but not final.

The reason the clan is nearly extinct is that its soul energy was exhausted during the long imprisonment and previous disasters. If soul energy fully runs out, true death becomes possible.

Gameplay consequences:

- mission fails;
- territory remains occupied;
- temporary expedition loot may be lost;
- hero recovery takes campaign days;
- stronger heroes may take longer to restore;
- while recovery happens, enemies can advance their plans.

Future support systems can reduce this risk:

- rescued mages;
- ritualists;
- clan buildings;
- recovery upgrades;
- artifacts;
- magical protection that shortens recovery or prevents territory loss.

## Campaign Time

Campaign time is measured in days.

The day counter gives a clear cost to expeditions, failure, and recovery.

Initial rules can be simple:

```text
on_mission_success:
  world_day += 1

on_hero_death:
  recovery_days = calculated value
  world_day += recovery_days
  enemy_pressure += recovery_days
```

Later, the day system can drive:

- enemy pressure;
- attacks on liberated land;
- resource production;
- recovery progress;
- timed story events;
- political opportunities;
- faction reactions.

## Settlement Resources

The settlement should have a small set of clear resources at first.

Core resources:

- `Food`: supports survivors and growth;
- `Ore`: supports weapons, armor, repairs, and crafting;
- `SoulEnergy`: supports recovery and clan survival;
- `People`: represents population, rescued survivors, and specialists.

Campaign and political resources:

- `Renown`: how widely known the clan and hero are;
- `Influence`: practical social or political leverage.

`Renown` is fame, fear, and public legend. `Influence` is the ability to pressure, persuade, negotiate, recruit, or unlock support.

The first implementation does not need deep use of all resources. The architecture should support them as a shared `ResourceWallet` or similar campaign data structure.

## Politics, Factions, And Authority

A deeper political layer should be planned for later.

The continent contains other clans, states, rulers, collaborators, neutral groups, and potential allies. Some helped seal the player's people away. Others may be afraid, opportunistic, guilty, or waiting to see whether the clan is truly returning.

Future political systems can track:

- faction relations;
- trust;
- respect;
- fear;
- suspicion;
- debt;
- authority;
- treaties or oaths;
- betrayal risk.

`Authority` should represent whether others recognize the player as a serious heir and leader, not just as a strong fighter.

The system can support situations where:

- a clan joins because it respects strength;
- mages help because trust is high;
- a ruler submits out of fear;
- neutral settlements offer people because renown is high;
- traitors scheme because the player's authority threatens them.

This layer should not be part of the first playable prototype, but the architecture should leave space for a future `FactionSystem`, `ReputationSystem`, and `InfluenceSystem`.

## Clan Power

`ClanPower` is a future numeric summary of a clan or faction's overall strength.

It is not just one resource. It is a rating that can be derived from multiple factors:

- population;
- military strength;
- magical strength;
- economy;
- territory control;
- political authority;
- alliances;
- prestige;
- heroes;
- mages;
- artifacts.

Possible future structure:

```text
ClanPower
- total_power
- military_power
- magic_power
- economic_power
- political_power
- territory_power
```

For early architecture, this can remain a simple value. Later, it can affect diplomacy, enemy pressure, faction respect, counterattack strength, and whether other clans see the player as a real power.

## Visual And Technical Style

The project should use true 3D rather than 2D isometric rendering.

Preferred visual approach:

- low-poly fantasy;
- readable silhouettes;
- simple character animations;
- strong VFX to make attacks feel powerful;
- stylized magic rather than realistic simulation;
- atmosphere from lighting, color, fog, particles, and sound.

Animation complexity should stay intentionally modest. The game should not depend on complex Blender animation work. Instead, Godot-side effects and procedural timing should carry much of the combat feel.

## Combat Direction

Combat is centered on magic and sword abilities.

Magic is the primary spectacle and should be treated as a first-class system. Sword attacks can be simple, but they should often trigger extra magical effects.

Example target ability:

`SwordWaveAbility`

When the player performs a sword swing, a magical wave spawns in front of the character, travels forward, damages enemies, optionally knocks them back, emits particles/light, and fades out.

This kind of ability lets a simple Blender animation feel much stronger in-game.

## Control Scheme

The initial control scheme is `WASD + mouse aim`.

Movement:

- `W`, `A`, `S`, `D` move the character on the ground plane;
- movement is independent from aim direction;
- the player should be able to move away while still aiming at enemies.

Aim:

- the mouse cursor defines the character's facing direction;
- the character should always rotate toward the mouse position projected onto the ground;
- combat abilities use this shared aim direction.

Mouse actions:

- mouse click will be used for attack, casting, or contextual action;
- the exact binding is intentionally deferred;
- architecture should treat mouse click as input intent, not as hardcoded sword-only behavior.

This control scheme supports active survival combat and makes magic, projectiles, sword waves, and area attacks easier to aim.

## Architecture Principle

The player character should not contain hardcoded logic for every spell or attack.

Instead, combat should be built around an ability system:

- the player requests an ability use;
- the ability checks cooldowns, cost, and targeting rules;
- the ability spawns projectiles, hitboxes, VFX, sounds, and gameplay effects;
- each ability can be tuned or replaced independently.

This should make it easy to add variations later, such as:

- fireball;
- ice cone;
- lightning strike;
- magic shield;
- dash;
- sword wave;
- aura;
- summon;
- area explosion.

## First Vertical Slice

The first playable milestone should prove the core feel, not the full game.

Target slice:

- base menu;
- small node-based world map;
- one available territory;
- one simple expedition setup screen;
- short three-room liberation mission;
- 3D isometric combat room;
- player movement;
- simple player placeholder model;
- one dummy enemy type;
- one basic sword attack;
- one sword wave magic effect;
- enemy damage handling;
- mission success/failure result;
- day counter;
- basic soul recovery result on death.

If this slice feels good, the project has a strong foundation.

## Proposed Core Folders

The project should eventually be organized with clear boundaries:

```text
res://scenes/
res://scenes/boot/
res://scenes/base/
res://scenes/campaign/
res://scenes/expedition/
res://scenes/player/
res://scenes/enemies/
res://scenes/abilities/
res://scenes/vfx/
res://scenes/levels/
res://scenes/rooms/
res://scripts/
res://scripts/core/
res://scripts/base/
res://scripts/campaign/
res://scripts/player/
res://scripts/enemies/
res://scripts/combat/
res://scripts/abilities/
res://scripts/vfx/
res://scripts/rooms/
res://scripts/resources/
res://resources/
res://resources/abilities/
res://resources/territories/
res://resources/rooms/
res://resources/factions/
res://resources/stats/
res://assets/
res://assets/models/
res://assets/materials/
res://assets/audio/
res://assets/textures/
```

This structure can be adjusted as the project grows, but the main rule is that gameplay systems, scenes, assets, and tunable resources should not be mixed together randomly.

## Initial Technical Choices

Recommended Godot direction:

- 3D project;
- `Boot.tscn` as the initial Godot scene;
- `CharacterBody3D` for the player;
- `Camera3D` with fixed isometric angle;
- `WASD + mouse aim` control;
- ground-plane mouse projection for facing and targeting;
- `Area3D` for hitboxes and damage zones;
- `Resource` files for ability definitions when useful;
- `Resource` files for territory, room, faction, and item definitions;
- separate scenes for abilities and VFX;
- separate campaign state from combat state;
- simple state handling for player actions;
- placeholder primitives before final art.

## Deferred Decisions

These are intentionally not locked yet:

- exact mouse click binding: attack, cast, interact, or context-sensitive action;
- enemy AI architecture;
- progression system details;
- inventory, equipment, and loot depth;
- save system;
- exact procedural room generation method;
- exact art theme inside fantasy survival.
- detailed political formulas;
- exact clan power formula;
- exact recovery time formula;

## Non-Goals For The Beginning

The project should not start by building:

- a full inventory system;
- complex RPG stats;
- many enemy types;
- advanced animation graphs;
- large open world levels;
- final-quality art pipeline;
- complex quest systems.
- full political simulation;
- deep faction diplomacy;
- complex clan power formulas;

Those can come later. The beginning should focus on feel: movement, camera, one enemy, one sword attack, one magical sword wave.

## Future Reminder

When continuing development, preserve this direction unless the developer explicitly changes it:

The game is a 3D isometric low-poly survival-action roguelite project focused on magic effects, simple sword combat, reclaiming territory, and rebuilding a nearly destroyed clan. The first goal is a clean architectural foundation and a small vertical slice with base menu, node map, short liberation expedition, soul recovery, and a sword wave ability.
