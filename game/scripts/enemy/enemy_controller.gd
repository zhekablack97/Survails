extends CharacterBody3D
class_name EnemyController

signal money_dropped(position: Vector3, amount: int)

enum AttackMode { MELEE, RANGED }

const HealthScene := preload("res://scripts/combat/health.gd")
const EnemyProjectileScene := preload("res://scripts/combat/enemy_projectile.gd")

@export var attack_mode := AttackMode.MELEE
@export var max_health := 30
@export var contact_damage := 5
@export var move_speed := 3.2
@export var preferred_range := 5.0
@export var melee_range := 1.15
@export var attack_cooldown := 1.0
@export var projectile_speed := 10.0
@export var projectile_spawn_height := 0.35
@export var obstacle_probe_distance := 2.2
@export var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@export var collision_safe_margin := 0.001
@export_range(0.0, 1.0, 0.01) var money_drop_chance := 0.33

var player: Node3D
var projectile_parent: Node
var _attack_timer := 0.0
var _health: Health
var _visual_material := StandardMaterial3D.new()

func setup(enemy_player: Node3D, mode: AttackMode, enemy_projectile_parent: Node) -> void:
	player = enemy_player
	attack_mode = mode
	projectile_parent = enemy_projectile_parent

func _ready() -> void:
	add_to_group("enemies")
	_ensure_health()
	_ensure_visuals()

func _physics_process(delta: float) -> void:
	if player == null or _health == null or _health.is_dead():
		return
	_attack_timer = maxf(_attack_timer - delta, 0.0)
	var to_player := player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	if distance <= 0.01:
		return
	var direction_to_player := to_player.normalized()
	var desired_direction := _desired_direction(direction_to_player, distance)
	velocity.x = desired_direction.x * move_speed
	velocity.z = desired_direction.z * move_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
	_try_attack(distance, direction_to_player)

func _desired_direction(direction_to_player: Vector3, distance: float) -> Vector3:
	if attack_mode == AttackMode.RANGED and distance < preferred_range - 0.5:
		direction_to_player = -direction_to_player
	elif attack_mode == AttackMode.RANGED and distance <= preferred_range + 0.5:
		direction_to_player = Vector3.ZERO
	return _avoid_obstacles(direction_to_player)

func _avoid_obstacles(base_direction: Vector3) -> Vector3:
	if base_direction.length_squared() < 0.001:
		return Vector3.ZERO
	var from := global_position + Vector3.UP * 0.45
	var to := from + base_direction.normalized() * obstacle_probe_distance
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = _raycast_exclude_list()
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return base_direction.normalized()
	var side := Vector3(-base_direction.z, 0.0, base_direction.x).normalized()
	return (base_direction + side * 1.2).normalized()

func _raycast_exclude_list() -> Array:
	var excluded := [get_rid()]
	var collision_player := player as CollisionObject3D
	if collision_player != null:
		excluded.append(collision_player.get_rid())
	return excluded

func _try_attack(distance: float, direction_to_player: Vector3) -> void:
	if _attack_timer > 0.0:
		return
	if attack_mode == AttackMode.MELEE and distance <= melee_range:
		_damage_player()
		_attack_timer = attack_cooldown
	elif attack_mode == AttackMode.RANGED:
		_shoot(direction_to_player)
		_attack_timer = attack_cooldown

func _damage_player() -> void:
	if player == null:
		return
	var player_health := player.get_node_or_null("Health")
	if player_health != null and player_health.has_method("apply_damage"):
		var final_damage := maxi(1, contact_damage - InventoryManager.get_equipped_defense())
		player_health.apply_damage(final_damage)

func _shoot(direction_to_player: Vector3) -> void:
	var parent := projectile_parent if projectile_parent != null else get_tree().current_scene
	var projectile := EnemyProjectileScene.new() as CombatProjectile
	projectile.speed = projectile_speed
	projectile.configure(direction_to_player, contact_damage, "player", Color(0.75, 0.75, 0.75, 1.0), "cube")
	parent.add_child(projectile)
	projectile.global_position = global_position + direction_to_player * 1.0 + Vector3.UP * projectile_spawn_height

func _ensure_health() -> void:
	_health = get_node_or_null("Health") as Health
	if _health == null:
		_health = HealthScene.new() as Health
		_health.name = "Health"
		_health.max_health = max_health
		add_child(_health)
	_health.died.connect(_on_died)

func _on_died() -> void:
	if randf() > money_drop_chance:
		queue_free()
		return
	money_dropped.emit(global_position, _roll_money_reward())
	queue_free()

func _roll_money_reward() -> int:
	return randi_range(1, 10)

func _ensure_visuals() -> void:
	_visual_material.albedo_color = Color(0.55, 0.15, 0.12, 1.0) if attack_mode == AttackMode.MELEE else Color(0.22, 0.22, 0.65, 1.0)
	if get_node_or_null("EnemyMesh") == null:
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "EnemyMesh"
		var mesh := SphereMesh.new()
		mesh.radius = 0.55
		mesh.height = 1.3
		mesh_instance.mesh = mesh
		mesh_instance.scale = Vector3(1.0, 1.25, 0.8)
		mesh_instance.material_override = _visual_material
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(mesh_instance)
	if get_node_or_null("EnemyCollision") == null:
		var collision := CollisionShape3D.new()
		collision.name = "EnemyCollision"
		var shape := CapsuleShape3D.new()
		shape.radius = 0.5
		shape.height = 1.25
		collision.shape = shape
		add_child(collision)
