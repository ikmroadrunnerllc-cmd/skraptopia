# Block Hub dress-up (design page, draft for the user)

Status: **OK'd by the user 2026-12-01 (build it as planned). Built 2026-12-01.**
The Block Hub (`Scenes/junk_lair/block_hub.tscn`) is the room under the tavern where the three letter sockets open the
three ice wings, and the D door leads to the Letter Lock. Right now it is a big empty gray room: three colored stripes
for doors, floating letters, a sign and a shrine. It should feel like the middle of Zephyrion's hideout, and like the
Letter Lock you see at the end.

## What stays the same
The size, the doors, where the sockets are, the first-visit talk, the sign, the shrine and how the puzzles work.
Nothing to relearn, no new lines. Only the look changes, plus small feedback when something opens.

## Player feeling
"Three roads, one for each boss I beat, and one locked door watching me." Each door should say which boss it belongs
to before you read anything, and the D door should look like the clay door you will open at the end.

## Map sketch (same 40 × 24 room)
```
 ####[ A: tin-can porthole ]######[ B: kiln brick arch ]######[ C: parade curtains ]####
 ##   blue puddles, bubbles         embers, scorch marks          bunting, confetti      ##
 ##   [socket A]                    [socket B]                    [socket C]             ##
 ##                                                                                      ##
 ##           clay footprints ......................................> (o)(o)(o)  lamps ##
 ##                                                                     [ D: small clay  ##
 ##                    ( junk heap: stolen toys, a crown, a teddy )        door, 3 eyes ]##
 ##                                                                                      ##
 ##        [shrine]           [sign]                                                     ##
 ########################## entrance from the Scrap Path ##################################
```

## The pieces
| Piece | What you see | When it changes |
|---|---|---|
| **A door** (Iron Jaws) | A rusty tin-can rim around the doorway, blue puddles and rising bubbles in front | Socket A used: the tin lid swings up with a clank and a splash |
| **B door** (Kilnoxx) | A brick kiln arch with glowing embers, scorch marks on the floor | Socket B used: the bricks slide aside with a puff of sparks |
| **C door** (Captain CrackJack) | Red curtains and red-white-blue bunting, a little confetti on the floor | Socket C used: the curtains draw open with a drum roll |
| **Sockets** | Block-shaped holes pressed into clay, the letter carved above, glowing when used | Used: the block clicks in, glows, pops back out (as now) |
| **D door** | A small clay door like the Letter Lock's, with 3 sleepy eyes | Each solved wing lights one of **three lamps above it** (the sign already says "Three lights above it: one for each wing") and one eye opens; all three lit: the door yawns open |
| **Floor** | Dark cobbles in the middle; water tiles near A, kiln brick near B, parade cobbles near C (same idea as the Letter Lock) | — |
| **Clay footprints** | A trail of dirty clay footprints from the entrance to the D door | A hint, and foreshadowing: Zephyrion went this way |
| **Junk heap** | Zephyrion's stash in the middle: stolen toys, a paper crown, a teddy, coins. Solid, walk around it | — |
| **Little life** | Clay drips from the ceiling now and then, dust drifting | — |

## Art
- Mostly the tiles and toy pictures we already have, plus code shapes like the Letter Lock.
- The D door reuses the Letter Lock clay door picture (a cut of it).
- Optional PixelLab pictures (13 free left today): a tin-can door rim and a kiln arch, if the code shapes look too plain.

## Playtest checks (`only=lair`)
- The hub still works exactly as before (all current checks still pass).
- Each socket plays its door effect once and the door stays open on return.
- The D door lamps match the solved wings (0, 1, 2, 3) and stay lit on return.
- The junk heap and props never block a path (entrance → every door, shrine, sign).

## Open questions
1. OK to build this, or change something?

## Built (2026-12-01)
- Builder `_hub_dress` (+ `_oval`) in `../skraptopia_dev_tools/build_lair.gd`, called from `_hub`; `-- only=hub` rebuilds just the hub. Gates A-D are now transparent; the door art (`DoorArtA/B/C/D`) covers them.
- Script `Scenes/junk_lair/hub_scene.gd`: socket flags play the door effect (A lid clanks up with a splash, B bricks slide down in sparks, C curtains draw apart with a drum and confetti); on arrival each newly solved wing lights a lamp and opens an eye (flags `hub_lamp_a/b/c`), and all three slide the clay D door away (`hub_d_awake`). Embers flicker, clay drips now and then.
- Junk heap at tiles 18-22 x 9-11 (solid), footprints from the entrance to the D door, puddles at A, a small kiln floor and scorch marks at B, confetti at C.
- No PixelLab pictures used; the D door is a cut of the Letter Lock clay door.
- Playtest `only=lair` 0 failures (new HD1-HD5).
