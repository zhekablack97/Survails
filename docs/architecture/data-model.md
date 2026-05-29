# Data Model

The project should rely on Godot `Resource` files for tunable game data where useful.

The architecture should stay expandable. New rooms, enemies, weapons, armor types, abilities, magic schools, items, territories, and factions should be addable through data and focused scenes/scripts rather than by rewriting core systems.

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

`EquipmentData`

- id;
- name;
- equipment type;
- weapon, armor, or accessory category;
- stat modifiers;
- ability hooks;
- upgrade hooks;
- crafting and dismantling hooks later.

`LootData`

- id;
- name;
- loot type;
- stack size;
- material value;
- sell value later;
- dismantle result later;
- crafting tags later.

## Runtime State Versus Static Data

Static data describes what a thing is.

Runtime state describes what happened in the current save or current expedition.

Examples:

- `TerritoryData` says a territory exists and what it can contain.
- `CampaignState` says whether that territory is occupied, available, liberated, or threatened in the current save.
- `AbilityData` says what an ability does.
- player runtime state says whether that ability is equipped and on cooldown.

Loot collected in an expedition should become runtime expedition state first. After a successful mission result, confirmed loot moves into base storage.
