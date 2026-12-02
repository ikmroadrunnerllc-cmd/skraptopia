# Lair wing gates + wing C floor: design page (2026-12-02)

Status: **built 2026-12-02 (user OK'd).**

## Today vs new
| Today | New |
|---|---|
| Each wing's exit gate (top of the ice field) is a flat colored square | A picture that matches the wing's boss, like the hub doors |
| Wing A gate: dark blue square | **Rusty tin-can lid**: ribbed blue-grey metal, rivets, rust spots |
| Wing B gate: dark orange square | **Iron kiln grate** with embers (the same grate as the Kiln Maze) |
| Wing C gate: tan square | **Red-and-white striped parade barrier** with gold trim |
| Wing C floor: flat cream checker | **Polished parade stage boards**: waxed cream planks with shine streaks and a few confetti flecks |

Gates still vanish when the wing is solved (same flag). Puzzle, rocks, sizes unchanged.
Sketches: `../skraptopia_dev_tools/lair_gate_art/compare.png` (gates), `floor_compare.png` (floor).

## Change
- New art `assets/items/lair/gate_a.png`, `gate_c.png`, `floor_c.png` (gate B reuses `assets/items/kiln/maze_grate.png`).
- Builder `build_lair.gd`: `_gate` takes an optional picture; wing C floor is one tiled picture instead of the checker.
- Builder has a new `only=wings` mode.

No new lines, no PixelLab, no flag changes.

## Built
- Art `assets/items/lair/gate_a.png`, `gate_c.png`, `floor_c.png` (script `../skraptopia_dev_tools/lair_gate_art/draw.py`, `floor.py`).
- Builder `build_lair.gd`: WINGS entries have `gate` (+ `floor` for C); `_gate(..., picture)`; `_ice_field(..., gate_picture, floor_picture)`; new `only=wings`.
- The wing scenes were patched by hand (gate node -> TextureRect, wing C checker -> one tiled TextureRect), because a rebuild
  reshuffles the junk piles on the walls (the random sequence no longer matches the last full build). A future rebuild gives the same gates/floor, new junk layout.
- Shots `../skraptopia_dev_tools/screenshots/wings_new.png`. `only=lair` 0 failures.
