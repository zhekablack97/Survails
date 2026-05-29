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
