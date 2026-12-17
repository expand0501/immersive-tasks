# Immersive Tasks: code review (2026-12-17)

Mod `immersive-tasks`, `src` at 0.1.1 (unreleased), commit `7be4e1d`, clean working tree. Full review of
`src\gamedata` (6 scripts, dialogs XML, ltx, eng/rus strings, circle texture). Profiles checked: `Claude Test` (active)
and `G.A.M.M.A` for the wrapped functions. Static checks: `tools\mod-check.ps1` 0 errors, 0 warnings.

No crash or save-corruption defect was found. The findings are one gameplay hole, one wrong test conclusion, and small
items.

## Findings

### 1. Lies about location tasks are rarely caught (medium, inference)

**Fixed in 0.1.1 (Expand chose option (a), 2026-12-17):** a location is judged once, at the deadline; the defenders are
not held there. The scripted-squad difference is still open. In-game check of the new rule: not run yet.

[imt_core.script:615](../../src/gamedata/scripts/imt_core.script:615), [:686](../../src/gamedata/scripts/imt_core.script:686)

- **Trigger:** the player reports a location task without clearing it ("ok" verdict, a lie).
- **Path:** `run_checks` calls `zone_is_clear` every 2 s until the deadline (6-24 game hours). The first sample where no
  enemy squad of the smart has `current_action == 1` and targets it sets `check.done = true`, and that never resets.
- **Why that happens often:** the winning status function (463- Tasks QoL Pack, `tasks_assault.script:131-142`) resets
  `squad.stay_time` and sets `force_online` on the defenders each time it runs, so they stay while the task runs. Once
  the report completes the task, nothing does that any more. When the defenders' stay ends, or a squad changes target or
  is moving (`current_action` 0), one 2 s sample is enough. Over 6-24 hours that is likely.
- **Consequence:** the risk of lying about a location is much smaller than for a bounty. The design (`docs\notes.md`
  section 9: "also if they left by themselves") accepts squads that leave. It does not mention that the hold on them
  ends at the report.
- **Smaller difference:** the QoL test skips squads with a script target (unless `var.scripted`). `zone_is_clear` counts
  them. After a report, a scripted enemy squad at the place makes `zone_is_clear` stricter than the game's own rule.
  The `mutant_zone` test relies on such a squad.
- **Fix options (gameplay, Expand decides):** (a) judge only at the deadline, not "at any moment"; (b) count a place as
  cleared only after N clear samples in a row; (c) keep the current rule and write in the readme that defenders who
  leave clear the place. Make the scripted-squad rule match the game's either way.
- **Check:** a debug line when a zone check flips to done (squad count, actions). Then, in a save with a sim squad
  holding a location, report it untouched and skip game time in steps to the deadline. If the check flips well before
  the deadline, this is confirmed. A spawned scripted squad gives an inconclusive result, because it never leaves.

### 2. History note: "ask is offered only while the target lives" is wrong (low, verified)

[docs/history.md](../history.md) (0.1.1 run 082214), [imt_dialog.script:46](../../src/gamedata/scripts/imt_dialog.script:46)

`can_ask` has no alive check: it needs any running bounty plus `imt_core.can_ask(npc)`, which allows one question per
person per 24 game hours. In scenario `dialog`, the same NPC (`giver`) is asked by click first
(`zzz_claude_autotest_imt.script:765`). That NPC then can't be asked again for 24 hours, so the line is missing after
the kill for that reason. The mod does what the design says (a dead target gets the same chance). Correct the note.
A check with a second, unasked NPC after the kill would prove it.

### 3. "Task updated" news stays off after the mod is switched off (low, verified code path)

[imt_core.script:370](../../src/gamedata/scripts/imt_core.script:370), [:288](../../src/gamedata/scripts/imt_core.script:288)

The target wrapper sets `tsk.dont_send_update_news = true`. `hand_back` never restores it, so a task handed back to the
game gets no "updated" news until the next load (the field is re-read from the task ini when the task object is built).
Fix: in `hand_back`, `tsk.dont_send_update_news = task_manager.task_ini:r_bool_ex(tsk.id, "dont_send_update_news", false)`.

