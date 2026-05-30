$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scripts/player/player_controller.gd",
    "game/scenes/expedition/TestExpedition.tscn",
    "docs/architecture/combat-systems.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing required player-control file: $file"
    }
}

$project = Get-Content "game/project.godot" -Raw
$inputActions = @(
    "move_forward",
    "move_back",
    "move_left",
    "move_right"
)

foreach ($action in $inputActions) {
    if ($project -notmatch [regex]::Escape($action)) {
        throw "Missing input action in project.godot: $action"
    }
}

$playerScript = Get-Content "game/scripts/player/player_controller.gd" -Raw
$scriptChecks = @(
    "extends CharacterBody3D",
    "Input.get_vector",
    "move_forward",
    "move_back",
    "move_left",
    "move_right",
    "intersect_ray",
    "look_at",
    "move_and_slide",
    "gravity",
    "is_on_floor",
    "safe_margin"
)

foreach ($needle in $scriptChecks) {
    if ($playerScript -notmatch [regex]::Escape($needle)) {
        throw "player_controller.gd does not contain expected content: $needle"
    }
}

$scene = Get-Content "game/scenes/expedition/TestExpedition.tscn" -Raw
$sceneChecks = @(
    '0, 1.2, 0',
    'res://scripts/player/player_controller.gd',
    '[node name="PlayerCube" type="CharacterBody3D"',
    '[node name="PlayerMesh" type="MeshInstance3D" parent="PlayerCube"',
    '[node name="PlayerCollision" type="CollisionShape3D" parent="PlayerCube"',
    '[node name="Camera3D" type="Camera3D" parent="."'
)

foreach ($needle in $sceneChecks) {
    if ($scene -notmatch [regex]::Escape($needle)) {
        throw "TestExpedition.tscn does not contain expected content: $needle"
    }
}

$docs = Get-Content "docs/architecture/combat-systems.md" -Raw
if ($docs -notmatch "Player Controller Implementation") {
    throw "Combat documentation does not describe the player controller implementation."
}

Write-Host "Player control scaffold verification passed."
