# Inventory Equipment Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the first working inventory/equipment slice: chest loot, backpack, equipment UI, comparison, defense/weight stats, pause access, base access, and save integration.

**Architecture:** Keep item definitions as code data for this prototype, store only item IDs in saves, and expose runtime inventory through an `InventoryManager` autoload. UI is built in GDScript like the current HUD/base prototype, while 3D chest interaction stays in a focused controller.

**Tech Stack:** Godot 4.6 GDScript, JSON profile saves through `SaveManager`, code-built `Control` UI, generated 3D arena objects.

---

## Files

- Create: `game/scripts/items/item_database.gd` - static test item definitions and helper lookups.
- Create: `game/scripts/inventory/inventory_manager.gd` - backpack/equipment state, stats, save import/export.
- Create: `game/scripts/ui/inventory_window.gd` - modal character/backpack UI.
- Create: `game/scripts/ui/pause_menu.gd` - expedition pause menu and language settings.
- Create: `game/scripts/loot/chest_controller.gd` - 3D chest visuals, range detection, `F` interaction, loot grant.
- Create: `tools/verify_inventory_system.ps1` - architecture verification for the slice.
- Modify: `game/project.godot` - add `InventoryManager` autoload and input actions.
- Modify: `game/scripts/save/save_manager.gd` - default save fields, migration, inventory autosave API.
- Modify: `game/scripts/base/base_scene.gd` - add inventory button and open inventory UI.
- Modify: `game/scripts/expedition/test_expedition.gd` - add pause menu, inventory UI, chest hookup.
- Modify: `game/scripts/rooms/test_level_generator.gd` - spawn chests in generated arena.
- Modify: `game/scripts/combat/health.gd` - optional defense-aware damage method.
- Modify: `game/scripts/enemy/enemy_controller.gd` - apply defense when damaging player.
- Modify: `docs/project-context.md` - already references inventory docs; keep current.
- Modify: `docs/architecture/inventory-systems.md` - update with implementation details.
- Modify: `docs/architecture/save-systems.md` - add inventory/equipment saved fields.
- Modify: `docs/architecture/expedition-systems.md` - add chest and pause menu behavior.
- Modify: `docs/architecture/combat-systems.md` - add defense formula integration.

---

### Task 1: Verification Skeleton For Inventory

**Files:**
- Create: `tools/verify_inventory_system.ps1`

- [ ] **Step 1: Add failing verification script**

Create `tools/verify_inventory_system.ps1`:

```powershell
$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scripts/items/item_database.gd",
    "game/scripts/inventory/inventory_manager.gd",
    "game/scripts/ui/inventory_window.gd",
    "game/scripts/ui/pause_menu.gd",
    "game/scripts/loot/chest_controller.gd",
    "docs/architecture/inventory-systems.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing inventory-system file: $file"
    }
}

function Assert-Contains($file, $needle) {
    $content = Get-Content $file -Raw
    if ($content -notmatch [regex]::Escape($needle)) {
        throw "$file does not contain expected content: $needle"
    }
}

Assert-Contains "game/project.godot" 'InventoryManager="*res://scripts/inventory/inventory_manager.gd"'
Assert-Contains "game/project.godot" 'interact='
Assert-Contains "game/scripts/items/item_database.gd" 'class_name ItemDatabase'
Assert-Contains "game/scripts/items/item_database.gd" '"defense"'
Assert-Contains "game/scripts/items/item_database.gd" '"weight"'
Assert-Contains "game/scripts/inventory/inventory_manager.gd" 'signal inventory_changed'
Assert-Contains "game/scripts/inventory/inventory_manager.gd" 'func add_item'
Assert-Contains "game/scripts/inventory/inventory_manager.gd" 'func equip_item'
Assert-Contains "game/scripts/inventory/inventory_manager.gd" 'func get_equipped_defense'
Assert-Contains "game/scripts/save/save_manager.gd" '"inventory"'
Assert-Contains "game/scripts/save/save_manager.gd" '"equipment"'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'class_name InventoryWindow'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'BackpackGrid'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'EquipmentPanel'
Assert-Contains "game/scripts/ui/pause_menu.gd" 'class_name ExpeditionPauseMenu'
Assert-Contains "game/scripts/ui/pause_menu.gd" 'SettingsPanel'
Assert-Contains "game/scripts/loot/chest_controller.gd" 'class_name ChestController'
Assert-Contains "game/scripts/loot/chest_controller.gd" 'InventoryManager.add_item'
Assert-Contains "game/scripts/rooms/test_level_generator.gd" 'ChestController'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'InventoryManager.get_equipped_defense'

Write-Host "Inventory system verification passed."
```

