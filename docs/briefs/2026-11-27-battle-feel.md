# Brief: E1 Battle feel (2026-11-27)

Goal: at any moment in a fight, the player can tell **whose turn it is**, **who is about to be hit**, and **why an enemy moved twice**.

## Reference breakdown (ideas only, in our words)
- **Classic side-view turn battles:** the acting hero steps forward and gets a small marker over the head; the window of the acting hero is highlighted; enemies flash white just before they act.
- **Turn-strip battles (portraits in a queue):** the queue shows who goes next; a fast unit simply appears twice in the queue, so double moves are never a surprise.
- **Modern pixel-art battles:** a short banner names the move before it lands ("Slime attacks!"); a target marker sits on the victim for a beat, then the hit.

## Decisions
- Take: marker over the acting hero, enemy flash + step, a move banner before the hit, a target marker, double turns shown in the strip.
- Change: our markers are plain triangles in our own colors (gold = your hero, red = enemy's target), same style as the existing target arrow.
- Drop: camera moves and zooms (too much work for the deadline).
- Speed rule: an enemy faster than the slowest living hero gets a 2nd move in a round with **35%** chance (`BONUS_MOVE_CHANCE`, settled 2026-11-27). A raging boss always moves twice; the special keeps its every-other-round pace (round = special + attack, next round = attack + attack; settled 2026-11-27, option A).

## Mockup (640×360, side view)
```
+--------------------------------------------------------------+
| [turn strip: Demari Casimir Asmara Slime Slime(+) Bat ...]   |  (+) = bonus move
|                                                              |
|          v  <- gold arrow, bobs 3 px                         |
|   Asmara Casimir Demari        >>> Slime  (flash, steps 12px)|
|                     v  <- red arrow on the target, 0.35 s    |
|                                                              |
|  [What will Demari do?]   <- message line                     |
| [card Demari: GLOW] [card Casimir] [card Asmara] [commands]  |
+--------------------------------------------------------------+
```

## States
- Hero's turn: gold arrow over that hero's sprite, card glow (already there), the message line keeps the existing "What will Demari do?", which already names whose turn it is.
- Targeting an enemy: the existing yellow arrow on the enemy; the gold hero arrow stays.
- Enemy acts: gold arrow hidden → enemy flashes white and steps toward the party → message "<Enemy> attacks!" → red arrow over each target for 0.35 s → hit.
- Bonus move: message "<Enemy> moves again!" before the 2nd action; the turn strip shows the enemy twice.
- Knocked-out hero: never gets the gold or red arrow.
- Front view (Party in battle: Off): same arrows, enemy steps down instead of left.

## Touches
- `Scenes/battle/battle.gd` only (arrows, enemy wind-up, bonus moves, turn keys).
- `../skraptopia_dev_tools/playtest.gd` (new checks).

## Out of scope
New art, camera moves, hero speed giving heroes extra turns, sounds beyond the existing `attack` cue.

## Done when
1. No new errors or warnings on import or a game run.
2. Playtest: a fast foe moves twice in some rounds and once in others (fixed seed); a slow foe never moves twice; a raging boss moves twice every round with the special every other round; the turn strip lists the bonus move; all old checks pass.
3. Screenshots: gold arrow on a hero, red arrow on a target.
4. The user fights a few battles and says OK.
