$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scripts/combat/health.gd",
    "game/scripts/combat/projectile.gd",
    "game/scripts/combat/spell_projectile.gd",
    "game/scripts/combat/enemy_projectile.gd",
    "game/scripts/combat/spell_caster.gd",
    "game/scripts/enemy/enemy_controller.gd",
    "game/scripts/enemy/enemy_spawner.gd",
    "game/scripts/ui/combat_hud.gd",
    "game/scripts/expedition/test_expedition.gd",
    "docs/plans/gameplay-combat-slice.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing gameplay file: $file"
    }
}

function Assert-Contains($file, $needle) {
    $content = Get-Content $file -Raw
    if ($content -notmatch [regex]::Escape($needle)) {
        throw "$file does not contain expected content: $needle"
    }
}

Assert-Contains "game/scripts/combat/health.gd" '@export var max_health := 100'
Assert-Contains "game/scripts/combat/health.gd" 'signal died'
Assert-Contains "game/scripts/combat/projectile.gd" 'class_name CombatProjectile'
Assert-Contains "game/scripts/combat/projectile.gd" 'target_group'
Assert-Contains "game/scripts/combat/projectile.gd" 'PROJECTILE_BLOCKER_GROUP'
Assert-Contains "game/scripts/combat/projectile.gd" '_blocks_projectile'
Assert-Contains "game/scripts/combat/projectile.gd" 'final_damage = maxi(1, damage - InventoryManager.get_equipped_defense())'
Assert-Contains "game/scripts/combat/projectile.gd" 'health.apply_damage(final_damage)'
Assert-Contains "game/scripts/rooms/test_level_generator.gd" 'projectile_blockers'
Assert-Contains "game/scripts/combat/spell_projectile.gd" 'target_group = "enemies"'
Assert-Contains "game/scripts/combat/enemy_projectile.gd" 'target_group = "player"'
Assert-Contains "game/scripts/combat/enemy_projectile.gd" 'visual_kind = "cube"'
Assert-Contains "game/scripts/combat/spell_caster.gd" 'Input.is_action_just_pressed("spell_fire")'
Assert-Contains "game/scripts/combat/spell_caster.gd" 'Input.is_action_just_pressed("spell_ice")'
Assert-Contains "game/scripts/combat/spell_caster.gd" '@export var spell_damage := 10'
Assert-Contains "game/scripts/combat/spell_caster.gd" 'Color(1.0, 0.12, 0.04, 1.0)'
Assert-Contains "game/scripts/combat/spell_caster.gd" 'Color(0.35, 0.85, 1.0, 1.0)'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'enum AttackMode { MELEE, RANGED }'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" '@export var max_health := 30'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" '@export var contact_damage := 5'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" '@export var projectile_spawn_height := 0.35'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'Vector3.UP * projectile_spawn_height'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" '@export var preferred_range := 5.0'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'intersect_ray'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'ProjectSettings.get_setting("physics/3d/default_gravity")'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'is_on_floor()'
Assert-Contains "game/scripts/enemy/enemy_controller.gd" 'elif attack_mode == AttackMode.RANGED:'
Assert-Contains "game/scenes/expedition/TestExpedition.tscn" 'anchor_left = 1.0'
Assert-Contains "game/scenes/expedition/TestExpedition.tscn" 'offset_left = -180.0'
Assert-Contains "game/scenes/expedition/TestExpedition.tscn" 'text = "UI_FINISH_EXPEDITION"'
Assert-Contains "game/scripts/enemy/enemy_spawner.gd" 'signal all_waves_defeated'
Assert-Contains "game/scripts/enemy/enemy_spawner.gd" 'reinforcement_delay'
Assert-Contains "game/scripts/ui/combat_hud.gd" 'PlayerHealthBar'
Assert-Contains "game/scripts/ui/combat_hud.gd" 'show_death'
Assert-Contains "game/scripts/ui/combat_hud.gd" 'show_victory'
Assert-Contains "game/scripts/ui/combat_hud.gd" 'return_to_clan_requested'
Assert-Contains "game/scripts/ui/combat_hud.gd" '_on_return_button_pressed'
Assert-Contains "game/scripts/expedition/test_expedition.gd" 'health.max_health = 100'
Assert-Contains "game/scripts/expedition/test_expedition.gd" 'SpellCaster'
Assert-Contains "game/scripts/expedition/test_expedition.gd" 'EnemySpawner'
Assert-Contains "game/scripts/expedition/test_expedition.gd" 'CombatHud'
Assert-Contains "game/project.godot" 'spell_fire'
Assert-Contains "game/project.godot" 'physical_keycode":49'
Assert-Contains "game/project.godot" 'spell_ice'
Assert-Contains "game/project.godot" 'physical_keycode":50'
Assert-Contains "docs/project-context.md" 'docs/plans/gameplay-combat-slice.md'
Assert-Contains "docs/plans/gameplay-combat-slice.md" 'Requirement Checklist From User Message'

$allScripts = Get-ChildItem game/scripts -Recurse -Filter *.gd
foreach ($script in $allScripts) {
    $content = Get-Content $script.FullName -Raw
    if ($content.Contains('`n') -or $content.Contains('`t')) {
        throw "Script contains escaped PowerShell newline/tab leftovers: $($script.FullName)"
    }
}

Write-Host "Gameplay combat verification passed."
