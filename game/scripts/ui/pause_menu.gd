extends CanvasLayer
class_name ExpeditionPauseMenu

signal inventory_requested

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

	var continue_button := Button.new()
	continue_button.text = "Продолжить"
	continue_button.pressed.connect(close)
	panel.add_child(continue_button)

	var inventory_button := Button.new()
	inventory_button.text = "Инвентарь"
	inventory_button.pressed.connect(func(): inventory_requested.emit())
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
