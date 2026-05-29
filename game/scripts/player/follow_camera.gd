extends Camera3D

@export var target_path: NodePath
@export var follow_offset := Vector3(0.0, 12.0, 12.0)
@export var follow_speed := 8.0

var _target: Node3D

func _ready() -> void:
	_target = get_node_or_null(target_path) as Node3D
	current = true

func _process(delta: float) -> void:
	if _target == null:
		return

	var desired_position := _target.global_position + follow_offset
	global_position = global_position.lerp(desired_position, clampf(delta * follow_speed, 0.0, 1.0))
	look_at(_target.global_position, Vector3.UP)