- [ ] **Step 2: Run verification and confirm it fails**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_inventory_system.ps1
```

Expected: failure because inventory files do not exist yet.

- [ ] **Step 3: Commit verification skeleton**

```powershell
git add tools\verify_inventory_system.ps1
git commit -m "Add inventory system verification"
```

---

### Task 2: Item Data And Inventory Manager

**Files:**
- Create: `game/scripts/items/item_database.gd`
- Create: `game/scripts/inventory/inventory_manager.gd`
- Modify: `game/project.godot`

- [ ] **Step 1: Create item database**

Create `game/scripts/items/item_database.gd`:

```gdscript
extends Node
class_name ItemDatabase

const SLOT_WEAPON := "weapon"
const SLOT_ARMOR := "armor"
const SLOT_BOOTS := "boots"
const SLOT_ACCESSORY := "accessory"

const ITEMS := {
	"red_armor": {
		"name": "Красная броня",
		"description": "Учебная броня: заметная защита и умеренный вес.",
		"slot": SLOT_ARMOR,
		"icon_color": Color(0.85, 0.18, 0.12, 1.0),
		"defense": 2,
		"weight": 3
	},
	"blue_armor": {
		"name": "Синяя тяжелая броня",
		"description": "Тяжелый тестовый доспех с высокой защитой.",
		"slot": SLOT_ARMOR,
		"icon_color": Color(0.15, 0.35, 0.95, 1.0),
		"defense": 4,
		"weight": 6
	},
	"green_boots": {
		"name": "Зеленые сапоги",
		"description": "Легкие сапоги для проверки слота обуви.",
		"slot": SLOT_BOOTS,
		"icon_color": Color(0.18, 0.75, 0.28, 1.0),
		"defense": 1,
		"weight": 1
	},
	"yellow_sword": {
		"name": "Желтый меч",
		"description": "Оружейный плейсхолдер. Сейчас не влияет на урон.",
		"slot": SLOT_WEAPON,
		"icon_color": Color(0.95, 0.78, 0.18, 1.0),
		"defense": 0,
		"weight": 2
	},
	"white_charm": {
		"name": "Белый оберег",
		"description": "Аксессуар-заготовка для будущей магии.",
		"slot": SLOT_ACCESSORY,
		"icon_color": Color(0.92, 0.92, 0.86, 1.0),
		"defense": 1,
		"weight": 0
	}
}

static func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, {})

static func get_all_item_ids() -> Array:
	return ITEMS.keys()

static func get_random_item_id() -> String:
	var ids := get_all_item_ids()
	if ids.is_empty():
		return ""
	return ids[randi_range(0, ids.size() - 1)]
```

- [ ] **Step 2: Create inventory manager**

Create `game/scripts/inventory/inventory_manager.gd`:

```gdscript
extends Node

signal inventory_changed

const DEFAULT_EQUIPMENT := {
	"weapon": "",
	"armor": "",
	"boots": "",
	"accessory": ""
}

var backpack: Array[String] = []
var equipment := DEFAULT_EQUIPMENT.duplicate()

