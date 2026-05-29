# Campaign Systems

## Base Direction

The base starts as a menu, not as a walkable 3D hub.

The base menu should eventually contain:

- current campaign day;
- settlement resources;
- hero status;
- clan status;
- world map access;
- equipment and loadout;
- expedition preparation;
- events and story messages;
- future building and specialist systems.

The first version can be simple:

```text
BaseMenu
-> WorldMapMenu
-> LoadoutMenu
-> StartExpedition
```

## Continent Map

The campaign map uses territory nodes.

Each node represents a territory that can be occupied, available, contested, liberated, or threatened. The player expands outward from the initial foothold by clearing available neighboring nodes.

Each territory node should eventually define:

- stable id;
- display name;
- biome;
- resource value;
- threat level;
- status;
- neighboring nodes;
- mission type;
- rewards;
- story flags if needed.

The main territory status flow:

```text
occupied -> available -> in expedition -> liberated
```

Later systems can add:

```text
liberated -> threatened -> occupied again
```

if enemy pressure becomes high enough.

## Campaign Time

Campaign time is measured in days.

The day counter gives a clear cost to expeditions, failure, and recovery.

Initial rules can be simple:

```text
on_mission_success:
  world_day += 1

on_hero_death:
  recovery_days = calculated value
  world_day += recovery_days
  enemy_pressure += recovery_days
```

Later, the day system can drive:

- enemy pressure;
- attacks on liberated land;
- resource production;
- recovery progress;
- timed story events;
- political opportunities;
- faction reactions.

## Settlement Resources

Core resources:

- `Food`: supports survivors and growth;
- `Ore`: supports weapons, armor, repairs, and crafting;
- `SoulEnergy`: supports recovery and clan survival;
- `People`: represents population, rescued survivors, and specialists.

Campaign and political resources:

- `Renown`: how widely known the clan and hero are;
- `Influence`: practical social or political leverage.

The first implementation does not need deep use of all resources. The architecture should support them as a shared `ResourceWallet` or similar campaign data structure.

## Success And Failure

If a mission succeeds:

- the territory becomes liberated;
- the base gains resources or resource production;
- neighboring territory nodes can unlock;
- the hero keeps confirmed rewards;
- story flags can advance.

If the hero dies:

- the mission fails;
- the territory remains occupied;
- temporary loot may be lost;
- recovery consumes campaign days;
- enemy pressure can increase.
