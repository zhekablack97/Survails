# First Vertical Slice

The first playable milestone should prove the core feel, not the full game.

## Target Slice

- main menu with new game and continue;
- save/load foundation for the first campaign state;
- first base screen styled like a Darkest Dungeon-style action screen;
- action to talk to the clan leader;
- action to choose where to go;
- small node-based world map;
- one available territory;
- one simple expedition setup screen;
- generated first location as one large arena with borders and noise-placed tree obstacles;
- short liberation mission;
- 3D isometric combat room;
- enemies;
- chests;
- basic collectible loot;
- player movement;
- simple player placeholder model;
- first field player is a movable `CharacterBody3D` cube controlled by `WASD`;
- first field player rotates toward the mouse using ground raycast aiming;
- one dummy enemy type;
- one basic sword attack;
- one sword wave magic effect;
- enemy damage handling;
- mission success/failure result;
- day counter;
- basic soul recovery result on death.
- territory becomes liberated on the global map after clearing;
- after the first liberation, a second base action appears: go home.

If this slice feels good, the project has a strong foundation.

## Non-Goals For The Beginning

The project should not start by building:

- a full inventory system;
- complex RPG stats;
- many enemy types;
- advanced animation graphs;
- large open world levels;
- final-quality art pipeline;
- complex quest systems;
- full political simulation;
- deep faction diplomacy;
- complex clan power formulas.

Those can come later. The beginning should focus on feel: movement, camera, one enemy, one sword attack, one magical sword wave, and a tiny campaign loop.

## First User Flow

```text
Main Menu
-> New Game or Continue
-> Base Screen
   -> talk to clan leader
   -> choose where to go
-> Territory Selection
-> First Generated Location
   -> enemies
   -> chests
   -> basic loot
-> Clear Location
-> Mission Result
   -> territory appears liberated on global map
   -> new base action appears: go home
-> Base Screen
```

The first loot does not need to be equippable. It only needs to be collectible, shown in results, and brought back to base storage.
