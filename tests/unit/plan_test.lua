-- Offline tests for 1.5.0: balance preset, location lies, asking around, second chance (tools\lua-test.ps1 -Mod immersive-tasks).
local T = require("harness")

local rules = T.load_script("imt_rules")

local function settings(saved)
	local mcm = T.load_script("imt_mcm", { ui_mcm = { get = function(path) return saved[path:sub(5)] end } })
	mcm.load_settings()
	return mcm.cfg, mcm
end

T.test("preset: decides the sliders without custom_balance, saved ones don't count", function()
	local c = settings({ balance = "hard", radius = 75, extra_cap = 1000 })
	T.eq(c.radius, 200)
	T.eq(c.report_timer, 1) -- the same in every preset
	T.eq(c.extra_cap, 5000)
	T.eq(c.loc_found, 80)
	T.eq(c.bargain_rank, 5)
	c = settings({})
	T.eq(c.radius, 150)
	T.eq(c.report_timer, 1)
end)

T.test("preset: with custom_balance the sliders decide", function()
	local c = settings({ balance = "hard", custom_balance = true, radius = 75 })
	T.eq(c.radius, 75)
	T.eq(c.report_timer, 1) -- the slider's default, not the preset
end)

T.test("ask_chance, narrow_radius, found_chance", function()
	T.eq(rules.ask_chance(false), 0.35)
	T.eq(rules.ask_chance(true), 0.6)
	T.eq(rules.narrow_radius(200, 1), 150)
	T.eq(rules.narrow_radius(200, 9), 75)
	T.eq(rules.found_chance(60, 2), 0.4)
	T.eq(rules.found_chance(60, 9), 0.3)
end)

