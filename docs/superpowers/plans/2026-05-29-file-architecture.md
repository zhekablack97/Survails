# File Architecture Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create the first Godot file architecture scaffold for Survails without implementing gameplay logic yet.

**Architecture:** The scaffold follows the documented split between campaign, expedition, combat, data, VFX, and assets. It creates focused folders, minimal root scenes, lightweight scripts, and project autoload entries so later features can attach cleanly without a giant manager.

**Tech Stack:** Godot 4.6 project, GDScript, `.tscn` scenes, `.tres` resources later, git.

---

## Context To Read First

- `docs/project-context.md`
- `docs/architecture/overview.md`
- `docs/architecture/scene-flow.md`
- `docs/architecture/data-model.md`
- `docs/plans/vertical-slice.md`

## Files And Responsibilities

- Create: `game/scenes/boot/Boot.tscn` - initial scene that calls global initialization and routes to base later.
- Create: `game/scenes/base/BaseMenu.tscn` - placeholder base menu root.
- Create: `game/scenes/campaign/WorldMap.tscn` - placeholder territory map root.
- Create: `game/scenes/base/LoadoutMenu.tscn` - placeholder equipment/loadout root.
- Create: `game/scenes/expedition/ExpeditionRoot.tscn` - placeholder expedition flow root.
- Create: `game/scenes/rooms/CombatRoom.tscn` - placeholder 3D combat room root.
- Create: `game/scenes/campaign/MissionResult.tscn` - placeholder result screen root.
- Create: `game/scripts/core/game_state.gd` - global high-level state autoload.
- Create: `game/scripts/core/scene_loader.gd` - global scene transition helper autoload.
- Create: `game/scripts/campaign/campaign_state.gd` - campaign state container.
- Create: `game/scripts/campaign/world_clock.gd` - day counter container.
- Create: `game/scripts/resources/resource_wallet.gd` - settlement resource wallet.
- Create: `game/scripts/core/project_paths.gd` - scene path constants.
- Modify: `game/project.godot` - set `Boot.tscn` as main scene and register initial autoloads.
- Create: `.gitkeep` files in empty folders so git preserves the architecture.

## Task 1: Create Folder Skeleton

**Files:**
- Create directories under `game/scenes`, `game/scripts`, `game/resources`, and `game/assets`.
- Create `.gitkeep` files in empty folders.

- [ ] **Step 1: Create the folder skeleton**

Run:

```powershell
New-Item -ItemType Directory -Force -Path `
  game\scenes\boot, `
  game\scenes\base, `
  game\scenes\campaign, `
  game\scenes\expedition, `
  game\scenes\player, `
  game\scenes\enemies, `
  game\scenes\abilities, `
  game\scenes\vfx, `
  game\scenes\levels, `
  game\scenes\rooms, `
  game\scripts\core, `
  game\scripts\base, `
  game\scripts\campaign, `
  game\scripts\player, `
  game\scripts\enemies, `
  game\scripts\combat, `
  game\scripts\abilities, `
  game\scripts\vfx, `
  game\scripts\rooms, `
  game\scripts\resources, `
  game\resources\abilities, `
  game\resources\territories, `
  game\resources\rooms, `
  game\resources\factions, `
  game\resources\stats, `
  game\resources\items, `
  game\assets\models, `
  game\assets\materials, `
  game\assets\audio, `
  game\assets\textures | Out-Null
```

Expected: command exits successfully.

- [ ] **Step 2: Preserve empty folders in git**

Run:

```powershell
$folders = @(
  'game\scenes\player',
  'game\scenes\enemies',
  'game\scenes\abilities',
  'game\scenes\vfx',
  'game\scenes\levels',
  'game\scripts\base',
  'game\scripts\player',
  'game\scripts\enemies',
  'game\scripts\combat',
  'game\scripts\abilities',
  'game\scripts\vfx',
  'game\scripts\rooms',
  'game\resources\abilities',
  'game\resources\territories',
  'game\resources\rooms',
  'game\resources\factions',
  'game\resources\stats',
  'game\resources\items',
  'game\assets\models',
  'game\assets\materials',
  'game\assets\audio',
  'game\assets\textures'
)
foreach ($folder in $folders) {
  New-Item -ItemType File -Force -Path "$folder\.gitkeep" | Out-Null
}
```

Expected: `.gitkeep` files exist in empty folders.

