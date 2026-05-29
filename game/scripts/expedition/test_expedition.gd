extends Node3D

const BASE_SCENE := "res://scenes/base/BaseScene.tscn"

func _ready() -> void:
	%FinishButton.pressed.connect(_on_finish_pressed)

func _on_finish_pressed() -> void:
	get_tree().change_scene_to_file(BASE_SCENE)
