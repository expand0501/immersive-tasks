# Immersive Tasks: code review 7 (2026-12-19)

Mod `immersive-tasks`, `src` at 0.1.1 (unreleased), commit `6a5ef2c` plus the uncommitted fixes of reviews 4 to 6. Full read of the
6 scripts, dialogs XML, ltx, English strings and both readmes; the task functions and squad script that win in MO2 profile
`Claude Test` (active); task configs of vanilla, `gamma-main` and `gamma-dev2`. Static checks: `mod-check.ps1` 0 errors, 0
warnings; `lua-test.ps1` 8 of 8 pass. No in-game run. Nothing was changed in the mod.

**Follow-up 2026-12-19:** finding 1 accepted as it is (Expand); finding 2 fixed in `src` 0.1.1; finding 4 fixed in `src` 0.1.1 and
PDA Expanded 2.6.3; finding 5 fixed in `src` 0.1.1; finding 3 open. Offline tests only, nothing run in game.

No crash, save-corruption or stuck-task defect found. Two new low findings, both about what the original task code does around
our wrappers; three points carried over.

## New findings

### 1. The game's own message gives away where the enemies of a location task are (low-medium; verified by code reading, not seen in game)

**Status: accepted, stays (Expand, 2026-12-19).**

- **Trigger:** a person describes a "clear the location" job to the player.
- **Path:** the task's `on_job_descr` runs `xr_effects.setup_assault_task` (winner: 463- Tasks QoL Pack,
  `tasks_assault.script:529`). One frame later `postpone_for_next_frame` (`:155`) sends a message with the enemy type and
  `dynamic_news_helper.GetPointDescription` of a squad member: the map plus the nearest landmark ("near ...").
- **Consequence:** the player reads the landmark next to the enemies, while the mod draws a circle of 125 m (Immersive) or 300 m
  (Hardcore) whose centre is deliberately off. The search is mostly answered before it starts.
- **Not affected:** bounties. Their message names only the target, faction and map, which the mod tells as well.
- **Fix (needs Expand's decision):** wrap `setup_assault_task`, drop that queued message for covered tasks and send one with the
  enemy type and the map only. Or keep it as the client's briefing and say so in the notes.
- **Check:** ask for such a job and read the message. PDA Expanded's taskboard shows its own details; check it too.

### 2. A false report about a location leaves the enemy squad forced online (low, verified by code reading)

**Status: fixed (0.1.1, `free_squad`).** Done in the task callback instead of `report`, so a cancelled or failed task frees the squad
too. No test for other tasks at the same squad: they force it again at their next check (3 s).

[imt_core.script:505](../../src/gamedata/scripts/imt_core.script:505) (`report`)

- **Trigger:** the player reports a location that is still held, after the game has seen the squad there.
- **Path:** while such a task runs, the original status function sets `squad.force_online = true` (`tasks_assault.script:145`) and
  nothing ever clears it. `sim_squad_scripted:check_online_status` (`:1039`) turns it into `forced_online_status`, and
  `can_switch_offline` then returns false.
- **Consequence:** the squad can't go offline at a distance until the next load (the flag isn't in the squad's save data). A small,
  avoidable load, more with several such reports in one session. In the original game the task normally ends with the squad's
  death, so this happens only after a cancel or failure; here an early report is a normal move.
- **Fix:** in `report`, for a location that isn't `rec.done`: read `squad_id` from `load_var(db.actor, rec.id)` before the task ends
  and set that squad's `force_online` to nil, unless another active location task uses the same squad.
- **Check:** report a held location, walk out of online range, look at `squad.online`.

## Carried over

### 3. Fixes of reviews 2 and 4 to 6 have no recorded in-game run (main risk before a build)

`docs/history.md` ends with 2026-12-17, and `reports\` holds no later `imt` run. Never run: `new_giver`, `dead_time`, `zone_pda`.
The location PDA was rewritten twice without a run.

### 4. PDA Expanded's task list doesn't show the search information (medium-low, verified; review 6, finding 1)

**Status: fixed (0.1.1 `imt_core.task_info`, PDA Expanded 2.6.3).** Not seen in game.

Still open: `ui_pda_map_tasks.script:921` shows `current_descr`, our text is only in the engine task. Needs a change in both mods.

### 5. "I'll have someone look into it" is also said for locations (nit; review 6, finding 3)

**Status: fixed (0.1.1).** Locations get `st_imt_accept_zone_2` instead (Expand, 2026-12-19).

Still open: `st_imt_accept_2` announces a check that locations never get.

## Earlier fixes, checked in the code

- Review 6, finding 2 (one PDA per location): fixed, `pda_alive` compares the section.
- Review 5, finding 1 (PDA at a place that already counts as clear): fixed.
- Russian readme: matches the English one (not read in reviews 5 and 6).

## Checked, no problem found

- **Failure conditions of covered tasks:** they run before our status function, so one that reacts to the target's death would reveal
  it. None does in `gamma-main` and `gamma-dev2`: they test the giver, daylight (two night hunts), the helper squad of one raid
  task, or whether the location is available.
- **Target PDA on the body:** `death_manager` goes through a body's items again after each load and when it is searched. It doesn't
  remove our item, except on people whose config says `dont_keep_items`, who lose everything.
- **Rewards:** GAMMA's task rewards pay through `dialogs.relocate_money`, which the bonus counts.
- **Task callback:** PDA Expanded's two wrappers call the one before them; records are still dropped.
- **Engine functions:** `character_name_str`, `map_get_object_spot_static` and `map_change_spot_hint` exist in the baseline engine.
- **Report, save and load between report and payout, mod off and on:** no double pay and no lost record found.
- **Strings:** 84 ids in both languages, same placeholders, cp1251 and CRLF.
- **Cost:** 2 s tick, at most 25 squads per frame during a scan.

## Recommended order

1. Finding 2, and Expand's decision on findings 1 and 5.
2. Run suite `imt` in game (needs Expand's OK), then build.
3. Finding 4 together with PDA Expanded.

## Not covered

In-game behavior, the circle's look, a real map change, removal from a save, mutant locations, Contract on Your Head's own code,
wording of the Russian in-game strings.
