# Immersive Tasks

Goal: kill tasks without exact markers or kill confirmation. The player searches with approximate information, reports the
job to the giver, and may lie about it, at the risk of losing goodwill later.

State: 0.1.0 in design, no code yet. **Read `docs\notes.md` (design document) before writing code.**

## Decisions (Expand, 2026-12-17)

- Covered: bounties and "clear the location" tasks, mutants included. Fetch, delivery, story and unknown tasks stay vanilla.
- Difficulty **MCM**: Immersive = circle (150 m, **MCM** 75-300); Hardcore = last point where a friendly or neutral squad saw
  the target. Sighting scan approved: **MCM** 10-120 s, default 30, only Hardcore with an active bounty, spread over frames.
- The game never reveals that the target is dead.
- Report accepted only after visiting the target's map and after a timer (**MCM**). Otherwise refusal without penalty.
- Reward is always paid; truth is checked 6-24 game hours later (**MCM**). A target dead by then = no lie.
- Lie: -150 goodwill (**MCM** multiplier), +50 % per repeat (**fixed**), message by goodwill.
- Target PDA = immediate trust and +25 % money (**MCM**). Mutant part as proof: after 0.1.
- "Angry clients" (**MCM**, default off): heat in Contract on Your Head when installed; otherwise no effect. No own hit
  squads. The reason on its contract PDA is patched by us.
- Full rules per switch state, and values still marked "proposed": `docs\notes.md`.

## Dependencies and conflicts

- No required mods. Optional: Contract on Your Head (0.12.0 beta checked).
- Incompatible: Bounty Task Rework, Fair Autocomplete Tasks.

## Related installed mods

- 463- Tasks QoL Pack - Serious: replaces `tasks_bounty.script` and `tasks_assault.script`; we wrap its functions at runtime.
- active-task-ui-enhancements: shows a "return" state from the task stage.
- 477- Tasks Guide Spot, 293- / 478- PDA Taskboard, dynamic-task-givers-demise: use task targets, stages or givers.

## Open items

- Circle size per map and zoom: prove first (`docs\notes.md`, section 11).
- Confirm the "proposed" values with Expand.
- Contract on Your Head is not installed: Expand installs it before that part is tested.
- GitHub repository: not created (needs Expand's OK, public or private).

## More detail

`docs\notes.md`: rules (sections 2-8), technical findings (9), compatibility (10), build order (11).
