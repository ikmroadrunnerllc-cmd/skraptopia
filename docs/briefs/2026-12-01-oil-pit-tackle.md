# Oil Pit: "Bobber's spilled tackle" (redo of the stepping-stone puzzle)

Status: **user picked A (2026-12-01): all of it, harder, spread over the whole pool, PixelLab sprites.**
The user: "the puzzle lacks luster and is not hard, it's pretty bare bones."

## What stays
Walk + hop (2-3 tiles), falling costs only time (back to the last safe stone), the tackle box on the
middle rock, the Tin Oil Can, the ambush, Asmara's line, the causeway draining after the win,
the party's box talk.

## What the player should feel
"The whole pool is a puzzle." First the obvious ways fail (planks, the north-west line that stops
just short), then a timing run along the south, a valve that wakes up a hidden path, and a long
loop round the north to drop onto the rock from above.

## Stepping things
| Thing | Look | Behaviour |
|---|---|---|
| Bottle cap | flat cap | safe, saves your spot |
| Bobber | red/white float | dips under and pops up on a beat (about 2 s up, 1 s down) |
| Tin can | dented can | sinks 1 s after you land, back up later |
| Rotten plank | broken board | sinks like a tin can |
| Lead sinker | grey weight | hidden under the oil until the valve is turned, then safe |
| Crate | wooden crate | push it into the oil anywhere along a shore: it becomes a stone where it went in |

## Map (oil is x 10-31, y 6-21; rock 20-23 x 12-15)
```
 x:   9 . 11 . 13 . 15 . . 18 . . . 22 . 24 . 26 . 28 . 30 . 32
 y9   |   c     b     t        c  ..x..  C  .  t  .  b  .  s           NW line stops 4 short of the C junction
 y12  |                              [ ROCK ]           s
 y13  |   p     p     p          [ BOX  can ]
 y15  |                              [      ]           s
 y16  |         c        t                              k   <- crate 2 lands here
 y17-                                                  [V islet 27-30 x 18-20: crate 2, valve, basin]
 y19  K   c     b     b     t        c     b     b     V
```
K = crate 1 pushed in at row 19 (the only row that lines up with the first cap). Pushing it in
at row 16 reaches a cap + tin pocket that goes nowhere; row 13 is the plank dead end.

## Solution
1. Push crate 1 along the west shore to row 19 and shove it in.
2. South run: cap -> two bobbers (same beat) -> tin can (keep moving) -> cap -> two more bobbers -> the valve islet.
3. Turn the valve: glug, the oil drops, lead sinkers rise in a line going north.
4. Push crate 2 north off the islet (twice) so it bridges to the first sinker.
5. Up the sinkers, west along the north row (bobber, tin can) to the junction cap above the rock.
6. Hop down onto the rock, grab the can, the box bursts open (same as now).

Resets: a cooling-water basin on the west shore (crate 1) and one on the islet (crate 2).

## Art (PixelLab, 16x16)
bobber, tin can, bottle cap, lead sinker, valve wheel, rotten plank, lure + fishing line (decor),
tackle box. Oil gets more sheen and bubbles.

## Flags
`oil_valve_open` (new, stays). `oil_crate_in` is gone: crates go back to the shore when you
leave (the drained causeway is the way out after the can).