func _ready() -> void:
	if SaveManager.has_active_profile():
		load_from_profile(SaveManager.active_profile)
	SaveManager.active_profile_changed.connect(load_from_profile)

func add_item(item_id: String) -> void:
	if ItemDatabase.get_item(item_id).is_empty():
		return
	backpack.append(item_id)
	_persist()

func equip_item(backpack_index: int, target_slot: String) -> bool:
	if backpack_index < 0 or backpack_index >= backpack.size():
		return false
	var item_id := backpack[backpack_index]
	var item := ItemDatabase.get_item(item_id)
	if item.is_empty() or str(item.get("slot", "")) != target_slot:
		return false
	backpack.remove_at(backpack_index)
	var old_item_id := str(equipment.get(target_slot, ""))
	equipment[target_slot] = item_id
	if old_item_id != "":
		backpack.append(old_item_id)
	_persist()
	return true

func unequip_item(slot: String) -> bool:
	var old_item_id := str(equipment.get(slot, ""))
	if old_item_id == "":
		return false
	equipment[slot] = ""
	backpack.append(old_item_id)
	_persist()
	return true

func get_equipped_defense() -> int:
	var total := 0
	for item_id in equipment.values():
		var item := ItemDatabase.get_item(str(item_id))
		total += int(item.get("defense", 0))
	return total

func get_equipped_weight() -> int:
	var total := 0
	for item_id in equipment.values():
		var item := ItemDatabase.get_item(str(item_id))
		total += int(item.get("weight", 0))
	return total

func export_save_data() -> Dictionary:
	return {
		"inventory": backpack.duplicate(),
		"equipment": equipment.duplicate()
	}

func load_from_profile(profile: Dictionary) -> void:
	backpack.clear()
	for item_id in profile.get("inventory", []):
		if not ItemDatabase.get_item(str(item_id)).is_empty():
			backpack.append(str(item_id))
	equipment = DEFAULT_EQUIPMENT.duplicate()
	var saved_equipment: Dictionary = profile.get("equipment", {})
	for slot in DEFAULT_EQUIPMENT.keys():
		var item_id := str(saved_equipment.get(slot, ""))
		var item := ItemDatabase.get_item(item_id)
		if not item.is_empty() and str(item.get("slot", "")) == slot:
			equipment[slot] = item_id
	inventory_changed.emit()

func _persist() -> void:
	if SaveManager.has_active_profile():
		SaveManager.set_inventory_state(backpack, equipment)
	inventory_changed.emit()
```

- [ ] **Step 3: Register autoloads**

Modify `[autoload]` in `game/project.godot` so item database is available before inventory manager:

```ini
ItemDatabase="*res://scripts/items/item_database.gd"
InventoryManager="*res://scripts/inventory/inventory_manager.gd"
```

- [ ] **Step 4: Run inventory verification**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_inventory_system.ps1
```

Expected: still fails because save/UI/chest pieces are not implemented yet.

- [ ] **Step 5: Commit item manager layer**

```powershell
git add game\scripts\items\item_database.gd game\scripts\inventory\inventory_manager.gd game\project.godot
git commit -m "Add item database and inventory manager"
```

---

### Task 3: Save Integration

**Files:**
- Modify: `game/scripts/save/save_manager.gd`
- Modify: `docs/architecture/save-systems.md`

- [ ] **Step 1: Add default inventory fields**

In `_create_default_profile`, include:

```gdscript
"inventory": [],
"equipment": {
	"weapon": "",
	"armor": "",
	"boots": "",
	"accessory": ""
},
```

- [ ] **Step 2: Add profile migration**

Add this method to `SaveManager`:

```gdscript
func _normalize_profile(profile: Dictionary) -> Dictionary:
	if not profile.has("inventory") or typeof(profile["inventory"]) != TYPE_ARRAY:
		profile["inventory"] = []
	if not profile.has("equipment") or typeof(profile["equipment"]) != TYPE_DICTIONARY:
		profile["equipment"] = {
			"weapon": "",
			"armor": "",
			"boots": "",
			"accessory": ""
		}
	for slot in ["weapon", "armor", "boots", "accessory"]:
		if not profile["equipment"].has(slot):
			profile["equipment"][slot] = ""
	return profile
```

