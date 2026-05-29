extends Control

const BASE_SCENE := "res://scenes/base/BaseScene.tscn"

var _slides: Array[String] = [
	"Slide 1: The clan returns from the sealed dimension.",
	"Slide 2: The heir prepares to reclaim the first land.",
]
var _current_slide := 0

func _ready() -> void:
	%NextButton.pressed.connect(_on_next_pressed)
	_show_slide()

func _show_slide() -> void:
	%SlideLabel.text = _slides[_current_slide]
	%NextButton.text = "Start" if _current_slide == _slides.size() - 1 else "Next"

func _on_next_pressed() -> void:
	_current_slide += 1
	if _current_slide >= _slides.size():
		get_tree().change_scene_to_file(BASE_SCENE)
		return
	_show_slide()
