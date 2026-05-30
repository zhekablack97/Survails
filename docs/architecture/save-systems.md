# Save Systems

## First Save Slice

The first save implementation uses 3 profile slots without character names. Names can be added later as another profile field without changing the slot structure.

Current rules:

- 3 profile slots are stored in `user://saves/slot_1.json`, `slot_2.json`, and `slot_3.json`.
- `user://saves/active_slot.json` stores the last active slot for the `Continue` button.
- `SaveManager` is an Autoload at `game/scripts/save/save_manager.gd`.
- Saves are JSON dictionaries for easy debugging during prototyping.
- Autosave runs when profiles are created, loaded as active, changed, and when returning from expedition to the base.

Current saved fields:

- `version`;
- `slot_id`;
- `profile_name` placeholder;
- `money`;
- `world_day`;
- `inventory` as an array of item IDs;
- `equipment` as a slot-to-item-ID dictionary;
- `created_at_unix`;
- `updated_at_unix`.

Inventory saves store stable item IDs only. Static item names, descriptions, defense, weight, and placeholder colors are resolved from the item database at runtime.

## Main Menu Flow

The main menu supports:

- `Continue`: loads the last active profile and opens the base;
- `Load Profile`: opens the slot list and loads an existing profile;
- `New Game`: opens the slot list and creates/replaces the selected slot;
- `Exit`.

The first version does not ask for a character name. This keeps the prototype close to a Diablo-like slot flow while avoiding extra UI until character identity matters.

## Money Loot Flow

Enemies emit a `money_dropped` signal on death. `TestExpedition` spawns a yellow thin cylinder `MoneyPickup` at the death position.

Current enemy money drop rule: each enemy has a `1/3` drop chance (`money_drop_chance := 0.33`). If money drops, the pickup amount is rolled randomly from `1` to `10`.

Money picked up during an expedition is temporary `_pending_money`. It appears in the combat HUD but is not committed to the profile until the player exits through the gate and chooses `Вернуться в поселение`. If the player dies, pending money is discarded for this prototype.

## Exit Gate Flow

After all enemy waves are defeated, the expedition does not end immediately. `TestExpedition` spawns `ExitGate`, a white cube arch with an `Area3D` trigger.

When the player enters the gate, the HUD shows:

- `Продолжить сборы`: close the menu and keep exploring;
- `Вернуться в поселение`: add pending money to the active profile, autosave, and return to `BaseScene`.
