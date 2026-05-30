extends Control

const BASE_SCENE := "res://scenes/base/BaseScene.tscn"

var _slides: Array[String] = [
	"UI_STORY_SLIDE_1",
	"UI_STORY_SLIDE_2",
]
var _current_slide := 0

func _ready() -> void:
	%NextButton.pressed.connect(_on_next_pressed)
	_show_slide()

func _show_slide() -> void:
	%SlideLabel.text = tr(_slides[_current_slide])
	%NextButton.text = tr("UI_START" if _current_slide == _slides.size() - 1 else "UI_NEXT")

func _on_next_pressed() -> void:
	_current_slide += 1
	if _current_slide >= _slides.size():
		get_tree().change_scene_to_file(BASE_SCENE)
		return
	_show_slide()
