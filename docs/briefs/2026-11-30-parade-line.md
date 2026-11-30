# Parade Line (Captain CrackJack area, train puzzle stage 2): design page (draft for the user to approve)

Status: **approved by the user 2026-11-30 and built.**
The user (2026-11-30) liked the Switch Yard train puzzle and picked "pick up the parade cars" for a second stage.

## Where it goes
Parade Depot → (Switch Yard, stage 1: the whistle) → Conductor gives the Platform Pass → the parade gate opens →
**Parade Line (new map, north of the Depot)** → Captain CrackJack.
- Captain CrackJack **moves out of the Depot** up to a bigger parade stage at the top of the Parade Line
  (same as Kilnoxx moving into the Kiln Heart). The Depot's little stage stays as decoration.
- Target level 8, same as the Depot.

## The idea
The Captain won't come down until his parade starts, and the parade train is missing its three **float cars**:
red, white and blue. They're parked on side tracks. Use the switches to send the little engine (from stage 1) down a
side track; it bumps the car and couples it on. Bring all three, **in red-white-blue order**, to the stage, and the
parade begins... with the Captain blasting down to fight you.

**New twist over stage 1:** the order. The cars are NOT parked in order (the nearest one is blue), so you have to read
the colors and plan which side track to visit first, second and third.

## What the player should feel
"Oh, I know switches now. But wait, which car first?" A little plan, three satisfying couplings with the train getting
longer each time, then a big payoff: the parade marches and the boss shows up.

## Map sketch (about 40 × 24)
```
 ##########################################
 ##        [  BIG PARADE STAGE  ]  CJ     ##   CJ = Captain CrackJack
 ##               ||                      ##
 ##   (W car)====(S3)                     ##   S3 west: white car
 ##               ||                      ##
 ##              (S2)======(R car)        ##   S2 east: red car
 ##               ||                      ##
 ##   (B car)====(S1)                     ##   S1 west: blue car (nearest = the trap)
 ##               ||        cadet         ##
 ##            [ENGINE]                   ##
 ##        bushes      bushes             ##
 ###########[ parade gate from Depot ]#####
```

## How it plays
- Each switch either goes **straight on** (toward the stage) or **off to its side track**.
- Wind the engine: it follows the tracks to wherever the switches point.
  - Reaches a car **in the right order:** *clunk*, the car couples on; the engine backs up to the start, pulling it.
  - Reaches a car **out of order:** a cadet blows a whistle and the engine backs up without it (line below).
  - Reaches **the stage** with all three cars in order: the parade starts (payoff below).
  - Reaches **the stage** without all three: the cadet sends it back (line below).
- Coupled cars follow behind the engine on the tracks, so the train visibly grows.
- Solution: S2 east (red) → S2 back + S3 west (white) → S3 back + S1 west (blue) → all straight to the stage.

## Lines (all new: please OK or change them)
- First time in (once): Asmara *"Those are the parade floats. Red, white and blue, all over the place."* /
  Casimir *"A parade without floats is just people walking."*
- Sign: *"Parade Line. Floats go red, then white, then blue. By order of the Captain!"*
- Wrong order (Nutcracker Cadet): *"Halt! Red leads the parade, then white, then blue!"*
- At the stage, not finished (Nutcracker Cadet): *"No floats, no parade! Back you go!"*
- Each car couples: `["", "Clunk! The red float hooks on."]` (white / blue the same)
- Payoff: `["", "The parade train rolls up to the stage. Drums! Flags! Confetti!"]` /
  Captain CrackJack bursts off the stage with his jets (screen shake, smoke, confetti) /
  `["Captain CrackJack", "WHO started MY parade without ME?!"]` → walk into him to fight.
- After the win: the Block C prize and the old after-fight flow stay as they are.

## Art and sound (in the project)
- Tracks, levers, engine, steam: same as the Switch Yard (same builder helpers).
- Float cars: little flatbeds in red, white and blue with a flag or a star on top (simple shapes, like the engine).
- Big stage: the red-carpet stage look from the Depot, wider, with bunting; confetti particles for the payoff.
- Captain CrackJack: his new front-facing idle frames; jets + smoke for his entrance.
- Music: `area_parade_depot.ogg`; his boss song in the fight.

## Flags
`parade_line_seen`, `float_red`, `float_white`, `float_blue`, `parade_started` (intro done). Boss win as now.

## Playtest checks (`only=parade` while building)
- The parade gate leads to the Parade Line only after the Platform Pass.
- Each side track couples its car only in R-W-B order; wrong order sends the engine back without it.
- Coupled cars follow the engine; the stage refuses an unfinished train.
- The full train starts the parade once; Captain CrackJack's intro plays once, then the fight starts by walking into him.
- Captain CrackJack is no longer in the Depot. Exits put the player on open ground.

## Time
About 5–7 minutes.

## Built (2026-11-30)
- Map `Scenes/boss_areas/parade_line.tscn` (builder `_parade_line()` in `../skraptopia_dev_tools/build_boss_areas.gd`, `-- only=parade` rebuilds the Depot + Parade Line), script `Scenes/boss_areas/parade_line_scene.gd`.
- The Depot has a door in its top wall (column 30) past the parade gate (`ExitToParadeLine`, marker `FromParadeLine`). Captain CrackJack left the Depot; the little Depot stage stays.
- Track: one trunk up to the big stage, S1 west = blue, S2 east = red, S3 west = white. All switches start "straight", so the first wind goes to the stage and the cadet sends it back.
- Coupled floats trail the engine along the track; at the start they wait on a short yard spur that bends east along the bottom.
- Lever and engine builders are now shared with the Switch Yard (`_levers`, `_wind_engine`); the Switch Yard rebuilds the same.
- Art: `assets/items/parade/` float_red/white/blue.png, parade_stage.png. Confetti in red, white and blue.
- Flags: `parade_line_seen`, `float_red`, `float_white`, `float_blue`, `parade_started`.
- Extra small lines (please OK): visiting an emptied side track reuses "BONK! The engine hits the bumper and chugs back."; winding after the parade: "The parade train rests by the stage."
- Playtest: `only=parade` (PL1-PL10 + BA3.6). Shots: `shots_parade_line.gd -- dir=<folder>` → `screenshots/parade_line/`.
