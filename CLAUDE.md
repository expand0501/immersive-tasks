# Immersive Tasks

Goal: kill tasks without exact markers or kill confirmation. The player searches with approximate information, reports the
job to the giver, and may lie about it, at the risk of losing goodwill later.

State: 1.1.0 published as a stable GitHub release (2026-12-20, github.com/expand0501/immersive-tasks, public; 1.0.0 = code of 0.1.2, 1.1.0 adds the report from the PDA). Last published: 2.1.0 (2026-12-24, stable: saved targets remember the player). 2.0.0 (same day; = 1.7.4 renumbered, whose GitHub release was deleted; everything since 1.3.0: more pay, balance preset, location lies, asking around, second chance, deal with the target, client personality, reviews 11-13). 1.6.0 to 1.7.4 have offline tests only; the MCM page was checked in game by Expand. All 12 scenarios of suite `imt` pass (2026-12-17, `docs\history.md`); Expand has not
played it yet. Design: `docs\notes.md`.

## Decisions (Expand, 2026-12-17)

- Covered: bounties and "clear the location" tasks, mutants included. Fetch, delivery, story and unknown tasks stay vanilla.
- Difficulty **MCM**: Immersive = circle (100 / 150 / 200 m by preset, **MCM** 75-300); Hardcore = last point where a friendly or neutral squad saw
  the target. Sighting scan approved: **MCM** 10-120 s, default 15, only Hardcore with an active bounty, spread over frames.
- The circle stays inside its level: moved first, then smaller for that task (Expand, 2026-12-22), at least half the radius (**fixed**, proposed).
- The game never reveals that the target is dead.
- Report accepted only after a timer (**MCM**, default 1 game hour); before it, refusal without penalty. No map visit
  check (Expand, 2026-12-18).
- Reward is always paid; a bounty's truth is checked 6-24 game hours later (**MCM**). A target dead by then = no lie. Location tasks are checked too when `location_check` is on (1.5.0, `docs\notes.md`, 16.2); off = only the report timer.
- Lie: -150 goodwill (**MCM** multiplier), +50 % per repeat (**fixed**), message by goodwill.
- Target PDA = immediate trust and +25 % money (**MCM**). Location tasks: on the first squad leader that dies there, at the death,
  even before the place is clear (Expand, 2026-12-18). Mutant part as proof: after 0.1.
- "Angry clients" (**MCM**, default on): heat in Contract on Your Head when installed; otherwise no effect. No own hit
  squads. The reason on its contract PDA is patched by us.
- Someone else killed a bounty target (Expand, 2026-12-22): after a delay (two **MCM** sliders `rumour_min` 1, `rumour_max` 24 game hours) the giver calls the job off:
  no pay, no penalty, an advance is kept. Until then it can be reported. Replaced the rumour. An earlier hit by the player or a companion = own kill. `docs\notes.md`, section 14.
- Advance payment (Expand, 2026-12-22): **MCM** `advance` (on), `advance_share` 40 %, `advance_fee` 20 %, `advance_days` 3; at the deadline the giver asks if the job is done, then 24 h to report or pay back (**fixed**), then it counts as a lie. Section 13.
- A dead giver ends the task as cancelled, without a penalty (Expand, 2026-12-22).
- The game's briefing message may name the landmark near the enemies of a location task; it stays (Expand, 2026-12-19).
- Remote report from PDA Expanded (Expand, 2026-12-20; released in 1.1.0, offline tests only, not run in game): **MCM** `remote_report`, default On; same timer, pay, truth check and
  lie rules; no target-PDA bonus remotely; works with Better Tasklist alone (reports at once) or with Contacts (conversation). `docs\notes.md`, section 12.
- Full rules per switch state, and values still marked "proposed": `docs\notes.md`.

