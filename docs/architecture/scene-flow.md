# Godot Scene Flow

The project should use a small set of clear root scenes instead of one large scene that owns everything.

## Initial Scene Flow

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

## Scene Responsibilities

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
- outputs a loadout configuration used by the expedition.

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

## Dev Level Button

Temporary dev navigation uses a visible UI button instead of a global keyboard shortcut.

Current implementation:

- reusable scene: `game/scenes/dev/DevLevelButton.tscn`;
- script: `game/scripts/dev/dev_level_button.gd`;
- text: `Тестовый уровень`;
- location: bottom-right corner of 2D flow screens;
- target: `res://scenes/expedition/TestExpedition.tscn`.

The button is intentionally temporary and should be removed or hidden once proper dev tools or normal campaign navigation exist.
