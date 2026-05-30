extends Node3D

const ChestControllerScene := preload("res://scripts/loot/chest_controller.gd")

@export var level_size := Vector2(96.0, 96.0)
@export var floor_height := 0.2
@export var border_height := 2.0
@export var border_thickness := 1.0
@export var tree_spacing := 4.0
@export var tree_noise_threshold := -0.18
@export var tree_height := 5.0
@export var tree_size := Vector2(1.2, 1.2)
@export var spawn_safe_radius := 10.0
@export var noise_seed := 1337
@export var noise_frequency := 0.075
@export var chest_positions: Array[Vector3] = [
	Vector3(-18.0, 0.6, -14.0),
	Vector3(16.0, 0.6, 12.0),
	Vector3(-10.0, 0.6, 20.0)
]

var _noise := FastNoiseLite.new()
var _floor_material := StandardMaterial3D.new()
var _border_material := StandardMaterial3D.new()
var _tree_material := StandardMaterial3D.new()

func _ready() -> void:
	_floor_material.albedo_color = Color(0.38, 0.42, 0.34)
	_border_material.albedo_color = Color(0.22, 0.24, 0.20)
	_tree_material.albedo_color = Color(0.16, 0.32, 0.14)
	_configure_noise()
	_generate_level()

func _configure_noise() -> void:
	_noise.seed = noise_seed
	_noise.frequency = noise_frequency
	_noise.noise_type = FastNoiseLite.TYPE_PERLIN

func _generate_level() -> void:
	for child in get_children():
		child.queue_free()

	_add_arena_floor()
	_add_borders()
	_add_noise_trees()
	_add_chests()

func _add_arena_floor() -> void:
	_add_box(
		"ArenaFloor",
		Vector3(0.0, -floor_height * 0.5, 0.0),
		Vector3(level_size.x, floor_height, level_size.y),
		_floor_material,
		true
	)

func _add_borders() -> void:
	var half_x := level_size.x * 0.5
	var half_z := level_size.y * 0.5
	_add_box("BorderNorth", Vector3(0.0, border_height * 0.5, -half_z), Vector3(level_size.x, border_height, border_thickness), _border_material, true, true)
	_add_box("BorderSouth", Vector3(0.0, border_height * 0.5, half_z), Vector3(level_size.x, border_height, border_thickness), _border_material, true, true)
	_add_box("BorderWest", Vector3(-half_x, border_height * 0.5, 0.0), Vector3(border_thickness, border_height, level_size.y), _border_material, true, true)
	_add_box("BorderEast", Vector3(half_x, border_height * 0.5, 0.0), Vector3(border_thickness, border_height, level_size.y), _border_material, true, true)

func _add_noise_trees() -> void:
	var half_x := level_size.x * 0.5
	var half_z := level_size.y * 0.5
	var start_x := -half_x + tree_spacing
	var end_x := half_x - tree_spacing
	var start_z := -half_z + tree_spacing
	var end_z := half_z - tree_spacing

	var x := start_x
	while x <= end_x:
		var z := start_z
		while z <= end_z:
			var position := Vector3(x, tree_height * 0.5, z)
			if _should_place_tree(position):
				_add_tree(position)
			z += tree_spacing
		x += tree_spacing

func _should_place_tree(position: Vector3) -> bool:
	var flat_position := Vector2(position.x, position.z)
	if flat_position.length() < spawn_safe_radius:
		return false
	return _noise.get_noise_2d(position.x, position.z) < tree_noise_threshold

func _add_tree(position: Vector3) -> void:
	_add_box("Tree", position, Vector3(tree_size.x, tree_height, tree_size.y), _tree_material, true, true)

func _add_chests() -> void:
	for chest_position in chest_positions:
		var chest := ChestControllerScene.new() as ChestController
		chest.name = "Chest"
		add_child(chest)
		chest.global_position = chest_position

func _add_box(node_name: String, position: Vector3, size: Vector3, material: Material, with_collision: bool, blocks_projectiles: bool = false) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	if blocks_projectiles:
		body.add_to_group("projectile_blockers")
	add_child(body)

	var mesh := BoxMesh.new()
	mesh.size = size

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "%sMesh" % node_name
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	body.add_child(mesh_instance)

	if with_collision:
		var shape := BoxShape3D.new()
		shape.size = size
		var collision := CollisionShape3D.new()
		collision.name = "%sCollision" % node_name
		collision.shape = shape
		body.add_child(collision)

	return body
