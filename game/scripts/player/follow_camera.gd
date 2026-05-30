extends Camera3D

@export var target_path: NodePath
@export var follow_offset := Vector3(0.0, 12.0, 12.0)
@export var fixed_rotation_degrees := Vector3(-45.0, 0.0, 0.0)

var _target: Node3D

func _ready() -> void:
	_target = get_node_or_null(target_path) as Node3D
	rotation_degrees = fixed_rotation_degrees
	current = true

func _physics_process(_delta: float) -> void:
	if _target == null:
		return

	global_position = _target.global_position + follow_offset
	rotation_degrees = fixed_rotation_degrees
