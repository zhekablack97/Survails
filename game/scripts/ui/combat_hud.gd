extends CanvasLayer
class_name CombatHud

signal return_to_clan_requested
signal continue_collecting_requested

var _health_bar: ProgressBar
var _health_label: Label
var _loot_label: Label
var _overlay: Control
var _result_label: Label
var _return_button: Button
var _continue_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_hud()

func bind_health(health: Health) -> void:
	set_health(health.current_health, health.max_health)
	health.health_changed.connect(set_health)

func set_health(current_health: int, max_health: int) -> void:
	if _health_bar == null:
		return
	_health_bar.max_value = max_health
	_health_bar.value = current_health
	_health_label.text = "HP: %d / %d" % [current_health, max_health]

func set_pending_money(amount: int) -> void:
	if _loot_label != null:
		_loot_label.text = "Добыча: %d" % amount

func show_death() -> void:
	_show_result("Ты погиб", "Переместиться в клан", false)

func show_victory() -> void:
	show_exit_gate_available()

func show_exit_gate_available() -> void:
	if _result_label != null:
		_result_label.text = "Враги побеждены. Найди белые ворота."

func show_exit_gate_menu(pending_money: int) -> void:
	_show_result("Ворота открыты\nДобыча: %d" % pending_money, "Вернуться в поселение", true)

func hide_result() -> void:
	_overlay.visible = false
	get_tree().paused = false

func _show_result(title: String, button_text: String, show_continue: bool) -> void:
	_overlay.visible = true
	_result_label.text = title
	_return_button.text = button_text
	_continue_button.visible = show_continue
	get_tree().paused = true

func _build_hud() -> void:
	_health_bar = ProgressBar.new()
	_health_bar.name = "PlayerHealthBar"
	_health_bar.offset_left = 24.0
	_health_bar.offset_top = 24.0
	_health_bar.offset_right = 244.0
	_health_bar.offset_bottom = 48.0
	add_child(_health_bar)

	_health_label = Label.new()
	_health_label.name = "PlayerHealthLabel"
	_health_label.offset_left = 28.0
	_health_label.offset_top = 50.0
	_health_label.offset_right = 240.0
	_health_label.offset_bottom = 76.0
	add_child(_health_label)

	_loot_label = Label.new()
	_loot_label.name = "PendingMoneyLabel"
	_loot_label.offset_left = 28.0
	_loot_label.offset_top = 78.0
	_loot_label.offset_right = 240.0
	_loot_label.offset_bottom = 104.0
	add_child(_loot_label)
	set_pending_money(0)

	_overlay = Control.new()
	_overlay.name = "CombatResultOverlay"
	_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	add_child(_overlay)

	var panel := ColorRect.new()
	panel.color = Color(0.02, 0.02, 0.02, 0.78)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(panel)

	_result_label = Label.new()
	_result_label.name = "ResultLabel"
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_result_label.add_theme_font_size_override("font_size", 32)
	_result_label.anchor_left = 0.5
	_result_label.anchor_top = 0.5
	_result_label.anchor_right = 0.5
	_result_label.anchor_bottom = 0.5
	_result_label.offset_left = -260.0
	_result_label.offset_top = -120.0
	_result_label.offset_right = 260.0
	_result_label.offset_bottom = -35.0
	_overlay.add_child(_result_label)

	_continue_button = Button.new()
	_continue_button.name = "ContinueCollectingButton"
	_continue_button.process_mode = Node.PROCESS_MODE_ALWAYS
	_continue_button.text = "Продолжить сборы"
	_continue_button.anchor_left = 0.5
	_continue_button.anchor_top = 0.5
	_continue_button.anchor_right = 0.5
	_continue_button.anchor_bottom = 0.5
	_continue_button.offset_left = -150.0
	_continue_button.offset_top = -10.0
	_continue_button.offset_right = 150.0
	_continue_button.offset_bottom = 34.0
	_continue_button.pressed.connect(_on_continue_button_pressed)
	_overlay.add_child(_continue_button)

	_return_button = Button.new()
	_return_button.name = "ReturnToClanButton"
	_return_button.process_mode = Node.PROCESS_MODE_ALWAYS
	_return_button.anchor_left = 0.5
	_return_button.anchor_top = 0.5
	_return_button.anchor_right = 0.5
	_return_button.anchor_bottom = 0.5
	_return_button.offset_left = -150.0
	_return_button.offset_top = 44.0
	_return_button.offset_right = 150.0
	_return_button.offset_bottom = 88.0
	_return_button.pressed.connect(_on_return_button_pressed)
	_overlay.add_child(_return_button)

func _on_continue_button_pressed() -> void:
	hide_result()
	continue_collecting_requested.emit()

func _on_return_button_pressed() -> void:
	return_to_clan_requested.emit()
