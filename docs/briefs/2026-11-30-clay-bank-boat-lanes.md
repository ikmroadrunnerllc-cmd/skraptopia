# Clay Bank boat lanes: design page (draft for the user to approve)

Status: **built 2026-12-01** (user OK'd it as planned, twist included).
The user (2026-11-30) on the floodgates puzzle: "have the boat in the water with a marked path, levers all lined up,
and we can use obstacles." This redoes the floodgates (`docs/briefs/2026-11-30-clay-bank-floodgates.md`).

## What changes
| Now (floodgates) | New (boat lanes) |
|---|---|
| Thin 1-tile channels, mostly dry dirt | Wide open water: the boat floats on a real pond |
| No clear path, just blue squares | **Lanes marked with red-and-white bobber buoys** (the Lantern Pond corks), so you can see every way the boat can go |
| Levers spread out, one on an island | **All 3 levers in one row** on the bank next to the boat, painted red, yellow, blue |
| Gate arrows only | Each **gate is a floating boom** painted the same color as its lever, so you know which lever moves which gate |
| Whirlpool, snag, pipe loop | **Obstacles in the water** on the wrong lanes: whirlpool, fishing-line snag, log jam |

## Map sketch (same 48 × 28 bank, same path in from the Dock, same exit to the Oil Pit)
```
 ################################################
 ## reeds    ~~~~~~~~~~~ POND ~~~~~~~~~~~  reeds ##
 ##   [R][Y][B]  <-- levers in a row, on the bank ##
 ##               [BOAT]                          ##
 ##        o o o o  ||  o o o o                    ##   o = buoys marking the lanes
 ##   @@ <====== (R gate)                          ##   @@ whirlpool
 ##        o o o o  ||  o o o o                    ##
 ##               (Y gate) ======> ///  snag        ##
 ##        o o o o  ||  o o o o                    ##
 ##  log jam ##<== (B gate) ==> [LANDING] -- path   ##
 ##                                                ##
 P=> path from Bobber's Dock          exit => Oil Pit
```
- **Red gate:** left → whirlpool; straight → on down.
- **Yellow gate:** right → fishing-line snag; straight → on down.
- **Blue gate:** left → log jam; right → the landing.
- **Answer:** red straight, yellow straight, blue right.

## The twist (instead of the island lever)
The blue lever is old and **rusted onto the red gate's chain** (you can see the chain run from it to both gates).
Pulling blue swings the blue gate **and** the red gate. So once blue points at the landing, red points at the
whirlpool, and you have to pull red again to fix it. Small "aha", no backtracking walk.
(If this is too tricky, drop it and every lever moves only its own gate.)

## How it plays
- Walk up to a lever: it clunks, its gate swings, the gate's arrow turns.
- Walk up to the boat: wind it. The camera rides along as it chugs down the buoy lanes. You can't move until it stops.
  - **Whirlpool:** spins round and round, spat back to the start.
  - **Snag:** caught in old fishing line, wobbles free, drifts back.
  - **Log jam:** BONK, bounces off the logs, drifts back.
  - **Landing:** toot, the spring hops out onto the landing. Then the old payoff: the stream drains, fish flop, crab runs.
- The boat (and the spring) only shows up after Bobber's quest is accepted (content rule 1).

## Lines (new ones need the user's OK)
- Kept: the first-visit talk, the whirlpool line, the snag line, the landing toot, Asmara's and Casimir's spring lines.
- New, log jam: `["", "BONK! The boat bounces off the log jam and drifts back."]`
- New, first pull of the blue lever (once): `["Casimir", "That lever's rusted onto the red gate's chain. Both of them moved."]`
- Removed: the pipe loop line and "Better step out of the channel first!" (no walkable channels any more).

## Art
- Buoys: Lantern Pond red bobber (already in the project). Boat: the toy boat we have.
- Gates: a floating log boom with a colored flag (code shapes). Levers: the Switch Yard levers with colored knobs.
- Log jam: 3 logs (code shapes or toyset). Whirlpool and snag: as now.

## Playtest checks (`only=clay`)
- No boat before Bobber's quest. Each wrong lane sends the boat back and gives nothing.
- Pulling blue also swings red. The right route gives the spring once and drains the stream once.
- The levers stand in one row; coming back later shows the solved gates. Exits put the player on open ground.

## Built (2026-12-01)
- Builder `_floodgates` in `../skraptopia_dev_tools/build_boss_areas.gd` (`-- only=clay_bank`, then `git checkout resources/tilesets/creek_swamp.tres`).
  Pond `BOAT_POND` = tiles x 4-17, y 4-13 (solid). Levers Red/Yellow/Blue at (5,2) (7,2) (9,2) on the north bank; boat starts at (12,4).
  Gates at (12,6) (12,9) (12,12); whirlpool (6,6), snag (16,9), log jam (6,12), landing planks (18-19,12), spring lands at (19,12).
  The old G3 island rocks are gone.
- Start: red straight, yellow aside (snag), blue aside (log jam). Answer: yellow, blue (red swings aside too), red.
- Script `clay_bank_scene.gd`: gates `Red`/`Yellow`/`Blue`, blue also flips red (chain + red gate wobble), Casimir's chain line once (flag `clay_chain_seen`), log jam bonk, buoys bob.
- Gate flags are small squares (a triangle flag read as a second arrow).
- Playtest `only=clay` 0 failures (FG0-FG9). Shots: `../skraptopia_dev_tools/screenshots/boatlanes/`.
- The sign still says "Floodgates. Flip a lever to turn the water. Mind the whirlpool!" (unchanged).
- The two new lines (log jam BONK, Casimir chain line) were OK'd by the user on 2026-12-01.
