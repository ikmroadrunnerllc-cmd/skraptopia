# Kiln Yard (Kilnoxx / Phoenix): design page (approved by user 2026-11-29)

Status: **design confirmed — ready to build on user go-ahead.**
Area 2 of 3 boss regions. Gives Block B + Phoenix Feather (key item, once-per-battle revive).
Flame Blade + Kiln-Fired Clay set reward on `kiln_cooled`. Party target level: 5.

---

## Design decisions (confirmed 2026-11-29)

| Decision | Choice |
|---|---|
| Player movement | Zelda-style: free movement, 1-tile push per interact |
| Urns + plates | 3 clay urns, 3 glowing orange plates, any urn on any plate (`any_order = true`) |
| Pushable object look | Heavy cracked clay kiln urns (from `toyset_32.png`) |
| Target spot look | Floor plates that glow orange when a urn lands on them |
| Room size | ~36 × 26 tiles, scrolling (bigger than one screen at zoom 2) |
| Reset | Grey-blue reset stone (`push_block.gd` reset_stone already built) |
| Gate | Kiln gate grinds open when all 3 plates are lit |

---

## What the player should feel

**Kiln Maze:** "This room is bigger than it looks. Where do I even start?" Exploration first, then
the creeping realization that pushing a urn the wrong direction gets it stuck. The satisfying glow
of each plate and the gate grinding open at the end.

**Kiln Yard:** "Those sludges are keeping the fire going — beat them and it'll die." Relief each time
a wall section hisses out. Big payoff when the last one drops.

---

## Beat 1 — Kiln Maze (~5 min, scrolling puzzle)

### Room layout (36 × 26 tiles)

```
     Col: 0         1         2         3    35
          0123456789012345678901234567890123456
 Row  0:  ################[G]##################  ← gate (opens when all 3 plates lit)
 Row  1:  #...P3..........#....................#
 Row  2:  #.....#####.....#..kiln bricks......#
 Row  3:  #U3...#   #.....######################
 Row  4:  #.....#   #.....#
 Row  5:  #.....#####.....#
 Row  6:  #...............#
 Row  7:  ########.........#########
 Row  8:          #.......#       #
 Row  9:          #..P2...#       #
 Row 10:          #.......#       #
 Row 11:          ###...###  U2...#
 Row 12:            #...#   ######
 Row 13:            #...#
 Row 14:  ##########.....############
 Row 15:  #..P1.....#   #...........#
 Row 16:  #.........#   #...U1......#
 Row 17:  #.....#####   ############
 Row 18:  #.....#
 Row 19:  R.....############################
 Row 20:  #.....................................#
 Row 21:  #.....................................#
 Row 22:  #######################################
 Row 23:              E (entrance from Road Carpet gap)

U1 = Urn 1 (south-east, easy to reach)
U2 = Urn 2 (east pocket, requires going around)
U3 = Urn 3 (north-west, near the gate — the twist)
P1/P2/P3 = orange floor plates (glow when an urn lands)
R  = reset stone (puts all 3 urns back to start)
G  = kiln gate (opens north to the Kiln Yard)
```

### Intended solution (verified solvable)

