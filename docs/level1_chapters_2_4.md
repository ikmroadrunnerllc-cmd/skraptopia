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
- [x] C3b.4 The user solved it and said OK (2026-11-27)


## Battle feel, equipment and the new menu (approved by the user 2026-11-27)
Order: E1 → E2 → E3 → E4 → Chapter 4 (required) → A1 Arena/bounty board (only if on time). Dec 6 spare, Dec 7 presentation.
UI and feel work follows the project skill `skraptopia-game-ui` (grill → brief in `docs/briefs/` → prompts → build → verify → hand off).

### Phase E1: Battle feel  (target: Nov 28)  status: gate-check
- Active hero: bouncing gold arrow over them, glow on their card, "<name>'s turn" text.
- Enemy turn: the enemy flashes and steps forward, a banner "<enemy> attacks!", a red arrow on the target before the hit.
- Speed rule (user picked option A): an enemy faster than the slowest living party member gets a chance at a 2nd action each round; bosses always act twice while raging. The turn strip shows extra turns. The chance is one constant for balancing.
Gate E1: no errors; playtest (fast foe acts twice sometimes, slow foe once, raging boss twice, old checks pass); screenshot of both arrows; the user fights a few battles and says OK.
- [x] E1.1 No errors on import or a game run
- [x] E1.2 (425/425) Playtest: fast foe ~35% bonus moves and acts twice with one, slow foe never, raging boss twice with the special every other round, turn strip shows the bonus move
- [x] E1.3 Screenshots `../skraptopia_dev_tools/screenshots/e1_*.png` (gold and red arrows, front and side view)
- [ ] E1.4 The user fights a few battles and says OK

