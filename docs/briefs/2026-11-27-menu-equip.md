# Brief: E3 New menu + Equip screen (2026-11-27)

Goal: one classic JRPG menu where the player sees the whole party at a glance and can change gear in 2 presses.

## Reference breakdown (ideas only, in our words)
- **Classic 16-bit party menus:** party rows on the left (face, name, level, HP/MP), a narrow command column on the right, a small strip at the bottom with money and time. Picking a command that needs a hero moves the cursor onto the party rows.
- **Classic equip screens:** the hero's slots on one side, the gear that fits the chosen slot on the other; while the cursor rests on a piece, the stat line shows the new number with an up or down arrow, before anything is confirmed. Left/right switches hero without leaving the screen.
- **Modern pixel-art menus:** same layout, but empty slots still show a faint slot icon so the screen never looks broken; set pieces show "2/3" progress.

## Decisions
- Take: party left / commands right / bottom bar; equip compare with ▲/▼ before confirming; left/right switches hero; set progress "Cardboard 2/3 (+5 HP)"; faint slot icons for empty slots.
- Change: our own wood-frame theme (`ui/themes/jrpg_theme.tres`) and Kyrise / Hedgy / Ninja Adventure icons.
- Drop: big character art, menu animations beyond a quick fade.

## Mockup: main menu (640×360)
```
+------------------------------------------------+-----------------+
| [face] Demari   Lv 4    HP  40/40  ======      | > Items         |
|                         MP  10/10  ===         |   Skills        |
| [face] Casimir  Lv 4    HP  50/50  ======      |   Equip         |
|                         MP   8/8   ==          |   Status        |
| [face] Asmara   Lv 4    HP  34/34  =====       |   Notebook      |
|                         MP  16/16  ====        |   Quests        |
|                                                |   Settings      |
|                                                |   Restart       |
|                                                |   Close         |
+------------------------------------------------+-----------------+
| Block Town                 Time 0:42             Buttons 120      |
+-------------------------------------------------------------------+
```
Sub-pages (Items, Skills, Status, Notebook, Quests, Settings, Restart) open in the left area; the command column stays visible and greyed. Esc/B goes back one step; from the main list it closes the menu.

## Mockup: Equip screen (replaces the left area and the command column)
```
+-------------------------------------------------------------------+
|  <  Demari  >     ATK 17 ▲20   DEF 9   SPD 6   HP 40   MP 10      |
+--------------------------------+----------------------------------+
| [ic] Weapon  Plain Steel       | [ic] Fine Steel            x1    |
| [ic] Head    -                 | [ic] Rose Blade            x1    |
| [ic] Body    Cardboard Armor   |      Remove                      |
| [ic] Feet    -                 |                                  |
| [ic] Acc 1   -                 |                                  |
| [ic] Acc 2   -                 |                                  |
+--------------------------------+----------------------------------+
| +6 ATK.                         Set: Cardboard 2/3 (+5 HP)        |
+-------------------------------------------------------------------+
```

## States
- Empty slot: faint slot icon + "-".
- Nothing fits the slot: right list shows "Nothing to equip" (disabled) and "Back".
- Compare: while a piece is focused, changed stats show "old ▲new" (green) or "old ▼new" (red); unchanged stats stay plain.
- Set progress: shown when the hero wears 1-2 pieces of a set; "complete" in gold with all 3.
- First open: cursor on Items; Equip opens on Demari's Weapon slot. Returning: the menu remembers the last command.
- Keyboard and pad: arrows/stick move, E/A confirm, Esc/B back, Q/E or LB/RB (and left/right on the slot list) switch hero.
- Settings page: "Boss music" and "Party in battle" toggles, both work exactly as before.
- Items page: same use-on-a-hero flow as today, now with item icons.

## Touches
- `ui/menus/pause_menu.gd` (rewritten), `ui/hud.tscn` (PauseMenu children only, if needed).
- `systems/game_state.gd`: `play_time` (counted while not paused in a menu or battle, saved), `place_name()`.
- `../skraptopia_dev_tools/playtest.gd`: old menu checks updated (index numbers move), new checks.

## Out of scope
A Retro-Inventory grid for Items (list with icons for now), sorting, buying (E4), equipping inside battle.

## Done when
1. No new errors or warnings.
2. Playtest: menu opens; every command opens its page and Back returns; Equip opens in 2 inputs; equipping from the screen changes stats and shows ▲/▼ before confirm; Remove works; set progress text; switching hero; Settings toggles still work; Restart still works; Notebook and Items still work.
3. Screenshots of every page (main, Items, Skills, Equip with compare, Status, Notebook, Quests, Settings).
4. The user opens the menu, equips gear (a test bag is given in debug runs with F4) and says OK. This also covers E2.4.
