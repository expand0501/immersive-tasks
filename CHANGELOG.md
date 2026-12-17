# Changelog

## 0.1.1

- Search circle smaller: default radius 125 m instead of 150 m (MCM range 75-300 unchanged; a value saved in MCM stays).
- Location tasks: a report is judged once, at the truth check. Before, one empty moment at any time before the check
  (for example a squad on the move) made a false report pass.
- Automatic in-game tests 2026-12-17: suite passes except the circle at other zoom levels (not measured) and mutant
  locations (test setup); dialog lines tested with real clicks (`docs/history.md`). Not played by hand yet.

## 0.1.0

- First version: bounties and "clear the location" tasks with a search circle (Immersive) or last sightings (Hardcore).
- Hidden completion, report to the client, truth check with goodwill loss, target PDA as proof, asking around, rumours.
- MCM menu, English and Russian. Optional: Contract on Your Head.
- Automatic in-game tests passed on 2026-12-17 (`docs/history.md`); not played by hand yet.
