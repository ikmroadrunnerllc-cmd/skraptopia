# Level 1: Chapters 2–4 (finishing the level)

Written 2026-11-26. The story comes from `level1_toy_box_kingdom.md` and the Level 1 dramatic design doc; this file only says how it gets built.
Each chapter gets its own branch, a gate, and one test by the user. Battle phase B3 (jobs + passives) waits until after Chapter 4.

## Changes because Asmara is in the party (demo decision, 2026-11-26)

- **Ch2:** Asmara walks back to her castle with Demari and Casimir. In the throne room she sits on her throne, hears Demari's story, then the guard bursts in. The beats are the same; she just arrives with you.
- **Ch3:** Asmara stays in the party for the investigation ("It's my book. I'm coming.").
- **Ch4:** after the knighting, Asmara stays at the castle. Demari leaves the kingdom with Casimir, as the design doc says.

## Chapter 2: The castle  (target: Nov 28)  status: building
Goal: walk from Road Carpet into Block Town, enter the castle, and get the quest.
Builds:
- **Block Town** map (builder script, Ninja Adventure tiles, the layout already agreed): castle at the top middle, shop and shrine spot at the entrance, market on the left, toy train station on the right, tavern at the top left, and bushes on the edges with the outskirts enemies (Paper-Dactyl, Mecha Orcs, Frost Spider, Ink-Dactyl, rare Gold Orc Knight).
- The Road Carpet top exit leads to Block Town.
- **Castle throne room** (a small interior map; the door in Block Town leads in).
- **Story scene:** Asmara takes her throne. Demari explains, and Asmara tells them about Yalboa, the witch's castle in the far south, and the kingdoms in between. The guard rushes in: "The SkrapBook has been stolen!" Asmara's deal: bring it back for passage and resources. She gives the starting Buttons. Flags `quest_skrapbook`.
- A few townsfolk lines that keep the witch's influence felt (Ninja Adventure placeholders, Royal Toy Battalion guards).
Gate C2:
- [ ] C2.1 No errors on import or a game run
- [ ] C2.2 Playtest: Road Carpet → Block Town → castle; the scene plays once and sets the quest flag and Buttons; you can't walk through buildings; old checks pass
- [ ] C2.3 Screenshots: Block Town and the throne room scene
- [ ] C2.4 The user walked in, got the quest and said OK

## Chapter 3: Investigation  (target: Dec 1)
Goal: find the thief's messages and work out where the meeting is. Split in two phases (2026-11-26) because saving and shrines don't exist yet.

### Phase C3a: Saving and shrines  (target: Nov 28)  status: done
Goal: the player can save at a shrine, quit, and pick up where they left off with "Continue".
Builds:
- Save/load in `systems/game_state.gd` and `systems/quest_manager.gd`: party, HP/MP, level, EXP, Buttons, items, key items, flags, notebook, beaten encounters, quests, and the scene + shrine to come back to. One save file (`user://save.dat`).
- `npcs/shrine.tscn` + `npcs/shrine.gd`: walk up, confirm "Rest and save?", HP/MP refill, a chime, "Game saved." Placeholder look: a Ninja Adventure statue.
- Shrines placed (bible): right after the tutorial clearing (Playroom Woods), near the Block Town entrance/shop, and outside the tavern (placed in C3b with the tavern). Placeholder look: the lantern post from `TilesetElement.png` (96, 48, 16×32). Woods shrine at tile (18,19) north of the tutorial clearing; Block Town shrine at (26,31) by the south entrance.
- Title screen: "Continue" shows only when a save exists, and loads it.
- Pause menu "Restart": goes back to the last save (bible), still with "Are you sure?".
Gate C3a:
- [x] C3a.1 No errors on import or a game run
- [x] C3a.2 Playtest: save at a shrine, change things, load: everything comes back (each field above); HP/MP refill; Continue hidden with no save, shown with one
- [x] C3a.3 Screenshots: a shrine, the title with Continue
- [x] C3a.4 The user saved, quit, pressed Continue and said OK (2026-11-27, after the Block Town shrine fix)

### Phase C3b: Clues, the block puzzle and clue 3  (target: Dec 1)  status: gate-check
Goal: find clues 1 and 2, solve the A-B-C-D block puzzle, and read clue 3, which opens the tavern.
Needs: Phase C3a done
Builds (Block Town builder, `../skraptopia_dev_tools/build_block_town.gd`, added after the rng loops):
- **Train station** (east side) with the **bench**: clue 1, the torn guard's uniform (flag `clue_uniform`).
- **Market wall note** (west side): clue 2, "Sludge kept the tin soldier busy... easy as A, B, C" (flag `clue_note`).
- **Tavern** outside (top left, door locked until clue 3; the interior is Ch4) and the **back alley** behind it.
- **Block puzzle** at the alley mouth: before `blocks_recovered` only heavy block D stands there with three empty spots and a sign. After it, A, B, C and D stand jumbled; push them (one tile per push) onto 4 marked spots in A-B-C-D order to open the alley. A wrong order does nothing; a reset spot puts the blocks back. `systems/push_block.gd` for the pushing.
- **Clue 3**: barrel behind the tavern, only after both clues: "Meet at the tavern when the bells ring. Bring the book." Sets `tavern_open`; the tavern door then leads to Ch4.
- The third shrine outside the tavern. Clue lines are written with the `skraptopia-story` skill (one idea per line).
Built 2026-11-27: tavern placeholder at the top left (cabin from TilesetHouse), alley behind it closed by an iron fence (flag `alley_open`), 4 spots + blocks in the yard below (16 pushes to solve, checked with a solver), reset stone with a "?", bench by the Depot sign, note on the market wall. The tavern door only says "unlocked" until Ch4 adds the interior.
Gate C3b:
- [x] C3b.1 No errors on import or a game run
- [x] C3b.2 (405/405) Playtest: clues in either order; clue 3 only after both; the puzzle (right order opens it, wrong order doesn't, reset works, blocks can't be pushed through walls); the tavern door stays shut until clue 3
- [x] C3b.3 Screenshots (`../skraptopia_dev_tools/screenshots/c3b_*.png`): each clue, the puzzle before and after, the third shrine
- [ ] C3b.4 The user solved it and said OK


