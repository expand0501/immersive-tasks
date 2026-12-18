# Immersive Tasks: code review 3 (2026-12-18)

Mod `immersive-tasks`, `src` at 0.1.1 (unreleased), commit `8839d6f` plus the uncommitted fixes of the
[second review](2026-12-18-code-review.md). Full read of the 6 scripts, dialogs XML, ltx and English strings; the
uncommitted diff was checked line by line. Profiles: `Claude Test` (active); `G.A.M.M.A` for the wrapped functions only.
Static checks: `mod-check.ps1` 0 errors, 0 warnings; `lua-test.ps1` 8 of 8 pass. No in-game run.

No crash or save-corruption defect found. One new behavior bug, one small compatibility note. The fixes of the second
review are correct by code reading.

## Findings

### 1. A lie about a location can pass as true right after a load or map change (medium-low; code path verified, frequency unknown)

[imt_core.script:641](../../src/gamedata/scripts/imt_core.script:641), [:711](../../src/gamedata/scripts/imt_core.script:711)

- **Trigger:** a location was reported without clearing it, and its truth check is due when a save or a new map has just
  loaded. Likeliest case: fast travel to another map. The game moves the clock forward and changes the map at once
  (vanilla `game_fast_travel.script:111`, then `ChangeLevel`), so the check can become due during the load.
- **Path:** `zone_is_clear` counts only squads with `current_action == 1` ("arrived"). The game doesn't save that value:
  `sim_squad_scripted:init_squad_on_load` sets it to 0, and only the squad's own first update can set it back to 1.
  The first `run_checks` comes about 2 s after the load. Every squad not updated by then counts as absent.
- **Consequence:** the lie is recorded as true: no penalty, and `honest()` even removes an earlier lie. The check is gone.
- **Evidence:** the game's own test waits for this case: `if not ( squad.first_update ) then ... return true` ("not all
  squads are loaded yet", QoL Pack 463 `tasks_assault.script`, `evaluate_squads_smarts`). Our copy of the test lacks it.
  Squad side: `sim_squad_scripted.script:89-93`, `:148`, `:359-364` (winning copy in `Claude Test`).
- **Fix:** for a due location check, if a squad in `SIMBOARD.smarts[check.smart].squads` has no `first_update` yet, leave
  the check in the list and try again at the next tick.
- **Settled by:** a location held by an ordinary squad, reported untouched, `due` set to the past, save, load: the result
  must be a lie. Inconclusive if the squad leaves, or if all squads were already updated at the first tick.

### 2. Night hunt of Duty in the North can end before it may be reported (low, inference)

`[dutyinthenorth_commander_task_night_mutant_hunt]` (Duty in the North 0.3.4, `tm_dutyinthenorth_task_repeatables.ltx:68`)
fails by itself at daybreak. With our report timer (default 2 game hours), a hunt taken less than that before daybreak
can't be reported in time. Without our mod a quick kill could be handed in at once.
Options for Expand: accept it, mention it in the readme, or leave this task vanilla.

## Checked, no problem found

- **Second review's fixes:** `character_name_str` exists in the baseline engine and is saved with the NPC; records of 0.1.0
  fall back to the translated name. The change of giver, `hand_back`, the return values of `task_callback`, the 10
  question slots and the type check for Contract on Your Head are consistent.
- **Giver dead, nobody to report to:** the covered tasks normally carry a `task_giver_alive` condition, which fails the task
  before our function runs. Four tasks have no such condition (`esc_m_trader_task_2`, `lider_monolith_haron_task_1`,
  `bar_visitors_barman_stalker_trader_task_2`, `_3`); they belong to named characters.
- **Covered tasks in `Claude Test`:** 201 sections found by a subagent's file scan (not recounted). The unusual ids come from
  Job to Done Redone (`simulation_task_29b` and similar) and Duty in the North. Both fit the normal task id prefixes;
  Duty's character files use the normal turn-in dialog, to which ours is added.
- **PDA Expanded:** its remote turn-in needs the final stage, which our tasks never show, so it can't reveal a kill.
- `is_legit_mutant_squad` exists in vanilla, the QoL Pack and the `gamma-main` / `gamma-dev2` copies.

## Recommended order

1. Finding 1, with an autotest scenario.
2. Run suite `imt` in game: the fixes of the second review (`new_giver`, `dead_time`) have not run yet.
3. Expand decides on finding 2.

## Not covered

In-game behavior, Russian wording, circle texture, real map change, removal from a save, mutant locations, tasks of
profile `G.A.M.M.A`.
