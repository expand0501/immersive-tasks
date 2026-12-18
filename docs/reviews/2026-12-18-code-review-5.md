# Immersive Tasks: code review 5 (2026-12-18)

Mod `immersive-tasks`, `src` at 0.1.1 (unreleased), commit `6a5ef2c` plus the uncommitted fixes of
[review 4](2026-12-18-code-review-4.md). Full read of the 6 scripts, dialogs XML, ltx, English strings and English readme.
MO2 profile: `Claude Test` (active); `G.A.M.M.A` not checked again. Static checks: `mod-check.ps1` 0 errors, 0 warnings;
`lua-test.ps1` 8 of 8 pass. No in-game run. Nothing was changed.

**Update, same day:** finding 2 is gone: Expand dropped the map visit check completely (`src` 0.1.1, not run in game). Findings 1
and 4 are fixed in `src` 0.1.1 (not run in game); `zone_pda` no longer resets "done". Finding 3 is open. Line links show the state before that change.

No crash or save-corruption defect found. Two behavior bugs, one test gap, one text leftover.

## Findings

### 1. A location that is already "done" gives no target PDA (medium-low; verified by code reading, frequency unknown)

[imt_core.script:789](../../src/gamedata/scripts/imt_core.script:789)

- **Trigger:** the game counts the place as clear while the player still finds enemies there. Ways: the defenders died or left
  and another enemy squad came; or the squad there has a script target, which the game's test ignores unless the task allows
  scripted squads (QoL Pack 463 `tasks_assault.script:132`).
- **Path:** the status function sets `rec.done` for good. `squad_on_npc_death` then skips the record because of `rec.done`.
- **Consequence:** the player kills the squad leader at the place and finds no PDA, against the readme and the decision of
  2026-12-18 ("the first squad leader that dies there"). No proof, no +25 %. The missing PDA also tells the player that the place
  already counted as clear.
- **Evidence:** the test scenario `zone_pda` has to set `rec().done = nil` by hand before each kill, because its spawned squad
  makes the place "done" at once (its own comment says so).
- **Fix:** remove `rec.done` from the condition in line 789. `put_leader_pda` doesn't depend on it; the "one PDA" check stays.
- **Check:** remove both `rec().done = nil` lines from `zone_pda`; the leader must still carry the PDA.

### 2. Hardcore: an honest kill on an unmarked map is refused without the PDA (low; verified by code reading)

[imt_core.script:171](../../src/gamedata/scripts/imt_core.script:171), [:494](../../src/gamedata/scripts/imt_core.script:494)

- **Trigger:** Hardcore; the target moves to another map without a sighting; the player meets and kills it there, and reports
  without its PDA (body gone, or looted by an NPC).
- **Path:** `rec.levels` is filled only when the marker moves, and it doesn't move for a dead target. `been_there` then knows only
  the old map.
- **Consequence:** "You haven't even been there", until the player visits the old map or an asked person moves the marker.
  Immersive isn't affected: its circle follows the target to the new map.
- **Fix:** in `npc_on_death_callback`, when the player's side killed the target, also set `rec.levels[level.name()] = true`.
  It reveals nothing: the player made the kill.
- **Check:** Hardcore, marker on another map, kill the target here, timer over, report without the PDA: must be "ok".

### 3. The fixes of reviews 2 and 4 still have no recorded in-game run (test gap)

`docs/history.md` ends with the runs of 2026-12-17. `new_giver`, `dead_time` and `zone_pda` exist but no result is recorded.
`zone_pda` also hides finding 1.

### 4. Texts that still say every report is checked (nit, verified)

- [README_EN.txt:5](../../src/README_EN.txt:5): "The client pays at once and checks later." True for bounties only.
- MCM hint `ui_mcm_imt_check_max_desc`: "The client checks a report ..." should say "a bounty report".
- `st_imt_accept_2` ("I'll have someone look into it") is also used for locations; fine as flavour.

The readme intro and the MCM hint have the same wording in Russian.

## Design question (not a bug)

Immersive has no pause between "New information" messages: each time a walking target leaves its circle, the player gets a new
circle and a message. Hardcore limits this to one per game hour or 100 m. With a 75 m circle the target can leave after about
30 m. How often this happens in play is unknown; look for it while playing before changing anything.

## Checked, no problem found

- **Review 4's fixes:** `squad_on_npc_death` is sent before the member is removed (winner "FIX (sim_squad_scripted.script 139)"),
  `online` is readable in the baseline engine, and the PDA is created up to 2 s later, outside the death event.
- **Taking the PDA:** the winning inventory (UI Rework G.A.M.M.A. Style) blocks moving quest items only out of the player's own bag,
  so it can be taken from a body.
- **Other mods that know the target (`Claude Test`):**
  - active-task-ui-enhancements: tries the task's current target first, which is our marker, so it shows the marker's place.
  - PDA Expanded's remote turn-in and G_FLAT's Gavrilenko fix complete only tasks in their final stage, which ours don't show.
  - xlibs / D.O.G.M.A: use the bounty list to leave such squads alone.
  - Task_Manager.2: its "Complete" button finishes any task; a manual cheat, not our concern.
- **Money:** D.O.G.M.A's replacement of `relocate_money` is temporary and calls the one before it; the bonus count survives.
- **Offers:** QoL Pack replaces `get_first_available_task` while loading, so our wrapper sits on top.
- **Records:** removal while looping, save between report and payout, marker trash, mod off and on.
- **Strings:** English and Russian have the same 87 ids and the same `$` placeholders.
- **Cost:** 2 s tick, 25 squads per frame in a scan; small.

## Recommended order

1. Finding 1, with `zone_pda` corrected.
2. Finding 4.
3. Run suite `imt` in game, then build.

## Not covered

In-game behavior, Russian wording, circle texture, real map change, removal from a save, mutant locations, profile `G.A.M.M.A`,
Contract on Your Head's own code. Z.H.O.P.A. also reads the bounty list; what it does with it was not traced.
