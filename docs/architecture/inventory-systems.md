# Inventory Systems

## First Inventory Slice

The first inventory slice should prove the full loop:

```text
chest loot
-> chest loot window
-> backpack
-> inventory window
-> item description and comparison
-> equip on character
-> defense and equipped weight update
-> save between scenes
```

This is a prototype system. It should stay simple enough to iterate while keeping boundaries clean for later RPG item depth.

## Item Data

Initial item definitions are plain data in code, not final `.tres` assets.

Implemented file:

- `game/scripts/items/item_database.gd`

Each item should have:

- stable `id`;
- localized name key;
- localized description key;
- equipment `slot`;
- placeholder icon color;
- `defense`;
- `weight`.

The inventory and saves should store item IDs. Static item stats should come from the item database. This avoids copying full item dictionaries into save files and keeps future balance changes easier.

## Equipment And Stats

The first equipment slots are intentionally minimal:

- weapon;
- armor;
- boots;
- accessory placeholder.

Character stats added by the first slice:

- equipped defense;
- equipped weight.

Defense uses flat action-game reduction:

```text
final_damage = max(1, incoming_damage - equipped_defense)
```

Weight is displayed but has no gameplay penalty yet. Later it can affect movement speed, dodge, stamina, or carrying limits.

Runtime inventory state is owned by the `InventoryManager` autoload at `game/scripts/inventory/inventory_manager.gd`.

## Inventory UI

The inventory window is available:

- from the base menu;
- from the expedition pause menu.

The first layout:

- character/equipment panel on the left;
- backpack panel on the right;
- selected item details and comparison near the panels.

Items are shown as colored cube placeholders so prototype equipment is visually readable before final art.

The inventory UI uses a white transparent full-screen backdrop so it reads as a clean modal over the base or expedition scene.

The UI supports drag/drop from backpack to equipment slots. While dragging, the player sees a semi-transparent preview block for the item. If an equipped slot is occupied, the old item returns to the backpack.

Equipped items can also be dragged back onto the backpack panel to unequip them.

Click-select still works as a fallback: click an item in the backpack, then click a compatible equipment slot.

## Expedition Pause Menu

Pressing `Esc` during expedition opens a pause menu:

- continue;
- inventory;
- settings.

Settings first contains only language selection and should reuse the existing localization flow.

Implemented files:

- `game/scripts/ui/inventory_window.gd`;
- `game/scripts/ui/pause_menu.gd`.

## Chests

Generated arenas should spawn a few placeholder chests.

Rules:

- player opens a nearby chest with `F`;
- a chest opens a white transparent loot window so the player sees what was found;
- taking the item adds it to the backpack through `InventoryManager.add_item`;
- closing the loot window without taking leaves the item in the chest for another interaction;
- opened chests cannot be looted again;
- opened chests visibly change state.

Chest placement belongs to the generated level layer. Chest interaction and loot emission belong to a focused chest controller.

Implemented chest script:

- `game/scripts/loot/chest_controller.gd`;
- `game/scripts/ui/chest_loot_window.gd`.

## Save Integration

Profiles should store:

- backpack inventory as item IDs;
- equipped items by slot as item IDs.

Inventory changes and equipment changes should autosave the active profile.

See the full design spec:

- `docs/superpowers/specs/2026-05-30-inventory-equipment-design.md`
