extends StaticBody3D
class_name ChestController

@export var interact_radius := 2.4

var _opened := false
var _closed_material := StandardMaterial3D.new()
var _opened_material := StandardMaterial3D.new()
var _mesh_instance: MeshInstance3D

func _ready() -> void:
	add_to_group("chests")
	_closed_material.albedo_color = Color(0.45, 0.24, 0.08, 1.0)
	_opened_material.albedo_color = Color(0.16, 0.12, 0.09, 1.0)
	_build_visuals()

func _unhandled_input(event: InputEvent) -> void:
	if _opened or not event.is_action_pressed("interact"):
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	if player.global_position.distance_to(global_position) > interact_radius:
		return
	_open()

func _open() -> void:
	_opened = true
	var item_id := ItemDatabase.get_random_item_id()
	InventoryManager.add_item(item_id)
	if _mesh_instance != null:
		_mesh_instance.material_override = _opened_material

func _build_visuals() -> void:
	_mesh_instance = MeshInstance3D.new()
	_mesh_instance.name = "ChestMesh"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.2, 0.8, 0.9)
	_mesh_instance.mesh = mesh
	_mesh_instance.material_override = _closed_material
	_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(_mesh_instance)

	var shape := BoxShape3D.new()
	shape.size = Vector3(1.2, 0.8, 0.9)
	var collision := CollisionShape3D.new()
	collision.name = "ChestCollision"
	collision.shape = shape
	add_child(collision)
