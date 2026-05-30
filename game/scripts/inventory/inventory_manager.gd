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
