$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scripts/save/save_manager.gd",
    "game/scripts/loot/money_pickup.gd",
    "game/scripts/expedition/exit_gate.gd",
    "docs/architecture/save-systems.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing save-system file: $file"
    }
}

function Assert-Contains($file, $needle) {
    $content = Get-Content $file -Raw
    if ($content -notmatch [regex]::Escape($needle)) {
        throw "$file does not contain expected content: $needle"
    }
}

Assert-Contains "game/project.godot" 'SaveManager="*res://scripts/save/save_manager.gd"'
Assert-Contains "game/scripts/save/save_manager.gd" 'const SLOT_COUNT := 3'
Assert-Contains "game/scripts/save/save_manager.gd" 'user://saves'
Assert-Contains "game/scripts/save/save_manager.gd" 'create_profile'
Assert-Contains "game/scripts/save/save_manager.gd" 'load_profile'
Assert-Contains "game/scripts/save/save_manager.gd" 'load_last_active_profile'
Assert-Contains "game/scripts/save/save_manager.gd" 'add_money'
Assert-Contains "game/scripts/save/save_manager.gd" 'set_inventory_state'
Assert-Contains "game/scripts/save/save_manager.gd" '"inventory"'
Assert-Contains "game/scripts/save/save_manager.gd" '"equipment"'
Assert-Contains "game/scripts/menu/main_menu.gd" 'ContinueButton'
Assert-Contains "game/scripts/menu/main_menu.gd" 'LoadProfileButton'
Assert-Contains "game/scripts/menu/main_menu.gd" 'SlotSelectPanel'
Assert-Contains "game/scripts/base/base_scene.gd" 'MoneyLabel'
Assert-Contains "game/scripts/base/base_scene.gd" 'SaveManager.get_money()'
Assert-Contains "game/scripts/loot/money_pickup.gd" 'class_name MoneyPickup'
Assert-Contains "game/scripts/loot/money_pickup.gd" 'CylinderMesh'
Assert-Contains "game/scripts/loot/money_pickup.gd" 'money_collected'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'money_dropped'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" '@export_range(0.0, 1.0, 0.01) var money_drop_chance := 0.33'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'money_dropped.emit(global_position, _roll_money_reward())'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'randf() > money_drop_chance'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'randi_range(1, 10)'
Assert-Contains "game/scripts/expedition/test_expedition.gd" 'ExitGate'
Assert-Contains "game/scripts/expedition/test_expedition.gd" '_pending_money'
Assert-Contains "game/scripts/expedition/test_expedition.gd" '_loot_confirmed'
Assert-Contains "game/scripts/expedition/test_expedition.gd" 'SaveManager.add_money'
Assert-Contains "game/scripts/expedition/exit_gate.gd" 'class_name ExitGate'
Assert-Contains "game/scripts/expedition/exit_gate.gd" 'body_entered'
Assert-Contains "docs/project-context.md" 'docs/architecture/save-systems.md'
Assert-Contains "docs/architecture/save-systems.md" '3 profile slots'

Write-Host "Save system verification passed."
