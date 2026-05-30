extends Node

signal locale_changed(locale: String)

const DEFAULT_LOCALE := "ru"

const MESSAGES := {
	"en": {
		"UI_CONTINUE": "Continue",
		"UI_LOAD_PROFILE": "Load profile",
		"UI_CHOOSE_SLOT": "Choose a slot",
		"UI_SLOT_OCCUPIED": "Slot %d: day %d, money %d",
		"UI_SLOT_EMPTY": "Slot %d: empty",
		"UI_BACK": "Back",
		"UI_MONEY": "Money: %d",
		"UI_INVENTORY": "Inventory",
		"UI_SETTINGS": "Settings",
		"UI_HP": "HP: %d / %d",
		"UI_LOOT": "Loot: %d",
		"UI_COMBAT_YOU_DIED": "You died",
		"UI_COMBAT_RETURN_TO_CLAN": "Return to clan",
		"UI_COMBAT_VICTORY_HINT": "Enemies defeated. Find the white gate.",
		"UI_COMBAT_GATE_OPEN": "Gate open\nLoot: %d",
		"UI_COMBAT_RETURN_SETTLEMENT": "Return to settlement",
		"UI_COMBAT_CONTINUE_COLLECTING": "Continue collecting",
		"UI_DEV_TEST_LEVEL": "Test level",
		"UI_LANG_RU": "Russian",
		"UI_LANG_EN": "English",
		"UI_CHARACTER": "Character",
		"UI_BACKPACK": "Backpack",
		"UI_DEFENSE": "Defense",
		"UI_EQUIPPED_WEIGHT": "Equipped weight",
		"UI_EMPTY": "empty",
		"UI_WEAPON": "Weapon",
		"UI_ARMOR": "Armor",
		"UI_BOOTS": "Boots",
		"UI_ACCESSORY": "Accessory",
		"UI_SELECT_ITEM_HINT": "Choose an item in the backpack, then press a matching character slot.",
		"UI_WRONG_SLOT": "This item cannot be equipped in the selected slot.",
		"UI_EMPTY_SLOT": "Slot is empty.",
		"UI_SLOT": "Slot",
		"UI_WEIGHT": "Weight",
		"UI_CHEST": "Chest",
		"UI_TAKE": "Take",
		"UI_CHEST_HINT": "You found an item. Take it to move it into your backpack.",
		"ITEM_RED_ARMOR_NAME": "Red armor",
		"ITEM_RED_ARMOR_DESC": "Training armor: decent defense and moderate weight.",
		"ITEM_BLUE_ARMOR_NAME": "Blue heavy armor",
		"ITEM_BLUE_ARMOR_DESC": "A heavy test cuirass with high defense.",
		"ITEM_GREEN_BOOTS_NAME": "Green boots",
		"ITEM_GREEN_BOOTS_DESC": "Light boots for testing the footwear slot.",
		"ITEM_YELLOW_SWORD_NAME": "Yellow sword",
		"ITEM_YELLOW_SWORD_DESC": "Weapon placeholder. It does not affect damage yet.",
		"ITEM_WHITE_CHARM_NAME": "White charm",
		"ITEM_WHITE_CHARM_DESC": "Accessory placeholder for future magic."
	},
	"ru": {
		"UI_CONTINUE": "Продолжить",
		"UI_LOAD_PROFILE": "Загрузить профиль",
		"UI_CHOOSE_SLOT": "Выберите слот",
		"UI_SLOT_OCCUPIED": "Слот %d: день %d, деньги %d",
		"UI_SLOT_EMPTY": "Слот %d: пусто",
		"UI_BACK": "Назад",
		"UI_MONEY": "Деньги: %d",
		"UI_INVENTORY": "Инвентарь",
		"UI_SETTINGS": "Настройки",
		"UI_HP": "HP: %d / %d",
		"UI_LOOT": "Добыча: %d",
		"UI_COMBAT_YOU_DIED": "Ты погиб",
		"UI_COMBAT_RETURN_TO_CLAN": "Переместиться в клан",
		"UI_COMBAT_VICTORY_HINT": "Враги побеждены. Найди белые ворота.",
		"UI_COMBAT_GATE_OPEN": "Ворота открыты\nДобыча: %d",
		"UI_COMBAT_RETURN_SETTLEMENT": "Вернуться в поселение",
		"UI_COMBAT_CONTINUE_COLLECTING": "Продолжить сборы",
		"UI_DEV_TEST_LEVEL": "Тестовый уровень",
		"UI_LANG_RU": "Русский",
		"UI_LANG_EN": "English",
		"UI_CHARACTER": "Персонаж",
		"UI_BACKPACK": "Рюкзак",
		"UI_DEFENSE": "Защита",
		"UI_EQUIPPED_WEIGHT": "Одетый вес",
		"UI_EMPTY": "пусто",
		"UI_WEAPON": "Оружие",
		"UI_ARMOR": "Броня",
		"UI_BOOTS": "Сапоги",
		"UI_ACCESSORY": "Аксессуар",
		"UI_SELECT_ITEM_HINT": "Выбери предмет в рюкзаке, затем нажми подходящий слот персонажа.",
		"UI_WRONG_SLOT": "Этот предмет нельзя надеть в выбранный слот.",
		"UI_EMPTY_SLOT": "Слот пуст.",
		"UI_SLOT": "Слот",
		"UI_WEIGHT": "Вес",
		"UI_CHEST": "Сундук",
		"UI_TAKE": "Забрать",
		"UI_CHEST_HINT": "Ты нашел предмет. Забери его, чтобы положить в рюкзак.",
		"ITEM_RED_ARMOR_NAME": "Красная броня",
		"ITEM_RED_ARMOR_DESC": "Учебная броня: заметная защита и умеренный вес.",
		"ITEM_BLUE_ARMOR_NAME": "Синяя тяжелая броня",
		"ITEM_BLUE_ARMOR_DESC": "Тяжелый тестовый доспех с высокой защитой.",
		"ITEM_GREEN_BOOTS_NAME": "Зеленые сапоги",
		"ITEM_GREEN_BOOTS_DESC": "Легкие сапоги для проверки слота обуви.",
		"ITEM_YELLOW_SWORD_NAME": "Желтый меч",
		"ITEM_YELLOW_SWORD_DESC": "Оружейный плейсхолдер. Сейчас не влияет на урон.",
		"ITEM_WHITE_CHARM_NAME": "Белый оберег",
		"ITEM_WHITE_CHARM_DESC": "Аксессуар-заготовка для будущей магии."
	}
}

func _ready() -> void:
	set_locale(DEFAULT_LOCALE)

func set_locale(locale: String) -> void:
	if not MESSAGES.has(locale):
		locale = DEFAULT_LOCALE
	TranslationServer.set_locale(locale)
	locale_changed.emit(locale)

func translate(key: String) -> String:
	var locale := TranslationServer.get_locale()
	var messages: Dictionary = MESSAGES.get(locale, MESSAGES[DEFAULT_LOCALE])
	if messages.has(key):
		return str(messages[key])
	var server_value := tr(key)
	return server_value if server_value != "" else key
