extends Area3D
class_name MoneyPickup

signal money_collected(amount: int)

@export var amount := 5
@export var fall_height := 0.45
@export var coin_radius := 0.35
@export var coin_height := 0.08

func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)
	_build_coin()
	global_position.y += fall_height

func _physics_process(delta: float) -> void:
	if global_position.y > coin_height * 0.5:
		global_position.y = maxf(coin_height * 0.5, global_position.y - 4.0 * delta)

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	money_collected.emit(amount)
	queue_free()

func _build_coin() -> void:
	if get_node_or_null("CoinCollision") == null:
		var collision := CollisionShape3D.new()
		collision.name = "CoinCollision"
		var shape := CylinderShape3D.new()
		shape.radius = coin_radius
		shape.height = coin_height
		collision.shape = shape
		add_child(collision)
	if get_node_or_null("CoinMesh") == null:
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "CoinMesh"
		var mesh := CylinderMesh.new()
		mesh.top_radius = coin_radius
		mesh.bottom_radius = coin_radius
		mesh.height = coin_height
		mesh_instance.mesh = mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(1.0, 0.86, 0.08, 1.0)
		material.emission_enabled = true
		material.emission = Color(1.0, 0.68, 0.05, 1.0)
		material.emission_energy_multiplier = 0.25
		mesh_instance.material_override = material
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(mesh_instance)
