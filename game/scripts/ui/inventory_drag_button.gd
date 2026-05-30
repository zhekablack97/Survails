extends Button
class_name InventoryDragButton

var owner_window: InventoryWindow
var drag_source := ""
var backpack_index := -1
var equipment_slot := ""
var item_id := ""

func _get_drag_data(_at_position: Vector2) -> Variant:
	if owner_window == null or item_id == "":
		return null
	var item := ItemDatabase.get_item(item_id)
	if item.is_empty():
		return null
	set_drag_preview(owner_window.create_drag_preview(item, item_id))
	if drag_source == "backpack":
		return {
			"source": "backpack",
			"index": backpack_index,
			"item_id": item_id
		}
	if drag_source == "equipment":
		return {
			"source": "equipment",
			"slot": equipment_slot,
			"item_id": item_id
		}
	return null
