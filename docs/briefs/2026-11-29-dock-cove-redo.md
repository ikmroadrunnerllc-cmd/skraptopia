# Bobber's Dock + Sunken Cove redo: design page (draft for the user to approve)

Status: **built 2026-11-29, waiting on the user test.**
The user (2026-11-29): once you reach the Iron Jaws part it "is just a mimic of the first section". The Dock and the Cove still use the very first look (flat sand, brown boxes for water, a grey box for the island), while the Clay Bank and the Oil Pit use the swamp tiles and effects.
Bobber clanking over for the hook scene is already fixed (`5f393c38`).

## What stays (story is canon)
- All lines: the hook scene, Bobber's quest, the bridge scene, the Cove intro, the after-win scene. Word for word.
- The order: Woods → Dock (Bobber, quest) → Clay Bank → Oil Pit → Drift Channel (R2c) → shortcut back to the Dock → bridge → Cove → Iron Jaws.
- The Iron Jaws fight itself (Clay Splash, rage line, Wind-Up Chomp).

## What the player should feel
- **Dock:** "this frog's home is falling apart, and something big lives out there." Quiet, a bit spooky, the fin glimpsed far off.
- **Cove:** "this is its lair." Bigger, darker water, junk and gears everywhere, then a loud entrance.

## Dock: beats (draft)
1. **Arrive** from the woods at the bottom: a muddy bank in the swamp tiles, reeds, the shrine.
2. **The dock:** real wooden planks out over murky water, posts with rope, a crooked lantern. Bobber stands at the end (clanks over for the hook, done).
3. **The broken drawbridge:** two raised halves with big toy gears on each side, a few teeth bitten out. The gap shows dark water below.
4. **Far off:** the tin-can island with Block A on top; the fin circles it, sometimes a ripple trail and a glint of the wind-up key.
5. **Side bits:** the gap east to the Clay Bank (as now), the R2c shortcut lands here later, 1-2 bushes on the bank.
6. **Bridge scene (existing lines):** Bobber launches onto the lever, the gears turn with a clatter, both bridge halves swing down with a slam and a splash.

## Cove: beats (draft)
1. **Arrive** over the lowered bridge onto a small dock at the bottom of a wide, dark pool (scrolls, bigger than one screen).
2. **The lair:** half-sunk junk around the edge: bottle caps, a toy boat on its side, rusty springs, loose gears bobbing. Copper/olive/purple colors from the Iron Jaws concept art.
3. **The island:** a big tin can, lid half open like a jaw, Block A glinting on top. A plank walkway leads to it.
4. **Intro (existing lines):** the water bubbles, a wake circles the island twice, then Iron Jaws bursts up with a big splash, a screen shake and a spray of gears.
5. **After the win (existing lines):** the spring pops, it winds down and sinks with bubbles, Block A arcs onto the dock with a splash, Bobber hops in.

## Map sketches (not to scale)
Dock (~40 x 24, one screen and a bit):
```
 ##########################################
 ##~~~~~~~~~~~~~~~~ to Cove ~~~~~~~~~~~~~##
 ##~~~~~~~~~~~ G[==  ==]G ~~~~~~ (A) ~~~~##
 ##~~~~~~~~~~~~~~~ gap ~~~~~~~~ /^\ fin ~##
 ##~~~~~~~~~~~~~~ |  | ~~~~~~~~~~~~~~~~~~##
 ##~~~~~~~~ L ==|dock|== ~~~~~~~~~~~~~~~~##
 ##""""~~~~~~~~ |B   | ~~~~~~~~~~~""""   ##
 ##  "" reeds   |    |   reeds ""     ::=> Clay Bank
 ##   x   .....  ....  .....      bush   ##
 ##  S (shrine)   path    !              ##
 ################ P #######################
 G gears  [==  ==] raised bridge halves  (A) island + Block A  B Bobber
 L lantern  S shrine  ! sign  P from the woods  :: gap east
```
Cove (~48 x 30, scrolls):
```
 ################################################
 ##~~~~ junk ~~~~~~~~~~~~~~~~~~~~~~~~ boat ~~~~##
 ##~~ gears ~~~~~~~~~ _______ ~~~~~~~~~~~~~~~~~##
 ##~~~~~~~~~~~~~~~~~ / CAN  \ ~~~ springs ~~~~~##
 ##~~~~ caps ~~~~~~ |  (A)   | ~~~~~~~~~~~~~~~~##
 ##~~~~~~~~~~~~~~~~ |  IJ    | ~~~~~~~~~~~~~~~~##
 ##~~~~~~~~~~~~~~~~~ \______/ ~~~~~ gears ~~~~~##
 ##~~~~~~~~~~~~~~~~~~~ |  | ~~~~~~~~~~~~~~~~~~~##
 ##~~~~~~~~~~~~~~~~~~~ |  | ~~~~~~~~~~~~~~~~~~~##
 ##~~~~~~~~~~~~~~~ [ small dock ] ~~~~~~~~~~~~~##
 ################## bridge #######################
 IJ Iron Jaws (rises here)  (A) Block A  |  | walkway
```

