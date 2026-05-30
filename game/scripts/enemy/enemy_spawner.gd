extends Node3D
class_name EnemySpawner

signal all_waves_defeated
signal enemy_spawned(enemy: EnemyController)

const EnemyScene := preload("res://scripts/enemy/enemy_controller.gd")

@export var reinforcement_delay := 1.2

var _player: Node3D
var _projectile_parent: Node
var _current_wave := 0
var _waiting_for_reinforcements := false
var _finished := false

var _waves := [
	[
		{"position": Vector3(-8.0, 1.2, -6.0), "mode": EnemyController.AttackMode.MELEE},
		{"position": Vector3(8.0, 1.2, -7.0), "mode": EnemyController.AttackMode.RANGED},
		{"position": Vector3(-14.0, 1.2, 0.0), "mode": EnemyController.AttackMode.MELEE}
	],
	[
		{"position": Vector3(-10.0, 1.2, 7.0), "mode": EnemyController.AttackMode.MELEE},
		{"position": Vector3(0.0, 1.2, -12.0), "mode": EnemyController.AttackMode.MELEE},
		{"position": Vector3(10.0, 1.2, 6.0), "mode": EnemyController.AttackMode.RANGED},
		{"position": Vector3(14.0, 1.2, -1.0), "mode": EnemyController.AttackMode.RANGED}
	]
]

func setup(enemy_player: Node3D, enemy_projectile_parent: Node) -> void:
	_player = enemy_player
	_projectile_parent = enemy_projectile_parent

func _ready() -> void:
	_spawn_next_wave()

func _process(_delta: float) -> void:
	if _finished or _waiting_for_reinforcements:
		return
	if _alive_enemies().is_empty():
		if _current_wave < _waves.size():
			_waiting_for_reinforcements = true
			get_tree().create_timer(reinforcement_delay).timeout.connect(_spawn_next_wave)
		else:
			_finished = true
			all_waves_defeated.emit()

func _spawn_next_wave() -> void:
	_waiting_for_reinforcements = false
	if _player == null or _current_wave >= _waves.size():
		return
	for definition in _waves[_current_wave]:
		var enemy := EnemyScene.new() as EnemyController
		enemy.setup(_player, definition["mode"], _projectile_parent)
		add_child(enemy)
		enemy.global_position = definition["position"]
		enemy_spawned.emit(enemy)
	_current_wave += 1

func _alive_enemies() -> Array:
	return get_tree().get_nodes_in_group("enemies")
