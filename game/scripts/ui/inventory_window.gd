extends CanvasLayer
class_name InventoryWindow

const InventoryDragButtonScene := preload("res://scripts/ui/inventory_drag_button.gd")

signal closed

var _root: Control
var _backpack_grid: GridContainer
var _equipment_panel: VBoxContainer
var _details_label: Label
var _stats_label: Label
var _title_label: Label
var _backpack_title: Label
var _close_button: Button
var _selected_backpack_index := -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_refresh()
	if not InventoryManager.inventory_changed.is_connected(_refresh):
		InventoryManager.inventory_changed.connect(_refresh)
	if not LocalizationSettings.locale_changed.is_connected(_on_locale_changed):
		LocalizationSettings.locale_changed.connect(_on_locale_changed)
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
	background.color = Color(1.0, 1.0, 1.0, 0.78)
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

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 26)
	character_panel.add_child(_title_label)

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

	_backpack_title = Label.new()
	_backpack_title.add_theme_font_size_override("font_size", 26)
	backpack_panel.add_child(_backpack_title)

	_backpack_grid = GridContainer.new()
	_backpack_grid.name = "BackpackGrid"
	_backpack_grid.columns = 4
	_backpack_grid.add_theme_constant_override("h_separation", 8)
	_backpack_grid.add_theme_constant_override("v_separation", 8)
	_backpack_grid.set_drag_forwarding(Callable(), _can_drop_on_backpack, _drop_on_backpack)
	backpack_panel.add_child(_backpack_grid)

	_close_button = Button.new()
	_close_button.custom_minimum_size = Vector2(180.0, 44.0)
	_close_button.pressed.connect(close)
	backpack_panel.add_child(_close_button)

