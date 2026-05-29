extends Node3D

@export var room_count := 4
@export var room_size := Vector2(22.0, 22.0)
@export var room_spacing := 28.0
@export var corridor_width := 6.0
@export var floor_height := 0.2
@export var wall_height := 2.0
@export var wall_thickness := 1.0

var _floor_material := StandardMaterial3D.new()
var _wall_material := StandardMaterial3D.new()

func _ready() -> void:
	_floor_material.albedo_color = Color(0.20, 0.23, 0.20)
	_wall_material.albedo_color = Color(0.12, 0.14, 0.12)
	_generate_level()

func _generate_level() -> void:
	for child in get_children():
		child.queue_free()

	var centers: Array[Vector3] = []
	for index in range(room_count):
		var center := Vector3(index * room_spacing, 0.0, 0.0)
		centers.append(center)
		_add_room(center, room_size, index > 0, index < room_count - 1)

	for index in range(centers.size() - 1):
		_add_corridor(centers[index], centers[index + 1])

func _add_room(center: Vector3, size: Vector2, open_west: bool, open_east: bool) -> void:
	_add_box("RoomFloor", center + Vector3(0.0, -floor_height * 0.5, 0.0), Vector3(size.x, floor_height, size.y), _floor_material, true)

	var half_x := size.x * 0.5
	var half_z := size.y * 0.5
	var side_wall_segment := (size.y - corridor_width) * 0.5
	var side_wall_offset := corridor_width * 0.5 + side_wall_segment * 0.5
	_add_wall(center + Vector3(0.0, wall_height * 0.5, -half_z), Vector3(size.x, wall_height, wall_thickness))
	_add_wall(center + Vector3(0.0, wall_height * 0.5, half_z), Vector3(size.x, wall_height, wall_thickness))
	_add_side_wall(center, -half_x, open_west, side_wall_segment, side_wall_offset)
	_add_side_wall(center, half_x, open_east, side_wall_segment, side_wall_offset)

func _add_corridor(from: Vector3, to: Vector3) -> void:
	var midpoint := (from + to) * 0.5
	var length := absf(to.x - from.x)
	_add_box("CorridorFloor", midpoint + Vector3(0.0, -floor_height * 0.5, 0.0), Vector3(length, floor_height, corridor_width), _floor_material, true)
	_add_wall(midpoint + Vector3(0.0, wall_height * 0.5, -corridor_width * 0.5), Vector3(length, wall_height, wall_thickness))
	_add_wall(midpoint + Vector3(0.0, wall_height * 0.5, corridor_width * 0.5), Vector3(length, wall_height, wall_thickness))

func _add_wall(position: Vector3, size: Vector3) -> void:
	_add_box("Wall", position, size, _wall_material, true)

func _add_side_wall(center: Vector3, x_offset: float, has_opening: bool, segment_length: float, segment_offset: float) -> void:
	if not has_opening:
		_add_wall(center + Vector3(x_offset, wall_height * 0.5, 0.0), Vector3(wall_thickness, wall_height, room_size.y))
		return
	_add_wall(center + Vector3(x_offset, wall_height * 0.5, -segment_offset), Vector3(wall_thickness, wall_height, segment_length))
	_add_wall(center + Vector3(x_offset, wall_height * 0.5, segment_offset), Vector3(wall_thickness, wall_height, segment_length))

func _add_box(node_name: String, position: Vector3, size: Vector3, material: Material, with_collision: bool) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	add_child(body)

	var mesh := BoxMesh.new()
	mesh.size = size

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "%sMesh" % node_name
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	if with_collision:
		var shape := BoxShape3D.new()
		shape.size = size
		var collision := CollisionShape3D.new()
		collision.name = "%sCollision" % node_name
		collision.shape = shape
		body.add_child(collision)

	return body
