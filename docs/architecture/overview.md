# Architecture Overview

## Core Direction

Survails is a 3D isometric survival-action roguelite with a low-poly fantasy style.

The player controls a hero viewed from an angled top-down camera, similar in readability to Diablo-like isometric games, but the gameplay direction leans more toward active survival combat than classic click-to-move ARPG control.

The main fantasy is:

- simple sword combat;
- expressive magic effects;
- waves or groups of enemies;
- strong visual feedback from spells, impacts, sword waves, lights, particles, and sound;
- low-poly models supplied or created by the developer when possible.

## Visual And Technical Style

The project uses true 3D rather than 2D isometric rendering.

Preferred visual approach:

- low-poly fantasy;
- readable silhouettes;
- simple character animations;
- strong VFX to make attacks feel powerful;
- stylized magic rather than realistic simulation;
- atmosphere from lighting, color, fog, particles, and sound.

Animation complexity should stay intentionally modest. The game should not depend on complex Blender animation work. Instead, Godot-side effects and procedural timing should carry much of the combat feel.

## Main Layers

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

## Proposed Core Folders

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

This structure can be adjusted as the project grows, but gameplay systems, scenes, assets, and tunable resources should not be mixed together randomly.

## Current Deferred Decisions

- exact mouse click binding: attack, cast, interact, or context-sensitive action;
- enemy AI architecture;
- progression system details;
- inventory, equipment, and loot depth;
- save system;
- exact procedural room generation method;
- exact art theme inside fantasy survival;
- detailed political formulas;
- exact clan power formula;
- exact recovery time formula.
