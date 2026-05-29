$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scripts/rooms/test_level_generator.gd",
    "game/scripts/player/follow_camera.gd",
    "game/scenes/expedition/TestExpedition.tscn",
    "docs/architecture/expedition-systems.md",
    "docs/architecture/combat-systems.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing required generated-level file: $file"
    }
}

$generator = Get-Content "game/scripts/rooms/test_level_generator.gd" -Raw
$generatorChecks = @(
    "extends Node3D",
    "FastNoiseLite",
    "level_size",
    "tree_spacing",
    "tree_noise_threshold",
    "spawn_safe_radius",
    "border_height",
    "_generate_level",
    "_add_arena_floor",
    "_add_borders",
    "_add_noise_trees",
    "_add_tree",
    "ArenaFloor",
    "Border",
    "Tree",
    "StaticBody3D",
    "BoxMesh",
    "BoxShape3D"
)

foreach ($needle in $generatorChecks) {
    if ($generator -notmatch [regex]::Escape($needle)) {
        throw "test_level_generator.gd does not contain expected content: $needle"
    }
}

if ($generator -match "_add_room") {
    throw "test_level_generator.gd must not use room generation for the arena prototype."
}
if ($generator -match "_add_corridor") {
    throw "test_level_generator.gd must not use corridor generation for the arena prototype."
}

$camera = Get-Content "game/scripts/player/follow_camera.gd" -Raw
$cameraChecks = @(
    "extends Camera3D",
    "target_path",
    "follow_offset := Vector3(0.0, 12.0, 12.0)",
    "fixed_rotation_degrees := Vector3(-45.0, 0.0, 0.0)",
    "rotation_degrees = fixed_rotation_degrees",
    "global_position = _target.global_position + follow_offset"
)

foreach ($needle in $cameraChecks) {
    if ($camera -notmatch [regex]::Escape($needle)) {
        throw "follow_camera.gd does not contain expected content: $needle"
    }
}

if ($camera -match "look_at") {
    throw "follow_camera.gd must not call look_at during follow; camera rotation should stay fixed."
}
if ($camera -match "lerp") {
    throw "follow_camera.gd must not use lerp yet; instant follow avoids camera bounce during prototype movement."
}

$scene = Get-Content "game/scenes/expedition/TestExpedition.tscn" -Raw
$sceneChecks = @(
    "res://scripts/rooms/test_level_generator.gd",
    "res://scripts/player/follow_camera.gd",
    '[node name="LevelRoot" type="Node3D" parent="."]',
    '[node name="Camera3D" type="Camera3D" parent="."]',
    'target_path = NodePath("../PlayerCube")',
    '[node name="PlayerCube" type="CharacterBody3D" parent="."]'
)

foreach ($needle in $sceneChecks) {
    if ($scene -notmatch [regex]::Escape($needle)) {
        throw "TestExpedition.tscn does not contain expected content: $needle"
    }
}

$expeditionDocs = Get-Content "docs/architecture/expedition-systems.md" -Raw
if ($expeditionDocs -notmatch "First Arena Noise Level Implementation") {
    throw "Expedition documentation does not describe the first arena noise level implementation."
}

$combatDocs = Get-Content "docs/architecture/combat-systems.md" -Raw
if ($combatDocs -notmatch "Follow Camera Implementation") {
    throw "Combat documentation does not describe the follow camera implementation."
}

Write-Host "Generated level scaffold verification passed."
