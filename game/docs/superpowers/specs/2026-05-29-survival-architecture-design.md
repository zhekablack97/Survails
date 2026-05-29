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

- 3D test arena;
- isometric camera;
- player movement;
- simple player placeholder model;
- one dummy enemy;
- one basic sword attack;
- one sword wave magic effect;
- enemy damage handling;
- cooldown or attack timing;
- basic UI feedback if needed.

If this slice feels good, the project has a strong foundation.

## Proposed Core Folders

The project should eventually be organized with clear boundaries:

```text
res://scenes/
res://scenes/player/
res://scenes/enemies/
res://scenes/abilities/
res://scenes/vfx/
res://scenes/levels/
res://scripts/
res://scripts/core/
res://scripts/player/
res://scripts/enemies/
res://scripts/combat/
res://scripts/abilities/
res://scripts/vfx/
res://resources/
res://resources/abilities/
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
- `CharacterBody3D` for the player;
- `Camera3D` with fixed isometric angle;
- `Area3D` for hitboxes and damage zones;
- `Resource` files for ability definitions when useful;
- separate scenes for abilities and VFX;
- simple state handling for player actions;
- placeholder primitives before final art.

## Deferred Decisions

These are intentionally not locked yet:

- exact control scheme: likely `WASD + mouse aim`, but still to confirm;
- enemy AI architecture;
- progression system;
- inventory or loot depth;
- save system;
- level generation versus handcrafted arenas;
- exact art theme inside fantasy survival.

## Non-Goals For The Beginning

The project should not start by building:

- a full inventory system;
- complex RPG stats;
- many enemy types;
- advanced animation graphs;
- large open world levels;
- final-quality art pipeline;
- complex quest systems.

Those can come later. The beginning should focus on feel: movement, camera, one enemy, one sword attack, one magical sword wave.

## Future Reminder

When continuing development, preserve this direction unless the developer explicitly changes it:

The game is a 3D isometric low-poly survival-action project focused on magic effects and simple sword combat. The first goal is a clean architectural foundation and a small vertical slice with a sword wave ability.
