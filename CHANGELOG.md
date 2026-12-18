# Changelog

## 0.1.1

- Search circle smaller: default radius 125 m instead of 150 m (MCM range 75-300 unchanged; a value saved in MCM stays).
- Location tasks: no truth check any more. The report timer is the only check, so a report right after a load or map change can't be judged by a half-loaded world.
- Report timer: default 1 game hour (was 2), so short night tasks can be reported before they fail.
- Fixed: a task from the PDA taskboard couldn't be reported after its giver died and the squad's leader took it over.
- Fixed: in Hardcore an answer about a dead target showed the time of its death. "Last seen" is now the time of the news.
- A target can't be asked about itself. Up to 10 bounties can be asked about (was 5).
- Mod switched off in MCM: active tasks get their normal description and "task updated" messages back.
- A lie no longer passes as true when the game language was changed before the truth check (tasks taken from now on).
- Contract on Your Head: an unknown save format of that mod is left alone.
- The fixes of the second code review (2026-12-18, the points above) are not tested in game yet.
- Automatic in-game tests 2026-12-17: suite passes except the circle at other zoom levels (not measured) and mutant
  locations (test setup); dialog lines tested with real clicks (`docs/history.md`). Not played by hand yet.

## 0.1.0

- First version: bounties and "clear the location" tasks with a search circle (Immersive) or last sightings (Hardcore).
- Hidden completion, report to the client, truth check with goodwill loss, target PDA as proof, asking around, rumours.
- MCM menu, English and Russian. Optional: Contract on Your Head.
- Automatic in-game tests passed on 2026-12-17 (`docs/history.md`); not played by hand yet.
