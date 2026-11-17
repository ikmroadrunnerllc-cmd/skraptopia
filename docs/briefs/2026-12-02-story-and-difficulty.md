# Simpler ending path, Asmara stays home, harder fights, entrances: design page (2026-12-02)

Status: **all decisions settled with the user (Q1-Q20, 2026-12-02). Not built yet.**
Story part is also in the bible ("Simplified ending path and Asmara stays home").

## A. Story path
- Throne room: Asmara says *"I can't leave the castle unguarded. Take these Buttons for supplies."*; no join; she stays on her throne.
- After the 3rd boss (any order), in that area: Casimir *"That's all three blocks!"* / Demari *"The back alley in Block Town. Let's go!"*. Quest log: "Open the back alley in Block Town."
- Clues 1-3 (station bench, market wall note, barrel) removed. Back-alley block puzzle kept; solving it opens the tavern.
- Tavern (payday):
  ```
  ""          The tavern goes quiet.
  ""          A palace guard sits in the corner, counting a pile of coins.
  Casimir     That's no guard. That uniform is missing a sleeve!
  Casimir     Wait... That's the guard who ran into the throne room shouting "stolen"! It was HIM!
  Zephyrion   Ugh. Customers. I said a QUIET table.
  Demari      That voice... You're the shadow from the throne room!
  Zephyrion   You beat the fish. The bird. Even the Captain. My whole crew!
  Zephyrion   That's it. I'm paying off my partner and getting out of this kingdom.
  Demari      How many eyes does one guy need?
  Zephyrion   All of them. I keep an eye on my money.
  Zephyrion   The book's mine. My partner here is just collecting his half.
     [table flip]
  ""          In the mess, the fake guard grabs the coins and bolts for the back door.
  ""          Something small and shiny clinks on the floor.
  ""          It's a badge shaped like a sewing needle.
  Casimir     That's Yalboa's mark. So the witch is behind this.
  Zephyrion   Gotta run. Roll. Ooze. Whatever.
  ""          Zephyrion drops through a trapdoor behind the bar!
  Casimir     After him!
  ```
- Den talk: add Zephyrion *"That sludge in the woods? Mine too. Cheap help."* after the "thank yous" line; cut Asmara's line and his "No thanks, Your Highness" reply.
- Den after the win: Casimir *"It... opened for you. Nobody has ever been able to open it."*, Demari's line as now, Casimir *"Come on. The princess will want to see this."* (cut "found its owner").
- Knighting opens with Asmara *"You opened the SkrapBook? Nobody has ever... Show me."*
- All other Asmara lines outside the castle are cut (boss areas, Letter Lock).

## B. Asmara out of the party
- Party = Demari + Casimir. Her skills and her 6 armor pieces removed; Sticky Gloves removed.
- Notebook page shows stats and drops after the monster is beaten once; no "Steal:" line, no Inspect.
- Old saves that have her in the party: she is taken out on load.

## C. Difficulty
- **Enemy levels:** each enemy has a base level for its area (woods 1-2, boss areas 3-6, lair 7-8). Fight level = max(base, party level), +1 if the party's gear is strong, at most party level +2. Stats +10% per level above base. Bosses fight at party level +2.
- **Slower leveling:** about 1.6x the EXP per level.
- **Rage gate:** before a boss has raged, no hit takes it below 50% HP; reaching 50% enrages it at once. No single hit does more than 25% of a boss's max HP.
- **Extra moves:** calm boss 40% chance of 2 moves per round; enraged always 2, plus 25% for a 3rd.
- **Move sets** (plus the existing rage specials; Zephyrion gets a new rage "Landslide", hits both, with a banner):
  - Iron Jaws: Crunch, Clay Splash (both), Gear Spray (3 hits, random), Rust Bite (DEF down).
  - Kilnoxx: Ember Peck (burn), Feather Storm (both), Kiln Blast (big single), Fired Clay Shell (own DEF up 2 turns).
  - Captain CrackJack: Bayonet Jab, Cannon Volley (both), Double March (2 hits), "Attention!" (a hero loses a turn).
  - Zephyrion: Clay Punch, Mud Glob (slow), Triple-Eye Beam (both), Reshape (heals once per half).
- Balanced for 2 heroes.

## D. Cutscenes
- Demari (and Casimir) turn to face whoever speaks; on narrator lines they face the main action. One shared helper; every cutscene checked with screenshots.
- Iron Jaws intro: camera pans to the boss and back.

## E. Boss-area entrances (PixelLab, 1 picture each, preview first)
- Kilnoxx (Road Carpet, the brown patch with the orange box): brick kiln archway, glowing fire mouth, crooked chimney with smoke, cracked urns; ember particles.
- Iron Jaws (woods pond): wooden dock gate made from a fishbowl rim, wind-up key on top, rope; bubbles.
- Captain CrackJack (Block Town east edge, just a sign now): red-white-blue parade arch, bunting flags, drum and toy cannon; fluttering flags.
- Clean up anything old around each entrance (the "old path" the user saw is probably near the pond).
