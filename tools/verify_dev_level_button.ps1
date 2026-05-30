$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scenes/dev/DevLevelButton.tscn",
    "game/scripts/dev/dev_level_button.gd",
    "docs/architecture/scene-flow.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing required dev level button file: $file"
    }
}

$script = Get-Content "game/scripts/dev/dev_level_button.gd" -Raw
$scriptChecks = @(
    "extends Button",
    "TEST_EXPEDITION_SCENE",
    "pressed.connect",
    "change_scene_to_file"
)

foreach ($needle in $scriptChecks) {
    if ($script -notmatch [regex]::Escape($needle)) {
        throw "dev_level_button.gd does not contain expected content: $needle"
    }
}

$buttonScene = Get-Content "game/scenes/dev/DevLevelButton.tscn" -Raw
$buttonChecks = @(
    "res://scripts/dev/dev_level_button.gd",
    "anchors_preset = 3",
    "anchor_left = 1.0",
    "anchor_top = 1.0",
    "anchor_right = 1.0",
    "anchor_bottom = 1.0",
    "text = "
)

foreach ($needle in $buttonChecks) {
    if ($buttonScene -notmatch [regex]::Escape($needle)) {
        throw "DevLevelButton.tscn does not contain expected content: $needle"
    }
}

$sceneFiles = @(
    "game/scenes/menu/MainMenu.tscn",
    "game/scenes/story/StorySlides.tscn",
    "game/scenes/base/BaseScene.tscn"
)

foreach ($scene in $sceneFiles) {
    $content = Get-Content $scene -Raw
    if ($content -notmatch [regex]::Escape("res://scenes/dev/DevLevelButton.tscn")) {
        throw "$scene does not instance DevLevelButton.tscn."
    }
}

$docs = Get-Content "docs/architecture/scene-flow.md" -Raw
if ($docs -notmatch "Dev Level Button") {
    throw "scene-flow.md does not document the dev level button."
}

Write-Host "Dev level button verification passed."