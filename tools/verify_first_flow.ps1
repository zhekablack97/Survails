$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scenes/menu/MainMenu.tscn",
    "game/scenes/story/StorySlides.tscn",
    "game/scenes/base/BaseScene.tscn",
    "game/scenes/expedition/TestExpedition.tscn",
    "game/scripts/menu/main_menu.gd",
    "game/scripts/story/story_slides.gd",
    "game/scripts/base/base_scene.gd",
    "game/scripts/expedition/test_expedition.gd"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing required first-flow file: $file"
    }
}

$project = Get-Content "game/project.godot" -Raw
if ($project -notmatch 'run/main_scene="res://scenes/menu/MainMenu.tscn"') {
    throw "Main scene is not set to MainMenu.tscn"
}

$sceneChecks = @{
    "game/scenes/menu/MainMenu.tscn" = @(
        "res://scripts/menu/main_menu.gd",
        "NewGameButton",
        "ExitButton"
    )
    "game/scenes/story/StorySlides.tscn" = @(
        "res://scripts/story/story_slides.gd",
        "SlideLabel",
        "NextButton"
    )
    "game/scenes/base/BaseScene.tscn" = @(
        "res://scripts/base/base_scene.gd",
        "HouseButton",
        "HouseMenu",
        "ExpeditionSelect"
    )
    "game/scenes/expedition/TestExpedition.tscn" = @(
        "res://scripts/expedition/test_expedition.gd",
        "LevelRoot",
        "PlayerCube",
        "FinishButton"
    )
}

foreach ($scenePath in $sceneChecks.Keys) {
    $content = Get-Content $scenePath -Raw
    foreach ($needle in $sceneChecks[$scenePath]) {
        if ($content -notmatch [regex]::Escape($needle)) {
            throw "$scenePath does not contain expected content: $needle"
        }
    }
}

Write-Host "First flow scaffold verification passed."
