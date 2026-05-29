# Expedition Systems

## Mission Types

The main mission type is `LiberationMission`.

For liberation, the player is not choosing one route and ignoring the rest. The territory must be fully cleared. A liberation mission contains a set of required rooms or zones. The territory is liberated only when all required rooms are cleared in a single expedition.

Future mission types can behave differently:

- `InfiltrationMission`: stealth, theft, castle entry, assassination, branching routes;
- `HuntMission`: tracking a specific elite or monster;
- `DefenseMission`: defending liberated land or the base;
- `StoryMission`: special scripted events around traitors, rulers, or clan history.

Branching paths are appropriate for infiltration and special missions, but basic liberation means full territorial cleansing.

## Expedition Structure

Liberation missions are completed in one run, closer to a roguelite expedition.

The player chooses a territory, prepares equipment and abilities, enters the expedition, clears all required rooms, and returns with the result.

Initial expedition shape:

```text
Territory selected
-> Expedition setup
-> Room 1
-> Room 2
-> Room 3
-> Final room
-> Mission result
-> Base menu
```

Rooms are not necessarily literal indoor rooms. They can be combat spaces or local zones:

- field;
- forest edge;
- ruins;
- enemy nest;
- resource point;
- corrupted shrine;
- mine entrance;
- camp.

The first prototype should use a small required sequence, such as three rooms, while the architecture allows larger territory templates later.

## Expedition State

`ExpeditionRoot` should own the temporary state of the current run:

- selected territory;
- selected loadout;
- room sequence;
- current room index;
- cleared rooms;
- temporary loot;
- mission result;
- hero run state.

Permanent campaign state should only be changed when the expedition ends and its result is applied.
