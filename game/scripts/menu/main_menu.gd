extends Control

const STORY_SCENE := "res://scenes/story/StorySlides.tscn"

func _ready() -> void:
	%NewGameButton.pressed.connect(_on_new_game_pressed)
	%ExitButton.pressed.connect(_on_exit_pressed)

func _on_new_game_pressed() -> void:
	get_tree().change_scene_to_file(STORY_SCENE)

func _on_exit_pressed() -> void:
	get_tree().quit()