Call it after loading JSON and after creating defaults:

```gdscript
active_profile = _normalize_profile(parsed)
```

and:

```gdscript
active_profile = _normalize_profile(_create_default_profile(slot_id))
```

- [ ] **Step 3: Add inventory save API**

Add:

```gdscript
func set_inventory_state(inventory: Array, equipment: Dictionary) -> void:
	if not has_active_profile():
		return
	active_profile["inventory"] = inventory.duplicate()
	active_profile["equipment"] = equipment.duplicate()
	save_active_profile()
```

- [ ] **Step 4: Update save docs**

In `docs/architecture/save-systems.md`, add `inventory` and `equipment` to saved fields and describe that profile saves store item IDs.

- [ ] **Step 5: Run checks**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_save_system.ps1
powershell -ExecutionPolicy Bypass -File tools\verify_inventory_system.ps1
```

Expected: save check passes; inventory check still fails on UI/chests.

- [ ] **Step 6: Commit save integration**

```powershell
git add game\scripts\save\save_manager.gd docs\architecture\save-systems.md
git commit -m "Persist inventory and equipment"
```

---

### Task 4: Inventory Window UI

**Files:**
- Create: `game/scripts/ui/inventory_window.gd`
- Modify: `game/scripts/base/base_scene.gd`

- [ ] **Step 1: Create inventory window**

Create `game/scripts/ui/inventory_window.gd` with `class_name InventoryWindow`.

Key structure:

```gdscript
extends CanvasLayer
class_name InventoryWindow

signal closed

var _root: Control
var _backpack_grid: GridContainer
var _equipment_panel: VBoxContainer
var _details_label: Label
var _stats_label: Label
var _selected_backpack_index := -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_refresh()
	InventoryManager.inventory_changed.connect(_refresh)

func open() -> void:
	visible = true
	_refresh()

func close() -> void:
	visible = false
	closed.emit()
```

Build names required by verification:

```gdscript
_backpack_grid.name = "BackpackGrid"
_equipment_panel.name = "EquipmentPanel"
```

Backpack item buttons:

```gdscript
button.text = item.get("name", item_id)
button.modulate = item.get("icon_color", Color.WHITE)
button.pressed.connect(func(): _select_backpack_item(index))
```

Equipment buttons:

```gdscript
button.text = "%s: %s" % [slot, item_name]
button.pressed.connect(func(): _try_equip_selected(slot))
```

Comparison text:

```gdscript
var delta_defense := int(item.get("defense", 0)) - int(current_item.get("defense", 0))
var delta_weight := int(item.get("weight", 0)) - int(current_item.get("weight", 0))
_details_label.text = "%s\n%s\nЗащита: %d (%+d)\nВес: %d (%+d)" % [
	item.get("name", item_id),
	item.get("description", ""),
	item.get("defense", 0),
	delta_defense,
	item.get("weight", 0),
	delta_weight
]
```

For this first UI implementation, clicking an item selects it and clicking a compatible equipment slot equips it. True mouse drag/drop can be added in a follow-up once the data path is proven.

- [ ] **Step 2: Add inventory button to base**

In `game/scripts/base/base_scene.gd`, preload and create the window:

```gdscript
const InventoryWindowScene := preload("res://scripts/ui/inventory_window.gd")

var _inventory_window: InventoryWindow
```

Add a button:

```gdscript
func _build_inventory_button() -> void:
	var button := Button.new()
	button.name = "InventoryButton"
	button.text = "Инвентарь"
	button.offset_left = 32.0
	button.offset_top = 112.0
	button.offset_right = 220.0
	button.offset_bottom = 156.0
	button.pressed.connect(_open_inventory)
	add_child(button)
