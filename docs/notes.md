# Immersive Tasks - design document (version 0.1)

Agreed with Expand on 2026-12-17. "Proposed" = a value or detail filled in while writing this document, not discussed
yet: build with it, tell Expand, and keep it easy to change. Code references: `anomaly` =
`reference\anomaly-1.5.3\scripts`, `QoL` = `F:\GAMMA\mods\463- Tasks QoL Pack - Serious\gamedata\scripts`.
Everything under "Technical findings" comes from reading code; nothing has been run in game.

## 1. Idea

The player no longer gets an exact marker on a kill target, and the game never confirms the kill. They search with
approximate information, decide for themselves that the job is done, and report it to the task giver. They can also lie:
the reward is paid either way, but a lie found out later costs goodwill and may bring a contract on their head.

## 2. Which tasks

- **Bounties** (`status_functor = bounty_task`) and **"clear the location"** (`assault_task_status_functor`). Mutant hunts are
  the second type, with mutant squads as the enemy.
- Not covered, ever: fetch and delivery (Expand: the player can't lie about them), story tasks (`storyline = true`),
  and every unknown task type. Allow-list by status functor, so quest mods stay vanilla.

## 3. Search information (difficulty, **MCM** list, default Immersive)

| | Immersive | Hardcore |
|---|---|---|
| Bounty | circle that holds the target | "last seen" point with the time of the sighting |
| Location task | circle around the location | 300 m circle (**fixed**) |
| Radius | 100 m (**MCM** 75-300; 125 m until 1.1.0) | - |
| Offset | random, centre never exactly on the target (**fixed**) | exact place of the sighting |
| Update | only when the target leaves the circle or changes map, with a "new information" message | only on a new sighting, with a message |
| Target dead | marker stays unchanged | marker stays unchanged |

- The marker must never reveal a death, and neither may title, description, task news or the marker jumping to the giver.
- The task description keeps the target's name, faction and last known map.
- **Sighting (Hardcore):** a living squad friendly or neutral to the player is near the living target on the same map.
  Distance 100 m (**fixed**, proposed). First point = the target's position when the task is taken.
- **Scan interval:** **MCM** 10-120 s, default 15 (30 until 1.1.0). Expand approved this scan on 2026-12-17: only in Hardcore, only with an
  active bounty, spread over several frames. The approval covers nothing else.
- **Ask around:** friendly stalkers can be asked about the target and may give a new last-seen point. Needed for Hardcore;
  also offered in Immersive (proposed). Chance and cooldown per NPC: **fixed** (proposed: 35 %, one question per NPC per game day).
- **Rumour (until 1.1.0; now the giver calls the job off, section 14):** if someone other than the player killed the target, a message comes later, worded as hearsay. Delay: random between
  two **MCM** values, shortest (default 1; 6 until 1.1.0) and longest (default 24), each 1-24 game hours (Expand, 2026-12-17). If the
  shortest is above the longest, the two are swapped.

## 4. Reporting

- While a covered task is active, its giver has one neutral line, "The job is done", then a confirmation. Same line for
  truth and lie; the game never calls it a lie.
- The vanilla "task finished" topic must not appear for covered tasks, because it would reveal the truth.

The timer is the only condition. Expand dropped the rule that the player must have been on the target's map (2026-12-18,
since 0.1.1).

| Situation | Giver |
|---|---|
| Timer not over | refuses ("too fast"), no pay, no penalty |
| Timer over | pays in full; a bounty's truth is checked later |
| Player hands over the target's PDA | pays at once plus bonus, no timer, no later check |

- Timer: from taking the task, **MCM**, default 1 game hour (range 0-12).
- Refusals apply to true reports too. Otherwise a refusal would tell the player the target is alive.
- PDA exempt from the timer: proposed, so a fast honest kill isn't punished.

## 5. Truth check

- Bounties only. 6-24 game hours after the report (**MCM** maximum, default 24; minimum 6 **fixed**).
- Checked **then**, not at the report: target dead, whoever killed it = true.
- Location tasks (Expand, 2026-12-18, since 0.1.1): no truth check. The report timer is the only test, so a lie about a
  place can't pass as true after a load or map change, and a night hunt isn't judged at all.
