$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scripts/items/item_database.gd",
    "game/scripts/inventory/inventory_manager.gd",
    "game/scripts/ui/inventory_window.gd",
    "game/scripts/ui/inventory_drag_button.gd",
    "game/scripts/ui/chest_loot_window.gd",
    "game/scripts/ui/pause_menu.gd",
    "game/scripts/loot/chest_controller.gd",
    "docs/architecture/inventory-systems.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing inventory-system file: $file"
    }
}

function Assert-Contains($file, $needle) {
    $content = Get-Content $file -Raw
    if ($content -notmatch [regex]::Escape($needle)) {
        throw "$file does not contain expected content: $needle"
    }
}

Assert-Contains "game/project.godot" 'InventoryManager="*res://scripts/inventory/inventory_manager.gd"'
Assert-Contains "game/project.godot" 'interact='
Assert-Contains "game/scripts/items/item_database.gd" 'class_name ItemDatabase'
Assert-Contains "game/scripts/items/item_database.gd" '"defense"'
Assert-Contains "game/scripts/items/item_database.gd" '"weight"'
Assert-Contains "game/scripts/inventory/inventory_manager.gd" 'signal inventory_changed'
Assert-Contains "game/scripts/inventory/inventory_manager.gd" 'func add_item'
Assert-Contains "game/scripts/inventory/inventory_manager.gd" 'func equip_item'
Assert-Contains "game/scripts/inventory/inventory_manager.gd" 'func unequip_item'
Assert-Contains "game/scripts/inventory/inventory_manager.gd" 'func get_equipped_defense'
Assert-Contains "game/scripts/save/save_manager.gd" '"inventory"'
Assert-Contains "game/scripts/save/save_manager.gd" '"equipment"'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'class_name InventoryWindow'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'BackpackGrid'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'EquipmentPanel'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'set_drag_forwarding'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'create_drag_preview'
Assert-Contains "game/scripts/ui/inventory_drag_button.gd" 'class_name InventoryDragButton'
Assert-Contains "game/scripts/ui/inventory_drag_button.gd" 'set_drag_preview'
Assert-Contains "game/scripts/ui/inventory_drag_button.gd" '_get_drag_data'
Assert-Contains "game/scripts/ui/inventory_window.gd" '_can_drop_on_equipment_slot'
Assert-Contains "game/scripts/ui/inventory_window.gd" '_drop_on_equipment_slot'
Assert-Contains "game/scripts/ui/inventory_window.gd" '_can_drop_on_backpack'
Assert-Contains "game/scripts/ui/inventory_window.gd" '_drop_on_backpack'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'Color(1.0, 1.0, 1.0, 0.78)'
Assert-Contains "game/scripts/ui/inventory_window.gd" 'LocalizationSettings.translate'
Assert-Contains "game/scripts/ui/chest_loot_window.gd" 'class_name ChestLootWindow'
Assert-Contains "game/scripts/ui/chest_loot_window.gd" 'loot_taken'
Assert-Contains "game/scripts/ui/chest_loot_window.gd" 'InventoryManager.add_item'
Assert-Contains "game/scripts/ui/pause_menu.gd" 'class_name ExpeditionPauseMenu'
Assert-Contains "game/scripts/ui/pause_menu.gd" 'SettingsPanel'
Assert-Contains "game/scripts/ui/pause_menu.gd" 'LocalizationSettings.set_locale'
Assert-Contains "game/scripts/expedition/test_expedition.gd" '_expedition_locked'
Assert-Contains "game/scripts/expedition/test_expedition.gd" 'not _expedition_locked'
Assert-Contains "game/scripts/loot/chest_controller.gd" 'class_name ChestController'
Assert-Contains "game/scripts/loot/chest_controller.gd" 'ChestLootWindow'
Assert-Contains "game/scripts/rooms/test_level_generator.gd" 'ChestController'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'InventoryManager.get_equipped_defense'

Write-Host "Inventory system verification passed."
