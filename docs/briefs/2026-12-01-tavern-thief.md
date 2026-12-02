# Tavern thief: design page (2026-12-01)

Status: **built 2026-12-02 (user OK'd).**

The fake guard in the tavern uses the exact same sprite as the real Royal Guards, but Casimir says
"That uniform is missing a sleeve!" Nothing on screen shows it, and he slides out the back door without moving his legs.

## Today vs new
| Today | New |
|---|---|
| Same picture as the real guards | Copy of the guard sprite with **one bare arm** (the torn-off sleeve), so he looks like a guard but wrong |
| Slides to the back door, frozen | **Runs**: turns right and plays his walk frames on the way out |

Sketch: `../skraptopia_dev_tools/thief_art/compare.png` (top: real guard, bottom: thief; sitting pose, then running poses).

## Change
- New file `assets/characters/thief/thief_sheet.png` (guard sheet, same layout, sleeve pixels recolored to skin).
- `Scenes/junk_lair/tavern_scene.gd`: use the new sheet; while he runs, face right and cycle the 4 walk frames.

Real guards unchanged. No new lines, no PixelLab, no flag changes.

## Built
- `assets/characters/thief/thief_sheet.png` (made by `../skraptopia_dev_tools/thief_art/make.py`: olive sleeve pixels on the
  down- and right-facing walk frames turned to skin). `tavern_scene.gd` uses it and cycles frames 3/7/11/15 while he runs.
- Shots `../skraptopia_dev_tools/screenshots/thief_zoom.png`, `thief_run_view.png`. `only=lair` 0 failures.
