extends Node3D

const BASE_SCENE := "res://scenes/base/BaseScene.tscn"
const HealthScene := preload("res://scripts/combat/health.gd")
const SpellCasterScene := preload("res://scripts/combat/spell_caster.gd")
const EnemySpawnerScene := preload("res://scripts/enemy/enemy_spawner.gd")
const CombatHudScene := preload("res://scripts/ui/combat_hud.gd")
const InventoryWindowScene := preload("res://scripts/ui/inventory_window.gd")
const ExpeditionPauseMenuScene := preload("res://scripts/ui/pause_menu.gd")
const MoneyPickupScene := preload("res://scripts/loot/money_pickup.gd")
const ExitGateScene := preload("res://scripts/expedition/exit_gate.gd")

var _player_health: Health
var _combat_hud: CombatHud
var _combat_finished := false
var _expedition_locked := false
var _pending_money := 0
var _loot_confirmed := false
var _exit_gate: ExitGate
var _loot_root: Node3D
var _inventory_window: InventoryWindow
var _pause_menu: ExpeditionPauseMenu

func _ready() -> void:
	get_tree().paused = false
	%FinishButton.pressed.connect(_on_finish_pressed)
	_setup_pause_menu()
	_setup_combat()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _pause_menu != null and not _expedition_locked:
		if get_tree().paused and not _pause_menu.visible:
			return
		if get_tree().paused:
			_pause_menu.close()
		else:
			_pause_menu.open()

func _on_finish_pressed() -> void:
	_return_to_base()

func _setup_pause_menu() -> void:
	_pause_menu = ExpeditionPauseMenuScene.new() as ExpeditionPauseMenu
	_pause_menu.inventory_requested.connect(_open_inventory_from_pause)
	add_child(_pause_menu)

func _setup_combat() -> void:
	var player := $PlayerCube
	player.add_to_group("player")
	_ensure_player_shadow(player)

	var projectile_root := Node3D.new()
	projectile_root.name = "ProjectileRoot"
	add_child(projectile_root)

	_loot_root = Node3D.new()
	_loot_root.name = "LootRoot"
	add_child(_loot_root)

	_player_health = _ensure_player_health(player)
	_player_health.died.connect(_on_player_died)

	var spell_caster := SpellCasterScene.new() as SpellCaster
	spell_caster.name = "SpellCaster"
	spell_caster.setup_projectile_parent(projectile_root)
	player.add_child(spell_caster)

	_combat_hud = CombatHudScene.new() as CombatHud
	_combat_hud.name = "CombatHud"
	_combat_hud.return_to_clan_requested.connect(_confirm_return_to_base)
	_combat_hud.continue_collecting_requested.connect(_on_continue_collecting_requested)
	add_child(_combat_hud)
	_combat_hud.bind_health(_player_health)
	_combat_hud.set_pending_money(_pending_money)

	var spawner := EnemySpawnerScene.new() as EnemySpawner
	spawner.name = "EnemySpawner"
	spawner.setup(player, projectile_root)
	spawner.enemy_spawned.connect(_on_enemy_spawned)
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

func _on_enemy_spawned(enemy: EnemyController) -> void:
	enemy.money_dropped.connect(_on_enemy_money_dropped)

func _on_enemy_money_dropped(drop_position: Vector3, amount: int) -> void:
	var pickup := MoneyPickupScene.new() as MoneyPickup
	pickup.amount = amount
	_loot_root.add_child(pickup)
	pickup.global_position = drop_position
	pickup.money_collected.connect(_on_money_collected)

func _on_money_collected(amount: int) -> void:
	_pending_money += amount
	_combat_hud.set_pending_money(_pending_money)

func _on_player_died() -> void:
	_pending_money = 0
	_combat_hud.set_pending_money(_pending_money)
	if _expedition_locked:
		return
	_expedition_locked = true
	_combat_finished = true
	_combat_hud.show_death()

func _on_all_waves_defeated() -> void:
	if _combat_finished:
		return
	_combat_finished = true
	_spawn_exit_gate()
	_combat_hud.show_exit_gate_available()

func _spawn_exit_gate() -> void:
	if _exit_gate != null:
		return
	_exit_gate = ExitGateScene.new() as ExitGate
	_exit_gate.name = "ExitGate"
	add_child(_exit_gate)
	_exit_gate.global_position = Vector3(0.0, 0.0, -18.0)
	_exit_gate.exit_entered.connect(_on_exit_gate_entered)

func _on_exit_gate_entered() -> void:
	_expedition_locked = true
	_combat_hud.show_exit_gate_menu(_pending_money)

func _on_continue_collecting_requested() -> void:
	_expedition_locked = false

func _open_inventory_from_pause() -> void:
	if _inventory_window == null:
		_inventory_window = InventoryWindowScene.new() as InventoryWindow
		add_child(_inventory_window)
	_inventory_window.open()

func _confirm_return_to_base() -> void:
	_loot_confirmed = true
	_return_to_base()

func _return_to_base() -> void:
	if _loot_confirmed and _pending_money > 0:
		SaveManager.add_money(_pending_money)
		_pending_money = 0
	get_tree().paused = false
	SaveManager.save_active_profile()
	get_tree().change_scene_to_file(BASE_SCENE)
