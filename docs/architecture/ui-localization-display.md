# UI Localization And Display

## Language Direction

The project currently targets Russian UI text.

Godot localization is configured through:

- `game/localization/translations.csv`;
- imported `game/localization/translations.en.translation`;
- imported `game/localization/translations.ru.translation`;
- `game/scripts/core/localization_settings.gd`;
- `LocalizationSettings` autoload in `game/project.godot`.

For now, `LocalizationSettings` starts with:

```gdscript
set_locale("ru")
```

UI scenes should use translation keys instead of hardcoded player-facing text.

Examples:

- `UI_NEW_GAME`
- `UI_EXIT`
- `UI_GO_EXPEDITION`
- `UI_FINISH_EXPEDITION`

When adding new UI text, prefer `LocalizationSettings.translate("KEY")` for script-built UI. This service wraps the active Godot locale and emits `locale_changed` so open runtime UI can refresh immediately when the player changes language.

Important Godot detail:

- `translations.csv` is the source table;
- Godot imports it into `.translation` resources;
- `project.godot` should register the imported `.translation` files, not only the source CSV;
- text assigned from scripts should use `tr("KEY")`.

## Display Direction

The project should not start in Godot's tiny default window.

Base viewport:

- `1200x800`

Stretch:

- mode: `canvas_items`
- aspect: `expand`

Runtime display setup is handled by:

- `game/scripts/core/display_settings.gd`;
- `DisplaySettings` autoload in `game/project.godot`.

The current display policy:

- use `1200x800` when the screen can fit it;
- reduce the window if the player's screen is smaller;
- cap the default window size at `1200x800`;
- center the window on the current screen.

This is a first desktop-friendly default. Later, add an in-game settings menu for fullscreen, borderless, resolution presets, and UI scale.

## First Settings Menu

The expedition pause menu includes the first settings slice:

- `Continue`;
- `Inventory`;
- `Settings`;
- language buttons for Russian and English.

The current language buttons call `LocalizationSettings.set_locale("ru")` or `LocalizationSettings.set_locale("en")`. This updates `TranslationServer`, emits `locale_changed`, and lets open pause/inventory/chest UI redraw its labels immediately.

`LocalizationSettings` currently includes a small in-code fallback dictionary for script-built prototype UI and item text. This avoids waiting for Godot editor reimport of `.translation` files during rapid prototyping. Later, move these keys into `translations.csv` and imported `.translation` resources once the UI text stabilizes.
