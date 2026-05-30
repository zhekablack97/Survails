# Combat Systems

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

## Player Controller Implementation

The first playable field uses `game/scripts/player/player_controller.gd`.

Current implementation:

- attached to `PlayerCube` in `game/scenes/expedition/TestExpedition.tscn`;
- `PlayerCube` is a `CharacterBody3D`;
- visual placeholder is a cube mesh child;
- collision placeholder is a box collision child;
- movement uses Godot input actions `move_forward`, `move_back`, `move_left`, and `move_right`;
- movement is currently on the ground plane using world `X/Z` axes;
- aiming uses the active `Camera3D` to raycast from the mouse cursor into the 3D world;
- when the ray hits the floor, the player rotates toward the hit point with `look_at`.

This is intentionally a simple prototype controller. Later versions can add camera-relative movement, acceleration, dodge, animation states, attack locks, or separate aim smoothing.

## Follow Camera Implementation

The first combat camera uses `game/scripts/player/follow_camera.gd`.

Current implementation:

- attached to `Camera3D` in `game/scenes/expedition/TestExpedition.tscn`;
- follows `PlayerCube` using an exported `target_path`;
- uses an Alien Shooter-like top-down angled `follow_offset`;
- keeps `follow_offset = Vector3(0.0, 12.0, 12.0)`;
- keeps a fixed `rotation_degrees = Vector3(-45.0, 0.0, 0.0)`;
- avoids sideways X offset so `W` reads as upward movement on screen instead of diagonal side movement;
- follows the player in `_physics_process` with a fixed offset so camera and body stay in sync;
- does not call `look_at` every frame, because that caused a subtle camera rotation/bounce while the player moved.

The generated rooms are intentionally larger than the camera view, so camera follow is required for level traversal.

## Combat Building Blocks

Initial combat should use simple, understandable pieces:

- `CharacterBody3D` for the player;
- `Area3D` for hitboxes and damage zones;
- `CollisionShape3D` for body collision and attacks;
- health components for player and enemies;
- damage values and damage events;
- hurtbox/hitbox separation;
- enemy death events;
- player death events;
- damage events instead of hardcoded direct calls where practical;
- knockback as a core combat feature, even if the first implementation is simple.

The first combat implementation should include health, damage, hitbox/hurtbox logic, knockback, enemy death, player death, and reporting combat results back to the expedition layer.

## First Enemy AI

The first enemy type should be deliberately simple:

- detect player;
- move toward player;
- attack when close;
- take damage;
- die and report defeat.

More enemy types and elites should come after the player, ability, and room loop feel good.

## Death In Combat

Combat death should report to the expedition layer. The combat room should not directly apply campaign recovery or change territory state.

Expected flow:

```text
Player dies in CombatRoom
-> CombatRoom reports failure to ExpeditionRoot
-> ExpeditionRoot creates failed MissionResult
-> Campaign systems apply soul recovery and day advancement
```

## First Gameplay Combat Slice

The first playable combat slice is wired into `game/scenes/expedition/TestExpedition.tscn` through `game/scripts/expedition/test_expedition.gd`.

Runtime combat setup currently creates:

- `Health` on the player with `100` HP;
- `SpellCaster` on the player;
- `ProjectileRoot` for player and enemy projectiles;
- `EnemySpawner` for two waves;
- `CombatHud` for HP and result screens.

Initial combat numbers:

- player HP: `100`;
- player spell damage: `10`;
- enemy HP: `30`;
- enemy damage: `5`;
- ranged enemy preferred distance: about `5` meters.

The player dies when HP reaches zero. Expedition combat then pauses and shows a death screen with a clan return button. When all enemy waves are cleared, combat pauses and shows a victory screen with the same return flow.
## Gravity And Grounding

Player and enemy bodies use normal `CharacterBody3D` gravity instead of a fixed Y lock. This keeps the combat prototype compatible with future uneven terrain: floors, borders, and placeholder trees stay as static collision, while living combat bodies fall downward and settle on whatever ground collision is below them.

Current rule:

- player and enemies read `physics/3d/default_gravity` from `ProjectSettings`;
- `velocity.y` is reduced while the body is not on the floor;
- `velocity.y` is reset to `0` while grounded;
- magic projectiles stay gravity-free for now so spells fly straight.

Spawn height rule: living `CharacterBody3D` combat bodies should start slightly above ground collision, not exactly touching it. This avoids first-frame collision recovery pushing the body upward in Jolt. Current prototype spawn height is `y = 1.2` for the player and first enemies.

Ranged enemy projectile spawn height is intentionally lower than the enemy visual center. Current `EnemyController.projectile_spawn_height` is `0.35`, so cube shots travel through the player body instead of over the player placeholder.

## Equipment Defense

Equipped defense from `InventoryManager` reduces incoming enemy damage with flat action-game mitigation:

```text
final_damage = max(1, incoming_damage - InventoryManager.get_equipped_defense())
```

This applies to melee contact damage and enemy projectiles. The minimum damage stays `1` so enemies remain threatening even when prototype defense values are higher than base enemy damage.
