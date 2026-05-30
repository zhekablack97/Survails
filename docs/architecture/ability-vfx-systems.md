# Ability And VFX Systems

## Combat Direction

Combat is centered on magic and sword abilities.

Magic is the primary spectacle and should be treated as a first-class system. Sword attacks can be simple, but they should often trigger extra magical effects.

## Ability Architecture

The player character should not contain hardcoded logic for every spell or attack.

Instead, combat should be built around an ability system:

- the player requests an ability use;
- the ability checks cooldowns, cost, and targeting rules;
- the ability spawns projectiles, hitboxes, VFX, sounds, and gameplay effects;
- each ability can be tuned or replaced independently.

Basic melee combat should feel closer to Cat Quest or Cult of the Lamb: responsive, readable, and not animation-heavy.

Current input direction:

- basic attack can use mouse click or another primary attack input;
- abilities are triggered by keyboard keys;
- exact ability set is intentionally open because the spells have not been designed yet;
- the architecture must support adding many future weapon, armor, magic, and ability types.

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

## Sword Wave Target Ability

`SwordWaveAbility` is the first target ability.

When the player performs a sword swing, a magical wave spawns in front of the character, travels forward, damages enemies, optionally knocks them back, emits particles/light, and fades out.

This kind of ability lets a simple Blender animation feel much stronger in-game.

## VFX Principle

VFX should be separate from gameplay rules.

A sword wave can have:

- gameplay hit area;
- movement/lifetime script;
- visual mesh;
- material/shader;
- particles;
- temporary light;
- sound.

The hit area decides damage. The visual effect makes it feel powerful. Keeping those separate prevents visual iteration from breaking combat rules.

VFX details are not locked yet. The stable decision is that gameplay logic and visual presentation stay separate so effects can be improved without changing damage rules.

## Grimoire Prototype Spells

The first spell implementation treats the player magic kit as an early grimoire scaffold. The player can cast two placeholder spells from keyboard keys:

- `1`: fire spell, represented by a red sphere projectile;
- `2`: ice spell, represented by a light blue/cyan sphere projectile.

Both currently use the same gameplay behavior:

- spawned by `game/scripts/combat/spell_caster.gd`;
- represented by `game/scripts/combat/spell_projectile.gd`;
- inherit projectile behavior from `game/scripts/combat/projectile.gd`;
- deal `10` damage;
- damage only nodes in the `enemies` group.

This keeps the grimoire expandable: future spells can add cooldowns, costs, unlock state, special VFX, area effects, status effects, or different projectile movement without hardcoding every spell inside the player controller.

Enemy projectiles use the same projectile base through `game/scripts/combat/enemy_projectile.gd`. They are small cube projectiles, damage only the `player` group, pass through enemies, and stop on static blockers or nodes in the `projectile_blockers` group.

## Projectile Blocking

`CombatProjectile` stops on:

- `StaticBody3D` obstacles (arena borders, trees, future static props);
- any node in group `projectile_blockers` (use this for future destructible cover).

Spells still damage only `enemies`. Enemy shots still damage only `player`. Both use swept raycasts so fast projectiles do not tunnel through thin colliders.
