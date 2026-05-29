# UI Localization And Display

## Language Direction

The project currently targets Russian UI text.

Godot localization is configured through:

- `game/localization/translations.csv`;
- `game/scripts/core/localization_settings.gd`;
- `LocalizationSettings` autoload in `game/project.godot`.

For now, `LocalizationSettings` forces:

```gdscript
TranslationServer.set_locale("ru")
```

UI scenes should use translation keys instead of hardcoded player-facing text.

Examples:

- `UI_NEW_GAME`
- `UI_EXIT`
- `UI_GO_EXPEDITION`
- `UI_FINISH_EXPEDITION`

When adding new UI text, add a key to `translations.csv` and use that key in scenes or scripts.

## Display Direction

The project should not start in Godot's tiny default window.

Base viewport:

- `1920x1080`

Stretch:

- mode: `canvas_items`
- aspect: `expand`

Runtime display setup is handled by:

- `game/scripts/core/display_settings.gd`;
- `DisplaySettings` autoload in `game/project.godot`.

The current display policy:

- use `1920x1080` when the screen can fit it;
- reduce the window if the player's screen is smaller;
- cap the default window size at `2560x1440`;
- center the window on the current screen.

This is a first desktop-friendly default. Later, add an in-game settings menu for fullscreen, borderless, resolution presets, and UI scale.