- True: nothing happens. Lie: message from the giver, goodwill loss, lie counter +1, optional heat (section 7).
- The check must survive save/load and the end of the task object: store our own record (task id, giver id, name and
  faction, target id plus name and section against id reuse, map, deadline).
- If the giver is dead at the check: no message, no penalty (proposed).

## 6. Consequences

- **Goodwill:** -150 with the giver's faction, **MCM** multiplier (0-3, default 1; 0 = none). A typical task gives +50, so
  the net is -100. Each further lie to the same faction +50 % of the base (**fixed**).
- **No work:** from the second lie on, that giver offers no tasks for 3 game days. **MCM** switch, default on (proposed).
- **Message tone** by goodwill: friend = disappointed, neutral = annoyed, bad = threatening. Several variants each,
  English and Russian.
- Lie counter per faction; one honest task removes one lie (proposed).

## 7. Contract on Your Head (optional, detected at runtime)

Archive: `D:\Gamma Files\Mods\Contract_on_Your_Head_0.12.0_beta.zip`.

| "Angry clients" (**MCM**, default on; off until 1.1.0) | That mod | Lie found out |
|---|---|---|
| Off | any | message + goodwill only |
| On | missing | same as off |
| On | installed | also heat: first lie +40, each further one +120 (**fixed**) |

- No hit squads of our own.
- Call `coh_contracts.api.add_heat(faction, amount)`, guarded (table, function, `pcall`). It ignores factions without hirelings
  (renegade) and multiplies by its own MCM `heat_mult`.
- Its rules stay in force: threshold 100, 15 % per game hour, 2 grace days, 3 days between contracts, heat decay 0.5 per
  game hour, safe places.
- `queue_debt` is not suitable: accepts only its two lenders, sends mercenaries or bandits, loan texts.

**Reason on the contract PDA** (Expand 2026-12-17: patch it now, official support may come later). Reasons come from the
local table `grudges[faction].events`, a list of string ids; our id `st_imt_why_lied` ("Took pay for a job never done")
appended there shows up by itself. `grudges` is not in its `api`. Two ways:
1. **Preferred, no third-party files:** its `save_state` / `load_state` put the live table into `m_data.coh_contracts.grudges`.
   Keep a reference to `m_data` in our own callbacks, read `.coh_contracts.grudges` afterwards, and append our id once per
   faction. Callback order doesn't matter if it is read after the callbacks. Gap: a new game before its first save or load has
   no reference; then skip the reason (our message still explains it). Must be proven in game.
2. Fallback: a separate patch with a changed `coh_contracts.script` that exports `grudge` in `api`. Third-party content: not
   in our public zip without the author's permission.

## 8. Proof

- **Bounty:** the target's PDA is on the body however it died, as long as the body exists near the player. If another
  NPC loots it, only the bonus is lost.
- **Location with stalkers:** the first squad leader that dies there (within 100 m) carries one, put on the body at the death,
  even if the place isn't clear yet (Expand, 2026-12-18). Another leader gets one only if that PDA no longer exists.
  A squad's leader is its first living member, so the last member of a squad is always a leader.
- **Bonus:** +25 % money, **MCM** 0-100 %.
- Own item section (prefix `imt_`), can't be sold; record which task it belongs to. Remove it when the task ends.
- **Mutants: no proof in 0.1.** Later: a body part as proof. Expand pointed to "at least one mutant part" in
  `mods\drop-condition-overhaul\src\gamedata\scripts\lcc_always.script` (`make_loot_mutant`, MCM `mutant_part`, default off).
  It works only when the player opens the mutant's loot window, and only when every normal part roll failed.

## 9. Technical findings

- **`force_online`:** the assault status function sets it on the squad at the place and never clears it. `free_squad` does,
  in the task callback before the original, which clears the task's saved data.
- **Hooks:** modded exes `axr_main.on_game_start` loads every script first, then calls each `on_game_start`. QoL assigns its
  bounty and assault functions while loading, so wrapping them in our `on_game_start` is safe in both profiles
  (`Claude Test`, `G.A.M.M.A`; QoL is the only mod there that replaces them). Wrap, never ship copies. On an error in our
  code call the original.
