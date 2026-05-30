extends CombatProjectile
class_name SpellProjectile

func _ready() -> void:
	target_group = "enemies"
	visual_kind = "sphere"
	super._ready()