1. **Push Urn 1 west** (clears the east dead-end so it can't get stuck there)
2. **Push Urn 1 north** → lands on Plate 1. First plate glows. ✅
3. Navigate east corridor → reach Urn 2 in its pocket.
4. **Push Urn 2 west** (only exit from the pocket — east and south are walls).
5. **Push Urn 2 north, then west** → lands on Plate 2. Second plate glows. ✅
6. Navigate north-west corridor → reach Urn 3 (near the gate).
7. **Push Urn 3 south first** (east hits the kiln wall immediately — a false move).
8. **Push Urn 3 east, then north** → lands on Plate 3. Third plate glows. ✅
9. Gate grinds open. Walk through.

### The two traps (meaningful wrong moves)

| Trap | What happens | How to recover |
|---|---|---|
| Push Urn 1 east first | It slides into the dead-end corner and can't be reached from behind | Use reset stone |
| Push Urn 3 east first | It hits the kiln wall with nowhere to go — wastes a move | Push it south instead |

### Party moment (once, flag `kiln_maze_seen`)

- Casimir: "Three urns. Three marks on the floor. I sense a pattern."
- Demari: (sketches the room layout in the notebook — shown as a quick line drawing)
- Asmara: "Think before you push. Clay urns don't bounce back."

---

## Beat 2 — Kiln Yard (~5 min, fight + fire wall)

After the gate opens, Pip is just inside near the entrance.

**Pip's quest offer** (once, flag `pip_met`):
- Pip: "That fire wall won't drop on its own. The Magma Sludges are feeding it — been pouring heat into it for days."
- Pip: "Beat them out of here, one by one, and each section'll go cold."
- Casimir: "Five sludges. Five sections. Manageable."

5 rustling-bush ambushes (Magma Sludge, or Magma Sludge + Paper-Dactyl). Each fight put out,
one section of the fire wall hisses dark with an orange smoke puff.

Last sludge beaten → bigger hiss, all embers die, Pip: "That's the last of them! Go!"

**Boss: Kilnoxx, the Kiln Phoenix** (flag `kilnoxx_intro`):
- "": The kiln cracks open. Clay shards and sparks fly across the yard.
- Kilnoxx: *「我が羽よ、燃え上がれ！」* (WDXL Lubrifont TC, fire orange)
- Casimir: "... Does anyone here speak Japanese?"
- Demari: "No, but I'm pretty sure it means 'run.'"

Rage at 50% HP: white-gold palette shader, screen shake, Inferno Wings every other turn.

**After the win** (flag `kiln_cooled`):
- "": Kilnoxx drops, wings cracking, the kiln goes dark.
- Pip: "It's out. After all these days... it's finally out."
- Pip: "Here. Take this." → Phoenix Feather (key item).
- "": Block B clatters out of Kilnoxx's shattered wing.
- Asmara: "Two down. One block left."

Rewards: Block B + Phoenix Feather (key items), Flame Blade + Kiln-Fired Clay set (gear).

---

## Feel and effects

| Moment | Effect |
|---|---|
| Urn pushed | Low clay thud sound |
| Urn lands on plate | Plate glows orange, a warm chime |
| All 3 plates lit | Small screen shake, gate grinds open with a metallic groan |
| Each Magma Sludge beaten | Fire-wall section hisses, puff of orange smoke |
| Last sludge beaten | Bigger hiss, Pip line, path clears |
| Kilnoxx intro | Kiln cracks, sparks fly, screech |
| Kilnoxx rage | White-gold palette, screen shake |
| After the win | Wings crack, kiln goes dark, reward scene |

---

## Art (all already in project)

- Kiln brick walls + scorched floor tiles: already in `kiln_yard.tscn` from P2
- Clay urns: `toyset_32.png` pot sprites (already imported)
- Orange floor plates: `toyset_32.png` or colored `TilesetNature` tiles + a yellow/orange modulate
- Fire wall: existing orange flame tile rows + GPUParticles; each of 5 sections is a named node group that hides on its flag
- Reset stone: existing `push_block.gd` reset_stone mode (grey-blue rock sprite)
- Pip + `cool_kiln` quest: already in `kiln_yard.tscn`

---

## Systems (all already in project)

| System | Use |
|---|---|
| `push_block.gd` | 3 clay urns (1-tile push, `slide = false`) |
| `block_puzzle.gd` | Tracks 3 urns → 3 plates, `any_order = true`, flag `kiln_maze_open` |
| `push_block.gd` reset_stone | Reset stone puts all 3 urns back |
| `flag_switch.gd` | Gate: visible/passable on `kiln_maze_open`; fire wall sections: hidden on `sludge_1..5` |
| `OverworldEnemy` | 5 Magma Sludge rustling bushes in the yard |
| `Pickup` (quest) | Phoenix Feather + Block B after the win |
| `GameState.FLAG_GEAR` | Flame Blade + Kiln-Fired Clay set on `kiln_cooled` |

---

## Build plan (after user go-ahead)

1. `build_boss_areas.gd -- only=kiln`:
   - New `_kiln_maze()` → `Scenes/boss_areas/kiln_maze.tscn` (36×26, 3 urns, 3 plates, gate, reset stone)
   - Rework `_kiln_yard()`: add 5 fire-wall sections as named node groups, 5 bush placements, after-win scene
2. Connect: Road Carpet gap → Kiln Maze (south); gate → Kiln Yard (north)
3. `kiln_yard_scene.gd`: boss intro + after-win cutscene (plate/gate logic is handled by `block_puzzle.gd`)
4. `playtest.gd` checks: `kiln_maze_checks` + `kiln_yard_checks`; then live Godot bridge + screenshots; then user test

---

## Playtest checks

- **Maze:** puzzle solves when all 3 urns are on any 3 plates; `kiln_maze_open` flag persists on reload; reset stone restores all 3 urns to start positions; gate is not passable until `kiln_maze_open`
- **Yard:** each of 5 bush fights sets its flag; each flag hides one fire-wall section; Kilnoxx unreachable until all 5; `kiln_cooled` gives Block B + Phoenix Feather + gear exactly once; old boss checks still pass
- **End to end:** Road Carpet gap → Kiln Maze → Kiln Yard → Kilnoxx walkthrough works; `only=ba` 0 failures
