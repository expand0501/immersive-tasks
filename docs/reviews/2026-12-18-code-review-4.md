# Immersive Tasks: code review 4 (2026-12-18)

Mod `immersive-tasks`, `src` at 0.1.1 (unreleased), commit `6a5ef2c`, clean working tree. Full read of the 6 scripts,
dialogs XML, ltx, English strings and readmes. Profiles: `Claude Test` (active); `G.A.M.M.A` for the wrapped functions
and the squad script. Static checks: `mod-check.ps1` 0 errors, 0 warnings; `lua-test.ps1` 8 of 8 pass. No in-game run.

**Update, same day:** findings 1, 2, 3 and 5 fixed in `src` 0.1.1, not run in game; new scenario `zone_pda`. Expand's decisions:
the PDA appears at the leader's death; finding 4 (gossip) is declined, it stays as it is. Line links show the state before the fixes.

No crash or save-corruption defect found. One feature doesn't work (finding 1); the readmes are wrong in two places.

## Findings

### 1. Location tasks never put a target PDA on a body (medium; verified by code reading, not run in game)

[imt_core.script:776](../../src/gamedata/scripts/imt_core.script:776), [:852](../../src/gamedata/scripts/imt_core.script:852)

- **Trigger:** any "clear the location" task against people.
- **Path:** `zone_kill` runs from `npc_on_death_callback` and asks `get_object_squad(npc)` for the victim's squad. By then
  the victim has left its squad:
  1. The engine handles the death on the server first: `xrServer_process_event.cpp:228` calls `game->on_death`, and only
     line 243 sends the event on to the client object, whose `Die` leads to `npc_on_death_callback`.
  2. The server part runs `se_stalker:on_death` → `squad:on_npc_death` → `remove_npc` → `unregister_member`, which sets
     `m_group_id = 0xffff` (`alife_online_offline_group.cpp:153`).
  3. `get_object_squad` returns nil for that id (`_g.script:2455`), so `zone_kill` returns at its first check.
- **Consequence:** `rec.last_kill` is never set and `put_pda` finds no body. For locations there is no proof, no +25 %, and
  no way around the report timer. Nothing is logged. Bounties aren't affected: they use the target's id.
- **Same in both profiles:** the winning `sim_squad_scripted.script` has this order in `Claude Test` ("FIX
  (sim_squad_scripted.script 139)") and in `G.A.M.M.A` ("ZCP 1.4 Balanced Spawns").
- **Why the tests missed it:** scenario `zone` uses an empty location, `mutant_zone` expects no PDA, `pda` tests a bounty.
- **Fix:** call `zone_kill` from `squad_on_npc_death(squad, se_npc, killer)`. It is sent before the member is removed, so
  squad and leader are still known. Use `se_npc.id`, `se_npc:section_name()`, `se_npc.position` and `map.level_of(se_npc)`.
- **Check:** new scenario: a human squad holds a location, kill all its members, wait for `done`. `rec.last_kill` must be the
  leader and `rec.pda` set. Inconclusive if the bodies are gone before `done`.

**Decision that comes with the fix:** the PDA is created only when the whole location counts as cleared (the game checks every
3 s), not when the leader dies. A leader who was looted during the fight gets the PDA afterwards, and nothing tells the player
to look again. Either create it at the leader's death (simple to find, but then it is proof before the place is clear) or keep
it and say so in the readme.

### 2. The readmes still say that every report is checked (medium, verified)

[README_EN.txt:14](../../src/README_EN.txt:14), the same paragraph in [README_RU.txt](../../src/README_RU.txt)

"Without the PDA the client checks your story some hours later" is true only for bounties since 0.1.1. Limit the sentence to
bounties in both files. The answer `st_imt_accept_2` ("I'll have someone look into it") is also used for locations; it can stay
as flavour or be kept for bounties.

### 3. The removal step "throw away any target PDA" can't be done (low, verified)

[README_EN.txt:26](../../src/README_EN.txt:26), the same step in `README_RU.txt`, [mod_system_imt.ltx](../../src/gamedata/configs/mod_system_imt.ltx)

The item has `quest_item = true`, and the winning inventory script allows neither dropping nor moving such an item
(`ui_inventory.script:655`, `:2040`, UI Rework G.A.M.M.A. Style). The step isn't needed either: `drop_record` releases the PDA
when its task ends. Remove it from both readmes.

### 4. The game's own gossip gives away a living target (low, inference for how often it appears)

`DynamicNewsManager:GossipBounty` (winner in `Claude Test`: UDE_RUS_4, `dynamic_news_manager.script:2254`; also in vanilla) posts
the name and place of an active bounty target, but only while that target is online and alive. In Hardcore this is fresher than
"last seen". It names nobody after the death, so it doesn't confirm a kill. It can be accepted as a rumour; blocking it would
need another wrapper. Expand decides.

### 5. Leftovers of the removed location check (nit, verified)

- [imt_core.script:247](../../src/gamedata/scripts/imt_core.script:247): `rec.scripted` is written and never read.
- [imt_core.script:700](../../src/gamedata/scripts/imt_core.script:700): the comment describes judging a location; only
  bounties get there.
- `st_imt_lie_zone_*`: 9 unused strings in each language (`docs\notes.md` already says so).

## Checked, no problem found

- **Review 3:** finding 1 (location lie judged by a half-loaded world) is gone with the location check; finding 2 (night hunt) is
  eased by the 1 hour timer. A location check saved by an earlier build counts as true and does no harm.
- **Wrapped functions:** bounty and assault functions are won by 463- Tasks QoL Pack in both profiles. PDA Expanded replaces
  only `xr_effects.setup_bounty_task` and still fills `bounties_by_id`, which is what the mod reads.
- **Giver checks:** `is_task_giver_valid` accepts squads and traders; `punish` can't run without a giver id.
- **Goodwill pattern:** the reward's `complete_task_inc_goodwill(amount : faction)` order matches `giver_faction`.
- **Records:** removing entries while looping, the state after a load, the marker trash list, switching the mod off and on.
- **Cost:** the 2 s tick, the per-frame scan limit and the death callback are small.

## Recommended order

1. Finding 1 with its scenario, after Expand decides when the PDA appears.
2. Findings 2, 3 and 5 in the same version.
3. Run suite `imt`: the fixes of review 2 (`new_giver`, `dead_time`) have no recorded run yet.

## Not covered

In-game behavior, wording of the Russian strings, the circle texture, a real map change, removal from a save, mutant locations,
Contract on Your Head's own code.
