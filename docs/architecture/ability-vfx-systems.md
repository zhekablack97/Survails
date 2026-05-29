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