func _refresh() -> void:
	if _backpack_grid == null or _equipment_panel == null:
		return
	_title_label.text = LocalizationSettings.translate("UI_CHARACTER")
	_backpack_title.text = LocalizationSettings.translate("UI_BACKPACK")
	_close_button.text = LocalizationSettings.translate("UI_CLOSE")
	_stats_label.text = "%s: %d\n%s: %d" % [
		LocalizationSettings.translate("UI_DEFENSE"),
		InventoryManager.get_equipped_defense(),
		LocalizationSettings.translate("UI_EQUIPPED_WEIGHT"),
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
		var item_name := LocalizationSettings.translate("UI_EMPTY") if item.is_empty() else _item_name(item, item_id)
		var button := InventoryDragButtonScene.new() as InventoryDragButton
		button.text = "%s: %s" % [_slot_label(slot), item_name]
		button.custom_minimum_size = Vector2(300.0, 42.0)
		button.owner_window = self
		button.drag_source = "equipment"
		button.equipment_slot = slot
		button.item_id = item_id
		button.set_drag_forwarding(Callable(), _can_drop_on_equipment_slot.bind(slot), _drop_on_equipment_slot.bind(slot))
		button.pressed.connect(_try_equip_selected.bind(slot))
		_equipment_panel.add_child(button)

func _rebuild_backpack() -> void:
	for child in _backpack_grid.get_children():
		child.queue_free()
	for index in range(InventoryManager.backpack.size()):
		var item_id := InventoryManager.backpack[index]
		var item := ItemDatabase.get_item(item_id)
		var button := InventoryDragButtonScene.new() as InventoryDragButton
		button.custom_minimum_size = Vector2(112.0, 72.0)
		button.text = _item_name(item, item_id)
		button.modulate = item.get("icon_color", Color.WHITE)
		button.owner_window = self
		button.drag_source = "backpack"
		button.backpack_index = index
		button.item_id = item_id
		button.pressed.connect(_select_backpack_item.bind(index))
		_backpack_grid.add_child(button)

func _can_drop_on_equipment_slot(_at_position: Vector2, data: Variant, slot: String) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	if str(data.get("source", "")) != "backpack":
		return false
	var item := ItemDatabase.get_item(str(data.get("item_id", "")))
	return not item.is_empty() and str(item.get("slot", "")) == slot

func _drop_on_equipment_slot(_at_position: Vector2, data: Variant, slot: String) -> void:
	if not _can_drop_on_equipment_slot(Vector2.ZERO, data, slot):
		_update_details(LocalizationSettings.translate("UI_WRONG_SLOT"))
		return
	var backpack_index := int(data.get("index", -1))
	if InventoryManager.equip_item(backpack_index, slot):
		_selected_backpack_index = -1
		_refresh()
	else:
		_update_details(LocalizationSettings.translate("UI_WRONG_SLOT"))

func _can_drop_on_backpack(_at_position: Vector2, data: Variant) -> bool:
	return typeof(data) == TYPE_DICTIONARY and str(data.get("source", "")) == "equipment"

func _drop_on_backpack(_at_position: Vector2, data: Variant) -> void:
	if not _can_drop_on_backpack(Vector2.ZERO, data):
		return
	var slot := str(data.get("slot", ""))
	if InventoryManager.unequip_item(slot):
		_selected_backpack_index = -1
		_refresh()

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
		_update_details(LocalizationSettings.translate("UI_WRONG_SLOT"))

func _select_equipped_item(slot: String) -> void:
	var item_id := str(InventoryManager.equipment.get(slot, ""))
	var item := ItemDatabase.get_item(item_id)
	if item.is_empty():
		_update_details(LocalizationSettings.translate("UI_EMPTY_SLOT"))
		return
	_details_label.text = "%s\n%s\n%s: %d\n%s: %d" % [
		_item_name(item, item_id),
		_item_description(item),
		LocalizationSettings.translate("UI_DEFENSE"),
		item.get("defense", 0),
		LocalizationSettings.translate("UI_WEIGHT"),
		item.get("weight", 0)
	]

func _update_details(extra_message := "") -> void:
	if _details_label == null:
		return
	if extra_message != "":
		_details_label.text = extra_message
		return
	if _selected_backpack_index < 0 or _selected_backpack_index >= InventoryManager.backpack.size():
		_details_label.text = LocalizationSettings.translate("UI_SELECT_ITEM_HINT")
		return
	var item_id := InventoryManager.backpack[_selected_backpack_index]
	var item := ItemDatabase.get_item(item_id)
	var slot := str(item.get("slot", ""))
	var current_item := ItemDatabase.get_item(str(InventoryManager.equipment.get(slot, "")))
	var delta_defense := int(item.get("defense", 0)) - int(current_item.get("defense", 0))
	var delta_weight := int(item.get("weight", 0)) - int(current_item.get("weight", 0))
	_details_label.text = "%s\n%s\n%s: %s\n%s: %d (%s)\n%s: %d (%s)" % [
		_item_name(item, item_id),
		_item_description(item),
		LocalizationSettings.translate("UI_SLOT"),
		_slot_label(slot),
		LocalizationSettings.translate("UI_DEFENSE"),
		item.get("defense", 0),
		_format_delta(delta_defense),
		LocalizationSettings.translate("UI_WEIGHT"),
		item.get("weight", 0),
		_format_delta(delta_weight)
	]

func _slot_label(slot: String) -> String:
	match slot:
		"weapon":
			return LocalizationSettings.translate("UI_WEAPON")
		"armor":
			return LocalizationSettings.translate("UI_ARMOR")
		"boots":
			return LocalizationSettings.translate("UI_BOOTS")
		"accessory":
			return LocalizationSettings.translate("UI_ACCESSORY")
		_:
			return slot

func _format_delta(value: int) -> String:
	if value >= 0:
		return "+%d" % value
	return str(value)

func _item_name(item: Dictionary, item_id: String) -> String:
	return LocalizationSettings.translate(str(item.get("name_key", item_id)))

func _item_description(item: Dictionary) -> String:
	return LocalizationSettings.translate(str(item.get("description_key", "")))

func create_drag_preview(item: Dictionary, item_id: String) -> Control:
	var preview := PanelContainer.new()
	preview.modulate = Color(1.0, 1.0, 1.0, 0.65)
	var label := Label.new()
	label.text = _item_name(item, item_id)
	label.modulate = item.get("icon_color", Color.WHITE)
	label.custom_minimum_size = Vector2(120.0, 52.0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	preview.add_child(label)
	return preview

func _on_locale_changed(_locale: String) -> void:
	_refresh()