- [ ] **Step 3: Verify folder skeleton**

Run:

```powershell
rg --files game
```

Expected: output includes `game\scenes\boot`, scene folders through files created later, and `.gitkeep` files in empty architecture folders.

- [ ] **Step 4: Commit folder skeleton**

Run:

```powershell
git add game
git commit -m "Create Godot folder architecture"
```

Expected: commit succeeds.

## Task 2: Add Core Autoload Scripts

**Files:**
- Create: `game/scripts/core/project_paths.gd`
- Create: `game/scripts/core/game_state.gd`
- Create: `game/scripts/core/scene_loader.gd`
- Create: `game/scripts/campaign/campaign_state.gd`
- Create: `game/scripts/campaign/world_clock.gd`
- Create: `game/scripts/resources/resource_wallet.gd`

- [ ] **Step 1: Create `project_paths.gd`**

Write `game/scripts/core/project_paths.gd`:

```gdscript
extends Node

const BOOT := "res://scenes/boot/Boot.tscn"
const BASE_MENU := "res://scenes/base/BaseMenu.tscn"
const WORLD_MAP := "res://scenes/campaign/WorldMap.tscn"
const LOADOUT_MENU := "res://scenes/base/LoadoutMenu.tscn"
const EXPEDITION_ROOT := "res://scenes/expedition/ExpeditionRoot.tscn"
const COMBAT_ROOM := "res://scenes/rooms/CombatRoom.tscn"
const MISSION_RESULT := "res://scenes/campaign/MissionResult.tscn"
```

- [ ] **Step 2: Create `world_clock.gd`**

Write `game/scripts/campaign/world_clock.gd`:

```gdscript
extends Node

signal day_changed(current_day: int)

var current_day: int = 1

func reset() -> void:
	current_day = 1
	day_changed.emit(current_day)

func advance_days(days: int) -> void:
	if days <= 0:
		return
	current_day += days
	day_changed.emit(current_day)
```

- [ ] **Step 3: Create `resource_wallet.gd`**

Write `game/scripts/resources/resource_wallet.gd`:

```gdscript
extends Node

const FOOD := "food"
const ORE := "ore"
const SOUL_ENERGY := "soul_energy"
const PEOPLE := "people"
const RENOWN := "renown"
const INFLUENCE := "influence"

var values: Dictionary = {
	FOOD: 0,
	ORE: 0,
	SOUL_ENERGY: 0,
	PEOPLE: 0,
	RENOWN: 0,
	INFLUENCE: 0,
}

func reset() -> void:
	for key in values.keys():
		values[key] = 0

func add(resource_id: String, amount: int) -> void:
	values[resource_id] = get_amount(resource_id) + amount

func get_amount(resource_id: String) -> int:
	return int(values.get(resource_id, 0))
```

- [ ] **Step 4: Create `campaign_state.gd`**

Write `game/scripts/campaign/campaign_state.gd`:

```gdscript
extends Node

enum TerritoryStatus {
	OCCUPIED,
	AVAILABLE,
	IN_EXPEDITION,
	LIBERATED,
	THREATENED,
}

var territories: Dictionary = {}
var first_liberation_completed: bool = false

func reset() -> void:
	territories.clear()
	first_liberation_completed = false

func set_territory_status(territory_id: String, status: TerritoryStatus) -> void:
	territories[territory_id] = status
	if status == TerritoryStatus.LIBERATED:
		first_liberation_completed = true

func get_territory_status(territory_id: String) -> TerritoryStatus:
	return territories.get(territory_id, TerritoryStatus.OCCUPIED)
```

- [ ] **Step 5: Create `game_state.gd`**

Write `game/scripts/core/game_state.gd`:

```gdscript
extends Node

var has_active_campaign: bool = false

func new_campaign() -> void:
	has_active_campaign = true
	if has_node("/root/WorldClock"):
		get_node("/root/WorldClock").reset()
	if has_node("/root/ResourceWallet"):
		get_node("/root/ResourceWallet").reset()
	if has_node("/root/CampaignState"):
		get_node("/root/CampaignState").reset()
```

- [ ] **Step 6: Create `scene_loader.gd`**

Write `game/scripts/core/scene_loader.gd`:

```gdscript
extends Node

func change_scene(scene_path: String) -> void:
	var tree := get_tree()
	if tree == null:
		return
	tree.change_scene_to_file(scene_path)
```