-- imt_core with the records of a save; w.now = game hours.
local function core(data, cfg)
	local w = { now = 0, lost = {}, tips = {}, callbacks = {}, roll = 0, squads = {}, smart = { squads = {} } }
	w.cfg = cfg or { enabled = true, difficulty = 1, goodwill_mult = 1, check_max = 6, second_chance = true, location_check = true,
		loc_found = 60, report_timer = 0, refuse_work = true }
	local person = { clsid = function() return 1 end, section_name = function() return "sim" end, alive = function() return w.target end,
		character_name_str = function() return "n" end, character_name = function() return "n" end }
	local giver = { clsid = function() return 1 end, section_name = function() return "giver" end, alive = function() return true end }
	w.target = true
	w.env = T.load_script("imt_core", {
		task_status_functor = { assault_task_status_functor = function() end, bounty_task = function() end },
		task_functor = { assault_task_target_functor = function() end, general_bounty_task = function() end },
		imt_mcm = { cfg = w.cfg, MODE_CIRCLE = 1, MODE_SEEN = 2, load_settings = function() end },
		imt_rules = rules,
		imt_map = { level_of = function() end, empty_trash = function() end, drop_marker = function() end },
		imt_advance = { tick = function() end, write_off = function() end },
		game = {
			translate_string = function(id) return id end,
			CTime = function() return { set = function() end } end,
			get_game_time = function() return { diffSec = function() return w.now * 3600 end } end,
		},
		db = { actor = { get_task = function() return {} end } },
		task_manager = { task_callback = function() end, get_task_manager = function()
			return { task_info = { a = {} }, set_task_completed = function() end }
		end },
		dialogs = { relocate_money = function() end },
		dynamic_news_helper = { send_tip = function(msg) w.tips[#w.tips + 1] = msg end },
		xr_effects = { fail_task_dec_goodwill = function(_, _, p) w.lost[#w.lost + 1] = p[1] end },
		relation_registry = { community_goodwill = function() return 0 end },
		alife_object = function(id)
			if id == 4 then return { position = {} } end
			if id == 2 then return person end
			if id == 3 then return giver end
			return w.squads[id]
		end,
		IsStalker = function() return true end,
		clsid = { online_offline_group_s = 99 },
		SIMBOARD = { smarts = { [4] = w.smart } },
		AC_ID = 0,
		RegisterScriptCallback = function(name, fn) w.callbacks[name] = fn end,
		CreateTimeEvent = function() end,
		ResetTimeEvent = function() end,
		printf = function() end,
	})
	w.env.on_game_start()
	w.callbacks.load_state({ imt = data })
	w.state = w.env.get_state()
	return w
end

local function run_checks(w, hour)
	w.now = hour
	w.env.run_checks()
end

local function bounty()
	return { id = "a", kind = "bounty", start = 0, faction = "bandit", name = "n", target = 2, target_sec = "sim", name_id = "n",
		giver = 3, giver_sec = "giver" }
end

T.test("second chance: half now, nothing more when the target dies in time", function()
	local w = core({ version = 2, tasks = { a = bounty() } })
	w.env.report("a")
	run_checks(w, 30)
	T.eq(w.lost[1], 75)
	T.eq(w.state.lies.bandit, 1)
	w.target = false
	run_checks(w, 60)
	T.eq(#w.lost, 1)
	T.eq(w.state.lies.bandit, nil)
	T.eq(#w.state.checks, 0)
end)

T.test("second chance: the other half when the target still lives; off = all at once", function()
	local w = core({ version = 2, tasks = { a = bounty() } })
	w.env.report("a")
	run_checks(w, 30)
	run_checks(w, 60)
	T.eq(w.lost[2], 75)
	T.eq(w.state.lies.bandit, 1)
	w = core({ version = 2, tasks = { a = bounty() } })
	w.cfg.second_chance = false
	w.env.report("a")
	run_checks(w, 30)
	T.eq(w.lost[1], 150)
end)

T.test("second chance: not for a check saved by 1.4.0", function()
	local check = { id = "a", due = 1, name = "n", name_id = "n", target = 2, target_sec = "sim", faction = "bandit", giver = 3, giver_sec = "giver" }
	local w = core({ version = 1, checks = { check } })
	run_checks(w, 2)
	T.eq(w.lost[1], 150)
end)

T.test("old circles are kept after the update", function()
	local old, older = bounty(), bounty()
	old.mode, old.full_radius = 1, 125
	older.id, older.mode = "b", 1
	local w = core({ version = 1, tasks = { a = old, b = older } })
	T.eq(w.state.tasks.a.base, 125)
	T.eq(w.state.tasks.b.base, 100)
	T.eq(w.state.version, 2)
end)

local function zone()
	return { id = "a", kind = "zone", start = 0, faction = "stalker", smart = 4, factions = { bandit = true }, giver = 3, giver_sec = "giver" }
end

local function squad(id, w, n)
	local s = { player_id = "bandit", away = 0, clsid = function() return 99 end, section_name = function() return "sq" end, npc_count = function() return n[1] end }
	s.position = { distance_to = function() return s.away end }
	w.squads[id], w.smart.squads[id] = s, true
	return s
end

T.test("location: done when the squads found there are gone, newcomers don't count", function()
	local w = core({ version = 2, tasks = { a = zone() } })
	local n = { 3 }
	squad(10, w, n)
	local rec = w.state.tasks.a
	w.env.list_squads(rec)
	squad(11, w, { 2 })
	w.env.watch_place(rec)
	T.eq(rec.done, nil)
	n[1] = 0
	w.env.watch_place(rec)
	T.eq(rec.done, true)
end)

-- 1.5.0, loc_list run 20261223-160424: a squad that only picked a new target was counted as gone 1 m from the place.
T.test("location: a squad off the list is gone only once it has moved away", function()
	local w = core({ version = 2, tasks = { a = zone() } })
	local s = squad(10, w, { 3 })
	local rec = w.state.tasks.a
	w.env.list_squads(rec)
	w.smart.squads[10] = nil
	s.away = 150
	w.env.watch_place(rec)
	T.eq(rec.done, nil)
	s.away = 151
	w.env.watch_place(rec)
	T.eq(rec.done, true)
end)

T.test("location: a false report comes out by the chance, a true one never", function()
	for _, case in ipairs({ { done = true, lost = 0 }, { loc_found = 100, lost = 1 }, { loc_found = 0, lost = 0 } }) do
		local rec = zone()
		rec.done = case.done
		local w = core({ version = 2, tasks = { a = rec } })
		w.cfg.loc_found = case.loc_found or 100
		rec.squads = {}
		w.env.report("a")
		run_checks(w, 30)
		T.eq(#w.lost, case.lost)
	end
end)

return T.run()
