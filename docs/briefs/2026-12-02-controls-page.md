# Controls page: design page (2026-12-02)

Status: **built 2026-12-02 (user OK'd).** Rules from the story bible (Menus and controls): rebind every action for keyboard and
controller, picking a key that's already used swaps the two, Reset to default, saved.

## Where
Pause menu -> Settings -> new line **Controls** -> a list:
```
Move up        W          D-pad Up
Move down      S          D-pad Down
Move left      A          D-pad Left
Move right     D          D-pad Right
Confirm / Talk Enter      A (bottom button)
Back           Esc        B (right button)
Menu           Esc        Start
Reset to default
Back
```
Pick a row -> "Press a key for Move up..." -> press any key: it's set. Then "Press a controller button (or wait 3 s to keep it)".
- If that key/button already belongs to another row, the two rows **swap**.
- Rebinding a row replaces its keys (so W *and* the arrow keys become just the new key). Reset brings all defaults back.
- The left stick always moves, whatever you set.
- Saved in the settings file, loaded when the game starts.

## Change
- New `systems/controls.gd` (the rows, apply / swap / reset / names), loaded from `GameState._ready`.
- `ui/menus/pause_menu.gd`: Controls line + list + "press a key" capture.
- Playtest checks: rebind, swap, reset, saved and loaded.

Known limit: the small key icons at the bottom of battles still show the default keys.

## Built
- `systems/controls.gd` (class Controls): `ROWS`, `value`, `rebind` (swap), `apply` (defaults first, then changed rows; stick axes kept), names.
- `systems/game_state.gd`: `controls`, loaded from `settings.cfg` [input] and applied in `_ready`; `set_controls()` saves.
- `ui/menus/pause_menu.gd`: Settings has "Controls"; `_show_controls`, `_start_capture`/`_capture`/`_end_capture` (key, then button with a 3 s wait).
- Playtest: `controls_checks` CT1-CT6 (also run inside the main menu checks), new `only=controls` mode; keeps the player's own saved controls.
- Shot `../skraptopia_dev_tools/screenshots/controls_page.png`.
