# Changelog

## 1.3.0

The "not your fault" rule was run in game by autotest; the reward rule has offline unit tests only.

- New: a task of any kind that fails through nobody's fault costs no goodwill or reputation (Dynamic Task Givers Demise Remake, now built in). MCM switch, on by default. Such a failure of a task with an advance also leaves you the advance.
- New: a task reward changes only the paying faction's goodwill (same effect as No Good Deed Goes Punished Remake by Garbus). MCM switch, on by default.
- Disable Dynamic Task Givers Demise (and its Remake) and No Good Deed Goes Punished Remake.

## 1.2.1

Not tested in game (offline unit tests only).

- Advance: when the deadline is over, the client now asks whether the job is done and says when it will be closed, so you get a reminder 24 game hours before you lose the rest of the pay. The task description says the same.

## 1.2.0

Not tested in game (offline unit tests only).

- New: advance payment. Ask the client of a bounty or location task for part of the pay up front, in person or in PDA Expanded's Contacts (needs 2.10.0). It costs a fee and sets a deadline. After a missed deadline or a cancelled job you have 24 game hours to pay it back; otherwise it counts as a lie. MCM: switch, size (40 %), fee (20 %), deadline (3 game days).
- New: if someone else kills a bounty target, the client hears of it after 1-24 game hours (the former rumour settings) and calls the job off: no pay, no penalty, an advance is yours. Until then the job can still be reported. This replaces the rumour.
- A target you or a companion hit before counts as your kill, whoever finished it.
- If the client dies, the job is cancelled without a goodwill loss. Before, a bounty failed and cost goodwill, and a location task stayed open for good.

- Fixed: the search circle was cut off in a straight line where the next level's map begins. It is now placed inside the level; when it can't fit there, it is smaller for that task (at least half of the radius set in MCM). Only a target right at the edge of a map can still have a slightly cut circle.
- Cut circles in existing saves are placed again once after loading. Whole ones stay where they are.
- A new circle radius in MCM now places the circles again instead of only resizing them, so they always hold the target.
- New MCM defaults: search circle 100 m (was 125), sighting interval 15 s (was 30), shortest rumour delay 1 game hour (was 6), "Angry clients" on (was off; it only does something with Contract on Your Head). Values already saved in MCM stay as they are.

## 1.1.0

Not tested in game (offline unit tests only).

- New: report a covered task from the PDA (bounties and "clear the location" tasks), with PDA Expanded's Better Tasklist (Turn in button; with Better Contacts it is a conversation with the giver, without it an instant report and a message). New MCM switch "Report jobs from the PDA", on by default.
- The same rules as in person: report timer (too early: the giver refuses, no penalty), truth check of bounties, lie penalty. The button looks the same whatever happened to the target.
- The target's PDA can't be handed over this way: no bonus and no instant trust.
- PDA Expanded's reduced PDA reward applies to such a report. Without PDA Expanded nothing changes.

## 1.0.0

- First stable release. Same code as 0.1.2; only the version label changes.
- Debug log in MCM is off by default.
- Tested by the automatic in-game suite only (see 0.1.1 and 0.1.0 below); not played by hand yet.

## 0.1.2

- First public pre-release. Contains everything listed under 0.1.1 below (0.1.1 was never published).
- Not played by hand yet: tested by the automatic in-game suite only.

## 0.1.1

- Search circle smaller: default radius 125 m instead of 150 m (MCM range 75-300 unchanged; a value saved in MCM stays).
- Location tasks: no truth check any more. The report timer is the only check, so a report right after a load or map change can't be judged by a half-loaded world.
- Reporting: you no longer need to have been on the target's map. The report timer is the only condition.
- Report timer: default 1 game hour (was 2), so short night tasks can be reported before they fail.
- Fixed: a task from the PDA taskboard couldn't be reported after its giver died and the squad's leader took it over.
- Hardcore: your own companions no longer count as a squad that saw the target.
- Fixed: in Hardcore an answer about a dead target showed the time of its death. "Last seen" is now the time of the news.
- A target can't be asked about itself. Up to 10 bounties can be asked about (was 5).
- Mod switched off in MCM: active tasks get their normal description and "task updated" messages back.
- A lie no longer passes as true when the game language was changed before the truth check (tasks taken from now on).
- Contract on Your Head: an unknown save format of that mod is left alone.
- Fixed: location tasks never put a target PDA on a body. The first squad leader killed there now carries it, whether or
  not the place already counts as clear.
- Fixed: a "clear the location" task that ended while the enemies were still there kept their squad loaded at any distance until the next load. This includes a squad that left the place or was replaced by another one while the task ran.
- Fixed: no rumour came when someone else killed a target that you had hit before.
- PDA Expanded 2.6.3 and newer: its task list shows the search information too.
- Reporting a location: the client no longer says someone will look into it, because locations are never checked.
- Readmes: only bounties are checked later; target PDAs need no removal step (the mod takes them back with the task).
- The fixes of the code reviews of 2026-12-18 and 2026-12-19 (the points above) are not tested in game yet.
- Automatic in-game tests 2026-12-17: suite passes except the circle at other zoom levels (not measured) and mutant
  locations (test setup); dialog lines tested with real clicks (`docs/history.md`). Not played by hand yet.

## 0.1.0

- First version: bounties and "clear the location" tasks with a search circle (Immersive) or last sightings (Hardcore).
- Hidden completion, report to the client, truth check with goodwill loss, target PDA as proof, asking around, rumours.
- MCM menu, English and Russian. Optional: Contract on Your Head.
- Automatic in-game tests passed on 2026-12-17 (`docs/history.md`); not played by hand yet.
