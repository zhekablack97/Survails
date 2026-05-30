extends Node
class_name ItemDatabase

const SLOT_WEAPON := "weapon"
const SLOT_ARMOR := "armor"
const SLOT_BOOTS := "boots"
const SLOT_ACCESSORY := "accessory"

const ITEMS := {
	"red_armor": {
		"name": "Красная броня",
		"description": "Учебная броня: заметная защита и умеренный вес.",
		"slot": SLOT_ARMOR,
		"icon_color": Color(0.85, 0.18, 0.12, 1.0),
		"defense": 2,
		"weight": 3
	},
	"blue_armor": {
		"name": "Синяя тяжелая броня",
		"description": "Тяжелый тестовый доспех с высокой защитой.",
		"slot": SLOT_ARMOR,
		"icon_color": Color(0.15, 0.35, 0.95, 1.0),
		"defense": 4,
		"weight": 6
	},
	"green_boots": {
		"name": "Зеленые сапоги",
		"description": "Легкие сапоги для проверки слота обуви.",
		"slot": SLOT_BOOTS,
		"icon_color": Color(0.18, 0.75, 0.28, 1.0),
		"defense": 1,
		"weight": 1
	},
	"yellow_sword": {
		"name": "Желтый меч",
		"description": "Оружейный плейсхолдер. Сейчас не влияет на урон.",
		"slot": SLOT_WEAPON,
		"icon_color": Color(0.95, 0.78, 0.18, 1.0),
		"defense": 0,
		"weight": 2
	},
	"white_charm": {
		"name": "Белый оберег",
		"description": "Аксессуар-заготовка для будущей магии.",
		"slot": SLOT_ACCESSORY,
		"icon_color": Color(0.92, 0.92, 0.86, 1.0),
		"defense": 1,
		"weight": 0
	}
}

static func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, {})

static func get_all_item_ids() -> Array:
	return ITEMS.keys()

static func get_random_item_id() -> String:
	var ids := get_all_item_ids()
	if ids.is_empty():
		return ""
	return ids[randi_range(0, ids.size() - 1)]
