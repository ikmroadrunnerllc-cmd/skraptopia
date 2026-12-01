# Zephyrion's den polish: design page (2026-12-01)

Status: **built 2026-12-01 (user OK'd).**
The final boss stage. Today it's one bright dirt room: a red carpet, a toy-brick wall, scattered
toys, Zephyrion standing at the top. He talks, you walk into him, and after the win he shrinks into
a brown rectangle. The top half of the room (behind the brick wall) is empty.

## What the player should feel
"This is his home, and it's sad and creepy." Dark, quiet, clay everywhere. He's been trying to
make himself into a toy. The fight should feel like the end of the road, and his fall should feel
like a real ending.

## Beats
1. **Walk in (dark).** The room is dim; only the carpet and a few candle lamps are lit. Clay drips
   from the ceiling: a shadow grows, then a blob splats (falls on the sides of the carpet, not on it).
   Getting hit: a flash and you're put back on the carpet, no HP lost. The carpet itself is safe,
   so the drips guard the hoard and the sides, not the main path.
2. **Halfway up the carpet: intro.** The camera glides up the carpet. Three eyes open in the dark,
   one at a time (the same three eyes as the D door), then the lamps flare and Zephyrion is there.
   His existing talk plays (lines unchanged). Then the camera glides back and you walk up to fight.
3. **Behind him: the SkrapBook** on a clay pedestal, glowing, with a few loose pages drifting around
   it. It's the goal you can see the whole time.
4. **The empty top half becomes his workshop**: a clay pit, and a row of lumpy clay copies of toys
   (a soldier, a pawn, a teddy, a block): the same toy pictures tinted clay-brown and squashed. He's
   been trying to make himself into a toy. The hoard of stolen chests and blocks stays on the sides.
5. **After the win.** His last line (unchanged), then he crumbles: dirt particles, a shake, the
   three eyes close one by one, a dirt pile is left. The pages flying into the SkrapBook become real
   paper pictures instead of white squares. The rest of the scene is unchanged.

## Map sketch (40 x 24, door at the bottom)
```
row  2  ####################################
row  4  #  [clay pit]  lumpy clay toys  ... #   workshop (was empty)
row  8  #      (SkrapBook on pedestal)       #
row 12  # hoard  [tower]=brick wall=[tower] hoard
row 13  #           o o o  <- eyes / Zephyrion
row 15  #   pawns    |carpet|    pawns       #
row 18  #  drip  drip |    | drip  drip      #   drips only off the carpet
row 23  ################ DOOR ###############
```

## Juice
| Moment | Effect |
|---|---|
| Walking in | Dim room (night tint), lamp glow pools, slow clay drip sounds |
| Drip | Shadow grows 0.8 s, splat + small shake if close |
| Intro | Camera glide, eyes open one by one (blink sound), lamps flare |
| SkrapBook | Soft glow pulse, 3 pages drifting |
| Crumble | Dirt burst, shake, eyes close, dust settles into a pile |

## No new lines
All talk is the existing text. The sign or any new line would come back to you first.

## Gate checks (playtest `only=lair`)
1. The intro plays once, then you can walk to him; the fight starts on touch.
2. A drip puts you back on the carpet with full HP; the carpet tiles are never hit.
3. After the win: crumble, pages fly, SkrapBook given once, then the throne room.
4. Coming back after the win: no Zephyrion, no drips running in a cutscene.

## Built notes
- Builder `build_lair.gd -- only=den` (new mode) + `_den_mood`: `Dark` (CanvasModulate), `Lamps` (6 candles with lights), `Eyes`, `Pedestal` (Book, Light, Pages), `ClayPit`, `ClayCopy0-4` (toy pictures through a clay shader), `IntroZone` (row 18 on the carpet).
- `den_scene.gd`: intro on the zone (pan, eyes, flare, same talk, `den_talk`), drips while he's alive (hit -> back to the carpet's middle), after the win: eyes close, dust burst + shake, dirt pile, the pedestal book floats down, paper pages fly in.
- The den's random floor dirt came out a little different (cosmetic).
- Playtest `only=lair` 0 failures (new DN1-DN3). Shots `../skraptopia_dev_tools/screenshots/denpolish/`.
