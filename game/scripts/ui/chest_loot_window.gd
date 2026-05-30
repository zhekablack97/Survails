extends CanvasLayer
class_name ChestLootWindow

signal loot_taken
signal closed_without_taking

var _item_id := ""
var _title_label: Label
var _item_label: Label
var _hint_label: Label
var _take_button: Button
var _close_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	if not LocalizationSettings.locale_changed.is_connected(_on_locale_changed):
		LocalizationSettings.locale_changed.connect(_on_locale_changed)
	_refresh_text()

func setup(item_id: String) -> void:
	_item_id = item_id
	if _item_label != null:
		_refresh_text()

func _build_ui() -> void:
	var root := Control.new()
	root.name = "ChestLootRoot"
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var background := ColorRect.new()
	background.color = Color(1.0, 1.0, 1.0, 0.68)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(background)

	var panel := VBoxContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -220.0
	panel.offset_top = -150.0
	panel.offset_right = 220.0
	panel.offset_bottom = 150.0
	panel.add_theme_constant_override("separation", 10)
	root.add_child(panel)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 28)
	panel.add_child(_title_label)

	_item_label = Label.new()
	_item_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_item_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_item_label.custom_minimum_size = Vector2(400.0, 100.0)
	panel.add_child(_item_label)

	_hint_label = Label.new()
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_hint_label)

	_take_button = Button.new()
	_take_button.custom_minimum_size = Vector2(180.0, 42.0)
	_take_button.pressed.connect(_take_loot)
	panel.add_child(_take_button)

	_close_button = Button.new()
	_close_button.custom_minimum_size = Vector2(180.0, 42.0)
	_close_button.pressed.connect(_close_without_taking)
	panel.add_child(_close_button)

func _refresh_text() -> void:
	if _title_label == null:
		return
	_title_label.text = LocalizationSettings.translate("UI_CHEST")
	_hint_label.text = LocalizationSettings.translate("UI_CHEST_HINT")
	_take_button.text = LocalizationSettings.translate("UI_TAKE")
	_close_button.text = LocalizationSettings.translate("UI_CLOSE")
	var item := ItemDatabase.get_item(_item_id)
	if item.is_empty():
		_item_label.text = ""
		return
	_item_label.text = "%s\n%s\n%s: %d\n%s: %d" % [
		LocalizationSettings.translate(str(item.get("name_key", _item_id))),
		LocalizationSettings.translate(str(item.get("description_key", ""))),
		LocalizationSettings.translate("UI_DEFENSE"),
		item.get("defense", 0),
		LocalizationSettings.translate("UI_WEIGHT"),
		item.get("weight", 0)
	]

func _take_loot() -> void:
	if _item_id != "":
		InventoryManager.add_item(_item_id)
	loot_taken.emit()
	queue_free()

func _close_without_taking() -> void:
	closed_without_taking.emit()
	queue_free()

func _on_locale_changed(_locale: String) -> void:
	_refresh_text()
