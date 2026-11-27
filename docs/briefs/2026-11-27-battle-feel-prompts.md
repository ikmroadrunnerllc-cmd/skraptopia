# Prompts: E1 Battle feel

Shared: only `Scenes/battle/battle.gd` changes in the game. No comments in new game code, no Variant `:=`. Read the brief first. Order: logic → UI → juice.

1. **Bonus moves (logic).** Add `BONUS_MOVE_CHANCE := 0.35`. At the start of each enemy phase, roll once per living foe: a foe gets 2 moves if it is raging, or if its speed is above the slowest living hero's speed and the roll hits. Store the moves per foe for this round. `_enemy_turn` runs each foe's moves back to back, with "<Enemy> moves again!" before the 2nd. Raging keeps `rage_turns` per action, so the special lands every other round. Check: playtest with a fixed rng seed.
2. **Turn strip (logic).** `_turn_keys` lists a foe twice when it has 2 moves this round; future rounds show one entry (the roll is not known yet), except raging bosses always show 2. Check: playtest reads the keys.
3. **Gold arrow (UI).** A second Polygon2D like `_arrow`, gold, bobbing over the acting hero's sprite during PLAYER_TURN and TARGETING; hidden otherwise. Check: screenshot.
4. **Enemy wind-up + red arrow (juice).** Before each foe action: white flash, step 12 px toward the party and back, message "<Enemy> attacks!" (or the move name), red arrow over each target for 0.35 s, then the hit. Check: screenshot + playtest still passes (time budget).

Built / verified:
- 1: `_roll_bonus`, `_move_count`, `_enemy_turn` in battle.gd; raging special every 4th action (`RAGE_SPECIAL_EVERY`). Playtest E1 + Rage checks (425/425).
- 2: `_turn_keys` uses `_move_count` / `_moves_left`. Playtest "the turn strip shows the bonus move".
- 3: `_hero_arrow` placed by `_above` (top of the visible sprite). Screens `e1_hero_arrow_front/side.png`.
- 4: `_windup` + `_mark_targets`. Screens `e1_target_arrow_front/side.png` (`../skraptopia_dev_tools/shots_e1.gd`).
