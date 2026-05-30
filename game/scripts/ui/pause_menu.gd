extends CanvasLayer
class_name ExpeditionPauseMenu

signal inventory_requested

var _settings_panel: VBoxContainer
var _continue_button: Button
var _inventory_button: Button
var _settings_button: Button
var _ru_button: Button
var _en_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_refresh_text()
	if not LocalizationSettings.locale_changed.is_connected(_on_locale_changed):
		LocalizationSettings.locale_changed.connect(_on_locale_changed)
	visible = false

func open() -> void:
	visible = true
	get_tree().paused = true

func close() -> void:
	visible = false
	get_tree().paused = false

func _build_ui() -> void:
	var root := Control.new()
	root.name = "PauseRoot"
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var background := ColorRect.new()
	background.color = Color(0.01, 0.01, 0.01, 0.72)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(background)

	var panel := VBoxContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -160.0
	panel.offset_top = -150.0
	panel.offset_right = 160.0
	panel.offset_bottom = 150.0
	panel.add_theme_constant_override("separation", 8)
	root.add_child(panel)

	_continue_button = Button.new()
	_continue_button.pressed.connect(close)
	panel.add_child(_continue_button)

	_inventory_button = Button.new()
	_inventory_button.pressed.connect(func(): inventory_requested.emit())
	panel.add_child(_inventory_button)

	_settings_button = Button.new()
	_settings_button.pressed.connect(_show_settings)
	panel.add_child(_settings_button)

	_settings_panel = VBoxContainer.new()
	_settings_panel.name = "SettingsPanel"
	_settings_panel.visible = false
	panel.add_child(_settings_panel)

	_ru_button = Button.new()
	_ru_button.pressed.connect(func(): LocalizationSettings.set_locale("ru"))
	_settings_panel.add_child(_ru_button)

	_en_button = Button.new()
	_en_button.pressed.connect(func(): LocalizationSettings.set_locale("en"))
	_settings_panel.add_child(_en_button)

func _show_settings() -> void:
	_settings_panel.visible = true

func _refresh_text() -> void:
	if _continue_button == null:
		return
	_continue_button.text = LocalizationSettings.translate("UI_CONTINUE")
	_inventory_button.text = LocalizationSettings.translate("UI_INVENTORY")
	_settings_button.text = LocalizationSettings.translate("UI_SETTINGS")
	_ru_button.text = LocalizationSettings.translate("UI_LANG_RU")
	_en_button.text = LocalizationSettings.translate("UI_LANG_EN")

func _on_locale_changed(_locale: String) -> void:
	_refresh_text()
