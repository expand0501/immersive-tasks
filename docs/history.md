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

## 1.4.0 (unreleased): more pay, first run in game (2026-12-22)

Run automatically, not tested by Expand. Profile `Claude Test`, save `claude_test`, `Anomaly QUARK`, live link, suite `imt`, run 20261222-233355:
5 PASS, 0 FAIL, 1 UNCLEAR. No Lua error from this mod in the game log.

- PASS: `basics` (105 checks), `pay_bargain` (2200 on top of 10950), `pay_bargain_fail` (goodwill -70 = 50 x economy factor), `pay_threat`
  (5000 on top of 11800, the limit; goodwill -210, heat +15, reason once), `pay_threat_fail` (72 h without work, also after a load; same roll).
- `pay_report` UNCLEAR: after the report no line was offered, so "the proof bonus counts as pay" is not shown. Inference: test setup, the
  loner giver resented the loner's death, so the goodwill loss would have made him hostile; his attitude was not logged. The runner now uses a
  giver of another faction and logs the attitude; passes in the next run.
- `log-triage.ps1` counts 7 "FATAL blocks": false alarm, the line is "[FE Promin Fix] Installed Fatal Error device registration fix".
- Forced results (chance 100 / 0 %): the chance formulas have offline tests only.
- Run 20261222-234327: `pay_report` PASS (2700 on top of 13437, the 2687 proof bonus included; giver's attitude 600). `pay_dialog` FAIL, test
  input: Expand clicked the bargain line, the scenario waits for the threat. The bargain was rolled at its normal chance (0.17) and failed.
- Run 20261222-234755: `pay_dialog` PASS with Expand's clicks: threat worked, 5000 on top of 11000 (the limit), heat +15.
- Verified by eye (`reports\immersive-tasks-shots\20261222-234327-pay-lines.jpg`): both lines stand in the game's own dialog after the giver's
  answer and the pay, in Russian, with the odds words.
- After these runs (Expand's request): the extra is paid with the giver's answer line, because its money message stood above the answer. Offline test
  added. Run 20261222-235427: `pay_bargain`, `pay_threat`, `pay_dialog` (Expand's clicks) PASS; the money message stands below the answer
  (by eye, `reports\immersive-tasks-shots\20261222-235427-money-below-answer.jpg`). `pay_report` not rerun: same change in the report dialog.
- Not run: `more_pay` of suite `pdaxct` (needs PDA Expanded 2.11.0), profile `G.A.M.M.A`.

## 1.5.0 (unreleased): second chance in game (2026-12-23)

Run automatically, not tested by Expand. Profile `Claude Test`, save `claude_test`, `Anomaly QUARK`, live link, suite `imt`.
Run 20261223-155201: `second` and `second_alive` PASS (10 checks each), no mod error lines. The other 1.5.0 scenarios
(`preset`, `ask`, `loc_list`, `loc_lie`) have not been run. A PDA Expanded file changed during the run (another mod; no effect seen).

Run 20261223-155751: `preset` (33 checks), `ask` (9), `loc_lie` (5) PASS. `loc_list` FAIL (`still_not_done`, `by_list`):
the job was marked done by the squad list 1 s after the second squad spawned, before any member was killed. Cause unknown:
inference, the spawned squad took another target and left the location's list (test setup), but not logged. PDA screen
shader files (PDA Expanded, another mod) changed during the run.

Runs 20261223-160235 and -160424, `loc_list` alone with squad logging: FAIL both (`listed`; then `still_not_done`, `by_list`).
Seen in -160424: within 1 s of spawning, the held squad was assigned to another location (1473 instead of 1455) and had left
1455's list while still 1 m from it and online; the mod marked the job done. The test does not hold its squad (test bug), and
the mod counts a new target as "left" even before the squad has moved.

Fix (2026-12-23): a listed squad is gone only when dead, or off the list and more than 150 m away (`LEAVE_DIST`); offline test
failed before, passes now. Runs 20261223-161829 and -162106, `loc_list,loc_lie,mutant_zone`: `loc_lie` PASS both times;
`loc_list` FAIL (`listed`) both times, so the fix is not proven in game; `mutant_zone` FAIL once on `not_done_2`, once on
`not_done` (the game's own check said "done"; location check off there, so not the fix; cause unknown).
The spawned squad still got another target within 1 s. Ruled out: `idle_time` (set to 1e9, no change) and the zombie
"seek" option (already off). Next: log who assigns the squad (`assign_squad_to_smart`, traceback).
Run 20261223-164707 (`loc_list`, reassignment logged): FAIL. Cause found: both spawned squads got a script target (1463, 1467)
about 1 s and 4 s after spawning (`sim_squad_scripted:specific_update`), although the test had cleared `scripted_target`,
`random_targets` and `action_condlist`. Test bug; where the target comes from is not known. The test now replaces
`get_script_target` on the held squad; not run yet.
Runs 20261223-165109 and -165323, `loc_list,loc_lie,mutant_zone`, test squads ignoring script targets: the squad now stays.
-165109: `loc_list` passed `still_not_done`, then a test logging bug crashed the game (fixed). -165323: `loc_lie` PASS;
`loc_list` FAIL because the task was cancelled mid-test, the spawned giver no longer alive (inference: the dogs killed them);
`mutant_zone` FAIL `not_done`, `not_done_2` (its existing squad is not held by the test; the game's check said "done").
Run 20261223-165651 (giver invulnerable, mutant squad held): `loc_list` PASS (7 checks: done once the listed squad is removed,
a newcomer doesn't count). `mutant_zone` FAIL `not_done`, `not_done_2`: the game's own check said "done" 3 s after the task
was given although the test set the squad to hold the place; cause unknown (location check off in that scenario).
The 150 m "off the list but near" case is covered by the offline test only.

### `mutant_zone` (2026-12-23, profile `Claude Test`, save `claude_test`, Quark, live link)

- Cause (verified, run 20261223-173523): "done" came from the game's own `evaluate_squads_smarts`. The test squad's first
  update moved it off its location (target nil, action 0), so the check found nobody there. Not the mod's code.
- The failing runs all had the squad at location 1462, which rejected it (`target_precondition` false); passing runs had 1473.
  Why 1462 rejects it: day-only mutants at an unsuitable time (inference, game hour not logged).
- Test fix: spawn the squad only at a lair. Run 20261223-175633: 8 of 8 PASS. Before: 20261223-173523 1 of 6,
  -174006 1 of 8, -174535 1 of 8, -175123 1 of 8.

### Contacts bargaining (2026-12-23, 1.5.0 live link, PDA Expanded 2.12.0 installed, `Claude Test`, `claude_test`, Quark)

- `pdaxct` `more_pay`, run 20261223-191313: PASS 12 checks. Bargain +250 and threat +650 on 1250 pay.
- Run 20261223-191018 FAIL was the test: its forced-success overrides no longer reach the mod's fixed min / max (1.5.0),
  and it spawned an unused stalker with no place to stand.

### Saved targets (2026-12-24, 2.1.0 live link, `Claude Test`, `claude_test`, Quark)

- Run 20261224-111221: `basics` PASS 126 checks, `saved` PASS 33 checks, no `[IMT] !` line.
- Seen: normal greeting before the deal, 3550 + 7100 paid, the remark once and then the normal greeting, the same after a save and load in one session
  (the dialog built before the load), half the bribe the next time, trusting client, advance 1250 without a fee.
- Not in game: asking (75 %), a threat, a later deal that comes out, a wounded target, profile `G.A.M.M.A`.
