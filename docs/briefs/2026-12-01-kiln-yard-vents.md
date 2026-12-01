# Kiln Yard vents: design page (2026-12-01)

Status: **built 2026-12-01 (user OK'd).**
User picked idea A: the sludges feed vents in the walls, the vents shoot fire across the yard,
and beating a sludge plugs its vent and puts out one part of the fire wall.

## What the player should feel
"The yard is spitting fire at me. Each sludge I beat makes it quieter." The yard starts loud and
dangerous and gets calmer one vent at a time, until the last section of the wall hisses out.

## Today vs new
| Today | New |
|---|---|
| 6 random bushes, any 5 Magma Sludge wins count | **5 sludge nests**, each a one-time fight next to its own vent |
| Nothing shoots | **5 wall vents** spit fireballs down lanes (same vents as the Kiln Maze) |
| A wall part goes out per win | Same, plus **that nest's vent goes dark** with a hiss and smoke puff |
| Fire wall = flat orange bars | Animated flames along the wall, sections die out one by one |
| Bushes still there | Bushes stay for EXP but only hold Paper Dactyls (so only the nests count) |

## Map sketch (40 x 24 tiles, player comes in from the bottom)
```
row  2  ###########[ K I L N ]###########     K = kiln mouth -> Kiln Heart
row  9  ~~~~~~~~~~~ FIRE WALL (5 parts) ~~~     ~ = fire wall, one part per nest
row 10   N1                N5            N2     N = sludge nest (one-time fight)
row 11  V1 >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>      V = vent, >>> / <<< = its fire lane
row 12   <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< V2
row 14   =========            =========        = = brick ruins (walls)
row 15   N3      |    Pip      |      N4
row 17   <<<<<< V3   shrine   V4 >>>>>>        V3/V4 sit in the ruin walls, firing out into the pockets
row 19   [chest] |             |
row 22  ################ IN ##############
```
- **Teach:** the safe middle (Pip, shrine, sign) has no lane. The first lanes you see are the
  pockets' (V3/V4): short, easy to time, a nest at the far end.
- **Test:** the top nests N1/N2/N5 sit behind two long lanes going opposite ways (rows 11 and 12).
  Time both.
- **Twist:** each nest you beat turns its vent off, so the order matters: clearing V1 or V2 first
  makes the middle nest N5 much easier.
- **Secret:** a small chest in the west pocket, tucked right behind V3's lane (Juice Box).

## Getting hit
Same as the Kiln Maze: white flash, a little shake, and you're put back at the yard's south
entrance. **No HP lost.** Vents pause during fights and dialogue.

## Juice
| Moment | Effect |
|---|---|
| Vent about to fire | Mouth glows (already in the vent code) |
| Fireball hits wall | Puff (already in the vent code) |
| Nest beaten (back from battle) | Vent hisses, smoke puff, mouth goes dark; its fire wall part dies with a shake |
| Last part out | Bigger hiss, embers drift away, Pip's "crackle's gone quiet" line (already written) |

## New lines (need your OK)
- Casimir, first time burned: "Ow! Right. The walls bite. Watch the glow before you cross."
- Sign by the entrance (replaces nothing, new): "Vents glow before they fire. Count to three."

## Gate checks (playtest `only=kiln`)
1. Each nest fights once and doesn't come back.
2. Beating nest i turns off vent i and one fire wall part; after 5, the wall is open and `kiln_cooled` is set.
3. A fireball sends the player to the entrance with full HP.
4. Bush fights no longer count toward the quest.
5. The safe middle (Pip, shrine, sign, entrance) is never in a lane.
6. Nests only show after Pip's quest is accepted (vents fire either way).

## Built notes
- Builder `_kiln_yard` (`build_boss_areas.gd -- only=yard`, new mode): `Nests/Nest1-5` (one-time `kiln_nest_1..5`, magma sludge picture `assets/characters/clay_enemies/clay_sludge/overworld_idle_magma.png`, made by `../skraptopia_dev_tools/sludge_art/make_strip.py`), `FireSpouts/Spout1-5` (V5 sweeps the nest row from the east), ruins now kiln brick, flame sprites on the fire wall, `VentChest` (flag `yard_vent_chest`, Juice Box), `SignVents`.
- `kiln_yard_scene.gd`: nests hidden until `cool_kiln` is accepted; back from a nest fight -> flag `yard_vent_N_out`, vent hisses dark, one wall part fades; burned -> `Arrive`, Casimir line once (`yard_burned_seen`).
- Two old lines changed to match (they said "bushes"): Pip "The Magma Sludges by the wall vents keep feeding it." and the quest's accepted line "They nest by the vents in the walls. Mind your eyebrows."
- Playtest `only=ba` 162/0 (new BA2.6-BA2.10). Shots `../skraptopia_dev_tools/screenshots/yardvents/`.
