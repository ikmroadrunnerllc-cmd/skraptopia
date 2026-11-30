# Kiln Heart (Kilnoxx's lair): design page (draft for the user to approve)

Status: **approved by the user 2026-11-30, built 2026-11-30, waiting on the user test.**
Built as drawn. Two changes found while playing it: the walkway uses darker brick tiles (the bright kiln
tiles looked like lava), and the camera glides up to the fire pit for the intro and the after-win scene,
then back to Demari, so both scenes happen on screen.
The user (2026-11-30): keep the Kiln Maze as it is, and add a new part of the Phoenix area:
a boss lair inside the kiln, like the Sunken Cove is for Iron Jaws.

## Where it goes
Road Carpet gap → Kiln Maze → Kiln Yard (Pip, 5 Magma Sludges, fire wall) → **Kiln Heart (new)** → Kilnoxx.
- Kilnoxx moves **out of the Kiln Yard** into the Kiln Heart.
- The brick kiln at the top of the Yard becomes the door: its glowing mouth is the way in.
- Target level stays 9–10. The Yard shrine is the last save before the fight.

## What the player should feel
"We're walking into an oven." Hot, glowing, quiet except for crackling. Shelves of half-baked
clay toys stare down. Then a loud entrance: the fire pit cracks open and the phoenix bursts out.

## Map sketch (about 40 × 30 tiles, scrolls like the Cove)
```
 ################################################
 ##  shelf  shelf  shelf   (chimney)  shelf    ##
 ##  of     of     clay      ||||     of       ##
 ##  toys   toys   pots     embers    toys     ##
 ##                                            ##
 ##   ash         .-~~~~~~~-.          ash     ##
 ##   pile       (  FIRE PIT  )        pile    ##
 ##              (    K  B    )                ##   K = Kilnoxx (hidden until intro)
 ##               '-~~~~~~~-'                  ##   B = Block B glinting in the coals
 ##    cracked     sparks    cracked           ##
 ##    bricks                bricks            ##
 ##          ===== brick walkway =====         ##
 ##          =====                =====        ##
 ##  cooling rack        cooling rack          ##
 ##  (clay toys)         (clay toys)           ##
 ##                                            ##
 #################### [ mouth ] #################
                         ^ from the Kiln Yard
```

## Beats
1. **Arrive** through the kiln mouth onto a brick walkway. The screen tints warm orange,
   embers float up, the fire pit glows and flickers at the top.
2. **Walk up** past cooling racks and shelves of half-baked clay toys (non-solid decor, off the path).
   Block B glints in the coals of the fire pit.
3. **Intro** (once, flag `heart_intro`), triggered on the walkway near the pit:
   - The pit pulses brighter three times, sparks shoot up, a rumble.
   - The bricks crack, Kilnoxx bursts out of the fire with a screech, a screen shake and a spray of sparks and clay shards.
   - `["", "The kiln cracks open. Clay shards and sparks fly across the chamber."]`
     (from the approved Kiln Yard page; "yard" changed to "chamber" because it now happens inside the kiln)
   - Then the fight starts by walking into Kilnoxx (same as now). The Japanese rage line, the party quips and
     Inferno Wings stay exactly as they are in battle.
4. **After the win** (once, flag `kiln_done`), lines from the approved Kiln Yard page, word for word:
   - `["", "Kilnoxx drops, wings cracking, the kiln goes dark."]` (the glow fades, the embers stop)
   - Pip hurries in from the mouth (stiff little steps, like Bobber).
   - `["Pip", "It's out. After all these days... it's finally out."]`
   - `["Pip", "Here. Take this."]` (a feather floats down from the cracked wing)
   - `["", "Block B clatters out of Kilnoxx's shattered wing."]`
   - `["Asmara", "Two down. One block left."]`
   - The battle already gives Block B + Phoenix Feather, so this scene **only shows** them. Nothing is given twice.
5. Coming back later: the kiln is dark and cold, no boss, embers gone.

## Small Kiln Yard fixes that come with it
- **Invisible wall fix:** the fire wall stops blocking you as soon as the 5th sludge is beaten
  (right now the flames vanish but you can't walk through until you talk to Pip again).
- Kilnoxx and his old spot removed from the Yard; the kiln mouth becomes the door, with a line on it while the wall is up.

## Art and sound (all already in the project)
- Floor: the scorched + kiln tiles from the Yard, darker toward the edges.
- Shelves / racks / pots: `toyset_32.png` and the HOUSE pots, tinted clay colors.
- Fire pit: kiln tiles + CPU particles (flames, embers, sparks), a flickering orange light.
- Kilnoxx: his existing frames. Music: `area_kiln_yard.ogg` in the lair, his boss song in the fight.
- Sounds: the existing crumble, hiss and screech-style sounds.

## Flags
`heart_intro` (intro seen), `kiln_done` (after-win scene seen). Boss win = `boss_kilnoxx` defeated (as now).

## Playtest checks
- Yard: after 5 sludges you can walk through where the wall was (before talking to Pip).
- Kiln mouth only lets you in once the wall is down.
- Intro plays once; leaving and coming back doesn't replay it.
- Boss fight starts from the lair; winning plays the after-win scene once; Block B + feather counted once.
- Exits put the player on open ground; decor doesn't block the walkway.
- Old checks still pass (`only=ba` 0 failures).

## Time
About 3–4 minutes (walk in, intro, fight, after-win).
