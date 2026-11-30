# Switch Yard (Captain CrackJack area): design page (draft for the user to approve)

Status: **approved by the user 2026-11-30, built 2026-11-30, waiting on the user test SY.4.**

## Built (what changed from the draft)
- Track layout as built: S1 starts **east** (bumper), right = **north**. S2 starts **north** (crate pile), right = **east**
  (the draft said west; east fits the drawn tracks). S3 starts **south** (loop), right = **north** (platform).
- The camera rides along with the engine while it runs, then glides back to Demari.
- Small narrator lines added for the wrong routes (please OK or change):
  *"BONK! The engine hits the bumper and chugs back."* / *"CRASH! The crates tumble down, and a chest falls out!"* /
  *"BONK! The engine bumps the crates and chugs back."* / *"The little engine rests at the platform."*
- The chest gives 60 Buttons and a Juice Box. The whistle is drawn as a small silver whistle (the old icon was a book).
- The engine, levers and boxcar are drawn from simple shapes (no train in the toy sheet).
The user (2026-11-30) picked the train-track switch puzzle for the Nutcracker section.
It turns "find my whistle" (a bare fetch quest, against the content rules) into a puzzle.

## Where it goes
Block Town → Parade Depot (the Conductor, the cadets, the parade gate) → **Switch Yard (new map, east of the Depot)**.
- The Depot's east side gets a gate to the Switch Yard. It opens once you accept the Conductor's quest
  (so the whistle never shows up before the quest, as the content rules require).
- The Conductor's lines stay word for word. They already point here:
  *"Last I had it, I was running from those Mecha Orcs by the east tracks."*
- Target level 8, same as the Depot.

## The idea
The whistle flew off while the Conductor ran, and it's caught on the smokestack of a little **wind-up toy
engine** stuck in the Switch Yard. You flip **3 track switches**, then **wind the engine's key** to send it off.
It follows the tracks. The right route brings it to the platform, where it stops with a *TOOT!* and the whistle
pops off. Wrong routes each do something different, so mistakes teach you instead of just failing.

## What the player should feel
"I can see the tracks. I just have to read them." Then a small twist, a proud *TOOT!*, and a reason to
explore the wrong routes once.

## Map sketch (about 40 × 24, one screen and a bit)
```
 ########################################
 ##  [PLATFORM]  (P)                   ##   P = where the whistle drops
 ##      ||                             ##
 ##      ||           x crates  <- dead end 1 (bumps a crate pile:
 ##      ||           |             a hidden chest falls out, once)
 ##     (S3)==========(S2)              ##
 ##      ||            ||               ##
 ##   loop back        ||   [boxcar]    ##   boxcar parked in front of S3's lever
 ##   to start         ||               ##
 ##      ||            ||               ##
 ## ===(S1)============++====== bumper  ##   dead end 2 (long run, the engine
 ##      ||                             ##   chugs back to the start)
 ##   [ENGINE] (wind key)               ##
 ##  bushes            bushes           ##
 #########[ gate from Depot ]############
```
(Rough. The real track layout is drawn once you OK the idea.)

## The puzzle
| Switch | Starts on | Right setting | Where you find it |
|---|---|---|---|
| S1 | east (the long run) | north | right next to the engine: easy, it **teaches** you |
| S2 | north (crate dead end) | west | across the yard: you have to **read** the tracks |
| S3 | south (loop back) | north | behind a parked **boxcar**: push the boxcar one step along the rails to reach the lever (the **twist**) |

- Each lever shows an arrow for which way its track points, and flips with a clunk.
- **Wind the engine** (talk to it) to run. You can't flip switches while it's moving.
- Wrong routes:
  - **Dead end 2 (S1 east):** it hits the bumper, a puff of steam, and it chugs back to the start.
  - **Dead end 1 (S2 north):** it bumps the crate pile. The first time, a **chest** falls out (Buttons + an item).
    Then it chugs back. This makes one wrong move worth trying.
  - **Loop (S3 south):** it rolls around and back to the start.
- **Right route:** S1 north → S2 west → S3 north → the platform. *TOOT!* The whistle pops off the smokestack
  and lands on the platform as a pickup (quest `platform_pass`, flag `whistle_found`, as now).
- **Reset:** the levers can always be flipped back. The boxcar can be pushed back with the usual grey-blue reset stone.

## Lines (new ones are marked; please OK or change them)
- Sign at the gate (**new**): *"Switch Yard. Wind the engine to go. Mind the switches!"*
- First time in (**new**, once): Casimir *"A whole yard of tracks. I sense a puzzle."* /
  Asmara *"That's the Conductor's whistle! It's stuck on the little engine's smokestack."*
- Whistle pops off (**new**): `["", "TOOT! The whistle pops off the smokestack and lands on the platform!"]`
- Picking it up: the existing message *"You found the Conductor's whistle!"*
- Back at the Conductor: the existing lines (*"My whistle! *TWEEEET!*"* ...), then the parade gate opens as now.

## Art and sound (in the project)
- Rails and ties: the Depot's rail look (thin rails on dark ties), with curves as short angled pieces.
- Engine and boxcar: toy-train look from `toyset_32.png` if a train is in the sheet, otherwise simple
  shapes (red engine, black smokestack, gold key) like the Cove's tin can.
- Levers: a post with a colored handle and an arrow. Steam puffs as particles.
- Sounds: the existing clunk/hit for levers, the wind-up sound for the key, the confirm chime for the *TOOT!*.
- Music: `area_parade_depot.ogg`.

## Flags
`switch_yard_seen` (first-time lines), `yard_chest` (the crate-pile chest), `whistle_found` (as now).

## Playtest checks
- The gate to the Switch Yard is shut before you accept the quest, and opens after.
- Each wrong route sends the engine back to the start. The chest falls out once, and only once.
- The boxcar has to be pushed before you can reach S3. The reset stone puts it back.
- The right route stops at the platform and drops the whistle exactly once.
- The whistle turns in to the Conductor and the parade gate opens (old check still passes).
- Exits put the player on open ground. Old checks still pass (`only=ba` 0 failures).

## Time
About 5–7 minutes (walk, read, a wrong run or two, the twist, the *TOOT!*).

## Later (not in this step)
A Captain CrackJack lair like the Kiln Heart (the parade stage, his big entrance) can come next if you want it.
