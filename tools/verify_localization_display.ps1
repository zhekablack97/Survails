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
    "game/scenes/expedition/TestExpedition.tscn"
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

$docs = Get-Content "docs/project-context.md" -Raw
if ($docs -notmatch "UI, localization, Russian text, window size, display scaling") {
    throw "project-context.md does not route UI/localization/display tasks."
}

Write-Host "Localization and display verification passed."