- [ ] **Step 7: Verify GDScript files are discoverable**

Run:

```powershell
rg --files game\scripts
```

Expected: output includes all six scripts.

- [ ] **Step 8: Commit core scripts**

Run:

```powershell
git add game\scripts
git commit -m "Add core project state scaffolding"
```

Expected: commit succeeds.

## Task 3: Add Placeholder Root Scenes

**Files:**
- Create: `game/scenes/boot/Boot.tscn`
- Create: `game/scenes/base/BaseMenu.tscn`
- Create: `game/scenes/campaign/WorldMap.tscn`
- Create: `game/scenes/base/LoadoutMenu.tscn`
- Create: `game/scenes/expedition/ExpeditionRoot.tscn`
- Create: `game/scenes/rooms/CombatRoom.tscn`
- Create: `game/scenes/campaign/MissionResult.tscn`

- [ ] **Step 1: Create `Boot.tscn`**

Write `game/scenes/boot/Boot.tscn`:

```ini
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/core/boot.gd" id="1_boot"]

[node name="Boot" type="Node"]
script = ExtResource("1_boot")
```

- [ ] **Step 2: Create `boot.gd`**

Write `game/scripts/core/boot.gd`:

```gdscript
extends Node

func _ready() -> void:
	if has_node("/root/SceneLoader"):
		get_node("/root/SceneLoader").change_scene("res://scenes/base/BaseMenu.tscn")
```

- [ ] **Step 3: Create `BaseMenu.tscn`**

Write `game/scenes/base/BaseMenu.tscn`:

```ini
[gd_scene format=3]

[node name="BaseMenu" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0

[node name="Title" type="Label" parent="."]
layout_mode = 1
offset_left = 32.0
offset_top = 32.0
offset_right = 420.0
offset_bottom = 72.0
text = "Survails Base"
```

- [ ] **Step 4: Create `WorldMap.tscn`**

Write `game/scenes/campaign/WorldMap.tscn`:

```ini
[gd_scene format=3]

[node name="WorldMap" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0

[node name="Title" type="Label" parent="."]
layout_mode = 1
offset_left = 32.0
offset_top = 32.0
offset_right = 420.0
offset_bottom = 72.0
text = "World Map"
```

- [ ] **Step 5: Create `LoadoutMenu.tscn`**

Write `game/scenes/base/LoadoutMenu.tscn`:

```ini
[gd_scene format=3]

[node name="LoadoutMenu" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0

[node name="Title" type="Label" parent="."]
layout_mode = 1
offset_left = 32.0
offset_top = 32.0
offset_right = 420.0
offset_bottom = 72.0
text = "Loadout"
```

- [ ] **Step 6: Create `ExpeditionRoot.tscn`**

Write `game/scenes/expedition/ExpeditionRoot.tscn`:

```ini
[gd_scene format=3]

[node name="ExpeditionRoot" type="Node"]
```

- [ ] **Step 7: Create `CombatRoom.tscn`**

Write `game/scenes/rooms/CombatRoom.tscn`:

```ini
[gd_scene format=3]

[node name="CombatRoom" type="Node3D"]

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]

[node name="DirectionalLight3D" type="DirectionalLight3D" parent="."]
transform = Transform3D(0.707107, -0.353553, 0.612372, 0, 0.866025, 0.5, -0.707107, -0.353553, 0.612372, 0, 6, 0)

[node name="Camera3D" type="Camera3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 0.707107, 0.707107, 0, -0.707107, 0.707107, 0, 10, 10)
current = true
```

- [ ] **Step 8: Create `MissionResult.tscn`**

Write `game/scenes/campaign/MissionResult.tscn`:

```ini
[gd_scene format=3]

[node name="MissionResult" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0

[node name="Title" type="Label" parent="."]
layout_mode = 1
offset_left = 32.0
offset_top = 32.0
offset_right = 420.0
offset_bottom = 72.0
text = "Mission Result"
```

- [ ] **Step 9: Verify scene files are discoverable**

Run:

```powershell
rg --files game\scenes
```

Expected: output includes all seven root scenes.

- [ ] **Step 10: Commit placeholder scenes**

Run:

```powershell
git add game\scenes game\scripts\core\boot.gd
git commit -m "Add root scene placeholders"
```

Expected: commit succeeds.

## Task 4: Register Main Scene And Autoloads

**Files:**
- Modify: `game/project.godot`