## Feel and effects (the "juice")
| Moment | Effect |
|---|---|
| Dock idle | Fin circles the far island, ripple trail, lantern flicker, rope sway |
| Bridge lowers | Gears spin, clatter, both halves swing down, slam + splash + shake |
| Cove idle | Junk bobs, gears float, bubbles, slow dark ripples |
| Iron Jaws rises | Wake circles twice, bubbles build, big splash, shake, gear spray |
| After the win | Spring pops, it sinks with bubbles, Block A arcs onto the dock with a splash |

## Art
- The user's swamp tiles (murky water, mud, reeds, roots, lily pads), darker for the Cove.
- Mana Seed: stone wall pieces, boulders, cave mouth if it fits; wooden stairs (`bonus wooden stairs (alt).png`) for the dock posts/steps.
- Lantern Pond (fish, ripple), Pixel Splash FX.
- Iron Jaws colors from the user's concept art (olive, purple, copper, red eye, wind-up key).

## Checks (gate)
- Hook scene, quest, bridge scene and the Cove intro / after-win still play once each with the same lines.
- The bridge gap blocks the way until `bridge_down`; afterwards you walk to the Cove.
- The Clay Bank gap and the woods exit still work; exits put the player on open ground.
- Decor never blocks a path, NPC, bush or exit.
- `only=ba` playtest passes; Claude plays both areas through the live bridge and looks at screenshots before the user test.
- The user plays it and says OK.

## Questions for the user (one at a time)
1. Scope: Dock + Cove, or only one? **Answer (2026-11-29): both (A).**
2. Should the Cove be bigger and scroll? **Answer (2026-11-29): yes (A), a wide dark pool with a plank walkway out to the island.**
3. OK to build as written? **Answer (2026-11-29): yes.**

## Built (2026-11-29)
- **Dock** (`_creek` + `_dock_dress`, `build_boss_areas.gd -- only=dock_cove`): same layout (story scenes and checks rely on it), new look: swamp mud and roots instead of sand and rocks, murky clay water with lily pads, ripples and two fish, dock posts with rope and a flickering lantern, raised bridge halves with bitten edges, four brass gears, a real tin-can island under Block A, a purple/copper fin with a wind-up key leaving a wake.
- **Bridge scene:** after the lever, the gears spin with clatter, the bridge slams down, splash + shake (same lines).
- **Cove** (`_cove` rewritten): 48x28 scrolling lair, dark water, a big tin can with its lid bent up into teeth and a shadow in the water, plank walkway + dock, bobbing junk (gears, caps, springs, a toy boat), bubbles, ripples.
- **Intro (same lines):** the wake circles the island twice, bubbles build, Iron Jaws bursts up with a big splash, roar, shake and a spray of gears.
- **After the win (same lines):** spring pops, it shudders, spits Block A onto the walkway with a splash, then sinks with bubbles; Bobber hops in.
- Bobber clanks over for the hook scene (`5f393c38`).
- Playtest: BA1.6 bridge halves, BA1.7 Cove scrolls + walkway + solid water; `only=ba` 0 failures. Shots: `shots_dock_cove.gd`, `shots_cove_intro.gd`.

## Left out
- The rope sway and Mana Seed stairs on the dock (the planks and posts read fine).