- **Stages:** the original status functor sets `tsk.stage = 1` when the target is dead or the place is cleared; stage 1 moves
  the marker to the giver (`general_bounty_task`, target field) and unlocks the turn-in topic
  (`axr_task_manager.get_first_finished_task`: stage == `stage_complete`). So: run the original, and when it sets the final
  stage, record "done" and put the stage back. After that stop calling it: it returns "fail" once the corpse is gone.
- **"Fail" without a kill:** the original also fails the task when the target object is missing or the smart is unavailable.
  Decide per case; a target that vanished must not fail the task visibly (that reveals it).
- **Completing:** `task_manager.get_task_manager():set_task_completed(task_id)`; rewards are in the task's `on_complete`
  (money, stash, `complete_task_inc_goodwill`). Check whether `on_complete` needs the final stage first.
- **Goodwill:** `xr_effects.fail_task_dec_goodwill` multiplies by the economy factor, as does the reward. Use the same path so
  the ratio holds at every difficulty.
- **Assault:** `anomaly\tasks_assault.script` scans all squads at most every 3 s and counts the place as cleared when no
  enemy squad targets it, also if they left by themselves. Saved data: `load_var(db.actor, task_id)` with `smart_id`,
  `is_enemy`; it is deleted when the task ends, so copy it.
- **Bounty target:** `axr_task_manager.bounties_by_id[task_id]`.
- **Marker:** a map spot needs an object id. Bounty Task Rework creates a `space_restrictor` with `alife():create` at the wanted
  place and adds the spot to it; release it when the task ends. Its "Last seen" is just the target's position, not a sighting.
- **Circle size:** the engine scales a spot with the map zoom between `scale_min` and `scale_max` (`UIMap.cpp`,
  `CUILevelMap::Draw`); vanilla spots stop at 3. Pixels per metre probably differ per map, so the size must be worked
  out per map. Add spots through `on_xml_read`, don't replace `map_spots.xml`. Solve this first: it decides the marker design.
- **Circle size, as built (verified in game 2026-12-17, 10 zoom levels on two maps):** pixels per metre at zoom 1 =
  `global_rect` width (`game_ini()`) / `bound_rect` width (`level.ltx`, `level_map`). Spot sizes are fixed in XML, so 110
  spot types in 4 % steps are registered and the first one that isn't too small is used (at most 4 % too big).
- **Circle cut at the level border (2026-12-22, from the engine source, not run in game):** each level is a tile of the global map
  and its spots are its children, so a neighbouring tile drawn later covers what sticks out. Tile order = address of the level
  name (`GameMaps`, a map keyed by `shared_str`), so it differs per session; Lua can't change it. `imt_rules.place_circle` keeps the
  circle inside `bound_rect` instead: target up to 0.9 of the radius from the centre, then shrinking in 5 % steps down to 0.5 (all
  **fixed**). `rec.radius` = drawn, `rec.full_radius` = wanted; records of 1.1.0 and older have neither (`adopt_circle`).
- **gamma-main and gamma-dev2 (2026-12-17):** every copy of the task functions (vanilla `tasks_bounty`; `tasks_assault`
  from two addons; QoL 463 as installed) assigns them while loading, so our
  wrappers in `on_game_start` sit on top in both. `aaaa_script_fixes_mp` also wraps `generate_available_tasks`; we wrap its result.
- **Death detection:** `npc_on_death_callback` fires only when the killer is a stalker or a mutant (`xr_motivator.script`).
  Also check "alive" in the status functor, and create the PDA there if it is missing. The victim has already left its squad by
  then; squad and leader are known only in `squad_on_npc_death`.

## 10. Compatibility

- Incompatible: Bounty Task Rework (wraps the same function), Fair Autocomplete Tasks (completes tasks by itself; disabled in
  both profiles). Name both in the readme.
- Check: active-task-ui-enhancements (enabled in `Claude Test`; shows a "return" state from the stage),
  PDA Taskboard and My Tasks mods (may show or turn in finished tasks), Tasks Guide Spot,
  dynamic-task-givers-demise (dead giver).
