# The Letter Lock: the final puzzle before Zephyrion (design page, draft for the user)

Status: **OK'd by the user 2026-12-01 (build it as planned, lines as written). Built 2026-12-01.**
Replaces the current final room (`Scenes/junk_lair/final_room.tscn`): a plain gray room with a small ice square where
you push A, B, C and D into a row. It works, but it's the "first version" look the Clay Bank and the Cove had before
their redos, and it doesn't feel like the end of the level.

## Where it sits
Tavern → trapdoor → Scrap Path → **Block Hub** (sockets A, B, C open the three ice wings) → all three wings done →
door D opens → **the Letter Lock (this page)** → Zephyrion's den → knighting → ending.
The hub, the wings and the den stay as they are. Only the final room is redone.

## Player feeling
"This is the last door, and everything I learned comes together here." The player should see the goal the moment
they walk in, recognise each piece from earlier areas, and get a big "A... B... C... D!" moment when it opens.

## The idea in one line
A giant clay door with **four letter slots and lots of blinking clay eyes** (Zephyrion's, "I keep an eye on my money").
Slide A, B and C up the ice into their slots **in order**, then wind up a little cart to carry **heavy block D**
(too heavy to push, as the story always said) into the last slot.

## Map sketch (about 30 × 20 tiles, scrolls a little)
```
 ##############################################
 ##          [ CLAY DOOR  o o o o o ]          ##   eyes blink; a slot lights up as each letter locks in
 ##          [ (A)  (B)  (C)  (D)  ]           ##   4 slots along the ice's top edge
 ##   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~   ||        ##
 ##   ~  ice    #       >     #  ~    ||        ##   #  rocks (a block stops against them)
 ##   ~       #     ^        ~       ||        ##   > ^ parade arrow tiles: a sliding block turns
 ##   ~   #        ~~ hole ~~   #  ~   ||        ##   ~~ water hole: a block that slides in sinks, bobs back to its pad
 ##   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~   ||        ##
 ##     [A]   [B]   [C]   (reset)      ||        ##   A, B, C hop out of the bag onto their pads
 ##                              [lever]||       ##
 ##                            [D on cart]       ##   track || runs up the right side to slot D
 ##                 entrance                     ##
 ##############################################
```
Every tile, rock, arrow and pad will be checked by the same step-by-step solver the wings used, so it is always
solvable and the playtest plays the real solution.

## How it plays (teach → test → twist)
1. **Walk in:** the camera pans up to the door; the eyes open one after another. Blocks A, B and C pop out of the
   bag onto their pads with a boing. D sits on a toy cart at the bottom of the track.
2. **Teach:** A slides straight up into slot A in one push. Clunk, chime, the A lights up, one eye squints.
3. **Test:** B can't go straight (a rock). Slide it onto a **parade arrow tile** and it turns up into slot B.
4. **Twist 1, the order:** the easiest block to slot early is C. Push C in before B and the lock **spits it back**
   (bonk, it slides back to its pad). The door only takes letters in order.
5. **Twist 2, the hole:** one obvious lane for C runs over the **water hole** (Iron Jaws' water): C sinks, then bobs
   back up on its pad. The right way goes around it, using a rock and an arrow.
6. **Finale, heavy D:** push D and it won't budge ("Still too heavy"). Pull the lever to set the track, wind the
   cart (like the Switch Yard engine) and the camera rides along as it carries D up to the last slot.
   Wind it before A, B and C are in and the lock rattles and the cart rolls back.
7. **Payoff:** A... B... C... D light up one by one with rising chimes, all the eyes snap shut, the clay door groans
   open with a shake and dust, and the den is through it.
- **Reset stone** puts A, B and C back on their pads (and the cart back), as in the other puzzles.
- **Secret:** an **E** block frozen in the ice off to the side. Talk to it: a joke line, and it gives a small item
  (a Juice Box) once.

Rough time: 4–6 minutes.

## What each piece brings back
| Piece | From |
|---|---|
| Ice sliding | the three wings |
| Arrow tiles | Captain CrackJack's parade (red, white and blue arrows) |
| Water hole that sends the block back | Iron Jaws and the boat drifting back |
| Wind-up cart, lever and track | the Switch Yard and the Parade Line |
| Heavy D | the story: "too heavy to carry" |
| Kiln brick floor around the ice, glowing cracks | Kilnoxx |

## Look and feedback
| Moment | What you see and hear |
|---|---|
| Room | Floor stitched from the three boss areas: murky water edges, kiln brick, parade cobbles and bunting, with junk on the walls |
| Block slides | Ice scrape sound, small snow puff when it stops |
| Arrow turn | The arrow flashes, a little drum tap |
| Hole | Splash, bubbles, the block bobs back up on its pad |
| Slot locks | Clunk, chime (rising note per letter), the letter glows, one eye squints |
| Wrong order | Bonk, the door shakes, the block slides back |
| D cart | Wind-up sound, camera rides along, toot at the top |
| Door opens | 4 chimes, eyes shut, screen shake, dust, door slides open |

## Lines (all new, need the user's OK)
- Walk in (once): `["Casimir", "A door with a lock made of letters. How very... educational."]`
- `["Asmara", "Then spell it for him. A, B, C, D. Quickly."]`
- Wrong order: `["", "Clunk! The lock spits the block back out. The letters go in order."]`
- Push D: `["", "Block D won't budge. Still far too heavy."]`
- Cart too early: `["", "The lock rattles. D goes last."]`
- Hole: `["", "Splash! The block sinks... and bobs back up on its pad."]`
- Door opens: `["", "A... B... C... D! The clay door groans open."]`
- Secret E: `["Demari", "An E? Sorry, buddy. Wrong puzzle."]` then `["", "Something was frozen under the E. You found a Juice Box!"]`

## Playtest checks (`only=lair`, new focused mode)
- The blocks appear on their pads only after the three wings are done; A, B, C still in the bag otherwise.
- Out-of-order letters bounce back; the hole sends a block back to its pad; D can't be pushed.
- The cart only delivers D after A, B, C; the door opens once, sets `den_open`, and the den works as before.
- Coming back later: the door stays open and nothing replays. The E gives its Juice Box once.
- The solver proves the room solvable, and the playtest plays the solution in the game.

## Left as is
The hub, the three wings, the tavern scene, the den, the knighting and the ending.

## Open questions
1. OK to build this, or change something?
2. Should the hub (gray room with three holes) get a matching dress-up too, as a second step?

## Built (2026-12-01)
- Builder `_final_room` in `../skraptopia_dev_tools/build_lair.gd` (`-- only=final` rebuilds just this room). Script `Scenes/junk_lair/final_lock_scene.gd` moves the blocks tile by tile with the same rules as the solver (`slide()`), so the game and the solver always agree.
- Field 13 x 8 at room tile (13, 8). Slots A, B, C above field columns 2, 6, 10; D's slot at (28, 7) on top of the cart track. Den door moved to x 21 (the middle of the clay door).
- Answer (8 pushes): A up; B down, right; C right; B up, left (arrow); C up, left (arrow). Then set the lever and wind the crank.
- A block that bounces or sinks goes back to where it was pushed from (the page said "its pad"; going back one push felt fairer and is simpler).
- Lever starts on the bumper spur: wind first and the cart bonks the bumper ("BONK! The cart hits the bumper and rolls back." reuses the Switch Yard wording).
- Flags: `lock_seen` (intro once), `secret_e` (Juice Box once), `den_open` (as before).
- Sign changed slightly: "\"Easy as A, B, C... and D.\" Slide the letters into the door in order." (was "...onto the top row in order.")
- Playtest `only=lock` (FL1-FL14, 18 checks) and `only=lair` (the whole lair, 49 checks): 0 failures. Shots `../skraptopia_dev_tools/screenshots/letterlock/`.
