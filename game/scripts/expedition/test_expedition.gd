extends Node3D

const BASE_SCENE := "res://scenes/base/BaseScene.tscn"
const HealthScene := preload("res://scripts/combat/health.gd")
const SpellCasterScene := preload("res://scripts/combat/spell_caster.gd")
const EnemySpawnerScene := preload("res://scripts/enemy/enemy_spawner.gd")
const CombatHudScene := preload("res://scripts/ui/combat_hud.gd")

var _player_health: Health
var _combat_hud: CombatHud
var _combat_finished := false

func _ready() -> void:
	get_tree().paused = false
	%FinishButton.pressed.connect(_on_finish_pressed)
	_setup_combat()

func _on_finish_pressed() -> void:
	_return_to_base()

func _setup_combat() -> void:
	var player := $PlayerCube
	player.add_to_group("player")
	_ensure_player_shadow(player)

	var projectile_root := Node3D.new()
	projectile_root.name = "ProjectileRoot"
	add_child(projectile_root)

	_player_health = _ensure_player_health(player)
	_player_health.died.connect(_on_player_died)

	var spell_caster := SpellCasterScene.new() as SpellCaster
	spell_caster.name = "SpellCaster"
	spell_caster.setup_projectile_parent(projectile_root)
	player.add_child(spell_caster)

	_combat_hud = CombatHudScene.new() as CombatHud
	_combat_hud.name = "CombatHud"
	_combat_hud.return_to_clan_requested.connect(_return_to_base)
	add_child(_combat_hud)
	_combat_hud.bind_health(_player_health)

	var spawner := EnemySpawnerScene.new() as EnemySpawner
	spawner.name = "EnemySpawner"
	spawner.setup(player, projectile_root)
	spawner.all_waves_defeated.connect(_on_all_waves_defeated)
	add_child(spawner)

func _ensure_player_health(player: Node) -> Health:
	var health := player.get_node_or_null("Health") as Health
	if health == null:
		health = HealthScene.new() as Health
		health.name = "Health"
		player.add_child(health)
	health.max_health = 100
	health.current_health = health.max_health
	return health

func _ensure_player_shadow(player: Node) -> void:
	var mesh := player.get_node_or_null("PlayerMesh") as MeshInstance3D
	if mesh != null:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _on_player_died() -> void:
	if _combat_finished:
		return
	_combat_finished = true
	_combat_hud.show_death()

func _on_all_waves_defeated() -> void:
	if _combat_finished:
		return
	_combat_finished = true
	_combat_hud.show_victory()

func _return_to_base() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(BASE_SCENE)
