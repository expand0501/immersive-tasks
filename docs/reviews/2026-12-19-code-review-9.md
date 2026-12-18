# Immersive Tasks: code review 9 (2026-12-19)

Mod `immersive-tasks`, `src` at 0.1.1 (unreleased), commit `6a5ef2c` plus the uncommitted fixes of reviews 4 to 8. Full read of
the 6 scripts, dialogs XML, ltx, English MCM strings and English readme; the bounty and assault functions that win in MO2
profiles `Claude Test` (active) and `G.A.M.M.A` (463- Tasks QoL Pack in both); vanilla `task_manager`, `task_objects` and parts of
`axr_task_manager`. Static checks: `mod-check.ps1` 0 errors, 0 warnings; `lua-test.ps1` 13 of 13 pass. No in-game run. Nothing was
changed in the mod's code.

**Follow-up 2026-12-19:** finding 1 fixed in `src` 0.1.1, with offline tests; not run in game. Finding 2 is open.

No crash, save-corruption or stuck-task defect found. One new low finding; the main risk is still the missing in-game run.

## Findings

### 1. One hit by the player suppresses the rumour about someone else's kill (low; verified by code reading, not seen in game)

[imt_core.script:332](../../src/gamedata/scripts/imt_core.script:332) (`killed_by_player`)

- **Trigger:** the player or a companion hits the target once, then another NPC or a mutant kills it in the same online session.
- **Path:** `npc_on_death_callback` (`:813`) knows the killer and sets `rec.by_player = false`. `killed_by_player` then evaluates
  `rec.by_player or st.tagged_by_actor`, so the tag of the earlier hit overrides the known killer. No rumour is scheduled.
- **Consequence:** no rumour ever comes for that task. The MCM hint promises one "if someone else kills your target". The task itself
  can still be reported and paid.
- **Maybe intended:** the game uses the same tag rule to count a bounty as the player's kill (`axr_task_manager.script:97`).
- **Fix, if not wanted:** use the tag only when the killer is unknown (`rec.by_player == nil`). Leave `by_player` nil when the victim is
  reported as its own killer, otherwise a target that dies of wounds from the player could be announced as someone else's kill.
- **Check:** offline test with a tagged target: killer NPC = rumour, killer player = none, no killer known = none.

### 2. The fixes of reviews 2 and 4 to 8 have no recorded in-game run (main risk before a build, carried over)

`docs/history.md` ends with the runs of 2026-12-17. `new_giver`, `dead_time` and `zone_pda` exist in suite `imt` but have no recorded
result. The suite has no scenario for a squad that is no longer forced online or for companions skipped by the Hardcore scan. The squad
release and `task_info` have offline tests; the companion rule has none. PDA Expanded's task list was not looked at in game.

## Fixes of review 8, checked in the code

- **Finding 1 (squad stays forced online):** fixed. `track_squad` compares the squad after each call of the original and frees the
  one that was replaced or left. The original returns before it clears the squad while its 3 s timer runs, so the squad isn't
  freed and forced again in between.
- **Finding 2 (companions as witnesses):** fixed. `axr_companions.companion_squads` is keyed by squad id, as the code expects.
- **Finding 3 (check without a map name):** fixed.

## Checked, no problem found

- **Old saves:** a location check saved by 0.1.0 has no target, so it ends as true, without a penalty.
- **Dead giver, location tasks:** the original status function has no giver test. Nearly all covered location tasks fail through their own
  `task_giver_alive` condition. A few named givers have none (the barman, Haron, the Garbage hunter trader): such a task can then only
  be cancelled. The original game has the same gap.
- **Radius changed in MCM:** a circle that no longer holds the stored position is drawn again, for living and dead targets alike.
- **Report and payout:** a forced "complete" survives a save, and a second report is refused.
- **Strings:** 85 ids in both languages; every id named in scripts and dialogs exists, including the nine lie messages.
- **Cost:** 2 s tick; at most 25 squads per frame during a scan.

## Recommended order

1. Expand's decision on finding 1; if fixed, with the offline test.
2. Suite `imt` in game (needs Expand's OK), with a look at PDA Expanded's task list.
3. Build 0.1.1.

## Not covered

In-game behavior, the circle's look, a real map change, removal from a save, mutant locations, Contract on Your Head's own code,
the wording of the Russian texts.
