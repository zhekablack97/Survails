$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/scripts/core/dev_shortcuts.gd",
    "game/project.godot",
    "docs/architecture/scene-flow.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing required dev-shortcut file: $file"
    }
}

$project = Get-Content "game/project.godot" -Raw
$projectChecks = @(
    "[autoload]",
    'DevShortcuts="*res://scripts/core/dev_shortcuts.gd"',
    "dev_open_test_level",
    '"physical_keycode":49',
    '"ctrl_pressed":true'
)

foreach ($needle in $projectChecks) {
    if ($project -notmatch [regex]::Escape($needle)) {
        throw "project.godot does not contain expected dev shortcut content: $needle"
    }
}

$script = Get-Content "game/scripts/core/dev_shortcuts.gd" -Raw
$scriptChecks = @(
    "extends Node",
    "TEST_EXPEDITION_SCENE",
    "dev_open_test_level",
    "InputEvent",
    "change_scene_to_file"
)

foreach ($needle in $scriptChecks) {
    if ($script -notmatch [regex]::Escape($needle)) {
        throw "dev_shortcuts.gd does not contain expected content: $needle"
    }
}

$docs = Get-Content "docs/architecture/scene-flow.md" -Raw
if ($docs -notmatch "Dev Shortcuts") {
    throw "Scene flow documentation does not mention Dev Shortcuts."
}

Write-Host "Dev shortcuts verification passed."
