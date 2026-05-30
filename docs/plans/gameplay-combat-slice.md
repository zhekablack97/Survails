# Gameplay Combat Slice Plan

## Goal

Build the first playable combat slice for the test expedition: player HP, two grimoire spells, enemy waves, enemy AI, enemy projectiles, and combat result screens.

## Requirement Checklist From User Message

- player uses a magic grimoire concept and can gain many future spells;
- first two spell types exist now: fire and ice;
- fire spell is a red sphere;
- ice spell is a light blue/cyan sphere;
- spells are triggered by keyboard keys;
- key `1` casts fire;
- key `2` casts ice;
- player base HP is `100`;
- player spell damage is `10`;
- enemies spawn in two waves: current enemies and reinforcements;
- enemies are oval ball placeholders;
- one enemy type damages by close contact;
- one enemy type shoots small cube projectiles;
- enemy damage is `5`;
- enemy HP is `30`;
- enemies do not damage other enemies;
- enemy projectiles pass through enemies;
- enemy projectiles damage the player;
- player has an HP bar in the top-left corner of the gameplay scene;
- player death shows a death screen and a button to return to the clan;
- clearing all enemies shows a victory screen and a button to return to the clan;
- enemies pursue the player;
- enemies try to avoid obstacles using simple steering for the prototype;
- ranged enemies try to stay around `5` meters from the player while shooting;
- melee enemies move into close range;
- projectiles are the base object used by both spells and enemy shots;
- projectiles stop on static obstacles and `projectile_blockers` nodes, but enemy shots still pass through other enemies;
- architecture and docs are updated together with implementation.

## Implementation Order

1. Add verification script that fails before gameplay files exist.
2. Add focused combat scripts: health, projectile base, spell projectiles, enemy projectiles, spell caster.
3. Add enemy scripts: enemy controller and two-wave spawner.
4. Add combat HUD: HP bar plus victory/death overlay.
5. Wire gameplay systems into `TestExpedition`.
6. Add input actions `spell_fire` and `spell_ice` to `project.godot`.
7. Update architecture docs so future work can find the systems.
8. Run structural verification and existing regression checks.

## Current Prototype Limits

This is intentionally not the final combat system. It does not yet include spell cooldowns, mana, spell unlock data, polished VFX, animation locks, loot rewards, or a true navigation mesh. Enemy obstacle avoidance is a lightweight steering/raycast prototype that is enough for the generated arena scaffold but can be replaced later with Godot navigation agents.