```

Open:

```gdscript
func _open_inventory() -> void:
	if _inventory_window == null:
		_inventory_window = InventoryWindowScene.new() as InventoryWindow
		add_child(_inventory_window)
	_inventory_window.open()
```

- [ ] **Step 3: Run checks**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_inventory_system.ps1
```

Expected: still fails on pause/chest/damage markers.

- [ ] **Step 4: Commit inventory UI**

```powershell
git add game\scripts\ui\inventory_window.gd game\scripts\base\base_scene.gd
git commit -m "Add inventory window UI"
```

---

### Task 5: Expedition Pause Menu And Settings

**Files:**
- Create: `game/scripts/ui/pause_menu.gd`
- Modify: `game/scripts/expedition/test_expedition.gd`

- [ ] **Step 1: Create pause menu script**

Create `game/scripts/ui/pause_menu.gd`:

```gdscript
extends CanvasLayer
class_name ExpeditionPauseMenu

signal inventory_requested

var _root: Control
var _settings_panel: VBoxContainer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false

func open() -> void:
	visible = true
	get_tree().paused = true

func close() -> void:
	visible = false
	get_tree().paused = false

func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var panel := VBoxContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -160.0
	panel.offset_top = -140.0
	panel.offset_right = 160.0
	panel.offset_bottom = 140.0
	_root.add_child(panel)

	var continue_button := Button.new()
	continue_button.text = "Продолжить"
	continue_button.pressed.connect(close)
	panel.add_child(continue_button)

	var inventory_button := Button.new()
	inventory_button.text = "Инвентарь"
	inventory_button.pressed.connect(inventory_requested.emit)
	panel.add_child(inventory_button)

	var settings_button := Button.new()
	settings_button.text = "Настройки"
	settings_button.pressed.connect(_show_settings)
	panel.add_child(settings_button)

	_settings_panel = VBoxContainer.new()
	_settings_panel.name = "SettingsPanel"
	_settings_panel.visible = false
	panel.add_child(_settings_panel)

	var ru_button := Button.new()
	ru_button.text = "Русский"
	ru_button.pressed.connect(func(): TranslationServer.set_locale("ru"))
	_settings_panel.add_child(ru_button)

	var en_button := Button.new()
	en_button.text = "English"
	en_button.pressed.connect(func(): TranslationServer.set_locale("en"))
	_settings_panel.add_child(en_button)

func _show_settings() -> void:
	_settings_panel.visible = true
```

- [ ] **Step 2: Wire pause menu into expedition**

In `game/scripts/expedition/test_expedition.gd`, add:

```gdscript
const InventoryWindowScene := preload("res://scripts/ui/inventory_window.gd")
const ExpeditionPauseMenuScene := preload("res://scripts/ui/pause_menu.gd")

var _inventory_window: InventoryWindow
var _pause_menu: ExpeditionPauseMenu
```

In `_setup_combat()` or `_ready()`:

```gdscript
_pause_menu = ExpeditionPauseMenuScene.new() as ExpeditionPauseMenu
_pause_menu.inventory_requested.connect(_open_inventory_from_pause)
add_child(_pause_menu)
```

Add input handling:

```gdscript
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _pause_menu != null and not _combat_finished:
		if get_tree().paused:
			_pause_menu.close()
		else:
			_pause_menu.open()
```

Open inventory:

```gdscript
func _open_inventory_from_pause() -> void:
	if _inventory_window == null:
		_inventory_window = InventoryWindowScene.new() as InventoryWindow
		add_child(_inventory_window)
	_inventory_window.open()
```