- PDA Expanded's task list can't read the engine task's description (no getter) and shows `current_descr`, which the game
  resets. So it asks `imt_core.task_info(task_id)`: the search text, or nil (not covered, mod off, no marker yet).
- Also grep `reference\repos\gamma-dev2\` for `tasks_bounty`, `tasks_assault`, `bounty_task`.
- Removing the mod mid-game: active tasks must work as vanilla again. Leave no altered stage behind.

## 11. Build order for 0.1

1. Circle proof of concept: size and zoom on two maps of different size.
2. Task layer: wrappers, hidden completion, own records, save/load.
3. Markers for both difficulties, sighting scan.
4. Report topic with timer; payout.
5. Truth check, goodwill, messages.
6. Target PDA and bonus.
7. Ask around, rumours, refusal of work.
8. Contract on Your Head: heat, then the reason on the PDA.
9. MCM menu, English and Russian strings, readmes, autotest suite.

In-game tests must cover: target killed by the player, by an NPC and offline; report before and after the kill; lie found out;
save/load in every state; map change; removing the mod with an active task.

## 12. Remote report from the PDA (Expand, 2026-12-20; rules agreed, coded, not run in game)

Covered tasks (bounty, location) can be reported from PDA Expanded, not only to the giver in person.

- **MCM** `remote_report`, default **On**. Off = today: PDA Expanded refuses with reason `imt_in_person`. Without PDA Expanded the switch does nothing.
- API (as built): `imt_core.remote_mode(task_id)` = "on" / "off" / nil (not covered), `imt_core.report_remote(task_id)` = verdict + the giver's answer
  `{ text, name, icon }` (it calls `report(task_id, false)`), `imt_core.announce(answer)` shows the answer as a message. PDA Expanded asks them when
  `imt_core` exists (`pdax_tasks.can_turn_in`, `turn_in`, `is_remote_report`); without it nothing changes. The giver's lines come from `imt_core.answer_text`,
  the same function the dialog uses.
- The Turn in button shows for every running covered task from the start, whatever the target's state (else it would reveal the truth).
- Two ways in, both work alone:
  - Better Tasklist with Better Contacts: the report is a Contacts conversation with the giver. The giver must be alive; every giver is reachable from the PDA, whatever the real distance (Expand).
  - Better Tasklist without Better Contacts: the button reports at once (as its other buttons do). A refusal ("too fast") comes as a
    PDA message from the giver.
- Unchanged: report timer (**MCM**), refusal without penalty, pay in full, truth check (bounties), lie penalty, `giver_dead` and `pda_tier` refusals.
- PDA Expanded's reduced PDA reward (`compensation_percent`) applies to covered tasks too (Expand: acceptable).
- Target PDA: **no** +25 % bonus and no instant trust on a remote report (it can't be handed over); the PDA is released with the task record.
- Refusal lines are the same as in person; never worded as a lie verdict.
- Tests: offline rules in `tests\unit`; a remote scenario in suite `imt`, with and without Better Contacts.

## 13. Advance payment (Expand, 2026-12-22; built in 1.2.0, offline tests only)

The player can ask the giver of a covered task for part of the pay up front. It costs part of the total, sets a deadline and
has to be paid back when the job isn't done. Today a covered task has no deadline and cancelling costs nothing, so without
these rules an advance would be free money.

**Asking**
- Once per task, any time before the report; in person (new line in our report dialog) or by message (Better Contacts).
- Amount = share of the lowest pay in the task's `on_complete` (`reward_random_money`, `reward_money`, times the economy factor), rounded
  down to 50. Goodwill >= 1000: the full **MCM** share; 0-999: half of it (**fixed**); below 0: refused.
- Also refused (**fixed**): the faction has a lie on record (`state.lies`), or another advance from it is still open. No readable money = no offer.
- The giver names the sum, what is held back later and the deadline before the player agrees.

**Settling:** `owed` = advance + fee. At the report the game pays in full, then `owed` is taken in the next frame (same way as the
PDA bonus, so Yellow Stash Chance and PDA Expanded still see the normal payment). Truth check, timer and target PDA stay as they are.

| What happens | Result |
|---|---|
| Reported in time | pay minus `owed` |
| Deadline missed | the giver asks if the job is done, as a reminder (Expand, 2026-12-22): report it within 24 game hours (**fixed**) for the rest of the pay, or return `owed` |
| Player cancels | the same message and 24 hours; paid back in person or in Contacts |
| 24 hours over, target alive / place not clear | default: job withdrawn, counted as a lie (goodwill -150 with the multiplier, +50 % per repeat, no work, heat) |
| 24 hours over, target dead or place clear, whoever did it, not reported | job closed without the rest of the pay, no penalty, the advance is kept, message |
| Someone else killed the target | bounty: the giver closes the job, the advance is kept (section 14) |
| Giver dead (whole squad, for a squad) | debt gone, money kept, no penalty |

- The message at the deadline is the same whether the target is alive or dead, so it gives nothing away.
- Cancelled bounty: the target is checked at the end of the 24 hours (`is_true`). Location: "clear" is copied from the record at the cancel.
- **Giver's death:** until 1.1.0 a bounty failed through its status function and `on_fail` took goodwill
  (dynamic-task-givers-demise can't see such failures); a location task stayed open. Now both end as cancelled, also without an
  advance. `on_fail` runs without its goodwill effects (`without_penalty`), because its cleanup lets the giver offer work again.

**Settings** (section "Advance payment")

| **MCM** | Default | Range |
|---|---|---|
| `advance` switch | On | |
| `advance_share`, % of the pay | 40 | 10-50 |
| `advance_fee`, % of the advance | 20 | 0-50 |
| `advance_days`, game days to finish | 3 | 1-7 |

| Switch state | Advance |
|---|---|
| `advance` off | no new ones; open ones go on by the rules above |
| `enabled` off | open ones are written off (the tasks go back to the game) |
| `remote_report` off | asking and paying back only in person |
| `refuse_work` / `angry_clients` off | a default has no refusal of work / no heat, as for a lie |

**PDA Expanded** (optional, own version of that mod)
- API: script `imt_advance` (`remote_mode`, `remote_debts`, `ask_line`, `offer_text`, `take`, `pay_line`, `pay`); rules and texts stay here.
- Contacts: button "Advance" in the task row (row 476 wide, four buttons need 458); conversation with the giver's offer, then agree / decline
  (`MAX_REPLIES` = 3). A cancelled task has no row any more, so the giver gets a debt row with "Pay back" and stays in the list while the debt is open.
- Fatal Error's low-tier PDA (`pda_tier`) blocks both, as it blocks turning in.
- Better Tasklist: sum and deadline come with `task_info`, no change there.
- Without PDA Expanded: dialog in person, reminders as normal messages.

- Cancelling from PDA Expanded costs the game's normal goodwill (it runs `on_fail`), with or without an advance.

Not checked: `on_complete` of tasks changed by the taskboard; paying back in person after the giver's squad changed its leader.

## 14. Bounty target killed by someone else (Expand, 2026-12-22; built in 1.2.0, offline tests only)

Expand's rule: some time after the death the giver writes that somebody else got the target, and the job is cancelled. No pay, no
penalty, an advance is kept. The relation between killer and giver plays no role (dropped as too complicated).

Details:
- Replaces the rumour (section 3): same trigger and timer (`rec.rumour`), but the message comes from the giver and the task ends
  (`set_task_cancelled`; the covered tasks have no `on_cancel`). The two rumour sliders (**MCM**) set the delay under a new name
  (default 1-24 game hours, Expand).
- Until the message comes the job can still be reported: full pay, the truth check passes. The target's PDA works as always.
- A target the player or a companion hit before counts as the player's kill, also when someone else finished it: the job stays open.
- The message names the killer's faction when known (`npc_on_death_callback`), else a general text; one more line when an advance was
  paid. Three variants each (**fixed**).
- A target that vanished without a known killer ends the same way.
- Only bounties. A location records only that it is clear, not who cleared it, so it is reported and paid as today.
- Any open debt of the task is cleared, also after a missed deadline or a cancel.
- Giver dead: no message, the task ends without a penalty (section 13).
- `enabled` off: nothing happens, the task is a vanilla one. `advance` off: same rule, without the line about the advance.
