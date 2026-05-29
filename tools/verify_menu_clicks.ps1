$ErrorActionPreference = "Stop"

$sceneFiles = @(
    "game/scenes/menu/MainMenu.tscn",
    "game/scenes/story/StorySlides.tscn",
    "game/scenes/base/BaseScene.tscn"
)

foreach ($file in $sceneFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing menu scene file: $file"
    }
}

foreach ($file in $sceneFiles) {
    $content = Get-Content $file -Raw
    if ($content -match '\[node name="Background" type="ColorRect" parent="."\](?s).*?(?=\n\[node|\z)') {
        $backgroundBlock = $Matches[0]
        if ($backgroundBlock -notmatch "mouse_filter = 2") {
            throw "$file Background ColorRect must ignore mouse input."
        }
    } else {
        throw "$file does not contain a Background ColorRect block."
    }
}

$devShortcuts = Get-Content "game/scripts/core/dev_shortcuts.gd" -Raw
if ($devShortcuts -notmatch "func _unhandled_input") {
    throw "Dev shortcuts must use _unhandled_input so GUI buttons receive clicks first."
}
if ($devShortcuts -match "func _input") {
    throw "Dev shortcuts must not use _input for global hotkeys that coexist with menus."
}

$docs = Get-Content "docs/architecture/scene-flow.md" -Raw
if ($docs -notmatch "Menu Input Safety") {
    throw "Scene flow documentation does not describe menu input safety."
}

Write-Host "Menu clickability verification passed."
