extends Node

const TEST_EXPEDITION_SCENE := "res://scenes/expedition/TestExpedition.tscn"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dev_open_test_level"):
		get_tree().change_scene_to_file(TEST_EXPEDITION_SCENE)
