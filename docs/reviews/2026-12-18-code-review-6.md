# Immersive Tasks: code review 6 (2026-12-18)

Mod `immersive-tasks`, `src` at 0.1.1 (unreleased), commit `6a5ef2c` plus the uncommitted fixes of reviews 4 and 5. Full read of
the 6 scripts, dialogs XML, ltx, English and Russian strings, English readme. MO2 profile `Claude Test` (active);
`G.A.M.M.A` for who wins the wrapped task functions. Static checks: `mod-check.ps1` 0 errors, 0 warnings; `lua-test.ps1` 8 of 8
pass. No in-game run. Nothing was changed.

No crash, save-corruption or stuck-task defect found. One visible gap with PDA Expanded, two nits, and the known test gap.

## Findings

### 1. PDA Expanded's task list doesn't show the search information (medium-low; verified by code reading, not seen in game)

[imt_core.script:352](../../src/gamedata/scripts/imt_core.script:352) (`describe`)

- **Trigger:** PDA Expanded's "Better Tasklist" part is installed (enabled in `Claude Test`, not present in `G.A.M.M.A`); the player opens a covered task there.
- **Path:** `describe` writes the target's name, faction, last known map and time only into the engine task
  (`tsk.t:set_description`). PDA Expanded's `ui_pda_map_tasks.script:921` shows `obj.current_descr`, the game's own text.
- **Consequence:** the list shows only the map of the marker and the distance to it. The target's name, its faction and, in
  Hardcore, the time of the last sighting are missing. They remain in the hint of the map marker. Players without that list aren't affected.
- **Fix:** keep the last text on the task object (for example `tsk.imt_info = info`, cleared in `hand_back`) and let PDA Expanded append it when
  present. Two limits rule out simpler ways:
  - The engine has no `get_description` (`GameTask_script.cpp`), so the list can't read the text back.
  - Writing our text into `tsk.current_descr` doesn't last: `CGeneralTask:check_task` compares it with the game's text and resets it at every check.
- **Scope:** needs a small change in `mods\pda-expanded` too, so it is a separate decision.
- **Check:** open the list with one bounty in each difficulty; the text must match the marker's hint, also after a load.

### 2. The "one PDA per location" test doesn't check what the id belongs to (nit, verified)

[imt_core.script:782](../../src/gamedata/scripts/imt_core.script:782)

`rec.pda and alife_object(rec.pda)` is also true when the first PDA is gone with its body and the game gave its id to another
object. Then no later leader gets a PDA. `drop_pda` and `has_pda` already compare the section. Fix: the same comparison here.

### 3. "I'll have someone look into it" is also said for locations (nit, verified)

`st_imt_accept_2`, chosen at random in [imt_dialog.script:35](../../src/gamedata/scripts/imt_dialog.script:35). Locations are never checked since
0.1.1, so the line announces something that can't happen. Earlier reviews kept it as flavour; listed only so the choice is
deliberate.

### 4. Fixes of reviews 2, 4 and 5 have no recorded in-game run (test gap, still open)

`docs/history.md` ends with the runs of 2026-12-17. Never run: `new_giver`, `dead_time`, `zone_pda`. This is the main risk before a build: the
location PDA was rewritten twice without a run.

## Fixes of review 5, checked in the code

- Finding 1 (PDA at a place that already counts as clear): fixed; `squad_on_npc_death` no longer looks at `rec.done`, and
  `zone_pda` no longer resets it.
- Finding 2 (map visit): gone with the map check; no leftover in scripts or strings.
- Finding 4 (texts): readme and MCM hint now limit the check to bounties, in both languages (Russian readme not read).

## Checked, no problem found

- **Every giver can take the report:** in vanilla, `gamma-main` and `gamma-dev2`, the named givers of covered tasks that have a
  character entry there all carry one of the two dialogs `on_dialog_list` looks for. The characters without it (Noah, Loki, Klenov, Olivar)
  give only `drx_sl_*` tasks of these types, which are story tasks and not covered.
- **Giver dies:** almost all location tasks have a `task_giver_alive` condition and fail by themselves; bounties fail through
  `is_task_giver_valid`. If the dead giver was the squad's leader, the game hands the task to the same dead person and it fails: game behavior.
- **Order inside one task check:** target function, marker change, status function. The hint is written after the new marker exists.
- **Job to Done Redone** (`Claude Test`) replaces `task_manager.script`; the only difference from vanilla is one nil check.
- **Goodwill loss:** No Good Deed Goes Punished Remake replaces `inc_faction_goodwill_to_actor`; the loss passes through it unchanged.
- **`squad_on_npc_death`:** sent before the member is removed in both profiles' squad script; `online` is readable in the baseline engine.
- **Strings:** 84 ids in both languages, same `$` placeholders. Scripts are ASCII with CRLF.
- **Cost:** 2 s tick, at most 25 squads per frame during a scan.

## Recommended order

1. Findings 2 and, if wanted, 3.
2. Run suite `imt` in game (needs Expand's OK), then build.
3. Finding 1 together with PDA Expanded.

## Not covered

In-game behavior, the circle's look, a real map change, removal from a save, mutant locations, Contract on Your Head's own code,
Z.H.O.P.A.'s use of the bounty list, the Russian readme.
