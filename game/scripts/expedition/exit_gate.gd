extends Area3D
class_name ExitGate

signal exit_entered

func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)
	_build_gate()

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		exit_entered.emit()

func _build_gate() -> void:
	if get_node_or_null("GateCollision") == null:
		var collision := CollisionShape3D.new()
		collision.name = "GateCollision"
		var shape := BoxShape3D.new()
		shape.size = Vector3(3.0, 2.5, 1.4)
		collision.shape = shape
		add_child(collision)
	_add_cube("LeftPillar", Vector3(-1.4, 1.0, 0.0), Vector3(0.45, 2.0, 0.45))
	_add_cube("RightPillar", Vector3(1.4, 1.0, 0.0), Vector3(0.45, 2.0, 0.45))
	_add_cube("TopBeam", Vector3(0.0, 2.15, 0.0), Vector3(3.25, 0.45, 0.45))

func _add_cube(node_name: String, local_position: Vector3, size: Vector3) -> void:
	if get_node_or_null(node_name) != null:
		return
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = local_position
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.92, 0.92, 0.86, 1.0)
	mesh_instance.material_override = material
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mesh_instance)
