# Clay Bank floodgates: design page (draft for the user to approve)

Status: **draft, waiting on the user's OK.**
The user (2026-11-30): the Iron Jaws puzzles don't match the Nutcracker one (Switch Yard). Picked: redo the Clay Bank puzzle
the same way. Nothing gets built until the user says yes or changes it.

## Why it doesn't match
- **Switch Yard:** a toy machine that fits its boss (a parade train). You set 3 levers, wind it up, then *watch* it go,
  and every wrong route is a little joke (BONK, CRASH, loop).
- **Clay Bank now:** push 3 crates into dam holes. Plain block pushing in mud; nothing says "wind-up tin fish",
  and you never sit back and watch your plan happen.

## The idea
The New Spring sits in a **little wind-up toy boat** stuck in the pond at the top of the bank.
The pond drains down through **three floodgate channels**. Each gate has a lever. Set the gates, **wind the boat**,
and the camera rides along as it floats down the channels. Get it to the **landing** by the path and the spring is yours.
Same "plan, wind, watch" as the Switch Yard, but with water, a boat and junk from Iron Jaws' creek.

## What the player should feel
"I know this kind of puzzle! But water goes everywhere..." Three funny fails, then a big payoff:
the boat docks, the last gate slams shut and the wild stream drains (the old drain payoff stays).

## Map sketch (same 48 × 28 bank, same path, secret and exit)
```
 ###################################################
 ##"""""""""""~~~~~~~~ POND ~~~~~~~~""""""""""""""##
 ##"    (L1)   ~~~~  [BOAT]  ~~~~~~   ^^^^^^^^^   ##
 ##"            ~~~~~~|G1|~~~~~~~      ^  (dry)  ^ ##
 ##"     whirlpool <==|  |==> fishing-line snag   ##
 ##"        @@        |G2|           ///         ##
 ##""   (L2)      <===|  |                B      ##
 ##   ""   back to    |G3|==> landing [=]       ::=> Oil Pit
 ##  "" the pond      |~~|      (L3)   "secret"  ##
 ##  ""  (loop)       |~~|  stream     " tunnel $" ##
P==> ..path..         |~~|             """"""""""" ##
 ###################################################

 [BOAT] the toy boat with the New Spring   G1-G3 floodgates   (L1)-(L3) their levers
 @@ whirlpool   /// snag of old fishing line   [=] the landing   $ chest   B bush   P from Bobber's Dock
```
- **G1** (top): left → **whirlpool**; down → on to G2.
- **G2** (middle): right → **fishing-line snag**; down → on to G3.
- **G3** (bottom): left → a channel that **loops back to the pond**; right → **the landing**.
- Answer: G1 down, G2 down, G3 right.
- **The twist:** L1 and L2 are easy to reach, but L3 sits across the lower channel. Set G2 to "right" and the water
  leaves the lower channel, so stepping stones show and you can walk over, flip L3, walk back, then set G2 to "down".
  (Same idea as the boxcar in the Switch Yard: one lever you have to work to reach.)

## How it plays
- Walk up to a lever: it flips (the arrow on the gate turns), the water in that channel changes direction.
- Walk up to the boat on the pond edge: wind it. The camera follows it down; the player can't move until it stops.
  - **Whirlpool:** the boat spins round and round, then gets spat back into the pond.
  - **Fishing-line snag:** it gets caught in old line, wobbles, the line snaps, it drifts back.
  - **Loop:** it floats round the long channel and ends up in the pond again.
  - **Landing:** it bumps the landing, *toot*, the spring pops out with a "boing" and you pick it up.
    Then G3 **slams shut**, splash + shake, and the stream drains top to bottom (the payoff we already have:
    dry mud, fish flop, the clay crab runs off). Now you can cross to the secret chest and the Oil Pit.
- The boat (and so the spring) only shows up after Bobber's quest is accepted (content rule 1).
  Before that the gates still work, but there's nothing to wind.

## Lines (all new: please OK or change them)
- First time at the pond (replaces the old "three holes" talk, once):
  `["Casimir", "A boat, a pond, and three gates. I sense a pattern."]` /
  `["Demari", "And a spring. Sitting in the boat. Of course."]` /
  `["", "Demari sketches the channels in the notebook."]`
- Sign by the levers: *"Floodgates. Flip a lever to turn the water. Mind the whirlpool!"*
- Whirlpool: `["", "The boat spins round and round... and gets spat back into the pond."]`
- Snag: `["", "The boat is caught in old fishing line! It wobbles free and drifts back."]`
- Loop: `["", "The boat floats the long way round... right back to the pond."]`
- Landing: `["", "Toot! The boat bumps the landing."]`, spring pickup as now, then
  Asmara (kept): *"Good. Now move, before it changes its mind."* and Casimir (kept): *"Now that's a spring in one's step."*

## Art and sound
- Bank, pond, stream, reeds, splash, fish, crab: what's there now (the user's swamp tiles).
- Levers, gate arrows, ride-along camera: same as the Switch Yard.
- New: a **small wind-up toy boat** (one PixelLab picture, ~32 px), **floodgate** doors (simple boards), a whirlpool
  (spinning ripple, code), a fishing-line snag (a few line strokes and a bent hook, code).
- Taken out: the 3 crates, the dam holes, the reset stone (nothing to reset any more: every run ends with the boat
  back in the pond or at the landing).

## Flags
Keep: `clay_dam_seen` (first talk), `spring_found`, `bank_dammed` (stream drained). New: none needed
(gate positions don't need saving; after `bank_dammed` the gates show the solved route).

## Playtest checks (`only=clay` while building)
- No boat before Bobber's quest; the boat appears after accepting it.
- Each wrong route sends the boat back to the pond and gives nothing.
- The right route gives `new_spring` once, sets `bank_dammed`, and the stream drains once.
- L3 can only be reached with G2 set the wrong way; you can always get back.
- Coming back later shows the dry bed and the solved gates. Exits put the player on open ground.

## Time
About 5–7 minutes (the crates took about 4).

## Built (2026-11-30, user said "build it")
- Channels under the pond at columns 14-22, rows 6-13; gates G1 (19,7), G2 (19,10), G3 (19,13); levers at (16,8), (16,11) and on the island (21,10).
  Start: G1 down, G2 down, G3 left (so the first wind takes the pipe loop). Dry channel beds can be walked on; running water blocks.
- Toy boat (`assets/items/creek/toy_boat.png`) carries the spring; hidden until Bobber's quest. Ride-along camera like the Switch Yard.
- Pipe loop: the boat shrinks into a pipe and pops out of an outlet in the pond.
- Landing: toot, the spring hops onto the landing planks; picking it up gives Casimir's line, a splash at G3 and the old drain payoff.
- Changed from the page: one new flag `clay_boat_docked` (so the spring stays out if you leave before picking it up).
  Flipping a gate while standing in that channel is refused ("Better step out of the channel first!", new line).
  After docking the levers say "The gates are stuck fast now. The boat is safe at the landing." (new line).
- Removed: the 3 crates, dam holes, reset stone, the crate pocket bramble and the spring-on-the-ledge pop. The dam spills still pour into the stream until it drains.
- Playtest: `only=clay` (FG0-FG9 + R2a checks), 0 failures; full `only=ba` 0 failures. Shots: `../skraptopia_dev_tools/screenshots/floodgates/`.
