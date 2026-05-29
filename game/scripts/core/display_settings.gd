extends Node

const BASE_WINDOW_SIZE := Vector2i(1920, 1080)
const MAX_WINDOW_SIZE := Vector2i(2560, 1440)
const SCREEN_MARGIN := Vector2i(80, 120)

func _ready() -> void:
	_apply_default_window_size()

func _apply_default_window_size() -> void:
	var screen_size := DisplayServer.screen_get_size()
	var available_size := Vector2i(
		maxi(screen_size.x - SCREEN_MARGIN.x, 640),
		maxi(screen_size.y - SCREEN_MARGIN.y, 360)
	)
	var target_size := Vector2i(
		mini(BASE_WINDOW_SIZE.x, available_size.x),
		mini(BASE_WINDOW_SIZE.y, available_size.y)
	)
	target_size.x = mini(target_size.x, MAX_WINDOW_SIZE.x)
	target_size.y = mini(target_size.y, MAX_WINDOW_SIZE.y)

	DisplayServer.window_set_size(target_size)
	DisplayServer.window_set_position((screen_size - target_size) / 2)
