# Immersive Tasks: code review (2026-12-18)

Mod `immersive-tasks`, `src` at 0.1.1 (unreleased), commit `8839d6f`, clean working tree. Full second review of
`src\gamedata` (6 scripts, dialogs XML, ltx, English strings), with a check of what is left from the
[review of 2026-12-17](2026-12-17-code-review.md). Profiles: `Claude Test` (active) and `G.A.M.M.A`.
Static checks: `mod-check.ps1` 0 errors, 0 warnings; `lua-test.ps1` 8 of 8 pass. No in-game run.

No crash or save-corruption defect found. Two new behavior bugs, both worth fixing before a release.

**Update, same day (Expand: "Fix all"):** fixed in `src` 0.1.1, not run in game: findings 1, 2, all points of 3, and the
open points of the first review, including scripted squads at the truth check. Kept as it is: the circle texture (its
generator chooses uncompressed on purpose, for the soft fill). Autotest scenarios added: `new_giver`, `dead_time`.

## New findings

### 1. A task can't be reported after its giver dies and the squad takes it over (medium, verified code path)

[imt_core.script:264](../../src/gamedata/scripts/imt_core.script:264), [:464](../../src/gamedata/scripts/imt_core.script:464)

- **Trigger:** a `simulation_task_*` bounty or location task taken from the PDA taskboard, whose giver then dies while
  other squad members live.
- **Path:** the taskboard gives the task with the person's own id (PDA Expanded `pda_taskboard.script:615`, `:816`).
  On the death, `axr_task_manager.squad_on_npc_death` puts `squad:commander_id()` into `tsk.task_giver_id`.
  `rec.giver` is copied once in `new_record` and never updated, so `tasks_of` still looks for the dead person.
- **Consequence:** nobody offers "The job is done". The vanilla turn-in topic stays hidden (stage 0), and a bounty doesn't
  fail either, because its new giver is valid. The task can only be cancelled. Vanilla lets the new leader take it.
- **Limits:** tasks taken in a dialog store the squad id and aren't affected. The callback fires before the dead member is
  removed (`sim_squad_scripted.script:493`), and the commander is the first member in the engine's list. So if the giver
  was the commander, the dead id is stored again: a bounty then fails as in vanilla.
- **Fix:** in `get_record`, when `tsk.task_giver_id` is set and differs from `rec.giver`, refresh `giver`, `giver_sec`,
  `giver_name` and `giver_icon` (move that block of `new_record` into a helper). Not for a reported task.
- **Check:** give a task with the id of a member who isn't the commander, kill that person, talk to the new leader: the
  report line must be there. Inconclusive if the giver was the commander.

### 2. Hardcore: asking about a target reveals that it is dead (medium, verified code path)

[imt_core.script:170](../../src/gamedata/scripts/imt_core.script:170), [:186](../../src/gamedata/scripts/imt_core.script:186), [:533](../../src/gamedata/scripts/imt_core.script:533)

- **Trigger:** Hardcore; the target is already dead; a person who "knows something" answers.
- **Path:** `update_marker` refreshes `rec.ptime` about once a second while the target lives and stops at its death. `ask`
  calls `move_marker`, which copies `ptime` to `rec.seen`, shown as "Last seen: $place, $time".
- **Consequence:** for a living target the time is always now; for a dead one it is the time of death. One answer with an
  old time proves the kill, against the main decision "the game never reveals that the target is dead". Switching
  the difficulty in MCM to Hardcore does the same.
- **Fix:** `rec.seen = time_text()` in `move_marker` and in `sighting` (line 544), and drop `ptime`. Every other caller of
  `move_marker` runs right after a fresh position, so nothing else changes.
- **Check:** kill the target, skip some game hours, ask until someone answers: the time must be the current one.

### 3. Smaller points (low)

- **The target can be asked about itself** ([imt_dialog.script:46](../../src/gamedata/scripts/imt_dialog.script:46), verified): neutral
  people can be bounty targets, and nothing excludes them from "I'm looking for someone", so a target can point at its own
  position. Hide a bounty from its own target.
- **Description stays changed after the mod is switched off** ([imt_core.script:288](../../src/gamedata/scripts/imt_core.script:288),
  verified): `hand_back` doesn't restore it, and the game rewrites it only when its own text changes. "Somewhere in the
  marked area" stays next to an exact marker until the task ends. Set `tr(tsk.current_descr)` in `hand_back`.
- **Only five bounties can be asked about** ([imt_dialog.script:7](../../src/gamedata/scripts/imt_dialog.script:7), verified): a sixth
  active bounty is never listed.
- **Changing the game language with a report pending** ([imt_core.script:136](../../src/gamedata/scripts/imt_core.script:136),
  inference): `character_name()` is translated, so the stored name no longer matches, the target counts as gone and a lie
  passes as true.
- **Outdated open item in `CLAUDE.md`** (verified): PDA Expanded's taskboard does call the wrapped
  `axr_task_manager.generate_available_tasks` (`pda_taskboard.script:778`, `:780`), so "no work after lies" should apply
  there. Not seen in game.

## Left from the review of 2026-12-17

| Finding | State in `8839d6f` |
|---|---|
| 1. Location lies rarely caught | Fixed; the new rule has not been run in game. Scripted squads still count in `zone_is_clear` but not in the game's own test |
| 2. Wrong history note about "ask" | Open |
| 3. "Task updated" news stays off after switching the mod off | Open; same function as the description point above |
| 4. Missing type check before writing to Contract on Your Head's table | Open |
| 5. Nits (`scan_step`, return values of `task_callback`, `tr(rec.level)`, texture size) | Open |

## Recommended order

1. Findings 1 and 2, with one autotest scenario each.
2. `hand_back` (news and description), target asked about itself, type check for Contract on Your Head, nits.
3. Documents: history note, open item in `CLAUDE.md`.

## Not covered

In-game behavior, Russian wording, the circle texture's look, PDA Expanded beyond how it gives, offers and turns in
tasks, removal of the mod from a save.
