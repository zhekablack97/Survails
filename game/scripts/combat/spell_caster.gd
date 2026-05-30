extends Node
class_name SpellCaster

const SpellProjectileScene := preload("res://scripts/combat/spell_projectile.gd")

@export var spell_damage := 10
@export var projectile_spawn_distance := 1.3
@export var projectile_spawn_height := 0.6

var fire_color := Color(1.0, 0.12, 0.04, 1.0)
var ice_color := Color(0.35, 0.85, 1.0, 1.0)
var _projectile_parent_node: Node

func setup_projectile_parent(parent: Node) -> void:
	_projectile_parent_node = parent

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("spell_fire"):
		_cast_spell(fire_color)
	if Input.is_action_just_pressed("spell_ice"):
		_cast_spell(ice_color)

func _cast_spell(color: Color) -> void:
	var owner_body := get_parent() as Node3D
	if owner_body == null:
		return
	var forward := -owner_body.global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.001:
		forward = Vector3.FORWARD
	forward = forward.normalized()

	var projectile := SpellProjectileScene.new() as CombatProjectile
	projectile.configure(forward, spell_damage, "enemies", color, "sphere")
	_projectile_parent().add_child(projectile)
	projectile.global_position = owner_body.global_position + forward * projectile_spawn_distance + Vector3.UP * projectile_spawn_height

func _projectile_parent() -> Node:
	if _projectile_parent_node != null:
		return _projectile_parent_node
	return get_tree().current_scene