- Goodwill rules for tasks of any kind (Expand, 2026-12-22), released in 1.3.0; each has its own **MCM** switch (on), independent of `enabled`:
  `blameless_free` (no loss for a failure through nobody's fault; on a covered task no advance debt, `tsk.imt_blameless`) and `no_side_goodwill` (a reward changes only the paying faction).
  The standalone Dynamic Task Givers Demise Remake is retired into this mod.
- More pay (Expand, 2026-12-22), released in 2.0.0: bargain or threaten after any paid job but storylines, in person and in Contacts, independent of `enabled`.
  All chances, limits, pay and costs **MCM**; **fixed**: one try, who can't be threatened, roll tied to the job, -10 points per earlier success in 3 days, heat +15 per threat (under `angry_clients`). Section 15.
- MCM name of `enabled` (Expand, 2026-12-22): "Immersive Assassination and Mutant Hunt Tasks"; the mod and its page stay "Immersive Tasks".

- 1.5.0 (Expand, 2026-12-23), released in 2.0.0: balance preset with hidden sliders, location lies, asking around, second chance.
  Rules in `docs\notes.md`, 16.1-16.4; "first lie" = no lie on record with that faction. Client personality (**MCM** `personality`, on) coded in 1.7.0, with natures that move with the player's reports (**MCM** `personality_change`, on; Expand, 2026-12-24) (`docs\notes.md`, 16.7).
- 1.6 (Expand, 2026-12-23): deal with the target (`docs\notes.md`, 16.5); killing the target after a deal costs 100 goodwill at any time. Mutant proof removed in 1.6.3.
- 2.1.0 (Expand, 2026-12-24): saved targets remember the player (**MCM** `grateful`, on): trusting client, 75 % when asked, advance without fee, half the bribe
  the next time; one remark in place of the greeting; a threat or a later deal that comes out ends it. `docs\notes.md`, 16.8.

## Files (`src\gamedata`)

- `scripts\imt_core.script`: records, wrappers of the task functions, truth check, sightings, save data. `imt_advance`: advance, deadline, debts. `imt_map`: markers,
  circle size. `imt_rules`: formulas (offline tests in `tests\unit`). `imt_dialog`, `imt_mcm`, `modxml_imt` (map spots, dialogs).
- `imt_bargain`: more pay (deal, chances, counting the pay, the game's finish dialogs).
- `zzz_dynamic_task_givers_demise` (blameless failures; keeps the original mod's file name to override it; rules in the tables at its top), `imt_rewards` (side goodwill).
- `textures\ui\imt_circle.dds`: made by `tools\make_circle.py`.

## Dependencies and conflicts

- No required mods. Optional: Contract on Your Head (0.12.0 beta checked).
- Incompatible: Bounty Task Rework, Fair Autocomplete Tasks. Built in, disable: Dynamic Task Givers Demise (and our Remake), No Good Deed Goes Punished Remake.

## Related installed mods

- 463- Tasks QoL Pack - Serious: replaces `tasks_bounty.script` and `tasks_assault.script`; we wrap its functions at runtime.
- PDA Expanded (ours, 2.6.3+): its task list calls `imt_core.task_info(task_id)`; since the remote report (not released) also `remote_mode`, `report_remote`, `announce`; keep these names. Contacts also calls `imt_advance.remote_mode`, `remote_debts`, `ask_line`, `offer_text`, `take`, `pay_line`, `pay` and shows the strings `st_imt_adv_open`, `_go`, `_accept`, `_decline`, `st_imt_ask_never_mind`. `answer_text` is shared with `imt_dialog`. Since 1.4.0 also `imt_bargain.begin`, `options`, `try`, `pay_uncounted`.
- active-task-ui-enhancements: shows a "return" state from the task stage.
- 477- Tasks Guide Spot, 293- / 478- PDA Taskboard, Job to Done - Redone: use task targets, stages or givers.

## Open items

- 2.1.0 saved targets: scenario `saved` passes in game (2026-12-24, `docs\history.md`), remark after a load included. Offline only: 75 % when asked, a threat,
  a later deal that comes out, no remark while wounded.
- 1.7.0 client personality: offline tests only (`tests\unit\nature_test.lua`), not run in game, no `imt` scenario. The suite runs with
  `personality` off; only `basics` checks its default.
- 1.5.0 in game (2026-12-23, `docs\history.md`): `preset`, `second`, `second_alive`, `ask`, `loc_list`, `loc_lie` PASS.
  A listed squad is gone only when dead, or off the list and over 150 m away ("near" case: offline test only). The game's own
  clear check still follows the squad's target. `mutant_zone` passes 8/8 (2026-12-23): earlier FAILs were the test's squad being moved on by the game.
- 1.4.0: more pay all `pay_*` scenarios pass in game (2026-12-22, `docs\history.md`). Contacts bargain and threat (`pdaxct` `more_pay`) pass with 1.5.0 (2026-12-23).

- 1.2.0: `advance` and `rumour` pass in game (2026-12-22, `docs\history.md`); dead givers offline tests only. The Contacts side is in PDA Expanded 2.10.0.
- Circle fitting (2026-12-22) (1.2.0) was not run in game: look at a circle at the Rostok / Bar border, and at a save with a cut one.
- Untested: real map change, removing the mod, profile `G.A.M.M.A`. Scenarios `map_change`, `fit`, `remove_make`, `remove_check` are written (2026-12-24), not run.
- Reviews 2 and 4 (`docs\reviews\2026-12-18-code-review.md`, `-4.md`): fixes in `src` 0.1.1, not run in game. New scenarios
  `new_giver`, `dead_time`, `zone_pda`. Review 5 (`-5.md`): fixed in `src`, not run in game. Review 8 (`2026-12-19-code-review-8.md`): findings 1-3 fixed in `src` (squad freed when replaced, companions skip sightings, nil place), offline tests only. Review 7
  (`2026-12-19-code-review-7.md`): findings 2, 4 and 5 fixed, not run in game. Review 9
  (`2026-12-19-code-review-9.md`): finding 1 fixed (a known killer decides about the rumour, an earlier hit only without one), offline tests only.
  Review 10: no new code defect. The game's own bounty gossip stays as it is (Expand, 2026-12-18).
- Review 11 (`docs\reviews\2026-12-23-code-review-11.md`): 1-3 fixed in 1.6.4, 4 in 1.6.5 (a failed job opens the advance debt, Expand 2026-12-24), not run in game (1 needs the current GAMMA "Jack Harris's Anti Lag" `tasks_assault.script`, in neither local profile). 5 (stale texts) fixed in 1.6.6. A target may pay a second deal, at half the bribe once one held (Expand, 2026-12-24).
- Review 12 (`docs\reviews\2026-12-24-code-review-12.md`): 1 (hints, readmes) and 2 (one penalty list, `imt_core.is_penalty` / `without_penalty`) fixed in `src` 1.7.0, offline tests only. A kill after a deal, before the report with the target's PDA, counts as a true report (Expand, 2026-12-24).
- Review 13 (`docs\reviews\2026-12-24-code-review-13.md`): 2 (a lucky lie took an earlier lie off the record) and 3 (texts) fixed in 1.7.4, offline tests only. 1 open, not fixed: targets left alive stay exempt from offline combat (`sim_offline_combat.task_squads`).
- PDA Expanded's taskboard calls the wrapped `generate_available_tasks`, so "no work after lies" should apply there; not seen in game.
- A save holding an `imt_target_pda` needs the mod: the readme asks players to finish covered tasks before removal (the mod then releases the PDA).
- Confirm the "proposed" values with Expand.
- Contract on Your Head 0.12.0 beta is installed in `Claude Test`: heat and reason pass the suite; its PDA page was not looked at.

- `blameless` seen in game 2026-12-22 (`docs\history.md`); `rewards` not run (needs No Good Deed disabled). Yellow Stash Chance can replace a covered job's pay, then the advance is not taken back (inference). Not covered: Duty in the North "broken signal" fails by script when its NPC dies.
- Readmes credit Banjaji's Task Givers Demise (1.5.1, Expand, 2026-12-23).

## More detail

`docs\notes.md`: rules (sections 2-8), technical findings (9), compatibility (10), build order (11). `docs\history.md`: test runs.
