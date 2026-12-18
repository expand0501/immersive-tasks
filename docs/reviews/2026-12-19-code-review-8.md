# Immersive Tasks: code review 8 (2026-12-19)

Mod `immersive-tasks`, `src` at 0.1.1 (unreleased), commit `6a5ef2c` plus the uncommitted fixes of reviews 4 to 7. Full read of
the 6 scripts, dialogs XML, ltx, English strings and English readme; the original task functions that win in MO2 profile
`Claude Test` (active), same winner (463- Tasks QoL Pack) in `G.A.M.M.A`; the two `tasks_assault.script` copies in `gamma-dev2`.
Static checks: `mod-check.ps1` 0 errors, 0 warnings; `lua-test.ps1` 12 of 12 pass. No in-game run. Nothing was changed in the mod.

No crash, save-corruption or stuck-task defect found in normal play. One fix of review 7 is incomplete, one design question for
Hardcore, one nit, and the known test gap.

## Findings

### 1. A squad that leaves the location stays forced online (low-medium; verified by code reading, frequency unknown)

[imt_core.script:449](../../src/gamedata/scripts/imt_core.script:449) (`free_squad`); incomplete fix of review 7, finding 2

- **Trigger:** "clear the location" task; the squad holding the place leaves it alive, for example to help another squad
  (`get_help_target_id` in `sim_squad_scripted:generic_update` changes its target), or another squad takes over as the one tracked.
- **Path:** the original status function clears `var.squad_id` at every check (`tasks_assault.script:315-317`) and sets it again
  only for a squad that still counts as holding the place.
  - No such squad: it sets the final stage, our record becomes "done", and `squad_id` stays nil.
  - Another squad: `squad_id` now names that one.
  - At the end of the task `free_squad` reads only `squad_id`, so it frees nobody, or only the last squad.
- **Consequence:** the squad that left keeps `force_online` and stays loaded at any distance until the next load. The changelog of
  0.1.1 says this is fixed. The original game has the same leak; the cost is extra load, not a broken task.
- **Why the tests pass:** `core_test.lua` covers "no saved squad" only as "doesn't crash".
- **Same in `gamma-dev2`:** both copies clear `squad_id` the same way.
- **Fix:** after each call of the original status function for a location, compare `var.squad_id` with the id remembered in the record.
  If it changed, free the remembered squad at once, then remember the new id. `free_squad` at the end uses the remembered id.
- **Check:** offline test: the original sets squad 7, then nil with stage 1; squad 7 must no longer be forced. Second case: 7, then 8.

### 2. Hardcore: the player's own companions count as a sighting squad (design question; code path verified, not seen in game)

[imt_core.script:588](../../src/gamedata/scripts/imt_core.script:588) (`squad_sees`)

- **Trigger:** Hardcore, active bounty, the player travels with companions.
- **Path:** the scan goes through all of `SIMBOARD.squads`. Companion squads are registered there and nothing excludes them; their
  relation to the player is neutral or friendly.
- **Consequence:** as soon as companions are within 100 m of the target, the marker jumps to its exact position, through walls, and is
  refreshed at every scan (default 30 s). The search ends at 100 m. "Last seen" also stops advancing when the target dies, which hints
  at the death.
- **The decision says** "where a friendly or neutral squad saw the target", which neither includes nor excludes companions.
- **Fix, if not wanted:** skip squads in `axr_companions.companion_squads` (guarded) in `squad_sees`.
- **Check:** Hardcore, one companion, target 80 m away behind a building: the marker must not move.

### 3. A check without a map name would stop the tick with an error (nit, verified; practically unreachable)

[imt_core.script:698](../../src/gamedata/scripts/imt_core.script:698)

`punish` calls `tr(check.level)`. `level` is nil only when no marker could ever be created for the task. `known_text` already
guards this. Fix: `place = check.level and tr(check.level)`.

### 4. Fixes of reviews 2 and 4 to 7 have no recorded in-game run (main risk before a build, carried over)

`docs/history.md` ends with 2026-12-17. `new_giver`, `dead_time` and `zone_pda` have no recorded result; the squad fix
and `task_info` have offline tests only. PDA Expanded's task list was not looked at in game.

## Checked, no problem found

- **Early completion by the game:** `axr_task_manager`'s death callback sets only stage 1, which the wrapper takes back.
- **Report against failure:** a forced "complete" wins over a "fail" found in the same check (`task_manager.script:133-162`).
- **Freeing a squad another task needs:** the dominance and smart control tasks set the flag again at each of their checks.
- **Rest of review 7's fixes:** the location line `st_imt_accept_zone_2` and `task_info` do what they should.
- **Dead target:** position, marker and texts stay as for a target that stands still, apart from finding 2.
- **Records:** task cancelled, failed, completed, save between report and payout, mod off and on.
- **Reused ids:** target, giver, marker and PDA are compared with their section before use.
- **Cost:** 2 s tick; at most 25 squads per frame during a scan.

## Recommended order

1. Finding 1 with two offline tests; finding 3 in the same edit.
2. Expand's decision on finding 2.
3. Suite `imt` in game (needs Expand's OK), then build.

## Not covered

In-game behavior, the circle's look, a real map change, removal from a save, mutant locations, Contract on Your Head's own code,
the Russian texts.