## Chapter 4: Climax  (target: Dec 3)  status: todo
Goal: catch the thief, beat Zephyrion, become a knight, and leave the kingdom.
Builds:
- **Tavern interior:** the thief hands the SkrapBook to Zephyrion, Zephyrion causes a scene, and the thief escapes and drops the Yalboa sewing-needle badge. Then the dragon joke and the **boss fight**.
- After the win: his last line, he crumbles into dirt, the notebook pages fly into the SkrapBook, and Demari can use it (the reversal).
- **Knighting** in the throne room: Asmara is surprised and makes Demari her personal knight, then grants passage.
- **Ending** text screens: Demari leaves the Toy Box Kingdom with Casimir. Then back to the title.
Gate C4:
- [ ] C4.1 No errors on import or a game run
- [ ] C4.2 Playtest: the story flags happen in order (tutorial → castle → clues → boss → knighting → ending)
- [ ] C4.3 Screenshots: tavern, boss, knighting, ending
- [ ] C4.4 The user played Level 1 start to finish and said OK

## After the story (Dec 4–6)
- **Target length: about 1 hour of play for Level 1** (user, 2026-11-26). The story chapters come first. Then add in-between content (side areas, extra fights, townsfolk errands) until a playthrough takes about an hour. Nothing extra goes in before the story is finished. First in-between item (settled 2026-11-26): rework the old village (`Scenes/main.tscn`) into a Toy Box hamlet side area with its own mini quest and a shop. Second (settled 2026-11-26): every Block Town building enterable, from one reusable room template, each house with a hint, joke, small item or errand.
- Polish and balance, then battle phase B3 (jobs + passives) if there's time, then B4 and B5.

## The three boss areas (approved by the user 2026-11-26; replaces "secret bonus bosses")
The 3 bosses are now **required**. Each has its **own dedicated map** with its own theme, NPC, dialogue and mini quest.
Each boss gives a **letter block** (A, B, C). The thief used the blocks to lock the back alley (the main puzzle area), and clue 2's
"...easy as A, B, C" points at them. The bosses keep their old prizes too (Steel Fang, Phoenix Feather, Star Medal).

**Why the bosses are there (story):** right after Asmara gives the quest, the throne room roof cracks open. A **shadow** drops in
(it's Zephyrion, but only his silhouette, so the tavern reveal still surprises): "Want your book, princess? Get past my crew."
Iron Jaws, Kilnoxx and Captain CrackJack drop in one by one, each grabbing a letter block, and fly off to their areas.
Zephyrion hired them with his commission money ("Subcontractors. Cheaper than wings.").

| | The Ticking Fishbowl | The Kiln Yard | The Parade Depot |
|---|---|---|---|
| Boss | Iron Jaws | Kilnoxx | Captain CrackJack |
| Way in | Playroom Woods: through the hidden bush gap, then the pond's north shore | Road Carpet: the scorched clearing behind the easy-to-miss gap | Block Town: the closed platform gate on the east edge |
| Open after | the boss cutscene (flag `bosses_revealed`) | same | same |
| Theme | a giant toy fishbowl: blue water, marble gravel, a sunken toy castle, wind-up toys | a craft-room kiln: scorched floor, melted crayons, clay pots, a wall of fire | a toy train depot dressed for a parade: tracks, flags, nutcracker cadets |
| Quest giver | **Bobber**, a wind-up frog | **Pip**, the old potter | **The Conductor** |
| Mini quest | **Wind the Rocks:** find 3 Wind-Up Keys hidden in the bowl to raise the stepping rocks | **Cool the Kiln:** beat 5 Magma Sludges to put out the fire wall | **Platform Pass:** find the Conductor's lost whistle in the depot yard for a Platform Pass |
| Bushes | Pipe Spider, Frost Spider | Magma Sludge, Paper-Dactyl | Mecha Orc Knight, Mecha Orc Lancer, Ink-Dactyl |
| Party level going in | 4 | 5 | 6 |
| Prize | Block A + Steel Fang | Block B + Phoenix Feather | Block C + Star Medal |
| Minutes | 10 | 10 | 9 |

**Zephyrion** (tavern): tuned for level 7. Level 1 ends at about level 8. Boss stats and EXP were lowered to match (they were tuned for 7–10).
**Quest "The Three Blocks"** starts in the cutscene and finishes by itself when all 3 blocks are found; then the back alley can open (Ch3 puzzle).

### Time budget (about 60 minutes)
| Part | Minutes |
|---|---|
| Opening, wake up, tutorial with Casimir | 5 |
| Road Carpet → Block Town → castle, meet Asmara, quest + boss cutscene | 8 |
| Ticking Fishbowl | 10 |
| Kiln Yard | 10 |
| Parade Depot | 9 |
| Ch3 clues + A-B-C-D puzzle + clue 3 | 8 |
| Ch4 tavern, Zephyrion, knighting, ending | 10 |

## Back burner (after the story is finished)
- Make each boss path a little harder still (more hidden routes, small hazards).
