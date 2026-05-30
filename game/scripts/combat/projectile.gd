extends Area3D
class_name CombatProjectile

@export var speed := 16.0
@export var damage := 10
@export var lifetime := 2.5
@export var target_group := ""
@export var visual_kind := "sphere"
@export var visual_color := Color(1.0, 0.2, 0.1, 1.0)
@export var visual_size := Vector3(0.45, 0.45, 0.45)

var direction := Vector3.FORWARD
var _age := 0.0

func configure(projectile_direction: Vector3, projectile_damage: int, projectile_target_group: String, projectile_color: Color, projectile_kind: String = "sphere") -> void:
	direction = projectile_direction.normalized()
	damage = projectile_damage
	target_group = projectile_target_group
	visual_color = projectile_color
	visual_kind = projectile_kind

func _ready() -> void:
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)
	_ensure_visuals()

func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	global_position += direction * speed * delta

func _on_body_entered(body: Node3D) -> void:
	if target_group != "" and not body.is_in_group(target_group):
		return
	var health := body.get_node_or_null("Health")
	if health != null and health.has_method("apply_damage"):
		health.apply_damage(damage)
		queue_free()

func _ensure_visuals() -> void:
	if get_node_or_null("ProjectileCollision") == null:
		var collision := CollisionShape3D.new()
		collision.name = "ProjectileCollision"
		var shape := SphereShape3D.new()
		shape.radius = maxf(visual_size.x, maxf(visual_size.y, visual_size.z)) * 0.5
		collision.shape = shape
		add_child(collision)

	if get_node_or_null("ProjectileMesh") == null:
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "ProjectileMesh"
		mesh_instance.mesh = _create_mesh()
		mesh_instance.material_override = _create_material()
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(mesh_instance)

func _create_mesh() -> Mesh:
	if visual_kind == "cube":
		var box := BoxMesh.new()
		box.size = visual_size
		return box
	var sphere := SphereMesh.new()
	sphere.radius = maxf(visual_size.x, visual_size.z) * 0.5
	sphere.height = visual_size.y
	return sphere

func _create_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = visual_color
	material.emission_enabled = true
	material.emission = visual_color
	material.emission_energy_multiplier = 0.8
	return material
