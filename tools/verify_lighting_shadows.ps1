$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scenes/expedition/TestExpedition.tscn",
    "game/scenes/shared/DefaultOutdoorLighting.tscn",
    "game/resources/environment/default_outdoor_environment.tres",
    "game/scripts/rooms/test_level_generator.gd",
    "docs/architecture/expedition-systems.md",
    "game/project.godot"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing required lighting file: $file"
    }
}

$scene = Get-Content "game/scenes/expedition/TestExpedition.tscn" -Raw
$sceneChecks = @(
    "DefaultOutdoorLighting.tscn",
    "PlayerMesh",
    "cast_shadow ="
)

foreach ($needle in $sceneChecks) {
    if ($scene -notmatch [regex]::Escape($needle)) {
        throw "TestExpedition.tscn does not contain expected lighting content: $needle"
    }
}

$lighting = Get-Content "game/scenes/shared/DefaultOutdoorLighting.tscn" -Raw
$lightingChecks = @(
    "default_outdoor_environment.tres",
    "DirectionalLight3D",
    "shadow_enabled = true",
    "directional_shadow_blend_splits = true",
    "shadow_filter = 2",
    "shadow_blur =",
    "light_angular_size ="
)

foreach ($needle in $lightingChecks) {
    if ($lighting -notmatch [regex]::Escape($needle)) {
        throw "DefaultOutdoorLighting.tscn does not contain expected lighting content: $needle"
    }
}

$environment = Get-Content "game/resources/environment/default_outdoor_environment.tres" -Raw
$environmentChecks = @(
    "ProceduralSkyMaterial",
    "background_mode = 2",
    "ambient_light_source = 3",
    "tonemap_mode = 3"
)

foreach ($needle in $environmentChecks) {
    if ($environment -notmatch [regex]::Escape($needle)) {
        throw "default_outdoor_environment.tres does not contain expected lighting content: $needle"
    }
}

$project = Get-Content "game/project.godot" -Raw
if ($project -notmatch "default_outdoor_environment.tres") {
    throw "project.godot does not register the default outdoor environment."
}
if ($project -notmatch "lights_and_shadows/directional_shadow/size=8192") {
    throw "project.godot does not use high-quality directional shadow size."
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
