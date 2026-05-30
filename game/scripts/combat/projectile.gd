extends Area3D
class_name CombatProjectile

const PROJECTILE_BLOCKER_GROUP := "projectile_blockers"

@export var speed := 16.0
@export var damage := 10
@export var lifetime := 2.5
@export var target_group := ""
@export var visual_kind := "sphere"
@export var visual_color := Color(1.0, 0.2, 0.1, 1.0)
@export var visual_size := Vector3(0.45, 0.45, 0.45)

var direction := Vector3.FORWARD
var _age := 0.0
var _resolved := false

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
	if _resolved:
		return
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	_move_along_ray(direction * speed * delta)

func _move_along_ray(motion: Vector3) -> void:
	var remaining := motion.length()
	if remaining <= 0.0001:
		return
	var travel_direction := motion / remaining
	var space := get_world_3d().direct_space_state
	var safety := 0
	while remaining > 0.0001 and safety < 8:
		safety += 1
		var from := global_position
		var to := from + travel_direction * remaining
		var query := PhysicsRayQueryParameters3D.create(from, to)
		query.collide_with_areas = false
		query.collide_with_bodies = true
		query.exclude = [get_rid()]
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			global_position = to
			return
		var hit_distance := from.distance_to(hit.position)
		global_position = hit.position - travel_direction * 0.02
		remaining -= maxf(hit_distance, 0.0)
		var body := _resolve_collision_body(hit.collider)
		if body == null:
			return
		if _should_pass_through(body):
			global_position = hit.position + travel_direction * 0.05
			remaining = maxf(remaining - 0.05, 0.0)
			continue
		if _try_apply_damage(body):
			_resolve()
			return
		if _blocks_projectile(body):
			_resolve()
			return
		return

func _on_body_entered(body: Node3D) -> void:
	_handle_collision(body)

func _handle_collision(body: Node3D) -> void:
	if _resolved or body == null:
		return
	if _should_pass_through(body):
		return
	if _try_apply_damage(body):
		_resolve()
		return
	if _blocks_projectile(body):
		_resolve()

func _resolve_collision_body(collider: Variant) -> Node3D:
	if collider == null:
		return null
	var node := collider as Node
	if node is CollisionShape3D:
		return node.get_parent() as Node3D
	return node as Node3D

func _should_pass_through(body: Node3D) -> bool:
	if target_group == "enemies" and body.is_in_group("player"):
		return true
	if target_group == "player" and body.is_in_group("enemies"):
		return true
	return false

func _try_apply_damage(body: Node3D) -> bool:
	if target_group == "" or not body.is_in_group(target_group):
		return false
	var health := body.get_node_or_null("Health")
	if health == null or not health.has_method("apply_damage"):
		return false
	var final_damage := damage
	if target_group == "player":
		final_damage = maxi(1, damage - InventoryManager.get_equipped_defense())
	health.apply_damage(final_damage)
	return true

func _blocks_projectile(body: Node3D) -> bool:
	if body is StaticBody3D:
		return true
	if body.is_in_group(PROJECTILE_BLOCKER_GROUP):
		return true
	return false

func _resolve() -> void:
	if _resolved:
		return
	_resolved = true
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