### Phase E2: Equipment data and effects  (target: Nov 29)  status: gate-check
- 6 slots per character: Weapon, Head, Body, Feet, Accessory 1, Accessory 2.
- `resources/equipment_data.gd`: slot, who can use it, stat bonuses, effect + chance, set name, price, unlock flag, icon. Data built by a builder script.
- 10 armor sets (Head + Body + Feet, set bonus for all 3): Cardboard (+5 HP), Tin Soldier (+10% DEF), Felt Wizard/Asmara (skills cost 1 less MP), Bottle-Cap (sometimes blocks a hit), Fishbowl Diver (immune to slow), Kiln-Fired Clay (immune to burn), Parade Captain (acts first on turn 1), Royal Guard (can't be stunned, +DEF), Bounty Hunter (+25% Buttons/EXP), Dragon-Scale (halves elemental damage, +ATK).
- Weapons: Hedgy swords (`Documents/Skraptopia Sprites Sheet/Hedgys Swords.png` + `Hedgys_Swordtember_2026_File.png`, 30 each, 32x32) for Demari and Casimir (Casimir's sword effects a bit stronger); Kyrise staffs for Asmara. Credit "Swords by Hedgy (Swordtember)" (license not yet checked).
- Accessories (Kyrise rings, necklaces, gloves): e.g. Wind-Up Key, Lucky Button Ring, Antidote Necklace, Sticky Gloves, Spare Battery.
- Art: Kyrise chest/boots/helmets in 5 colors (brown → silver → blue → gold → red = rarity) + 5 recolored sets; Ninja Adventure slot icons for empty slots. Copy only used icons into `assets/items/equipment/`.
- GameState: equipped pieces per character, stats include gear + set bonus, saved/loaded with the shrine save. Battle: effects (burn, slow, poison, heal on hit, double vs a type, always first, extra turn) with a popup.
Gate E2: equipping changes stats; set bonus only with all 3; each effect triggers; gear survives save/load; old checks pass.

**E2 build spec (written 2026-11-27, waiting on the user's yes):**
- `resources/equipment_data.gd` (id, name, slot, users, stat bonuses, effect + chance, bane family, set id, price, unlock flag, icon + tint). One catalog file `data/equipment/catalog.tres`, made by `../skraptopia_dev_tools/build_equipment.gd`. Icons copied to `assets/items/equipment/` (Hedgy sheets cut with AtlasTexture, Kyrise 32x32 armor tinted per set).
- `GameState`: `equipped[id][slot]`, `owned` gear list, `equip()/unequip()`, stats = level stats + gear + set bonus (in `refresh_stats`), saved/loaded. Nobody starts with gear, so today's balance stays the same until gear is found.
- Weapon effects when the hero uses **Attack**: burn (new foe status like poison), slow (the foe loses bonus moves; a raging boss moves once), poison, drain (heal 25% of the damage), bane (double damage vs a family; `family` added to EnemyData: clay, bug, paper, machine, boss), first (the party acts first on turn 1), extra (another action). Casimir's sword effect chances are x1.5.
- Set bonuses (all 3 pieces on one hero). Four planned bonuses need statuses or elements the battles don't have (enemies can't burn, slow or stun heroes), so they change:
  Cardboard +5 HP. Tin Soldier +10% DEF. Felt Wizard (Asmara) skills cost 1 less MP. Bottle-Cap 15% chance to block a hit.
  Fishbowl Diver **+3 Speed** (was immune to slow; faster heroes mean fewer enemy bonus moves). Kiln-Fired Clay **boss specials do half damage** (was immune to burn).
  Parade Captain the party acts first on turn 1. Royal Guard **+4 DEF, +10 HP** (was can't be stunned). Bounty Hunter +25% Buttons and EXP. Dragon-Scale **+15% ATK, +10% DEF** (was halves elemental damage). Balance 2026-11-28: Dragon-Scale pieces give 3 DEF each (was 5; the full set nearly tripled a hero's DEF right before Zephyrion).
- Weapons: Plain Steel +3, Fine Steel +6, Rose Blade +9 drain, Jeweled Sword +12 extra 15%, Ice Blade +8 slow 30%, Flame Blade +8 burn 30%, Candy-Cane Saber +7 bane machine, Vine Sword +9 poison 30%, Lightning Sword +11 extra 20%, Lemon-Slice Sword +6 drain, Feather Blade +14 first. Asmara: Twig Wand +2 ATK +5 MP, Crayon Staff +4 ATK +10 MP, Star Scepter +6 ATK +15 MP.
- Accessories: Wind-Up Key +2 SPD, Lucky Button Ring +10% Buttons, Antidote Necklace heal 3 HP each round, Sticky Gloves +20% steal chance, Spare Battery +5 MP.
- The user's own check for E2 moves into E3 (there's no Equip screen until then); E2 is proven by the playtest.
Built 2026-11-27 (user said yes to the spec). Parade Captain armor uses the gold pieces tinted orange so it doesn't look like Kiln-Fired Clay.
- [x] E2.1 No errors on import or a game run
- [x] E2.2 (456/456) Playtest: catalog 49 pieces / 10 sets; equip and unequip change stats; wrong user or slot refused; set bonus only with all 3; every weapon effect, set bonus and accessory triggers; gear survives save/load
- [x] E2.3 Icon sheet `../skraptopia_dev_tools/screenshots/e2_equipment_icons.png` (`shots_e2.gd`)
- [ ] E2.4 The user equips gear in E3's Equip screen and says OK

### Phase E3: New menu and Equip screen  (target: Dec 1)  status: gate-check
- JRPG main menu: party panel (face, Lv, HP/MP) left, commands right (Items, Skills, Equip, Status, Notebook, Quests, Settings, Restart), bottom bar (place, play time, Buttons). Settings toggles move into a Settings page and keep working.
- Equip screen: slots left, choice list right, ▲/▼ stat compare before confirming, set progress "2/3", effect text.
- Items screen with Retro Inventory slots. Keyboard and pad.
- Full `skraptopia-game-ui` workflow (reference breakdown of 2-3 famous JRPG menus, ideas only).
Gate E3: every page opens and works in playtest (old menu checks updated); screenshots of every page; the user tries it and says OK.
Built 2026-11-27 (brief `docs/briefs/2026-11-27-menu-equip.md`). Equip is menu, down, down, confirm (4 presses; the menu remembers the last command, so 2 when Equip was used last). Hero switch is left/right or LB/RB (E is confirm, so not Q/E). F8 in a debug run gives one of every gear piece.
- [x] E3.1 No errors on import or a game run
- [x] E3.2 (475/475) Playtest: every page opens, old menu checks moved to the new numbers, Equip compare/confirm/Remove/hero switch, preview never changes real HP, play time counts, stops in the menu and is saved
- [x] E3.3 Screenshots `../skraptopia_dev_tools/screenshots/e3_*.png` (`shots_e3.gd`)
- [ ] E3.4 The user opens the menu, presses F8, equips gear and says OK (also covers E2.4)

### Phase E4: Shop and rewards  (target: Dec 1)  status: gate-check
- Shop swords: Plain steel 80, Fine steel 200, Rose blade 600 (after `quest_skrapbook`), Jeweled sword 900 (after `blocks_recovered`). Cheap sets and accessories in the shop; stats compare in the shop.
- Quest-only swords: Ice blade (Iron Jaws quest), Flame blade (Kilnoxx quest), Candy-cane saber (CrackJack quest), Vine sword (all bounties), Lightning sword (Arena Gold), Lemon-slice sword (secret errand), Feather blade (beat Zephyrion).
- Quest sets: Fishbowl/Kiln/Parade from the 3 boss quests, Royal Guard for finishing Chapter 3.
Gate E4: buy, locked until the flag, each quest reward arrives.
Built 2026-11-28: every merchant sells the catalog gear that has a price (swords, staffs, Cardboard/Tin Soldier/Felt Wizard/Bottle-Cap pieces, accessories) under the items, with a stat line for each hero who can use the piece. Rose Blade shows after `quest_skrapbook`, Jeweled Sword after `blocks_recovered`. Rewards are given once when a flag is first set: `rocks_raised` Ice Blade + Fishbowl Diver set, `kiln_cooled` Flame Blade + Kiln-Fired Clay set, `platform_open` Candy-Cane Saber + Parade Captain set, `tavern_open` (end of Chapter 3) Royal Guard set, with a "Reward:" note. Feather Blade comes with Chapter 4 (beat Zephyrion); Lemon-Slice Sword waits for a secret errand; Vine, Lightning, Star Scepter, Bounty Hunter and Dragon-Scale go into the junk lair chests (Ch4).
- [x] E4.1 No errors on import or a game run
- [x] E4.2 (494/494) Playtest: what's for sale, locked swords hidden and refused until their flag, not enough Buttons, buying from the shop screen, per-hero compare, each quest reward once, no repeat after loading
- [x] E4.3 Screenshots `../skraptopia_dev_tools/screenshots/e4_*.png` (`shots_e4.gd`)
- [ ] E4.4 The user buys a sword and armor at the Block Town merchant and says OK

### Phase A1: Toy Arena + bounty board  (dropped 2026-11-27)
Replaced by Zephyrion's junk lair. Its rewards (Vine Sword, Lightning Sword, Star Scepter, Bounty Hunter set, Dragon-Scale set) go into the lair's chests.

## Chapter 4: Climax  (target: Dec 2-5)  status: gate-check
Goal: catch the thief, chase Zephyrion through his junk lair, beat him, become a knight, and leave the kingdom.
Replaces the old plan (boss fight inside the tavern). Decision: bible, "Final dungeon (settled 2026-11-27)".
Story lines below are **drafts waiting on the user's OK**.

### Phase C4a: Junk lair rooms and ice puzzles  (target: Dec 2)  status: gate-check
- `systems/push_block.gd`: `slide` option. On ice a pushed block keeps going until it hits something.
- `Scenes/junk_lair/` built by `../skraptopia_dev_tools/build_lair.gd`, 5 rooms (40x24 tiles each):
  - **Scrap Path**: arrive from the trapdoor; three bands (fishbowl blue, kiln orange, parade cream) with bushes of all 6 boss-area enemies; shrine.
  - **Block Hub**: sockets A, B, C. Setting a block (key items `block_a/b/c`) opens that wing's door. A fourth door (D) opens when all 3 wings are done.
  - **Wings A/B/C**: one ice room each, getting harder (fewest pushes: A 3, B 5, C 7; final room 10; user OK 2026-11-28; boss order stays free) (A water ice, B cracked kiln tiles, C parade arrow tiles): slide the block onto the plate to open the reward room. Chests: A Vine Sword + Bounty Hunter set, B Lightning Sword + Dragon-Scale set, C Star Scepter.
  - **Final room**: slide blocks A, B, C, D into A-B-C-D order on ice to open Zephyrion's den.
- Every ice room was designed with a breadth-first solver and the playtest plays each solution in the game.
- Built early so the lair can be reached: a plain tavern room (`tavern.tscn`, no cutscene yet) behind Block Town's tavern door, with the trapdoor behind the bar. Sockets read the block and give it back (it pops back out), so the blocks are free for the final room.
Gate C4a:
- [x] C4a.1 No errors on import or a game run
- [x] C4a.2 (517/517) Playtest: slide stops at walls and blocks; each socket opens its wing; each plate opens its reward room; chests give their gear once; A-B-C-D opens the den; a solver finds every ice room solvable
- [x] C4a.3 Screenshots `../skraptopia_dev_tools/screenshots/c4a_*.png` (`shots_c4a.gd`)
- [ ] C4a.4 The user plays through the lair and says OK

### Phase C4b: Tavern scene and trapdoor  (target: Dec 3)  status: gate-check
- `Scenes/junk_lair/tavern.tscn`: Block Town's tavern door (after `tavern_open`) leads inside. Cutscene once (flag `tavern_seen`): the thief (in a guard uniform, placeholder CamouflageGreen) hands the SkrapBook to Zephyrion, Zephyrion causes a scene, the thief escapes and drops the needle badge (key item `needle_badge`), Zephyrion drops through a trapdoor. The trapdoor leads to the Scrap Path.
Built 2026-11-28 (user OK'd the story drafts). `Scenes/junk_lair/tavern_scene.gd` (thief and Zephyrion are sprites made in code, Table4 is flipped), `systems/story_once.gd` for the hub's first-visit talk, key item `needle_badge` (Stamp icon placeholder).
Gate C4b:
- [x] C4b.1 No errors on import or a game run
- [x] C4b.2 (521/521) Playtest: the scene starts on the first visit, ends with the badge and the player free, plays only once; the hub talk plays once
- [x] C4b.3 Screenshots `../skraptopia_dev_tools/screenshots/c4b_*.png` (`shots_c4b.gd`)
- [ ] C4b.4 The user watches the tavern scene and says OK

### Phase C4c: Zephyrion, the SkrapBook, knighting, ending  (target: Dec 4-5)  status: gate-check
- **Den**: Zephyrion talks (his side of the story), boss fight. After the win: last line, he crumbles into dirt, the notebook pages fly into the SkrapBook (flag `skrapbook_recovered`, Feather Blade reward), the SkrapBook quest completes.
- **Throne room**: knighting cutscene, then the ending text screens, then the title.
Gate C4c:
Built 2026-11-28: `Scenes/junk_lair/den_scene.gd` (talk on the first visit, flag `den_talk`; after the win: last words, crumble, pages fly, key item `skrapbook`, flag `skrapbook_recovered` gives the Feather Blade, quest done, then the throne room), `castle_scene.gd` knighting (flag `knighted`), `ui/title/ending.tscn` (4 pages, credits music, back to the title). The dialogue box is taller (text fits two lines; it used to cut the second line off).
- [x] C4c.1 No errors on import or a game run
- [x] C4c.2 (530/530) Playtest: den talk once, win readies the quest, after-win scene gives the SkrapBook + Feather Blade and completes the quest, knighting in the throne room, ending, back to the title; all story flags set by the end
- [x] C4c.3 Screenshots `../skraptopia_dev_tools/screenshots/c4c_*.png` (`shots_c4c.gd`)
- [ ] C4c.4 The user played Level 1 start to finish and said OK

### Chapter 4 story (user OK 2026-11-28)
**Tavern** (Demari, Casimir, Asmara walk in; the room goes quiet):
- "": A palace guard sits in the corner booth, sliding a book across the table.
- Casimir: That's no guard. That uniform is missing a sleeve!
- Asmara: My SkrapBook!
- Zephyrion: Ugh. Customers. I said a QUIET table.
- Demari: How many eyes does one guy need?
- Zephyrion: All of them. I keep an eye on my money.
- Zephyrion: Book's mine now, princess. Bought and paid for... well, half paid.
- "": Zephyrion flips the table! Mugs and plates fly everywhere!
- "": In the mess, the fake guard bolts out the back door.
- "": Something small and shiny clinks on the floor.
- "": It's a badge shaped like a sewing needle. (key item: Needle Badge, "Dropped by the thief. A sewing needle... Yalboa's mark?")
- Asmara: That's Yalboa's mark. So the witch is behind this.
- Zephyrion: Gotta run. Roll. Ooze. Whatever.
- "": Zephyrion drops through a trapdoor behind the bar!
- Casimir: After him!
**Block Hub** (first visit):
- Casimir: Three holes in the wall... shaped like letter blocks.
- Demari: Good thing we pulled the blocks back out of the alley.
- Asmara: He built his whole hideout around those blocks. He planned this for a long time.
**Den** (before the fight):
- Zephyrion: You followed me through all that junk? Fine. Let's talk business.
- Zephyrion: Yalboa pays in gold. Your princess pays in "thank yous".
- Zephyrion: I'm a lump of dirt clay in a kingdom of toys. Nobody hires clay. I take the jobs I get.
- Asmara: You could have come to the castle.
- Zephyrion: And stood in line behind the tin soldiers? No thanks, Your Highness.
- Zephyrion: The book stays with me. Come and get it.
**After the win:**
- Zephyrion: You think I wanted this? Clay doesn't pay rent, kid...
- "": Zephyrion crumbles into a pile of dirt.
- "": The SkrapBook drops into the dust... and Demari's notebook starts to glow.
- "": The notebook's pages tear free and fly into the SkrapBook!
- Asmara: It... opened for you. Nobody has ever been able to open it.
- Demari: It feels like it remembers everything. Every page we wrote.
- Casimir: Well! I suppose it's found its owner.
**Knighting** (throne room):
- Asmara: Kneel, Demari.
- Asmara: For returning the SkrapBook, I name you my personal knight, Knight of the Toy Box Kingdom.
- Asmara: (to herself) The one person who can use the SkrapBook... I'll keep you close.
- Asmara: As promised: a royal pass. The border to the Paper Kingdom will open for you.
- Asmara: Casimir, go with them. Keep my knight in one piece.
- Casimir: Polished and ready, Your Highness!
**Ending text screens:**
1. "With the SkrapBook in hand and a royal pass in their pocket, Demari set out from the Toy Box Kingdom."
2. "Casimir marched beside them, humming a battalion song, a little off key."
3. "Somewhere far to the south, Yalboa the Arts n' Krafts Witch was waiting."
4. "End of Level 1. Thank you for playing!"

### Phase P1: Lair look  (target: Dec 4)  status: gate-check
Goal: the junk lair looks like a junk lair instead of tinted grass.
Needs: Phase C4a built (only the look changes, no layout or puzzle changes).
Builds (all in `../skraptopia_dev_tools/build_lair.gd`, then rebuild `Scenes/junk_lair/*.tscn`):
- Real floor tiles per room: tavern wood boards, dark cobblestone in the Scrap Path, hub and final room, orange brick in wing B, yellow stone in wing C, dark dirt in the den.
- Ice fields drawn with ice tiles (wing A and the final room) and orange "kiln" tiles (wing B); wing C keeps its cream checker.
- Junk piles (toy bricks, boxes, books, dice, cards, a teddy bear) on top of the rock walls in every room.
Gate P1:
- [x] P1.1 No errors on import or a game run
- [x] P1.2 (530/530) Playtest still passes (every ice room is still solved in the engine, the tavern scene and den still play)
- [x] P1.3 Screenshots `../skraptopia_dev_tools/screenshots/c4a_*.png` show the new look
- [ ] P1.4 The user walks through the lair and says it looks OK

### Phase H1: Toy Box Hamlet errand  (target: Dec 4)  status: gate-check
Goal: the quiet side village has its own small errand that gives the Lemon-Slice Sword (user OK 2026-11-28).
Needs: nothing (side content).
Builds:
- `data/npcs/lemonade_kid.tres` (Child sprite) and `data/quests/lemonade_stand.tres`: find 3 lemon slices (flags `lemon_slice_1..3`), completion flag `lemonade_done`.
- `Scenes/main.tscn` (text splice, uid kept): the Lemonade Kid and a stand sign on the top road, 3 sparkling lemon slices (by the pond, below the mossy house, by the frog statue).
- `assets/items/hamlet/lemon_slice.png` (16x16, drawn for the game).
- `systems/game_state.gd` FLAG_GEAR: `lemonade_done` gives the Lemon-Slice Sword.
Gate H1:
- [x] H1.1 No errors on import or a game run
- [x] H1.2 (538/538) Playtest: the kid gives the quest, 3 slices make it ready, finishing it gives the Lemon-Slice Sword once
- [x] H1.3 Screenshot of the hamlet with the kid and a slice
- [ ] H1.4 The user does the errand and says OK

### Phase H2: Enterable Block Town houses  (target: Dec 5)  status: gate-check
Goal: four Block Town houses can be entered, each with something to find (user OK 2026-11-28).
Needs: nothing (side content).
Builds:
- `../skraptopia_dev_tools/build_houses.gd` writes `Scenes/block_town/house_*.tscn` from one room template (8x6 wood floor, walls, a rug, door back out). Each room has a door marker `FromTown` and an exit to its `From<House>` marker in town.
- `Scenes/block_town/block_town.tscn` (text splice): 4 door spots (like `TavernDoor`) and 4 `From<House>` markers.
- Soldier house (orange roof, middle row): the Old Toy Soldier, a Great Sock War joke and a hint about cold air under the tavern floor.
- Tea house (beige, middle right): the Doll Family; talking heals the party (`NPCData.heals`).
- Marble house (red roof, bottom left): the Marble Kid; quest `lost_marble` (flag `marble_found`, completion `marble_done`, 50 Buttons via `QuestData.reward_buttons`); the marble sparkles in the far bottom-right corner of town.
- Dancer house (orange, bottom right): the Music-Box Dancer and a chest with a Juice Box (`Pickup.item`, flag `chest_dancer`).
Gate H2:
- [x] H2.1 No errors on import or a game run
- [x] H2.2 (558/558) Playtest: each door leads in and back out to the right spot, the tea heals, the marble pays 50 Buttons once, the chest gives the Juice Box once
- [x] H2.3 Screenshots `../skraptopia_dev_tools/screenshots/h2_*.png`
- [ ] H2.4 The user walks into the houses and says OK

### Phase P2: Boss area look  (target: Dec 5)  status: gate-check
Goal: the three boss areas look like their themes instead of tinted grass (user asked to continue with the boss areas, 2026-11-28; the looks are the ones in the bible's boss-area table).
Needs: nothing (only the look changes: no layout, quest, puzzle or fight changes).
Builds (all in `../skraptopia_dev_tools/build_boss_areas.gd`, then rebuild `Scenes/boss_areas/*.tscn`):
- The Ticking Fishbowl: marble-gravel floor, the bowl's water and edge drawn with real tiles, a sunken toy castle, seaweed and wind-up toys along the edges.
- The Kiln Yard: a scorched floor, a real fire wall (orange kiln tiles and flames instead of colored boxes), a brick kiln behind Kilnoxx, clay pots and melted crayons.
- The Parade Depot: a cobblestone yard, train tracks drawn as rails and ties, a parade gate made of a fence with red/white/blue bunting, a red-carpet stage, crates and barrels.
Gate P2:
- [x] P2.1 No errors on import or a game run
- [x] P2.2 (559/559) Playtest still passes (keys, rocks, fire wall, whistle, all three boss fights)
- [x] P2.3 Screenshots `../skraptopia_dev_tools/screenshots/ba_wide_*.png` show the new look
- [ ] P2.4 The user walks the three areas and says they look OK

### Phase F+Q: Battle turn order, skill list, hidden quest items  (Nov 28)  status: gate-check  (`5c07544c`)
- Turns mix heroes and enemies by speed + a random 0-3 roll each round (`battle.gd` `_round_order`, `_queue`, `_foe_act`, `_end_round`). Party-first gear still puts heroes ahead in the opening round.
- The skill list hides as soon as a skill is picked (it stayed up through the enemy turn).
- `Pickup.quest`: quest items stay hidden until their quest is accepted (lemon slices, marble, Wind-Up Keys, whistle).
- [x] Playtest 563/563 twice (random order). [ ] The user fights a few battles and says OK.

## Boss regions (user design, 2026-11-28; replaces the "Ticking Fishbowl" area and its Wind the Rocks quest)
Each boss area becomes a bigger region with its own story, helper and quest chain. Area 1 is designed by the user (below); Areas 2 and 3 follow once the user writes them. User picked **option A** for enemies: no new enemy art now; the Creek uses Clay Sludge, Pipe Spider and Frost Spider (Paperclip Eels and Bottle-Cap Crabs later if there's time).

### Phase R1: Clay-Bank Creek — Iron Jaws (Block A)  status: done (user OK 2026-11-29)
Helper: **Bobber the Wind-Up Frog** (MaskFrog sheet). Goal: oil Bobber's spring so he can lower the drawbridge to Iron Jaws' cove.
Way in: same as the Fishbowl (the hidden bush gap in Playroom Woods). Maps: `clay_bank_creek.tscn` + `sunken_cove.tscn` (new builder `../skraptopia_dev_tools/build_creek.gd`); the old `fishbowl.tscn` and quest `wind_keys` go away. The gear on `rocks_raised` (Ice Blade + Fishbowl Diver set) moves to the new flag `bridge_down`.
1. **Entrance & the hook.** A shrine right by the entrance path. Ahead, a wooden toy dock over a shallow clay sea with paper reeds.
   Cutscene (once): Bobber is stuck at the edge of the dock, his back key going click-clack-grind. Across the water a huge clockwork dorsal fin circles a cove; Block A sits on a tin-can island.
   - Bobber: "Ribbit—krrrk!—that metal shark took the big A-block and chewed right through the bridge gears! I could jump over and hit the manual lever, krrrk, if my spring wasn't rusted solid!"
   - Casimir: "A fellow wind-up in distress? Say no more, friend. Tell us what you need."
   - Asmara: "Make it quick. Every minute we play mechanic is another minute my SkrapBook gets further away."
   - Demari: (silently sketches Bobber's rusted spring in their notebook and nods)
   (Iron Jaws stays a clockwork piranha; Bobber calling it a "metal shark" is just a frog who doesn't know fish.)
2. **The creek bank (mini quest).** A winding bank of bottle-cap stepping stones and paper reeds. 2-3 rustling-bush ambushes. One optional side path behind a bush: a chest with Buttons or a set gear piece. At the far end, inside an overturned toy tackle box: a one-time fight, then the **Tin Oil Can** (key item).
3. **The bridge.** Back at the dock, cutscene: Demari oils Bobber's key; with a smooth whirrrr Bobber launches across the clay water, lands on the manual lever, and the toy drawbridge slams down. Bobber: "All yours, kids! Watch the teeth!" The party crosses into the **Sunken Cove**; Iron Jaws bursts out of the clay water, Block A snapped in its hinged jaws.
4. **Boss: Iron Jaws.** Intro line: "KRRK-CHOMP! Shiny block! Shiny scraps! All mine!"
   - Phase 1 (100-51%): heavy single bites and **Clay Splash** (hits the whole party). Rewards fast 2-3 skill doodle chains.
   - Rage at 50%: the boss song gets louder; its wind-up key spins until sparks fly off its back. Shaking line: **"CRANK IT TO THE RED! CHOMP 'EM TO SCRAPS!"** (replaces "Its spring winds tighter!"; the party quips stay).
   - Phase 2: faster, and a **telegraphed Wind-Up Chomp**: a warning turn ("Iron Jaws winds its key back..."), then a big bite; a hero who Defends takes a quarter. (No interrupt system.)
5. **Aftermath.** Cutscene: Iron Jaws' main spring pops harmlessly out of its back; it shudders, winds down and spits Block A onto the dock. The party gets **Block A**; Bobber hops over with a pouch of Buttons and a healing item. Asmara: "One block down. Two to go. Let's move."
Build order: R1a maps, R1b quest + cutscenes, R1c boss changes. Each with playtest checks (scenes play once, accept → oil can → bridge, Defend cuts the chomp, Block A and rewards once), screenshots, then the user test.

### Phase R2: Three puzzle areas on the way to Iron Jaws  (user design, 2026-11-29)
Replaces the single creek bank and the one-item oil quest. Bobber needs **3 pieces**: New Spring, Tin Oil Can, Wind-Up Key. Each area has one puzzle; solving it gives that piece and opens a path to the next area. Sunken Cove and the Iron Jaws fight stay as built in R1.
Route: Playroom Woods (hidden bush gap) → **Bobber's Dock** (the current `clay_bank_creek.tscn`, cut down: shrine, dock, Bobber, bridge to the Cove) → **Area 1 Clay Bank** → **Area 2 Oil Pit** → **Area 3 Drift Channel** → one-way shortcut back to the Dock → give Bobber all 3 → bridge → Sunken Cove.
Quest `oil_spring` becomes **"Fix Bobber"**: flags `spring_found`, `oil_can_found`, `wind_key_found`; done `bridge_down` (gear on `bridge_down` unchanged). Key items `new_spring`, `tin_oil_can`, `wind_up_key`. Pieces only appear after the quest is accepted (CONTENT_RULES). The Bottle-Cap Helm side chest moves to Area 1.
Art: existing tiles first. User's new `tiles/` pack (mud, murky water, shores, reeds, lily pads) waits until its source/license is known. Lantern Pond (red bobber = cork, bucket = tin can, ripple) and Pixel Splash FX (tinted dark = oil splash) are OK to ship.

#### R2a: Bobber's Dock + Area 1 Clay Bank  (target: Nov 30)  status: gate-check (`0cf14862`, 50/50 boss-area checks; waiting on user R2a.4)
- Dock cut down; new exit Dock → Clay Bank. Hook scene + quest offer stay ("I need 3 things: a new spring, oil, and my wind-up key").
- `clay_bank.tscn`: a muddy bank with a clay stream cutting across it. Push 3 clay blocks into the gaps of a dam (`push_block.gd` + `block_puzzle.gd`); when all 3 are in, the stream dries up (flag `bank_dammed`) and a path opens. **New Spring** on the far side. Side chest (Bottle-Cap Helm). 1-2 bush fights.
- Gate: G R2a.1 import + run no errors; .2 playtest: quest → dam 3 blocks → `bank_dammed` → spring gives `spring_found`, path to Area 2 open only after; .3 screenshot; .4 user tries it.

#### R2b: Area 2 Oil Pit  (target: Dec 1)  status: todo
- `oil_pit.tscn`: a dark oil pit with the Tin Oil Can on a center rock. New `systems/hop_grid.gd`: hop between stones in any direction (always 1-2 tiles apart, bright rim on safe stones); **sinking stones** (tin cans, rotten planks) go under about 1 s after you land; falling in oil = dark splash, back on the last safe stone.
- Step 1: push a boulder/crate into the oil edge, it becomes the first stone. Step 2: hop to the center. Grabbing the can starts the tackle-box ambush (one time), then hop back out; the path to Area 3 opens (`oil_can_found`).
- Gate: .1 no errors; .2 playtest: boulder makes a stone, sinking stone drops you back to the last safe one, can → ambush once, path opens; .3 screenshot; .4 user tries it.

#### R2c: Area 3 Drift Channel + hand-in  (target: Dec 2)  status: todo
- `drift_channel.tscn`: clay water flowing toward the Cove; red cork bobbers drift along fixed loops. Stand on a cork and it carries you; time hops cork to cork (Frogger style). Fall in = back on the bank. **Wind-Up Key** on the far island; then a one-way shortcut back to the Dock.
- Dock: with all 3 pieces, cutscene: Demari fits the spring, oils it, winds the key; Bobber launches onto the lever, bridge slams down (existing scene), `bridge_down`.
- Gate: .1 no errors; .2 playtest: corks move and carry the player, falling resets, key → shortcut, hand-in needs all 3 then `bridge_down`, Cove + boss still work (old BA1 checks updated); .3 screenshot; .4 user plays all 3 areas through to Iron Jaws.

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
