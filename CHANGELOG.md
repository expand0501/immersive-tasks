# Changelog

## 2.1.0

Automatic in-game test passed on 2026-12-24 (`docs/history.md`), plus offline tests; not played by hand.

- Targets you saved remember you. Once a target has paid both parts of a deal, they trust you as a client, know something about other targets more often (75 %) and take no fee for an advance. They show it in words only now and then, and once with a remark when you first talk to them again.
- Sent after the same person again, you can make another deal, but for half the bribe.
- Threatening them for more pay, or a later deal that comes out, ends it for good.
- MCM switch "Saved targets remember you", on by default. Deals finished before this version don't count.

## 2.0.0

Same files as 1.7.4, new version number only. Replaces the 1.7.4 release on GitHub.

## 1.7.4

Offline tests only, not run in game.

- Fixed: a lie about a bounty that came true because someone else killed the target also took an earlier lie to that faction off the record. It still costs nothing, but no longer makes up for anything.
- Texts: the hint of the proof bonus mentions the deal with the target; the readme no longer gives a fixed number of days without work after a failed threat (it depends on the preset).

## 1.7.3

Offline tests only, not run in game.

- Balance presets (Easy / Normal / Hard): search circle 100 / 150 / 200 m (was 150 / 200 / 300), goodwill lost for a threat 75 / 150 / 250 (Easy was 100), goodwill lost for failed bargaining 25 / 50 / 75 (Hard was 100). Circles of running jobs change too.
- The time before a client accepts a report no longer depends on the preset: 1 game hour in all of them (was 0 / 1 / 3). "Custom balance" still has the slider.

## 1.7.2

The MCM page is checked in game by Expand (2026-12-24); the rest by offline tests only.

- The sliders appear and disappear as soon as "Custom balance" is clicked, without Apply and reopening the page.
- The Default button resets hidden sliders too.

## 1.7.1

Offline tests only, not run in game.

- Fixed: "Custom balance" turned on after picking Easy or Hard now starts from that preset's values. The sliders came up with the Normal ones, so the balance changed without a word.

## 1.7.0

Offline tests only, not run in game.

- Clients have different characters: ordinary, trusting, suspicious or vengeful. It changes how soon you can report, how soon they check your story, how easily a lie comes out and what it costs. You can tell by what they say. MCM switch "Clients have different characters", on by default.
- Vengeful clients give no second chance after a lie.
- Clients remember you: a lie they catch or an advance you never pay back moves them one step from trusting through ordinary and suspicious to vengeful; three true reports in a row move them one step back. They say so. MCM switch "Clients' characters change", on by default; off, a person's character never changes.
- If you take a target's bribe but kill them before you report with their PDA, the report now counts as true: it makes up for an earlier lie and wins the client's trust.
- MCM hints and readmes say where a client's character changes the numbers; the hint of the fake proof chance names the right option ("Liars get no work").
- Internal: one list of goodwill penalties for all task endings.

## 1.6.6

Texts only.

- Readmes: "clear the location" reports are checked later too, not only bounties.

## 1.6.5

Offline tests only, not run in game.

- A job with an advance that fails now has to be paid back like a cancelled one. No debt for failures that aren't your fault (MCM "No loss for failures not your fault").

## 1.6.4

Offline tests only, not run in game.

- Fixed: current GAMMA can move a "clear the location" task to another place after you take it; the search circle and the checks now follow. If GAMMA cancels such a task, you no longer owe the advance back.
- Fixed: two deals with the same target no longer cost the goodwill twice when you kill them.
- Fixed: enemies who came to a place after its job was done are no longer kept online until you report.

## 1.6.3

Offline tests only, not run in game.

- Removed the mutant trophy: one kill was enough to be trusted at once.

## 1.6.2

Offline tests only, not run in game.

- When a faked death comes out, the target writes why the rest of the bribe isn't coming.

## 1.6.1

Offline tests only, not run in game.

- The mutant trophy is now in the mutant's loot window; you take it yourself.
- Killing a target who paid you costs 100 goodwill with their faction also after you got the whole bribe.

## 1.6.0

Offline tests only, not run in game.

- New: deal with the target. A bounty target that isn't hostile can pay you to fake their death (MCM switch; bribe, chance to be found out and chance of a contract come from the balance preset).
- New: mutant proof. Looting a mutant of a mutant job gives a trophy that works like a target's PDA (MCM switch).

## 1.5.1

- Credits in the readmes: Banjaji's Task Givers Demise. No gameplay changes.

## 1.5.0

In game (automatic runs): second chance, preset, asking around and a false location report pass; the squad list of location tasks pass. 1.4.0 was not released; its changes are part of this version.

- New: balance preset (Easy / Normal / Hard) in MCM. The sliders are hidden until "Custom balance" is on. Sliders you changed before don't count while it is off.
- New default search circle: 200 m (was 100). Running jobs keep their circle until the target leaves it.
- New: a false report of a "clear the location" task can come out (60 % on Normal; MCM switch). The job is done when the place was clear, or when the enemy squads you found there are gone.
- New: asking around. The target's own faction knows more often, and an answer makes the circle smaller.
- New: a second chance for a first bounty lie: half of the goodwill loss and 24 game hours to kill the target (MCM switch).
- MCM: the rank, group and limit sliders of bargaining and threats are gone; they stay at their former defaults.

## 1.4.0

Bargaining and threats were run in game by autotest, also with real clicks in the game's own dialog; the Contacts side was not.

- New: ask for more pay after any job that pays money, except storylines. One try per job, in person or in PDA Expanded's Contacts (needs 2.11.0): bargain (+20 %, works better with goodwill; a failure costs 50 goodwill) or threaten (+50 %, works better against lower ranks and smaller groups; always costs 150 goodwill, and after a failure that client has no work for you for 3 game days).
- Traders, mechanics, medics, leaders, story characters and your own faction can't be threatened. Neither line is offered when the goodwill loss would make the client hostile.
- With Contract on Your Head and "Angry clients" on, every threat adds a little heat (15; a first lie adds 40) and its own reason on the contract PDA.
- MCM: the main switch is now called "Immersive Assassination and Mutant Hunt Tasks"; it never covered the goodwill rules, bargaining or threats.
- Loading a save doesn't change the outcome. The dialogue shows the odds as a word.
- MCM: both have their own switch, and every chance, limit, pay and cost is a setting.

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
