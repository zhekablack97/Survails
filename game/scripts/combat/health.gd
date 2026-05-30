extends Node
class_name Health

signal health_changed(current_health: int, max_health: int)
signal died

@export var max_health := 100

var current_health := 100
var _dead := false

func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)

func apply_damage(amount: int) -> void:
	if _dead or amount <= 0:
		return
	current_health = maxi(current_health - amount, 0)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		_dead = true
		died.emit()

func heal(amount: int) -> void:
	if _dead or amount <= 0:
		return
	current_health = mini(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)

func is_dead() -> bool:
	return _dead
