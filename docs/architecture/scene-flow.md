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

## Dev Shortcuts

Development-only navigation helpers live in `game/scripts/core/dev_shortcuts.gd`.

Current shortcut:

- `Ctrl + 1`: immediately switches to `res://scenes/expedition/TestExpedition.tscn`.

This is meant for fast testing while building field movement, generated rooms, combat, and VFX. Production navigation should still go through the normal menu, base, map, and expedition flow.

## Menu Input Safety

2D menu scenes use large `ColorRect` nodes as backgrounds. These background controls must set `mouse_filter = 2` (`MOUSE_FILTER_IGNORE`) so they do not intercept clicks intended for buttons.

Global development shortcuts must use `_unhandled_input`, not `_input`, so normal GUI controls receive clicks first. This avoids dev-only navigation helpers breaking menu buttons.
