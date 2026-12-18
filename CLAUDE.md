# Immersive Tasks

Goal: kill tasks without exact markers or kill confirmation. The player searches with approximate information, reports the
job to the giver, and may lie about it, at the risk of losing goodwill later.

State: 0.1.0 built and committed (2026-12-17), not released. All 12 scenarios of suite `imt` pass (2026-12-17, `docs\history.md`); Expand has not
played it yet. Design: `docs\notes.md`.

## Decisions (Expand, 2026-12-17)

- Covered: bounties and "clear the location" tasks, mutants included. Fetch, delivery, story and unknown tasks stay vanilla.
- Difficulty **MCM**: Immersive = circle (125 m since 0.1.1, **MCM** 75-300); Hardcore = last point where a friendly or neutral squad saw
  the target. Sighting scan approved: **MCM** 10-120 s, default 30, only Hardcore with an active bounty, spread over frames.
- The game never reveals that the target is dead.
- Report accepted only after visiting the target's map and after a timer (**MCM**, default 1 game hour since 0.1.1). Otherwise refusal without penalty.
- Reward is always paid; a bounty's truth is checked 6-24 game hours later (**MCM**). A target dead by then = no lie. Location tasks have no truth check, only the report timer (Expand, 2026-12-18).
- Lie: -150 goodwill (**MCM** multiplier), +50 % per repeat (**fixed**), message by goodwill.
- Target PDA = immediate trust and +25 % money (**MCM**). Mutant part as proof: after 0.1.
- "Angry clients" (**MCM**, default off): heat in Contract on Your Head when installed; otherwise no effect. No own hit
  squads. The reason on its contract PDA is patched by us.
- Rumour after someone else's kill: two **MCM** sliders, shortest (6) and longest (24), each 1-24 game hours.
- Full rules per switch state, and values still marked "proposed": `docs\notes.md`.

## Files (`src\gamedata`)

- `scripts\imt_core.script`: records, wrappers of the task functions, truth check, sightings, save data. `imt_map`: markers,
  circle size. `imt_rules`: formulas (offline tests in `tests\unit`). `imt_dialog`, `imt_mcm`, `modxml_imt` (map spots, dialogs).
- `textures\ui\imt_circle.dds`: made by `tools\make_circle.py`.

## Dependencies and conflicts

- No required mods. Optional: Contract on Your Head (0.12.0 beta checked).
- Incompatible: Bounty Task Rework, Fair Autocomplete Tasks.

## Related installed mods

- 463- Tasks QoL Pack - Serious: replaces `tasks_bounty.script` and `tasks_assault.script`; we wrap its functions at runtime.
- active-task-ui-enhancements: shows a "return" state from the task stage.
- 477- Tasks Guide Spot, 293- / 478- PDA Taskboard, dynamic-task-givers-demise: use task targets, stages or givers.

## Open items

- Untested: real map change, removing the mod, mutant locations (test setup fails), profile `G.A.M.M.A`. 0.1.1 in `src` (circle 125 m), not built.
- Second review (`docs\reviews\2026-12-18-code-review.md`): fixes in `src` 0.1.1, not run in game. New scenarios `new_giver`, `dead_time`.
- PDA Expanded's taskboard calls the wrapped `generate_available_tasks`, so "no work after lies" should apply there; not seen in game.
- A save holding an `imt_target_pda` needs the mod: the readme asks players to finish covered tasks before removal.
- Confirm the "proposed" values with Expand.
- Contract on Your Head 0.12.0 beta is installed in `Claude Test`: heat and reason pass the suite; its PDA page was not looked at.
- GitHub repository: not created (needs Expand's OK, public or private).

## More detail

`docs\notes.md`: rules (sections 2-8), technical findings (9), compatibility (10), build order (11). `docs\history.md`: test runs.
