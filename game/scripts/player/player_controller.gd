extends CharacterBody3D

@export var move_speed := 6.0
@export var aim_ray_length := 1000.0
@export var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@export var collision_safe_margin := 0.001

func _ready() -> void:
	safe_margin = collision_safe_margin
	floor_snap_length = 0.2

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	velocity.x = move_direction.x * move_speed
	velocity.z = move_direction.z * move_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	_face_mouse_on_ground()

func _face_mouse_on_ground() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return

	var mouse_position := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_position)
	var ray_end := ray_origin + camera.project_ray_normal(mouse_position) * aim_ray_length
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return

	var target := hit["position"] as Vector3
	target.y = global_position.y
	if global_position.distance_squared_to(target) < 0.001:
		return
	look_at(target, Vector3.UP)
