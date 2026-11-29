# Clay Bank redo: design page (draft for the user to approve)

Status: **questions answered 2026-11-29, waiting for the go to build.** The user said the first Clay Bank "looks alright but lacks luster" (2026-11-29).
This page is the plan for the redo. Nothing gets built until the user says yes or changes it.

## Why the first version fell flat
1. One big empty rectangle that fits on one screen, so there's nothing to explore.
2. Plain colored boxes for water; it doesn't look like a creek.
3. Solving the puzzle has no drama: no splash, no sound, the water just vanishes.
4. Nobody reacts, so there's no reason to care about the dam.
5. The answer is visible at a glance, so it doesn't feel clever.
6. The New Spring just sits in a corner.

## What the player should feel
"This creek is wild and broken, and *we* fixed it." Curious at the start, a small "aha" at the third crate, and a big satisfying payoff when the water drains.

## The walk through the area (beats)
1. **Arrive (from Bobber's Dock).** A narrow muddy path between tall paper reeds. Through a gap in the reeds the player **sees the New Spring glinting on a ledge across the stream**: the goal is shown before it can be reached.
2. **The wild stream.** The clay stream cuts the area in two and is too fast to cross. The path leads north along the bank.
3. **The broken dam.** At the top, a pond spills through 3 holes in an old toy-brick dam. Three crates lie around. Party moment:
   - Casimir: "A dam with three holes. Three crates lying about. I sense a pattern."
   - Demari sketches the dam (shown as a line, like the hook scene).
4. **Crate 1: teach.** It already sits in line with the dam. One push: it slides in with a **splash + thunk + small screen shake**, and one of the three spill-streams stops. The stream gets thinner.
5. **Crate 2: test.** It sits lower down. Push it **up** until a stopper rock catches it, then **right** into the dam. Second splash, the stream gets thinner again.
6. **Crate 3: twist.** It sits in a little pocket inside the reeds, reached through a short reed tunnel. It can only come out one way, and if crate 2 is pushed in the wrong place first it blocks crate 3's lane. The **reset stone** (grey-blue rock) puts the crates back if the player gets stuck.
7. **Payoff.** The last crate lands: bigger shake, the water **drains from top to bottom over about 2 seconds**, wet mud turns to cracked dry mud, a few fish flop on the dry bed and splash back into the pond, a little clay crab scuttles away (no name, just scenery). Party line from Asmara: "Good. Now move, before it changes its mind."
8. **Cross and climb.** Walk down into the dry bed and across. A few Buttons lie on the dry bed (small bonus). Mud steps lead up to the spring ledge.
9. **The spring.** It **bounces out of the mud with a "boing"**, then the pickup message. Casimir: "Now *that's* a spring in one's step."
10. **The secret.** On the east side, a patch of reeds you can walk through hides a short tunnel to the **Bottle-Cap Helm** chest.
11. **The way on.** Planks lead east to the Oil Pit; they appear once the spring is found.
12. **Fights.** 2 rustling bushes on the east side, off the main path; none near the crates.

## Map sketch (not to scale)
The area becomes bigger than one screen (about 48 x 28 tiles), so the camera follows the player.

```
 ###################################################
 ##""""""""""""""~~~~~~~~~~~~~~"""""""""""""""""""##
 ##"   o      o  ~~~~ POND ~~~~"   ^^^^^^^^^^     ##
 ##"  [1]>   .  [=][=][=]####  "   ^  (S)   ^     ##
 ##"     .   .   |~  ~  ~|     "   ^^^^ ^^^^^     ##
 ##""   [2]  .   |~  ~  ~|   B "       ::         ##
 ##   ""      R  |~  ~  ~|            ::     B    ##
 ##     """"""   |~  ~  ~|        .....           ::=> Oil Pit
 ##  ""[3]  ""   |~  ~  ~|     ...      """""""""  ##
 ##  "" reeds    |~  ~  ~|   ..        "  secret " ##
 ## !  tunnel    |~  ~  ~|            "  tunnel $" ##
P==> ..path..    |~  ~  ~|             """""""""""" ##
 ###################################################

 [1][2][3] crates   o stopper rocks   R reset stone   [=] dam holes
 ~ water   " reeds   ^ ledge   (S) New Spring   $ chest   B bush   ! sign
 P entrance from Bobber's Dock   :: planks / mud steps
```

## Feel and effects (the "juice")
| Moment | Effect |
|---|---|
| Crate lands in the dam | Splash (Pixel Splash FX, tinted clay), thunk sound, 0.15 s screen shake, one spill-stream stops |
| All three in | Bigger shake, stream drains top to bottom (~2 s), mud dries, fish flop, crab scuttles |
| Walking in reeds | Reeds sway |
| Spring found | Spring bounces up with a "boing", sparkle, party line |
| Pond and stream | Moving ripples (Lantern Pond ripple), fish swimming in the pond |

## Art
- **Best:** the user's `tiles/` pack (mud, murky water, shores, reeds, lily pads). **Needs its source/license first.**
- **OK to ship now:** Lantern Pond (fish, ripple), Pixel Splash FX.
- **Fallback:** the game's current tiles.

## Checks (gate)
- Crates 1-3 each slide into a dam hole; each hole stops its spill-stream.
- Wrong order can block crate 3; the reset stone fixes it.
- The stream blocks the player until all 3 are in; afterwards the bed can be crossed.
- The drain plays once; coming back shows the dry bed.
- The spring is hidden until Bobber's quest is accepted, then gives `new_spring` once.
- The secret reed tunnel leads to the chest; the chest gives the Bottle-Cap Helm once.
- The planks to the Oil Pit appear only after the spring.
- Claude plays it through the live Godot bridge and takes screenshots before the user test.
- The user plays it and says OK.

## Questions for the user
1. Is a bigger area that scrolls OK? (Recommended: yes; it's what makes exploring possible.)
2. Is an unnamed little clay crab as scenery OK?
3. Are the party lines above OK, or do you want to write them?
4. Where is the `tiles/` pack from?

## Answers (user, 2026-11-29)
1. Bigger scrolling area: **yes**.
2. Unnamed clay crab: **yes**.
3. Party lines: **use as written**.
4. `tiles/` pack: **made by the user / their team**, so it's OK to use.

## Built (2026-11-29)
- 48x28 scrolling bank with the user's swamp tiles (mud floor, murky water + shores, mangrove-root hedges, reed and lily-pad tiles), clay-tinted water.
- Winding path: entrance (west) → along the bottom → north past the hedge belt → the crate meadow by the dam. A one-tile reed tunnel leads from the path into the crate-3 pocket.
- Dam: three toy bricks plus three holes with falling water. Each crate that lands: splash, thunk, small shake, its spill stops. The reset stone brings the spills back.
- Twist: crate 2 pushed left stops in crate 3's lane (rock at 7,10) and blocks it; the reset stone fixes it.
- Last crate: the camera pans to the stream, a big shake, the water drains top to bottom (~2 s) to cracked dry mud, 3 fish flop and jump back into the pond, a clay crab scuttles off, then Asmara's line and the camera returns.
- Party talk the first time you walk near the dam (flag `clay_dam_seen`).
- The New Spring glints in the mud on the rock ledge and pops out with a "boing" when you climb the mud steps; Casimir's line after you pick it up.
- Secret: one reed patch in the chest nook's wall can be walked through (it wobbles), and leads to the Bottle-Cap Helm.
- Fish swim and ripples move in the pond and stream.

## Left out (on purpose)
- Buttons on the dry bed: pickups can't give Buttons yet. Add if wanted.
- Planks to the Oil Pit: the Oil Pit doesn't exist yet, so the east sign stays. R2b adds the real exit.
- Reeds swaying everywhere: only the secret reed wobbles.
