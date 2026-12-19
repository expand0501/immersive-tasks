# Changelog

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
