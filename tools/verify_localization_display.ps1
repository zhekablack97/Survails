$ErrorActionPreference = "Stop"

$requiredFiles = @(
    "game/localization/translations.csv",
    "game/localization/translations.csv.import",
    "game/localization/translations.en.translation",
    "game/localization/translations.ru.translation",
    "game/scripts/core/localization_settings.gd",
    "game/scripts/core/display_settings.gd",
    "game/project.godot",
    "docs/architecture/ui-localization-display.md",
    "docs/project-context.md"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        throw "Missing required localization/display file: $file"
    }
}

$project = Get-Content "game/project.godot" -Raw
$projectChecks = @(
    "[autoload]",
    'LocalizationSettings="*res://scripts/core/localization_settings.gd"',
    'DisplaySettings="*res://scripts/core/display_settings.gd"',
    'locale/translations=PackedStringArray("res://localization/translations.en.translation", "res://localization/translations.ru.translation")',
    'locale/test="ru"',
    "window/size/viewport_width=1200",
    "window/size/viewport_height=800",
    'window/stretch/mode="canvas_items"',
    'window/stretch/aspect="expand"'
)

foreach ($needle in $projectChecks) {
    if ($project -notmatch [regex]::Escape($needle)) {
        throw "project.godot does not contain expected localization/display setting: $needle"
    }
}

if ($project -match "ï»¿config_version") {
    throw "project.godot contains a corrupted BOM config_version key."
}

$translations = Get-Content "game/localization/translations.csv" -Raw
$translationChecks = @(
    "keys,en,ru",
    "UI_NEW_GAME,New Game,Новая игра",
    "UI_EXIT,Exit,Выход",
    "UI_GO_EXPEDITION,Go on expedition,Пойти в поход",
    "UI_FINISH_EXPEDITION,Finish expedition,Закончить поход"
)

foreach ($needle in $translationChecks) {
    if ($translations -notmatch [regex]::Escape($needle)) {
        throw "translations.csv does not contain expected translation: $needle"
    }
}

$localizationScript = Get-Content "game/scripts/core/localization_settings.gd" -Raw
$localizationChecks = @(
    "signal locale_changed",
    "func set_locale",
    "func translate",
    'TranslationServer.set_locale(locale)'
)

foreach ($needle in $localizationChecks) {
    if ($localizationScript -notmatch [regex]::Escape($needle)) {
        throw "localization_settings.gd does not contain expected localization API: $needle"
    }
}

$storyScript = Get-Content "game/scripts/story/story_slides.gd" -Raw
if ($storyScript -notmatch [regex]::Escape("tr(")) {
    throw "story_slides.gd must translate runtime-assigned text with tr(...)."
}

$displayScript = Get-Content "game/scripts/core/display_settings.gd" -Raw
$displayChecks = @(
    "MAX_WINDOW_SIZE",
    "MAX_WINDOW_SIZE := Vector2i(1200, 800)",
    "BASE_WINDOW_SIZE := Vector2i(1200, 800)",
    "DisplayServer.screen_get_size",
    "DisplayServer.window_set_size",
    "DisplayServer.window_set_position"
)

foreach ($needle in $displayChecks) {
    if ($displayScript -notmatch [regex]::Escape($needle)) {
        throw "display_settings.gd does not contain expected content: $needle"
    }
}

$sceneFiles = @(
    "game/scenes/menu/MainMenu.tscn",
    "game/scenes/story/StorySlides.tscn",
    "game/scenes/base/BaseScene.tscn",
    "game/scenes/expedition/TestExpedition.tscn",
    "game/scenes/dev/DevLevelButton.tscn"
)

$forbiddenText = @(
    'text = "New Game"',
    'text = "Exit"',
    'text = "Next"',
    'text = "Start"',
    'text = "Clan House"',
    'text = "Go on expedition"',
    'text = "Choose destination"',
    'text = "First field"',
    'text = "Finish expedition"'
)

foreach ($scene in $sceneFiles) {
    $content = Get-Content $scene -Raw
    foreach ($needle in $forbiddenText) {
        if ($content -match [regex]::Escape($needle)) {
            throw "$scene still contains hardcoded UI text: $needle"
        }
    }
}

$cyrillicPattern = '[\p{IsCyrillic}]'
$uiSceneGlobs = @(
    "game/scenes/menu/*.tscn",
    "game/scenes/base/*.tscn",
    "game/scenes/story/*.tscn",
    "game/scenes/dev/*.tscn",
    "game/scenes/expedition/*.tscn"
)
$uiScriptGlobs = @(
    "game/scripts/ui/*.gd",
    "game/scripts/menu/*.gd",
    "game/scripts/base/*.gd"
)

function Test-HardcodedCyrillicUiText {
    param(
        [string]$FilePath,
        [string]$Pattern
    )
    $content = Get-Content $FilePath -Raw
    foreach ($match in [regex]::Matches($content, $Pattern)) {
        $value = $match.Groups[1].Value
        if ($value -match $cyrillicPattern) {
            throw "$FilePath contains hardcoded Cyrillic UI text: $($match.Value)"
        }
    }
}

foreach ($glob in $uiSceneGlobs) {
    foreach ($scenePath in Get-ChildItem -Path $glob -File) {
        Test-HardcodedCyrillicUiText -FilePath $scenePath.FullName -Pattern 'text\s*=\s*"([^"]+)"'
    }
}

foreach ($glob in $uiScriptGlobs) {
    foreach ($scriptPath in Get-ChildItem -Path $glob -File) {
        Test-HardcodedCyrillicUiText -FilePath $scriptPath.FullName -Pattern '\.text\s*=\s*"([^"]+)"'
    }
}

$requiredKeys = @(
    "UI_CONTINUE",
    "UI_LOAD_PROFILE",
    "UI_CHOOSE_SLOT",
    "UI_MONEY",
    "UI_HP",
    "UI_LOOT",
    "UI_COMBAT_VICTORY_HINT",
    "UI_DEV_TEST_LEVEL"
)

foreach ($key in $requiredKeys) {
    if ($translations -notmatch [regex]::Escape("$key,")) {
        throw "translations.csv is missing UI key: $key"
    }
}

$uiScripts = @(
    "game/scripts/menu/main_menu.gd",
    "game/scripts/base/base_scene.gd",
    "game/scripts/ui/combat_hud.gd",
    "game/scripts/ui/pause_menu.gd"
)

foreach ($script in $uiScripts) {
    $content = Get-Content $script -Raw
    if ($content -notmatch "LocalizationSettings\.translate\(") {
        throw "$script must use LocalizationSettings.translate(...) for player-facing text."
    }
    if ($content -notmatch "locale_changed") {
        throw "$script must react to LocalizationSettings.locale_changed."
    }
}

$docs = Get-Content "docs/project-context.md" -Raw
if ($docs -notmatch "UI, localization, Russian text, window size, display scaling") {
    throw "project-context.md does not route UI/localization/display tasks."
}

Write-Host "Localization and display verification passed."
