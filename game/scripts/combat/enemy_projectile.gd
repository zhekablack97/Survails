extends CombatProjectile
class_name EnemyProjectile

func _ready() -> void:
	target_group = "player"
	visual_kind = "cube"
	visual_size = Vector3(0.35, 0.35, 0.35)
	super._ready()
