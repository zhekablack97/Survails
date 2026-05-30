# Inventory And Equipment Design

## Goal

Build the first playable inventory slice:

```text
chest on expedition level
-> press F near chest
-> receive a test item
-> open inventory from base or pause menu
-> inspect item description and stat comparison
-> drag item onto the character
-> defense and equipped weight update
-> inventory and equipment persist between scenes
```

This is a prototype RPG layer, not the final itemization system.

## Scope For First Slice

Included:

- character inventory window;
- backpack grid/panel;
- character equipment panel;
- colored cube item icons;
- item description;
- comparison against currently equipped item;
- defense and equipped weight stats;
- base menu inventory access;
- expedition pause menu opened with `Esc`;
- pause menu buttons: continue, inventory, settings;
- settings menu language selector;
- generated expedition chests opened with `F`;
- chest loot as simple test equipment;
- inventory/equipment saved in the active profile;
- defense reduces incoming damage.

Deferred:

- item names typed by player;
- rarity tiers;
- magic affixes;
- stackable items;
- inventory capacity and weight penalties;
- selling;
- crafting integration;
- animated item models;
- final art;
- complex DnD-like hit chance or armor class.

## Recommended Approach

Use a simple data-first prototype:

- item definitions are plain dictionaries in a focused item database script;
- inventory and equipment are managed by one autoload;
- saves store item IDs, not full duplicated item data;
- UI asks the manager for current backpack, equipment, and computed stats;
- chests grant item IDs from a small loot table.

This keeps the first implementation fast while preserving a clean migration path to Godot `Resource` item assets later.

## Core Components

### Item Database

Responsible for static item definitions.

Each item has:

- `id`;
- `name_key`;
- `description_key`;
- `slot`;
- `icon_color`;
- `defense`;
- `weight`.

Initial item examples:

- red armor cube: medium armor, more defense, more weight;
- blue armor cube: heavy armor, high defense, high weight;
- green boots cube: boots, low defense, low weight;
- yellow weapon cube: weapon placeholder, no defense for now;
- white charm cube: accessory placeholder.

### Inventory Manager

Responsible for runtime inventory state.

Stores:

- `backpack`: array of item IDs;
- `equipment`: dictionary from slot name to item ID or empty string.

Provides:

- add item;
- equip item;
- unequip/swap item;
- compute equipped defense;
- compute equipped weight;
- export save data;
- import save data.

### Save Manager

Profiles gain two saved fields:

- `inventory`;
- `equipment`.

The active profile is autosaved when inventory or equipment changes.

### Inventory UI

The UI appears as a modal overlay.

Layout:

```text
[ Character / Equipment / Stats ]  [ Backpack Grid ]
[ selected item description and comparison area below or side ]
```

Behavior:

- clicking an item selects it and shows description;
- dragging a backpack item onto a compatible slot equips it;
- if the slot already has an item, the old item returns to the backpack;
- incompatible drops are ignored and the item returns to backpack;
- equipment slots can be clicked to inspect currently equipped item.

For the first slice, keyboard/controller support is deferred.

### Base Access

The base scene gets an `Inventory` button.

Opening inventory on base does not pause the game because the base is already menu-like.

### Expedition Pause Menu

Pressing `Esc` in expedition opens a pause overlay:

- `Continue`: closes pause menu;
- `Inventory`: opens inventory overlay;
- `Settings`: opens language selector.

When pause menu or inventory is open, combat should be paused through `get_tree().paused = true`.

Pause/inventory UI nodes that must still receive input should use Godot process mode that works while paused.

### Settings

The first settings slice only supports language selection:

- Russian;
- English.

It should reuse the existing localization settings flow instead of introducing a second language system.

### Expedition Chests

Generated arenas spawn a small number of chests.

First-slice rules:

- spawn 2 or 3 chests in open-ish positions;
- chest is a brown cube placeholder;
- player opens nearby chest with `F`;
- chest gives one random test item;
- opened chest cannot be looted again;
- opened chest visibly changes state, for example by color.

The level generator should own chest placement. A separate `ChestController` should own interaction and loot emission.

### Defense Formula

Use a simple action-friendly flat reduction:

```text
final_damage = max(1, incoming_damage - equipped_defense)
```

Example:

```text
enemy damage = 5
hero defense = 2
final damage = 3
```

Reasons:

- easy to understand;
- easy to verify;
- works with the current small enemy damage values;
- can later evolve into armor types, resistances, block, dodge, or percent mitigation.

### Weight

Equipped weight is computed and displayed but has no gameplay penalty in the first slice.

Future uses:

- movement speed penalty;
- dodge cost;
- stamina drain;
- backpack capacity;
- heavy armor tradeoffs.

## Data Flow

Opening a chest:

```text
Player presses F
-> ChestController checks player range
-> ChestController rolls item ID
-> InventoryManager.add_item(item_id)
-> SaveManager autosaves active profile
-> chest switches to opened state
```

Equipping an item:

```text
Inventory UI drag/drop
-> InventoryManager.equip_item(backpack_index, target_slot)
-> manager swaps old item if needed
-> manager emits inventory_changed
-> UI refreshes backpack, equipment, stats, comparison
-> SaveManager autosaves active profile
```

Taking damage:

```text
Enemy damage
-> player health damage entry point
-> current defense requested from InventoryManager
-> flat reduction applied
-> Health.apply_damage(final_damage)
```

## Testing And Verification

Add or extend verification scripts to check:

- inventory manager autoload is registered;
- save profile contains `inventory` and `equipment`;
- item database contains test items with defense and weight;
- inventory UI scene/script exists;
- base scene can open inventory;
- expedition pause menu has continue, inventory, settings;
- chest controller exists and emits/awards loot;
- generated level creates chests;
- damage path accounts for defense.

Manual test path:

1. Start or continue a profile.
2. Open inventory from base.
3. Start expedition.
4. Find a chest and press `F`.
5. Open inventory with `Esc -> Inventory`.
6. Equip the item.
7. Confirm defense and weight update.
8. Return to base.
9. Reload profile and confirm inventory/equipment persisted.

## Documentation Updates

Update:

- `docs/project-context.md`;
- `docs/architecture/inventory-systems.md`;
- `docs/architecture/save-systems.md`;
- `docs/architecture/expedition-systems.md`;
- `docs/architecture/combat-systems.md`;
- `docs/architecture/ui-localization-display.md`.

## Open Decisions

Resolved for the first slice:

- defense uses flat damage reduction;
- weight is display-only;
- items are dictionary-backed data for now;
- inventory is available from both base and expedition;
- expedition access uses `Esc` pause menu;
- chests use `F` interaction.

Still intentionally deferred:

- exact final equipment slot list;
- item rarity;
- final item art;
- weight penalties;
- crafting/selling integration;
- full settings menu.
