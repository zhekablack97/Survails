extends Control

const TEST_EXPEDITION_SCENE := "res://scenes/expedition/TestExpedition.tscn"
const InventoryWindowScene := preload("res://scripts/ui/inventory_window.gd")

var _money_label: Label
var _inventory_window: InventoryWindow
var _inventory_button: Button
var _money_amount := 0

func _ready() -> void:
	%HouseButton.pressed.connect(_on_house_pressed)
	%GoExpeditionButton.pressed.connect(_on_go_expedition_pressed)
	%CloseHouseMenuButton.pressed.connect(_on_close_house_menu_pressed)
	%FirstTerritoryButton.pressed.connect(_on_first_territory_pressed)
	%CloseExpeditionSelectButton.pressed.connect(_on_close_expedition_select_pressed)
	%HouseMenu.visible = false
	%ExpeditionSelect.visible = false
	_build_money_label()
	_build_inventory_button()
	_update_money_label(SaveManager.get_money())
	if not SaveManager.money_changed.is_connected(_update_money_label):
		SaveManager.money_changed.connect(_update_money_label)
	if not LocalizationSettings.locale_changed.is_connected(_on_locale_changed):
		LocalizationSettings.locale_changed.connect(_on_locale_changed)
	_refresh_text()
	SaveManager.save_active_profile()

func _on_house_pressed() -> void:
	%HouseMenu.visible = true

func _on_go_expedition_pressed() -> void:
	SaveManager.save_active_profile()
	%HouseMenu.visible = false
	%ExpeditionSelect.visible = true

func _on_close_house_menu_pressed() -> void:
	%HouseMenu.visible = false

func _on_first_territory_pressed() -> void:
	SaveManager.save_active_profile()
	get_tree().change_scene_to_file(TEST_EXPEDITION_SCENE)

func _on_close_expedition_select_pressed() -> void:
	%ExpeditionSelect.visible = false

func _build_money_label() -> void:
	_money_label = Label.new()
	_money_label.name = "MoneyLabel"
	_money_label.offset_left = 32.0
	_money_label.offset_top = 72.0
	_money_label.offset_right = 360.0
	_money_label.offset_bottom = 104.0
	add_child(_money_label)

func _build_inventory_button() -> void:
	_inventory_button = Button.new()
	_inventory_button.name = "InventoryButton"
	_inventory_button.offset_left = 32.0
	_inventory_button.offset_top = 112.0
	_inventory_button.offset_right = 220.0
	_inventory_button.offset_bottom = 156.0
	_inventory_button.pressed.connect(_open_inventory)
	add_child(_inventory_button)

func _open_inventory() -> void:
	if _inventory_window == null:
		_inventory_window = InventoryWindowScene.new() as InventoryWindow
		add_child(_inventory_window)
	_inventory_window.open()

func _update_money_label(money: int) -> void:
	_money_amount = money
	if _money_label != null:
		_money_label.text = LocalizationSettings.translate("UI_MONEY") % money

func _refresh_text() -> void:
	if _inventory_button != null:
		_inventory_button.text = LocalizationSettings.translate("UI_INVENTORY")
	_update_money_label(_money_amount)

func _on_locale_changed(_locale: String) -> void:
	_refresh_text()
