extends Control

const TEST_EXPEDITION_SCENE := "res://scenes/expedition/TestExpedition.tscn"

func _ready() -> void:
	%HouseButton.pressed.connect(_on_house_pressed)
	%GoExpeditionButton.pressed.connect(_on_go_expedition_pressed)
	%CloseHouseMenuButton.pressed.connect(_on_close_house_menu_pressed)
	%FirstTerritoryButton.pressed.connect(_on_first_territory_pressed)
	%CloseExpeditionSelectButton.pressed.connect(_on_close_expedition_select_pressed)
	%HouseMenu.visible = false
	%ExpeditionSelect.visible = false

func _on_house_pressed() -> void:
	%HouseMenu.visible = true

func _on_go_expedition_pressed() -> void:
	%HouseMenu.visible = false
	%ExpeditionSelect.visible = true

func _on_close_house_menu_pressed() -> void:
	%HouseMenu.visible = false

func _on_first_territory_pressed() -> void:
	get_tree().change_scene_to_file(TEST_EXPEDITION_SCENE)

func _on_close_expedition_select_pressed() -> void:
	%ExpeditionSelect.visible = false
