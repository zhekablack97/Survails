# Data Model

The project should rely on Godot `Resource` files for tunable game data where useful.

## Likely Resource Types

`TerritoryData`

- id;
- display name;
- biome;
- resource rewards;
- threat level;
- status rules;
- neighbors;
- mission type;
- room template list;
- story flags.

`RoomData`

- id;
- room type;
- biome;
- difficulty;
- enemy groups;
- reward rules;
- required/optional flag;
- scene/template reference.

`AbilityData`

- id;
- name;
- cooldown;
- cost;
- target rules;
- damage values;
- spawned scene references;
- VFX and sound references.

`EnemyData`

- id;
- name;
- health;
- damage;
- movement speed;
- attack range;
- scene reference;
- reward hooks.

`FactionData`

- id;
- name;
- type;
- relation values;
- clan power value or formula hooks;
- future politics hooks.

`ItemData`

- id;
- name;
- item type;
- stats;
- rarity later;
- equipment slot later.

## Runtime State Versus Static Data

Static data describes what a thing is.

Runtime state describes what happened in the current save or current expedition.

Examples:

- `TerritoryData` says a territory exists and what it can contain.
- `CampaignState` says whether that territory is occupied, available, liberated, or threatened in the current save.
- `AbilityData` says what an ability does.
- player runtime state says whether that ability is equipped and on cooldown.