- [ ] **Step 1: Update `project.godot` application section**

Modify `game/project.godot` so `[application]` contains:

```ini
[application]

config/name="Survails"
run/main_scene="res://scenes/boot/Boot.tscn"
config/features=PackedStringArray("4.6", "Forward Plus")
config/icon="res://icon.svg"
```

- [ ] **Step 2: Add autoload entries**

Add this section to `game/project.godot`:

```ini
[autoload]

ProjectPaths="*res://scripts/core/project_paths.gd"
GameState="*res://scripts/core/game_state.gd"
SceneLoader="*res://scripts/core/scene_loader.gd"
CampaignState="*res://scripts/campaign/campaign_state.gd"
WorldClock="*res://scripts/campaign/world_clock.gd"
ResourceWallet="*res://scripts/resources/resource_wallet.gd"
```

- [ ] **Step 3: Verify project configuration references exist**

Run:

```powershell
rg -n "run/main_scene|autoload|GameState|SceneLoader|CampaignState|WorldClock|ResourceWallet" game\project.godot
```

Expected: output includes the main scene and all autoload names.

- [ ] **Step 4: Commit project registration**

Run:

```powershell
git add game\project.godot
git commit -m "Register project entrypoint and autoloads"
```

Expected: commit succeeds.

## Task 5: Add Architecture README

**Files:**
- Create: `game/README.md`

- [ ] **Step 1: Create `game/README.md`**

Write:

```markdown
# Survails Godot Project

This folder contains the Godot game project.

## Folder Guide

- `scenes/boot`: initial entrypoint scenes.
- `scenes/base`: base menu and loadout UI scenes.
- `scenes/campaign`: world map and campaign result UI scenes.
- `scenes/expedition`: expedition flow scenes.
- `scenes/rooms`: combat room scenes and future room templates.
- `scenes/player`: player scenes.
- `scenes/enemies`: enemy scenes.
- `scenes/abilities`: gameplay ability scenes.
- `scenes/vfx`: visual effect scenes.
- `scripts/core`: global and cross-cutting scripts.
- `scripts/campaign`: campaign state, world time, and territory logic.
- `scripts/resources`: resource wallet and resource-related code.
- `resources`: Godot Resource data.
- `assets`: imported or authored art, audio, and texture assets.

For project context, start with `../docs/project-context.md`.
```

- [ ] **Step 2: Verify README exists**

Run:

```powershell
Test-Path game\README.md
```

Expected: `True`

- [ ] **Step 3: Commit README**

Run:

```powershell
git add game\README.md
git commit -m "Document Godot project folders"
```

Expected: commit succeeds.

## Task 6: Final Verification

**Files:**
- Verify all files created or modified in previous tasks.

- [ ] **Step 1: Check working tree**

Run:

```powershell
git status --short
```

Expected: no output.

- [ ] **Step 2: Check expected files**

Run:

```powershell
rg --files game docs/superpowers/plans
```

Expected: output includes:

```text
game\project.godot
game\scenes\boot\Boot.tscn
game\scenes\base\BaseMenu.tscn
game\scenes\base\LoadoutMenu.tscn
game\scenes\campaign\WorldMap.tscn
game\scenes\campaign\MissionResult.tscn
game\scenes\expedition\ExpeditionRoot.tscn
game\scenes\rooms\CombatRoom.tscn
game\scripts\core\game_state.gd
game\scripts\core\scene_loader.gd
game\scripts\core\project_paths.gd
game\scripts\core\boot.gd
game\scripts\campaign\campaign_state.gd
game\scripts\campaign\world_clock.gd
game\scripts\resources\resource_wallet.gd
game\README.md
docs\superpowers\plans\2026-05-29-file-architecture.md
```

- [ ] **Step 3: Optional editor verification**

Open the Godot project in the editor and confirm `Boot.tscn` loads. If the editor rewrites `.godot` cache files, do not commit `.godot` cache output unless intentionally required.

## Self-Review

- Spec coverage: the plan creates the folder structure from `overview.md`, the scene roots from `scene-flow.md`, and the first minimal global systems needed by `vertical-slice.md`.
- Scope control: the plan does not implement combat, inventory, procedural rooms, saves, or UI behavior beyond placeholders.
- Placeholder scan: no unfinished marker or undefined implementation task remains.
- Type consistency: autoload names match the scripts and `project.godot` entries.
