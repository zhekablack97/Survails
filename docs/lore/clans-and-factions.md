# Clans And Factions

## Political Layer

A deeper political layer is planned for later.

The continent contains other clans, states, rulers, collaborators, neutral groups, and potential allies. Some helped seal the player's people away. Others may be afraid, opportunistic, guilty, or waiting to see whether the clan is truly returning.

Future political systems can track:

- faction relations;
- trust;
- respect;
- fear;
- suspicion;
- debt;
- authority;
- treaties or oaths;
- betrayal risk.

`Authority` represents whether others recognize the player as a serious heir and leader, not just as a strong fighter.

Possible outcomes:

- a clan joins because it respects strength;
- mages help because trust is high;
- a ruler submits out of fear;
- neutral settlements offer people because renown is high;
- traitors scheme because the player's authority threatens them.

This layer should not be part of the first playable prototype, but the architecture should leave space for a future `FactionSystem`, `ReputationSystem`, and `InfluenceSystem`.

## Renown And Influence

`Renown` is how widely known the clan and hero are. It is fame, fear, and public legend.

`Influence` is practical social or political leverage. It is the ability to pressure, persuade, negotiate, recruit, or unlock support.

## Clan Power

`ClanPower` is a future numeric summary of a clan or faction's overall strength.

It is not just one resource. It is a rating that can be derived from multiple factors:

- population;
- military strength;
- magical strength;
- economy;
- territory control;
- political authority;
- alliances;
- prestige;
- heroes;
- mages;
- artifacts.

Possible future structure:

```text
ClanPower
- total_power
- military_power
- magic_power
- economic_power
- political_power
- territory_power
```

For early architecture, this can remain a simple value. Later, it can affect diplomacy, enemy pressure, faction respect, counterattack strength, and whether other clans see the player as a real power.
