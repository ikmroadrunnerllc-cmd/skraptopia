# Needle Badge icon: design page (2026-12-01)

Status: **built 2026-12-01 (user OK'd).**

## Today vs new
| Today | New |
|---|---|
| Key items list shows a generic 9x9 stamp picture | A 16x16 hand-drawn **brass pin with a steel sewing needle stuck through it and a red thread** trailing from the eye |

Same size and style as the other key-item icons (Steel Fang, Phoenix Feather, New Spring).
Sketch: `../skraptopia_dev_tools/needle_badge_art/compare2.png` (big, then 1x/2x/3x).

## Change
- New file `assets/items/lair/needle_badge.png`.
- `systems/game_state.gd`: the Needle Badge row points at it. Name and text unchanged.

No new lines, no PixelLab, no puzzle or flag changes.

## Built
- Icon `assets/items/lair/needle_badge.png`, key item row in `systems/game_state.gd` points at it.
- Found while building: the key items list is text only, so the icon never showed for the badge. Added to
  `Scenes/junk_lair/tavern_scene.gd`: the badge drops where the thief sat and bounces as he bolts, then floats up,
  grows and glints on "You got the Needle Badge!", and goes away after that line.
- Shots `../skraptopia_dev_tools/screenshots/badge_sheet.png` (script `shots_badge.gd`). `only=lair` 0 failures.
