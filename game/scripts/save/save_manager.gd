extends Node

signal active_profile_changed(profile: Dictionary)
signal money_changed(money: int)

const SLOT_COUNT := 3
const SAVE_DIR := "user://saves"
const ACTIVE_SLOT_PATH := "user://saves/active_slot.json"
const SAVE_VERSION := 1

var active_slot_id := 0
var active_profile: Dictionary = {}

func _ready() -> void:
	_ensure_save_dir()
	load_last_active_profile()

func create_profile(slot_id: int) -> Dictionary:
	_validate_slot(slot_id)
	active_slot_id = slot_id
	active_profile = _normalize_profile(_create_default_profile(slot_id))
	save_active_profile()
	_save_active_slot()
	active_profile_changed.emit(active_profile)
	money_changed.emit(get_money())
	return active_profile

func load_profile(slot_id: int) -> bool:
	_validate_slot(slot_id)
	var path := _slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	active_slot_id = slot_id
	active_profile = _normalize_profile(parsed)
	active_profile["slot_id"] = slot_id
	_save_active_slot()
	active_profile_changed.emit(active_profile)
	money_changed.emit(get_money())
	return true

func load_last_active_profile() -> bool:
	_ensure_save_dir()
	if FileAccess.file_exists(ACTIVE_SLOT_PATH):
		var file := FileAccess.open(ACTIVE_SLOT_PATH, FileAccess.READ)
		var parsed = JSON.parse_string(file.get_as_text()) if file != null else null
		if typeof(parsed) == TYPE_DICTIONARY and parsed.has("slot_id"):
			if load_profile(int(parsed["slot_id"])):
				return true
	for slot_id in range(1, SLOT_COUNT + 1):
		if load_profile(slot_id):
			return true
	return false

func has_active_profile() -> bool:
	return active_slot_id > 0 and not active_profile.is_empty()

func has_profile(slot_id: int) -> bool:
	_validate_slot(slot_id)
	return FileAccess.file_exists(_slot_path(slot_id))

func list_slots() -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	for slot_id in range(1, SLOT_COUNT + 1):
		var entry := {"slot_id": slot_id, "exists": false, "money": 0, "world_day": 1}
		var path := _slot_path(slot_id)
		if FileAccess.file_exists(path):
			var file := FileAccess.open(path, FileAccess.READ)
			var parsed = JSON.parse_string(file.get_as_text()) if file != null else null
			if typeof(parsed) == TYPE_DICTIONARY:
				entry["exists"] = true
				entry["money"] = int(parsed.get("money", 0))
				entry["world_day"] = int(parsed.get("world_day", 1))
		slots.append(entry)
	return slots

func save_active_profile() -> void:
	if not has_active_profile():
		return
	_ensure_save_dir()
	active_profile["updated_at_unix"] = Time.get_unix_time_from_system()
	var file := FileAccess.open(_slot_path(active_slot_id), FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(active_profile, "\t"))

func add_money(amount: int) -> void:
	if amount <= 0 or not has_active_profile():
		return
	active_profile["money"] = get_money() + amount
	save_active_profile()
	money_changed.emit(get_money())

func get_money() -> int:
	return int(active_profile.get("money", 0)) if has_active_profile() else 0

func set_inventory_state(inventory: Array, equipment: Dictionary) -> void:
	if not has_active_profile():
		return
	active_profile["inventory"] = inventory.duplicate()
	active_profile["equipment"] = equipment.duplicate()
	save_active_profile()

func get_world_day() -> int:
	return int(active_profile.get("world_day", 1)) if has_active_profile() else 1

func _create_default_profile(slot_id: int) -> Dictionary:
	var now := Time.get_unix_time_from_system()
	return {
		"version": SAVE_VERSION,
		"slot_id": slot_id,
		"profile_name": "Hero %d" % slot_id,
		"money": 0,
		"world_day": 1,
		"inventory": [],
		"equipment": {
			"weapon": "",
			"armor": "",
			"boots": "",
			"accessory": ""
		},
		"created_at_unix": now,
		"updated_at_unix": now
	}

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

func _save_active_slot() -> void:
	_ensure_save_dir()
	var file := FileAccess.open(ACTIVE_SLOT_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"slot_id": active_slot_id}, "\t"))

func _slot_path(slot_id: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot_id]

func _validate_slot(slot_id: int) -> void:
	assert(slot_id >= 1 and slot_id <= SLOT_COUNT, "Save slot id must be between 1 and 3.")

func _ensure_save_dir() -> void:
	var dir := DirAccess.open("user://")
	if dir != null and not dir.dir_exists("saves"):
		dir.make_dir_recursive("saves")
