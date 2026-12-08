# AI Usage Disclosure

## AI-Generated Art: PixelLab

Some of the pixel art in SkrapTopia was made with **PixelLab** (pixellab.ai), an AI pixel-art generator. I used it through its MCP connection, which lets an AI coding assistant send it requests. For each piece I wrote or approved the description, looked at the results, and picked, rejected or retouched them before anything went into the game.

### Boss battle animations (2026-11-21)

The bosses' battle animations were made with PixelLab's animation tool. I gave it a still picture of the boss and a description of the move, and it drew 9 frames (256x160). The frames were then cut, trimmed and looped for Godot (`assets/characters/bosses/`). The 8-frame overworld idle loops come from the same frames.

| Boss | Starting picture | PixelLab animations |
|---|---|---|
| **Iron Jaws** (wind-up fish) | Converted to pixel art with PixelLab's "image to pixel art" (200x160) | Idle bob, hover, lunge attack, wind-up-key special, enraged shaking |
| **Kilnoxx** | Pixel-art boss picture | Breathing idle, head-rear attack, rage roar with open jaw, smash (rises on back legs) |
| **Captain CrackJack** | Pixel-art boss picture | Breathing idle, turn left, arm-cannon attack, blaster-rifle crouch, angry rocket-jet rage |

- **Captain CrackJack's overworld look:** a separate PixelLab front-facing picture (2026-11-30) was tried and rejected for noisy pixels. He uses the front-facing idle frames instead.
- **Zephyrion is not PixelLab art.** He is a photographed clay model. A PixelLab pixel-art conversion was tried (2026-12-01) and rejected. His overworld look is the clay photos shrunk down with a dark pixel outline.

### Boss areas and puzzles (2026-11-30 to 2026-12-02)

| Where | PixelLab pieces in the game |
|---|---|
| Boss-area entrances | Kiln brick archway, fishbowl dock gate, toy parade arch (`assets/items/entrances/`) |
| Kiln Heart (Kilnoxx) | Glowing coal fire pit (`assets/items/kiln/kiln_fire_pit.png`) |
| Kiln Maze | Clay urn, floor plate, reset basin, iron grate, brick wall tile (`assets/items/kiln/maze_*`) |
| Sunken Cove (Iron Jaws) | Rusty tin-can island, toy boat (`assets/items/creek/`) |
| Oil Pit (Iron Jaws) | Tackle box, lure, plank, sinker, tin can, valve (`assets/items/oil_pit/`). The bobber and cap were drawn by hand. |
| Parade Depot (Captain CrackJack) | Parade stage, red/white/blue floats (`assets/items/parade/`) |
| Zephyrion's lair | Clay cave floor tileset (`assets/tiles/custom/lair_cave.png`), Letter Lock clay door (generated gray, then tinted to clay; `assets/items/lair/clay_door.png`) |

### What was not made with AI

- The characters' designs and concept art, Zephyrion's clay model, and the party portraits (Asmara, Demari, Casimir) are the team's own work.
- Licensed art packs (Mana Seed, Ninja Adventure, Brackeys platformer assets) and fonts are listed with their authors and licenses in the in-game credits.
