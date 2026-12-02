# Doodle chains + named combos: design page (2026-12-02)

Status: **built 2026-12-02 (user OK'd).** Rules come from the story bible (settled 2026-11-25); this page only fills in the details.

## How it plays
1. Demari picks Skills -> (target) -> the notebook page opens, like today.
2. The first drawing starts a **5-second ink bar** at the top of the page.
3. Each good drawing (70%+ match, enough MP left for it) is added to the chain: the guide row shows "Link 1", "Link 2"...
   Up to **3 links**.
4. The chain is cast when: 3 links are drawn, the ink bar runs out, a drawing fizzles (after the first), or the player presses
   **Esc / right-click / the controller's back button** ("Cast!").
   The very first drawing can still be retried on a fizzle, like today. Esc on an empty page still goes back.
5. The page closes and the links go off one after another. Link 2 gets **+15%** power, link 3 **+30%**. Each link pays its own MP.

## Named combos (two links in a row)
A big banner with the combo name (like the boss rage text, ink-blue), then the bonus:
| Combo | Draw | Bonus |
|---|---|---|
| **Ink Storm** | Ink Splash -> Scribble Strike | if the enemy is poisoned, Scribble Strike also lowers its Defense |
| **Clean Slate** | Scribble Strike -> Eraser Blast | Eraser Blast +25% |
| **Rude Awakening** | Lullaby Doodle -> Eraser Blast | double damage to sleeping enemies (they wake up) |
| **Bandage Party** | Patch Up -> Group Patch | Group Patch heals +25% (party poison doesn't exist yet) |

## Change
- `ui/battle/doodle_page.gd`: ink bar on (5 s), "Cast!" on Esc after a link, a small link counter.
- `Scenes/battle/battle.gd` `_open_doodle`: collect links, then cast them in order with the bonuses and combo banners.
- Playtest: new checks for links, +15%/+30%, timer/fizzle ending a chain, each combo. Old doodle checks keep passing.

New text: the 4 combo names (from the bible), "Link 2!", "Cast!" hint. No new art.

## Built
- `ui/battle/doodle_page.gd`: `INK_SECONDS` 5, `start_timer()` (the bar starts with the first accepted link, so a first-try
  fizzle can still be retried), `links` counter + "Link N   Esc / right-click: Cast!" on the page, cancel/right-click casts.
- `Scenes/battle/battle.gd`: `CHAIN_MAX`, `LINK_BONUS`, `COMBOS`, `COMBO_BOOST`; `_open_doodle` collects links, then casts
  them in order; a chain-ending fizzle / no-MP note shows for a moment first. `_combo` is read by `_use_skill`
  (Clean Slate / Bandage Party +25%, Rude Awakening x2 on sleepers, Ink Storm lowers a poisoned target's Defense).
  Combo banner reuses the boss rage banner (default font, blue).
- Also from the bible: the ink turns gold in the Zephyrion fight (`golden`, was never switched on).
- Playtest: new `only=doodle` mode; `chain_checks` CH0-CH10; `draw_cast` casts right after one drawing. 28/0.
- Shots `../skraptopia_dev_tools/screenshots/chain_link1.png`, `chain_combo.png`.
