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
	if not InventoryManager.inventory_changed.is_connected(_refresh):
		InventoryManager.inventory_changed.connect(_refresh)
	visible = false

func open() -> void:
	visible = true
	_refresh()

func close() -> void:
	visible = false
	closed.emit()

func _build_ui() -> void:
	_root = Control.new()
	_root.name = "InventoryRoot"
	_root.process_mode = Node.PROCESS_MODE_ALWAYS
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var background := ColorRect.new()
	background.color = Color(0.02, 0.018, 0.014, 0.86)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(background)

	var panel := HBoxContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -460.0
	panel.offset_top = -260.0
	panel.offset_right = 460.0
	panel.offset_bottom = 260.0
	panel.add_theme_constant_override("separation", 24)
	_root.add_child(panel)

	var character_panel := VBoxContainer.new()
	character_panel.custom_minimum_size = Vector2(360.0, 500.0)
	panel.add_child(character_panel)

	var title := Label.new()
	title.text = "Персонаж"
	title.add_theme_font_size_override("font_size", 26)
	character_panel.add_child(title)

	_stats_label = Label.new()
	_stats_label.name = "StatsLabel"
	character_panel.add_child(_stats_label)

	_equipment_panel = VBoxContainer.new()
	_equipment_panel.name = "EquipmentPanel"
	_equipment_panel.add_theme_constant_override("separation", 8)
	character_panel.add_child(_equipment_panel)

	_details_label = Label.new()
	_details_label.name = "ItemDetailsLabel"
	_details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details_label.custom_minimum_size = Vector2(330.0, 180.0)
	character_panel.add_child(_details_label)

	var backpack_panel := VBoxContainer.new()
	backpack_panel.custom_minimum_size = Vector2(500.0, 500.0)
	panel.add_child(backpack_panel)

	var backpack_title := Label.new()
	backpack_title.text = "Рюкзак"
	backpack_title.add_theme_font_size_override("font_size", 26)
	backpack_panel.add_child(backpack_title)

	_backpack_grid = GridContainer.new()
	_backpack_grid.name = "BackpackGrid"
	_backpack_grid.columns = 4
	_backpack_grid.add_theme_constant_override("h_separation", 8)
	_backpack_grid.add_theme_constant_override("v_separation", 8)
	backpack_panel.add_child(_backpack_grid)

	var close_button := Button.new()
	close_button.text = "Закрыть"
	close_button.custom_minimum_size = Vector2(180.0, 44.0)
	close_button.pressed.connect(close)
	backpack_panel.add_child(close_button)

func _refresh() -> void:
	if _backpack_grid == null or _equipment_panel == null:
		return
	_stats_label.text = "Защита: %d\nОдетый вес: %d" % [
		InventoryManager.get_equipped_defense(),
		InventoryManager.get_equipped_weight()
	]
	_rebuild_equipment()
	_rebuild_backpack()
	_update_details()

func _rebuild_equipment() -> void:
	for child in _equipment_panel.get_children():
		child.queue_free()
	for slot in InventoryManager.DEFAULT_EQUIPMENT.keys():
		var item_id := str(InventoryManager.equipment.get(slot, ""))
		var item := ItemDatabase.get_item(item_id)
		var item_name := "пусто" if item.is_empty() else str(item.get("name", item_id))
		var button := Button.new()
		button.text = "%s: %s" % [_slot_label(slot), item_name]
		button.custom_minimum_size = Vector2(300.0, 42.0)
		button.pressed.connect(_try_equip_selected.bind(slot))
		_equipment_panel.add_child(button)

func _rebuild_backpack() -> void:
	for child in _backpack_grid.get_children():
		child.queue_free()
	for index in range(InventoryManager.backpack.size()):
		var item_id := InventoryManager.backpack[index]
		var item := ItemDatabase.get_item(item_id)
		var button := Button.new()
		button.custom_minimum_size = Vector2(112.0, 72.0)
		button.text = str(item.get("name", item_id))
		button.modulate = item.get("icon_color", Color.WHITE)
		button.pressed.connect(_select_backpack_item.bind(index))
		_backpack_grid.add_child(button)

func _select_backpack_item(index: int) -> void:
	_selected_backpack_index = index
	_update_details()

func _try_equip_selected(slot: String) -> void:
	if _selected_backpack_index < 0:
		_select_equipped_item(slot)
		return
	if InventoryManager.equip_item(_selected_backpack_index, slot):
		_selected_backpack_index = -1
		_refresh()
	else:
		_update_details("Этот предмет нельзя надеть в выбранный слот.")

func _select_equipped_item(slot: String) -> void:
	var item_id := str(InventoryManager.equipment.get(slot, ""))
	var item := ItemDatabase.get_item(item_id)
	if item.is_empty():
		_update_details("Слот пуст.")
		return
	_details_label.text = "%s\n%s\nЗащита: %d\nВес: %d" % [
		item.get("name", item_id),
		item.get("description", ""),
		item.get("defense", 0),
		item.get("weight", 0)
	]

func _update_details(extra_message := "") -> void:
	if _details_label == null:
		return
	if extra_message != "":
		_details_label.text = extra_message
		return
	if _selected_backpack_index < 0 or _selected_backpack_index >= InventoryManager.backpack.size():
		_details_label.text = "Выбери предмет в рюкзаке, затем нажми подходящий слот персонажа."
		return
	var item_id := InventoryManager.backpack[_selected_backpack_index]
	var item := ItemDatabase.get_item(item_id)
	var slot := str(item.get("slot", ""))
	var current_item := ItemDatabase.get_item(str(InventoryManager.equipment.get(slot, "")))
	var delta_defense := int(item.get("defense", 0)) - int(current_item.get("defense", 0))
	var delta_weight := int(item.get("weight", 0)) - int(current_item.get("weight", 0))
	_details_label.text = "%s\n%s\nСлот: %s\nЗащита: %d (%s)\nВес: %d (%s)" % [
		item.get("name", item_id),
		item.get("description", ""),
		_slot_label(slot),
		item.get("defense", 0),
		_format_delta(delta_defense),
		item.get("weight", 0),
		_format_delta(delta_weight)
	]

func _slot_label(slot: String) -> String:
	match slot:
		"weapon":
			return "Оружие"
		"armor":
			return "Броня"
		"boots":
			return "Сапоги"
		"accessory":
			return "Аксессуар"
		_:
			return slot

func _format_delta(value: int) -> String:
	if value >= 0:
		return "+%d" % value
	return str(value)
