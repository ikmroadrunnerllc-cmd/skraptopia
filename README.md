# SkrapTopia

A top-down 2D JRPG made in Godot 4.7.2. Demari and Casimir chase a stolen SkrapBook
through the Toy Box Kingdom: four bosses, a clay-cave lair, doodle-casting battles
and a Boss Rush after the ending.

## Play it (no install)

1. Open the [Releases page](https://github.com/ikmroadrunnerllc-cmd/skraptopia/releases/latest).
2. Windows: download `SkrapTopia-v2.1-Windows.zip`, unzip it, and run `SkrapTopia.exe`.
   Linux: download `SkrapTopia-v2.1-Linux.tar.gz`, extract it, and run `SkrapTopia.x86_64`.

If Windows shows "Windows protected your PC", click **More info**, then **Run anyway**.

## Open the project in Godot

1. Install [Godot 4.7.2](https://godotengine.org/download) (the standard version, not .NET).
2. Download this repo: the green **Code** button, then **Download ZIP**, and unzip it.
   With git, clone it into a short folder such as `C:\Games\skraptopia`.
3. In Godot, click **Import**, pick `project.godot`, and wait for the first import to finish.
4. Press **F5** to play.

If `git clone` on Windows fails with "Filename too long", run
`git config --global core.longpaths true` once and clone again.

## Controls

| Action | Keyboard | Controller |
|---|---|---|
| Move | WASD or arrow keys | Left stick / D-pad |
| Talk / confirm | E, Space or Enter | A |
| Back | Esc | B |
| Menu | Esc or Tab | Start |

Keys can be changed in **Menu > Settings > Controls**.

## Test keys (only when run from Godot)

Press these while walking around to jump into a fight. Each one refills HP and MP first.

| Key | Fight |
|---|---|
| F1 | Giant Pipe Spider |
| F2 | Giant Magma Sludge |
| F3 | Giant Mecha Orc Knight |
| F4 | Zephyrion, the Dirt Clay Mercenary |
| F6 | A random group of 1-3 clay monsters |
| F7 | Mecha Orc Knight (regular monster) |

F1-F4 raise the party to about level 8 first. Only Zephyrion has a rage form; the three area bosses are easier fights.

## Credits and licenses

See the credits at the end of the game. The license files for every art, sound and
font pack are in `assets/licenses/`.