### 4. Contract on Your Head: writes into that mod's save table (low, inference)

[imt_core.script:648-660](../../src/gamedata/scripts/imt_core.script:648)

`raise_heat` edits `alife_storage_manager.get_state().coh_contracts.grudges` directly, in the format of 0.12.0 beta
(`kills`, `story`, `events`). The code checks that `grudges` is a table, but not `grudges[faction]` (line 656 indexes
it). A later CoH version with a different format could cause a Lua error or a malformed entry in CoH's data. The feature
is off by default. Smallest fix: `if g ~= nil and type(g) ~= "table" then return end`, and the CoH version checked in
the readme. Better long term: ask the CoH author for a public "reason" API.

### 5. Nits

- [imt_core.script:577](../../src/gamedata/scripts/imt_core.script:577): `scan_step` returns without clearing `scan` when
  `db.actor` is nil. That would stop all later sighting scans until a load. It can't happen today, because time events
  run from the actor update. Clear `scan` there, or drop the actor check.
- [imt_core.script:430](../../src/gamedata/scripts/imt_core.script:430): the `task_callback` wrapper drops the original's
  return values (rule: return all results). No effect today: vanilla and Job to Done (the winner) return nothing.
- [imt_core.script:351](../../src/gamedata/scripts/imt_core.script:351): `tr(rec.level)` errors if `rec.level` is nil.
  That happens only when `create_marker` failed and a load then set `new_text`. Use `rec.level and tr(rec.level)`;
  `text()` already keeps a missing `$place`.
- `textures\ui\imt_circle.dds`: 5.6 MB, uncompressed A8R8G8B8 1024² with mips. DXT5 (about 1.4 MB) or 512² would be
  much smaller; the ring edge needs a look before switching (skill `gamma-2d-graphics`).

## Checked, no problem found

- Wrapped functions: `bounty_task`, `general_bounty_task`, `assault_task_status_functor`, `assault_task_target_functor`
  are won by 463- Tasks QoL Pack in `Claude Test` and `G.A.M.M.A`. The skipped original target functions do only
  marking (red enemy spot, giver at stage 1). `is_legit_mutant_squad` and the faction list match the winning file. The
  same functions in GAMMA's own `tasks_assault.script` in `gamma-dev2` are unchanged.
- Task flow in the winning `task_manager.script` (Job to Done - Redone): `set_task_completed` → forced status →
  `task_callback` → `give_reward`. `task_callback` is called through the module table (`bind_stalker_ext`), so the
  wrapper is reached.
- Order in `check_task`: the target function runs before the status function. After the vanilla death callback sets
  stage 1, our target still returns the marker. active-task-ui-enhancements shows RETURN only when the target is the
  giver, so the short stage-1 window reveals nothing.
- Offer wrappers: `axr_task_manager` calls the module global, so QoL's own monkey-patch and ours both run.
- `ini_file("", 1, 1, 0, path)`: matches the 5-argument constructor of the baseline engine.
- Goodwill through `fail_task_dec_goodwill`: the economy factor is a documented decision.
- Strings: all 96 ids used exist in eng and rus, with the same id set in both. rus is cp1251, both files CRLF.
- Save data: plain tables, `version` field. `load_state` resets `state` and `scan`; the asked and refuse tables are
  pruned on save.
- Cost: `tick` every 2 s and the per-task functor calls are small. The Hardcore scan (25 squads per frame, every 30 s,
  only with an active Hardcore bounty) is as approved.

## Recommended order

1. Finding 1: Expand picks the location rule, then add a debug line and run a test with a real sim squad.
2. Findings 3 and 4 (small guards) and the nits in one patch version (0.1.2).
3. Correct the history note (finding 2).

## Not covered

Contract on Your Head's own code (only our write into its table was read); PDA Expanded's taskboard; removing the mod
from a save (already an open item); whether `game.translate_string(nil)` raises an error (nit 3, inference). No in-game
run for this review.
