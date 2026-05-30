# Survails Project Context

This file tells future work which project documents to read before making decisions.

## Always Read First

For any non-trivial task, read:

- `docs/project-context.md`
- `docs/architecture/overview.md`

## Task-Based Context Map

For lore, story, setting, clan history, enemies, traitors, or soul recovery:

- `docs/lore/world-lore.md`
- `docs/lore/clans-and-factions.md`

For Godot scene structure, transitions, root scenes, or project flow:

- `docs/architecture/overview.md`
- `docs/architecture/scene-flow.md`

For UI, localization, Russian text, window size, display scaling, or resolution behavior:

- `docs/architecture/ui-localization-display.md`
- `docs/architecture/scene-flow.md`

For base menu, world map, territories, resources, days, death consequences, or campaign state:

- `docs/architecture/campaign-systems.md`
- `docs/architecture/data-model.md`
- `docs/architecture/save-systems.md`

For inventory, equipment, item stats, backpack UI, character window, chests, loot items, or defense/weight:

- `docs/architecture/inventory-systems.md`
- `docs/architecture/save-systems.md`
- `docs/architecture/combat-systems.md`

For expeditions, liberation missions, rooms, mission results, or roguelite runs:

- `docs/architecture/expedition-systems.md`
- `docs/architecture/campaign-systems.md`

For player movement, combat input, enemies, damage, hitboxes, or death in combat:

- `docs/architecture/combat-systems.md`
- `docs/architecture/ability-vfx-systems.md`

For spells, sword attacks, ability resources, projectiles, hit areas, magic effects, or VFX:

- `docs/architecture/ability-vfx-systems.md`
- `docs/architecture/combat-systems.md`

For resources, Godot `Resource` files, territory data, room data, ability data, enemy data, items, or factions:

- `docs/architecture/data-model.md`

For the first implementation milestone or MVP scope:

- `docs/plans/vertical-slice.md`
- `docs/plans/gameplay-combat-slice.md`

## Current Core Decisions

- The game is a 3D isometric low-poly fantasy survival-action roguelite.
- Control is `WASD + mouse aim`.
- The player character always faces the mouse position projected onto the ground.
- The base starts as a menu, not a walkable 3D hub.
- The continent map uses territory nodes.
- Main territory missions are `LiberationMission` runs.
- Liberation clears all required rooms in one roguelite expedition.
- Death triggers soul recovery and advances campaign days.
- Politics, factions, authority, and `ClanPower` are planned future layers.

## Documentation Rule

When a new major architecture decision is made, update the relevant focused document and, if needed, update this context map.