- [ ] **Step 3: Run checks**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_inventory_system.ps1
```

Expected: still fails on chest/damage markers.

- [ ] **Step 4: Commit pause menu**

```powershell
git add game\scripts\ui\pause_menu.gd game\scripts\expedition\test_expedition.gd
git commit -m "Add expedition pause inventory menu"
```

---

### Task 6: Chests And Level Spawning

**Files:**
- Create: `game/scripts/loot/chest_controller.gd`
- Modify: `game/scripts/rooms/test_level_generator.gd`
- Modify: `game/project.godot`
- Modify: `docs/architecture/expedition-systems.md`

- [ ] **Step 1: Add interact input**

In `game/project.godot`, add an input action:

```ini
interact={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":70,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
```

- [ ] **Step 2: Create chest controller**

Create `game/scripts/loot/chest_controller.gd`:

```gdscript
extends StaticBody3D
class_name ChestController

@export var interact_radius := 2.4

var _opened := false
var _closed_material := StandardMaterial3D.new()
var _opened_material := StandardMaterial3D.new()
var _mesh_instance: MeshInstance3D

func _ready() -> void:
	add_to_group("chests")
	_closed_material.albedo_color = Color(0.45, 0.24, 0.08, 1.0)
	_opened_material.albedo_color = Color(0.16, 0.12, 0.09, 1.0)
	_build_visuals()

func _unhandled_input(event: InputEvent) -> void:
	if _opened or not event.is_action_pressed("interact"):
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	if player.global_position.distance_to(global_position) > interact_radius:
		return
	_open()

func _open() -> void:
	_opened = true
	var item_id := ItemDatabase.get_random_item_id()
	InventoryManager.add_item(item_id)
	if _mesh_instance != null:
		_mesh_instance.material_override = _opened_material

func _build_visuals() -> void:
	_mesh_instance = MeshInstance3D.new()
	_mesh_instance.name = "ChestMesh"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.2, 0.8, 0.9)
	_mesh_instance.mesh = mesh
	_mesh_instance.material_override = _closed_material
	_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(_mesh_instance)

	var shape := BoxShape3D.new()
	shape.size = Vector3(1.2, 0.8, 0.9)
	var collision := CollisionShape3D.new()
	collision.name = "ChestCollision"
	collision.shape = shape
	add_child(collision)
```

- [ ] **Step 3: Spawn chests in generator**

In `game/scripts/rooms/test_level_generator.gd`, add:

```gdscript
const ChestControllerScene := preload("res://scripts/loot/chest_controller.gd")

@export var chest_positions: Array[Vector3] = [
	Vector3(-18.0, 0.6, -14.0),
	Vector3(16.0, 0.6, 12.0),
	Vector3(-10.0, 0.6, 20.0)
]
```

Call after trees:

```gdscript
_add_chests()
```

Add:

```gdscript
func _add_chests() -> void:
	for chest_position in chest_positions:
		var chest := ChestControllerScene.new() as ChestController
		chest.name = "Chest"
		add_child(chest)
		chest.global_position = chest_position
```

- [ ] **Step 4: Update expedition docs**

Add chest behavior to `docs/architecture/expedition-systems.md`.

- [ ] **Step 5: Run checks**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_inventory_system.ps1
powershell -ExecutionPolicy Bypass -File tools\verify_generated_level.ps1
```

Expected: inventory check still fails only on damage marker if Task 7 is not done.

- [ ] **Step 6: Commit chest spawning**

```powershell
git add game\scripts\loot\chest_controller.gd game\scripts\rooms\test_level_generator.gd game\project.godot docs\architecture\expedition-systems.md
git commit -m "Add expedition loot chests"
```

---

### Task 7: Defense Applied To Damage

**Files:**
- Modify: `game/scripts/enemy/enemy_controller.gd`
- Modify: `docs/architecture/combat-systems.md`
- Modify: `docs/architecture/inventory-systems.md`

- [ ] **Step 1: Apply defense in enemy damage path**

In `game/scripts/enemy/enemy_controller.gd`, change `_damage_player()`:

```gdscript
func _damage_player() -> void:
	if player == null:
		return
	var player_health := player.get_node_or_null("Health")
	if player_health != null and player_health.has_method("apply_damage"):
		var final_damage := maxi(1, contact_damage - InventoryManager.get_equipped_defense())
		player_health.apply_damage(final_damage)
```

If enemy projectiles currently apply damage directly in `enemy_projectile.gd`, add the same reduction there for target group `"player"`:

```gdscript
var final_damage := damage
if target_group == "player":
	final_damage = maxi(1, damage - InventoryManager.get_equipped_defense())
health.apply_damage(final_damage)
```

- [ ] **Step 2: Document combat formula**

In `docs/architecture/combat-systems.md`, add:

```text
Equipped defense reduces incoming enemy damage with:
final_damage = max(1, incoming_damage - InventoryManager.get_equipped_defense())
```

- [ ] **Step 3: Run checks**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_inventory_system.ps1
powershell -ExecutionPolicy Bypass -File tools\verify_gameplay_combat.ps1
```

Expected: inventory and combat verification pass.

- [ ] **Step 4: Commit defense integration**

```powershell
git add game\scripts\enemy\enemy_controller.gd game\scripts\combat\enemy_projectile.gd docs\architecture\combat-systems.md docs\architecture\inventory-systems.md
git commit -m "Apply equipped defense to enemy damage"
```

---

### Task 8: Final Documentation And Regression Verification

**Files:**
- Modify: `docs/architecture/inventory-systems.md`
- Modify: `docs/architecture/save-systems.md`
- Modify: `docs/architecture/expedition-systems.md`
- Modify: `docs/architecture/combat-systems.md`
- Modify: `docs/architecture/ui-localization-display.md`

- [ ] **Step 1: Ensure docs describe actual implementation**

Confirm these points are documented:

```text
inventory manager is an autoload
items are ID-backed definitions
profile saves inventory/equipment
base has inventory access
expedition pause menu opens inventory/settings
chests open with F
defense formula is flat reduction
weight is display-only
```

- [ ] **Step 2: Run full relevant verification**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_inventory_system.ps1
powershell -ExecutionPolicy Bypass -File tools\verify_save_system.ps1
powershell -ExecutionPolicy Bypass -File tools\verify_gameplay_combat.ps1
powershell -ExecutionPolicy Bypass -File tools\verify_generated_level.ps1
powershell -ExecutionPolicy Bypass -File tools\verify_first_flow.ps1
powershell -ExecutionPolicy Bypass -File tools\verify_player_control.ps1
powershell -ExecutionPolicy Bypass -File tools\verify_localization_display.ps1
git diff --check
```

Expected: every PowerShell verification exits with code `0`; `git diff --check` has no whitespace errors.

- [ ] **Step 3: Inspect git status**

Run:

```powershell
git status --short --branch
```

Expected: only intended doc or verification changes remain before final commit.

- [ ] **Step 4: Commit final docs if needed**

```powershell
git add docs\architecture\inventory-systems.md docs\architecture\save-systems.md docs\architecture\expedition-systems.md docs\architecture\combat-systems.md docs\architecture\ui-localization-display.md
git commit -m "Document inventory implementation"
```

Skip this commit if all documentation was already committed in earlier tasks and the tree is clean.

---

## Self-Review

Spec coverage:

- Backpack and character equipment window: Task 4.
- Item descriptions and comparison: Task 4.
- Defense and equipped weight stats: Tasks 2, 4, 7.
- Save between scenes: Task 3.
- Base inventory access: Task 4.
- Expedition `Esc` menu with continue/inventory/settings: Task 5.
- Language selection in settings: Task 5.
- Chests generated on level and opened with `F`: Task 6.
- Loot as colored cube item placeholders: Tasks 2 and 4.
- Defense formula: Task 7.
- Documentation updates: Tasks 3, 6, 7, 8.

No placeholders are intentionally left. The first UI uses click-select then click-slot equip as a deliberate first implementation step, with true drag/drop left for the next UI refinement after the inventory data path works.
