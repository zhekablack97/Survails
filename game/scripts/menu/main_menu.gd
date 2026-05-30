extends Control

const STORY_SCENE := "res://scenes/story/StorySlides.tscn"
const BASE_SCENE := "res://scenes/base/BaseScene.tscn"

enum SlotMode { NEW_GAME, LOAD_PROFILE }

var _slot_panel: PanelContainer
var _slot_title: Label
var _slot_buttons: Array[Button] = []
var _slot_mode := SlotMode.NEW_GAME
var _close_slot_button: Button

func _ready() -> void:
	%NewGameButton.pressed.connect(_on_new_game_pressed)
	%ContinueButton.pressed.connect(_on_continue_pressed)
	%LoadProfileButton.pressed.connect(_on_load_profile_pressed)
	%ExitButton.pressed.connect(_on_exit_pressed)
	_build_slot_panel()
	_refresh_continue_button()
	_refresh_text()
	if not LocalizationSettings.locale_changed.is_connected(_on_locale_changed):
		LocalizationSettings.locale_changed.connect(_on_locale_changed)

func _on_new_game_pressed() -> void:
	_show_slot_panel(SlotMode.NEW_GAME)

func _on_continue_pressed() -> void:
	if SaveManager.load_last_active_profile():
		get_tree().change_scene_to_file(BASE_SCENE)

func _on_load_profile_pressed() -> void:
	_show_slot_panel(SlotMode.LOAD_PROFILE)

func _on_exit_pressed() -> void:
	get_tree().quit()

func _show_slot_panel(mode: SlotMode) -> void:
	_slot_mode = mode
	_refresh_slot_buttons()
	_refresh_text()
	_slot_panel.visible = true

func _hide_slot_panel() -> void:
	_slot_panel.visible = false

func _on_slot_pressed(slot_id: int) -> void:
	if _slot_mode == SlotMode.NEW_GAME:
		SaveManager.create_profile(slot_id)
		get_tree().change_scene_to_file(STORY_SCENE)
		return
	if SaveManager.load_profile(slot_id):
		get_tree().change_scene_to_file(BASE_SCENE)

func _refresh_continue_button() -> void:
	%ContinueButton.visible = SaveManager.load_last_active_profile()

func _refresh_slot_buttons() -> void:
	var slots := SaveManager.list_slots()
	for index in range(_slot_buttons.size()):
		var entry := slots[index]
		var slot_id := int(entry["slot_id"])
		var exists := bool(entry["exists"])
		_slot_buttons[index].disabled = _slot_mode == SlotMode.LOAD_PROFILE and not exists
		if exists:
			_slot_buttons[index].text = LocalizationSettings.translate("UI_SLOT_OCCUPIED") % [
				slot_id, int(entry["world_day"]), int(entry["money"])
			]
		else:
			_slot_buttons[index].text = LocalizationSettings.translate("UI_SLOT_EMPTY") % slot_id

func _refresh_text() -> void:
	%ContinueButton.text = LocalizationSettings.translate("UI_CONTINUE")
	%LoadProfileButton.text = LocalizationSettings.translate("UI_LOAD_PROFILE")
	%NewGameButton.text = LocalizationSettings.translate("UI_NEW_GAME")
	%ExitButton.text = LocalizationSettings.translate("UI_EXIT")
	if _slot_title != null:
		_slot_title.text = LocalizationSettings.translate(
			"UI_CHOOSE_SLOT" if _slot_mode == SlotMode.NEW_GAME else "UI_LOAD_PROFILE"
		)
	if _close_slot_button != null:
		_close_slot_button.text = LocalizationSettings.translate("UI_BACK")
	if _slot_panel != null and _slot_panel.visible:
		_refresh_slot_buttons()

func _on_locale_changed(_locale: String) -> void:
	_refresh_text()

func _build_slot_panel() -> void:
	_slot_panel = PanelContainer.new()
	_slot_panel.name = "SlotSelectPanel"
	_slot_panel.visible = false
	_slot_panel.anchor_left = 0.5
	_slot_panel.anchor_top = 0.5
	_slot_panel.anchor_right = 0.5
	_slot_panel.anchor_bottom = 0.5
	_slot_panel.offset_left = -220.0
	_slot_panel.offset_top = -150.0
	_slot_panel.offset_right = 220.0
	_slot_panel.offset_bottom = 150.0
	add_child(_slot_panel)

	var content := VBoxContainer.new()
	content.name = "SlotSelectContent"
	content.add_theme_constant_override("separation", 10)
	_slot_panel.add_child(content)

	_slot_title = Label.new()
	_slot_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(_slot_title)

	for slot_id in range(1, SaveManager.SLOT_COUNT + 1):
		var button := Button.new()
		button.name = "Slot%dButton" % slot_id
		button.pressed.connect(_on_slot_pressed.bind(slot_id))
		_slot_buttons.append(button)
		content.add_child(button)

	_close_slot_button = Button.new()
	_close_slot_button.name = "CloseSlotSelectButton"
	_close_slot_button.pressed.connect(_hide_slot_panel)
	content.add_child(_close_slot_button)
