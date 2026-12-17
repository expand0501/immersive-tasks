# Immersive Tasks: history

## 0.1.0, first in-game runs (2026-12-17)

Run automatically, not tested by Expand. Profile `Claude Test`, save `claude_test`, `Anomaly QUARK`, live link, suite `imt`.
Final state: all 12 scenarios PASS, no Lua errors of the mod.

| Run | Result |
|---|---|
| 20261217-065527 | `basics` PASS; `circle` stopped by a runner error (`GetAbsoluteRect` needs a `Frect`) |
| 20261217-070040 | `circle` FAIL: no zoom change, centre check invalid off screen (test bugs); sizes right |
| 20261217-071004 | PASS: `circle` (zoomed by hand through computer use), `kill`, `late_kill`, `rumour`, `zone`, `disabled`; FAIL: `pda` (mod bug), `lie`, `saveload` (test bugs) |
| 20261217-071823 | `pda` FAIL (same bug); game closed by the runner's `kill_entity` call (test bug) |
| 20261217-072156 | player killed by friends of the victim, run stopped (test bug: the runner now blocks hits) |
| 20261217-073219 | PASS: `pda`, `lie`, `saveload`; `kill`, `hardcore` FAIL (test bugs: waited too short, target never released) |
| 20261217-073751 | PASS: `hardcore`, `kill`, `talk`, `basics`, `rumour`, `zone` |

- **Circle, verified:** Cordon at 4 zoom levels and Jupiter (about half the scale) at 6: circle / true diameter 1.021 and
  1.027 at each of them (the 4 % ladder), concentric; seen on screenshots.
- **Mod bug fixed, verified:** the proof bonus was always 0. The engine changes the money later, and Yellow Stash Chance holds
  the pay back until the task callback is over. The pay is now counted in `dialogs.relocate_money` until the next frame.
- Debug lines showed `%.4f` as text: the game's `printf` only knows `%s`. Fixed.
- Four real tasks in the save (three bounties, one location) were taken over without errors.
- Contract on Your Head: heat +40 / +120 called, reason written once to its save table. Its PDA page was not looked at.

Untested: a real map change, removing the mod, mutant locations, real clicks in the dialogs, profile `G.A.M.M.A`.
