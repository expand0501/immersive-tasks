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

## 0.1.1 (unreleased): smaller circle, more runs (2026-12-17)

Default circle radius 150 -> 125 m (Expand: "slightly smaller"; MCM range 75-300 unchanged). Run automatically, not tested by
Expand. Profile `Claude Test`, save `claude_test`, `Anomaly QUARK`, live link, suite `imt`. No Lua errors of the mod
(two base errors in `aaa_sound_object_patch` / `footstep_script`).

| Run | Result |
|---|---|
| 20261217-081306 | PASS: `basics` (default 125), `kill`; FAIL: `circle` (zoom clicks), `dialog` (that person had already been asked: test order), `mutant_zone` (test setup) |
| 20261217-082214 | PASS: `dialog` (real clicks), `pda`, `lie`, `late_kill`, `rumour`, `hardcore`, `zone`, `disabled`, `talk`, `saveload`; FAIL: `circle` zoom counts, `mutant_zone` |
| 20261217-083212, -083536, -083751 | `mutant_zone` FAIL / UNCLEAR: test setup |

- **Circle at 125 m, verified:** Cordon and Jupiter at the default zoom, circle / true diameter 1.007, centred. Other zooms
  not measured: clicks on the 3D PDA's zoom buttons didn't zoom (the PDA lowers on left click); computer use has no numpad key.
- **Dialog clicks, verified:** "I'm looking for someone" lists the bounties and asking moves that marker; "The job is done" >
  task > reward paid > bye. The ask line was absent after the kill because that person had already been asked (one question per 24 game hours), not because the target was dead.
- **Mutant locations: still untested.** Every task was "done" within seconds although a mutant squad stood at the place. A
  spawned squad gets a script target (1458) from its section and the task ignores such squads; clearing it and setting
  arrival by hand did not change the verdict; the save has no mutant squad holding a Cordon location. The verdict comes from
  the game's own status function (wrapped), so this is a test-setup limit (inference), not a mod bug shown.

Untested: a real map change, removing the mod, mutant locations, circle at other zooms for 125 m, profile `G.A.M.M.A`.

## 1.3.0 (unreleased): goodwill rules, first run of the 1.2.0 scenarios (2026-12-22)

Run automatically, not tested by Expand. Profile `Claude Test` (with `998- No Good Deed Goes Punished Remake` enabled),
save `claude_test`, `Anomaly QUARK`, live link, suite `imt`.

| Run | Result |
|---|---|
| 20261222-195950 | stalled (test bug: no AI node for the target; runner fixed) |
| 20261222-202051 | PASS: `basics`, `kill`, `pda`, `late_kill`, `rumour`, `new_giver`, `disabled`, `lie`, `saveload`; FAIL: `advance`, `blameless` |
| 20261222-202936 | PASS: `advance` (Yellow Stash Chance roll set to 0); `blameless`: 4 checks PASS, `on_log` FAIL (test bug: line written before the runner's mark; fixed, not rerun) |

- `advance` FAIL: no pay and nothing held back. Inference: Yellow Stash Chance turned the pay into a yellow stash; then the
  advance stays with the player.
- `blameless`, verified: switch off, the failed task cost `stalker` goodwill; on, none lost and the log shows
  `cancelled without penalty: task_giver_alive(...) is false`.
  Unknown: why the game judged the spawned giver dead; removing the target (the intended cause) did not remove it.
- Not run: `rewards`, `hardcore`, `zone`, `zone_pda`, `mutant_zone`, `dead_time`, `talk`, `dialog`, `circle`.
