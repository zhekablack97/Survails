$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scenes/expedition/TestExpedition.tscn",
    "game/scripts/rooms/test_level_generator.gd",
    "docs/architecture/expedition-systems.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing required lighting file: $file"
    }
}

$scene = Get-Content "game/scenes/expedition/TestExpedition.tscn" -Raw
$sceneChecks = @(
    "shadow_enabled = true",
    "shadow_bias =",
    "ambient_light_source =",
    "ambient_light_energy =",
    "PlayerMesh",
    "cast_shadow ="
)

foreach ($needle in $sceneChecks) {
    if ($scene -notmatch [regex]::Escape($needle)) {
        throw "TestExpedition.tscn does not contain expected lighting content: $needle"
    }
}

$generator = Get-Content "game/scripts/rooms/test_level_generator.gd" -Raw
$generatorChecks = @(
    "cast_shadow",
    "GeometryInstance3D.SHADOW_CASTING_SETTING_ON"
)

foreach ($needle in $generatorChecks) {
    if ($generator -notmatch [regex]::Escape($needle)) {
        throw "test_level_generator.gd does not contain expected shadow content: $needle"
    }
}

$docs = Get-Content "docs/architecture/expedition-systems.md" -Raw
if ($docs -notmatch "Lighting And Shadows") {
    throw "Expedition documentation does not describe lighting and shadows."
}

Write-Host "Lighting and shadows verification passed."
