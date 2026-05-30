extends Button

const TEST_EXPEDITION_SCENE := "res://scenes/expedition/TestExpedition.tscn"

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	get_tree().change_scene_to_file(TEST_EXPEDITION_SCENE)
