-- Offline tests for bargaining and threats (imt_bargain, its formulas in imt_rules; tools\lua-test.ps1 -Mod immersive-tasks).
local T = require("harness")

local function settings()
	local mcm = T.load_script("imt_mcm", { ui_mcm = { get = function() end } })
	mcm.load_settings()
	return mcm.cfg
end
local rules = T.load_script("imt_rules")

-- One job "a" handed in to giver 5 (a bandit of the simulation, alone); w.roll replaces the job's roll.
local function setup(opt)
	opt = opt or {}
	local w = { now = 100, goodwill = 0, paid = {}, state = { bargains = {}, angry = {} }, roll = 0, adds = {} }
	w.cfg = settings()
	for k, v in pairs(opt.cfg or {}) do w.cfg[k] = v end
	w.person = {
		id = 5, group_id = 65535,
		clsid = function() return opt.trader and "trader" or "stalker" end,
		section_name = function() return opt.section or "sim_default_bandit_1" end,
		rank = function() return opt.rank or 0 end,
	}
	w.tsk = { storyline = opt.storyline, inited_time = 50 }
	w.info = { a = w.tsk }
	local my_rules = setmetatable({ job_roll = function() return w.roll end }, { __index = rules })
	local stubs = {
		imt_rules = my_rules,
		imt_mcm = { cfg = w.cfg },
		imt_core = {
			raise_heat = function(f, n, why) w.heat = f .. n .. why end,
			dbg = function() end,
			grateful = function() return opt.saved and not w.over end,
			end_gratitude = function() w.over = true end,
			line_id = function(base, nature) return base .. nature end,
			get_state = function() return w.state end,
			now_h = function() return w.now end,
			to_hours = function(t) return t end,
			giver_person = function(id) return id == 5 and w.person or nil end,
			giver_faction = function() return opt.faction or "bandit" end,
			text = function(id, v) return id .. v.odds end,
		},
		game = { translate_string = function(id) return id end },
		game_difficulties = { get_eco_factor = function() return opt.eco or 1 end },
		db = { actor = { character_rank = function() return opt.my_rank or 0 end } },
		AC_ID = 0,
		clsid = { online_offline_group_s = "squad" },
		IsStalker = function(_, c) return c == "stalker" end,
		alife_object = function() return nil end,
		level = { object_by_id = function() return nil end },
		character_community = function() return "actor_stalker" end,
		get_actor_true_community = function() return "stalker" end,
		relation_registry = {
			community_goodwill = function() return w.goodwill end,
			community_relation = function() return opt.relation or 0 end,
		},
		ini_sys = { r_string_ex = function(_, _, key)
			return key == "rating" and "novice, 3499, trainee, 6499, experienced, 8999, professional" or "-3000, 3000"
		end },
		story_objects = { story_id_by_object_id = opt.story and { [5] = "wolf" } or {} },
		axr_companions = { list_actor_squad_by_id = function() return opt.companions or {} end },
		axr_task_manager = {
			get_first_finished_task = function() return "a" end,
			set_finished_task_complete = function() w.handed_in = true end,
		},
		dialog_manager = {
			dm_init_dynamic_task_completed_dialog = function() end,
			dm_init_sim_dynamic_task_completed_dialog = function() end,
			add_script_dialog = function(from, to) w.adds[#w.adds + 1] = from .. ">" .. to end,
			add_dialog = function(from, to) w.adds[#w.adds + 1] = from .. ">" .. to end,
		},
		task = { completed = 1, fail = 2 },
		task_manager = {
			task_ini = { r_string_ex = function() return opt.on_complete or "%=reward_random_money(6000:6000)%" end },
			get_task_manager = function() return { task_info = w.info } end,
			task_callback = function() if w.during then w.during() end end,
		},
		dialogs = { relocate_money = function(_, sum) w.paid[#w.paid + 1] = sum end },
		xr_effects = { fail_task_dec_goodwill = function(_, _, p) w.goodwill = w.goodwill - p[1] end },
		CreateTimeEvent = function(_, _, _, fn) w.event = fn end,
		printf = function() end,
	}
	w.stubs = stubs
	w.b = T.load_script("imt_bargain", stubs)
	stubs.imt_bargain = w.b
	w.b.on_game_start()
	-- the engine's part: effects pay during the callback, others one frame later, then the count ends
	w.complete = function(sum, later)
		w.during = function() if sum > 0 then stubs.dialogs.relocate_money(nil, sum, "in") end end
		stubs.task_manager.task_callback({ get_id = function() return "a" end }, 1)
		w.info.a = nil
		local over = w.event()
		if later then stubs.dialogs.relocate_money(nil, later, "in") end
		return over, w.event()
	end
	w.kinds = function()
		local t = {}
		for i, o in ipairs(w.b.options()) do t[i] = o.kind end
		return table.concat(t, ",")
	end
	w.last = function() return w.paid[#w.paid] end
	return w
end

T.test("formulas: the proposal's examples", function()
	local c = settings()
	local function near(a, b) T.ok(math.abs(a - b) < 0.005, a .. " ~ " .. b) end
	near(rules.bargain_chance(c, rules.goodwill_share(1000, 3000), 0, 0), 0.2625)
	near(rules.bargain_chance(c, rules.goodwill_share(2000, 2000), 0, 0), 0.375)
	near(rules.bargain_chance(c, 1, 0, 0), 0.6)
	near(rules.bargain_chance(c, 1, 0, 2), 0.4)
	near(rules.bargain_chance(c, 1, 7, 0), 0.9)
	near(rules.bargain_chance(c, 0, -7, 0), 0.05)
	near(rules.threat_chance(c, 0, -2), 0.15)
	near(rules.threat_chance(c, 7, 3), 0.8)
	c.threat_min, c.threat_max = 80, 5
	near(rules.threat_chance(c, 7, 3), 0.8)
end)

T.test("rank steps, extra pay, odds", function()
	local list = "novice, 3499, trainee, 6499, experienced"
	T.eq(rules.rank_step(0, list), 0)
	T.eq(rules.rank_step(3499, list), 1)
	T.eq(rules.rank_step(9999, list), 2)
	T.eq(rules.extra_pay(6000, 20, 5000), 1200)
	T.eq(rules.extra_pay(6070, 20, 5000), 1200)
	T.eq(rules.extra_pay(60000, 50, 5000), 5000)
	T.eq(rules.extra_pay(0, 50, 5000), 0)
	T.eq(rules.odds(0.6), "likely")
	T.eq(rules.odds(0.25), "risky")
	T.eq(rules.odds(0.24), "hopeless")
end)

T.test("the job's roll: always the same, spread evenly, two kinds apart", function()
	T.eq(rules.job_roll("task_1100b"), rules.job_roll("task_1100b"))
	local below, both, n = 0, 0, 4000
	for i = 1, n do
		local b, t = rules.job_roll("simulation_task_7" .. i .. "b"), rules.job_roll("simulation_task_7" .. i .. "t")
		T.ok(b >= 0 and b < 1)
		if b < 0.25 then below = below + 1 end
		if b < 0.5 and t < 0.5 then both = both + 1 end
	end
	T.ok(math.abs(below / n - 0.25) < 0.04, below / n)
	T.ok(math.abs(both / n - 0.25) < 0.06, both / n)
end)

T.test("bargain works: 20 % on top, no goodwill lost, the next one is harder", function()
	local w = setup()
	w.b.begin("a", 5)
	T.eq(w.kinds(), "bargain,threat")
	w.complete(6000)
	T.ok(w.b.try("bargain"):find("^st_imt_bargain_ok_"))
	T.eq(w.last(), 1200)
	T.eq(#w.paid, 2)
	T.eq(w.goodwill, 0)
	T.eq(w.heat, nil)
	T.eq(w.kinds(), "", "one try")
	T.eq(w.b.try("threat"), "st_imt_gone")
	T.eq(w.state.bargains[5].n, 1)
	w.info.a = w.tsk
	w.roll = 0.2 -- 26 % the first time, 16 % now
	w.b.begin("a", 5)
	T.ok(w.b.try("bargain"):find("^st_imt_bargain_fail_"))
	T.eq(w.goodwill, -50)
	w.now, w.goodwill = 100 + 72, 0
	w.b.begin("a", 5)
	T.ok(w.b.try("bargain"):find("^st_imt_bargain_ok_"), "forgotten after 3 days")
end)

T.test("threat: goodwill lost either way, no work only after a failure", function()
	local w = setup()
	w.b.begin("a", 5)
	w.complete(6000)
	T.ok(w.b.try("threat"):find("^st_imt_threat_ok_"))
	T.eq(w.last(), 3000)
	T.eq(w.goodwill, -150)
	T.eq(w.state.angry[5], nil)
	T.eq(w.heat, "bandit15st_imt_why_threat")
	w = setup()
	w.roll = 0.99
	w.b.begin("a", 5)
	w.complete(6000)
	T.ok(w.b.try("threat"):find("^st_imt_threat_fail_"))
	T.eq(#w.paid, 1)
	T.eq(w.goodwill, -150)
	T.eq(w.state.angry[5], 172)
	T.eq(w.heat, "bandit15st_imt_why_threat")
end)

T.test("an answer before the pay is known is paid when it is", function()
	local w = setup()
	w.b.begin("a", 5)
	w.b.try("bargain")
	T.eq(#w.paid, 0)
	w.complete(6000)
	T.eq(w.last(), 1200)
end)

T.test("in a dialog the extra comes with the answer line, once (it stood above the answer, 1.4.0 test run)", function()
	local w = setup()
	w.b.begin("a", 5)
	w.complete(6000)
	w.b.try("threat", true)
	T.eq(#w.paid, 1, "not before the answer")
	w.b.pay_won()
	T.eq(w.last(), 3000)
	w.b.pay_won()
	T.eq(#w.paid, 2, "once")
	w = setup()
	w.b.begin("a", 5)
	w.b.try("bargain", true)
	w.b.pay_won()
	T.eq(#w.paid, 0, "the pay is not known yet")
	w.complete(6000)
	T.eq(w.last(), 1200)
	T.eq(#w.paid, 2)
	w = setup()
	w.roll = 0.99
	w.b.pay_won()
	w.b.begin("a", 5)
	w.complete(6000)
	w.b.try("bargain", true)
	w.b.pay_won()
	T.eq(#w.paid, 1, "nothing won")
end)

T.test("the pay is counted for two frames; item money and later money are not", function()
	local w = setup()
	w.b.begin("a", 5)
	w.during = nil
	local first, second = w.complete(4000, 1000)
	T.eq(first, false)
	T.eq(second, true)
	w.stubs.dialogs.relocate_money(nil, 9000, "in")
	w.b.try("bargain")
	T.eq(w.last(), 1000)
	w = setup()
	w.b.begin("a", 5)
	w.stubs.task_manager.task_callback({ get_id = function() return "a" end }, 1)
	w.b.pay_uncounted(nil, 5000, "in")
	w.stubs.dialogs.relocate_money(nil, 2000, "in")
	w.event() w.event()
	w.b.try("bargain")
	T.eq(w.last(), 400)
end)

T.test("a job that paid nothing (yellow stash) offers nothing", function()
	local w = setup()
	w.b.begin("a", 5)
	w.complete(0)
	T.eq(w.kinds(), "")
end)

T.test("who and what: storylines, item jobs, traders, story characters, own faction", function()
	local function kinds(opt)
		local w = setup(opt)
		w.b.begin("a", 5)
		return w.kinds()
	end
	T.eq(kinds({ storyline = true }), "")
	T.eq(kinds({ on_complete = "%=reward_item(vodka) =reward_stash(true)%" }), "")
	T.eq(kinds({ on_complete = "%=fetch_reward_and_remove(a:0.8)%" }), "bargain,threat")
	T.eq(kinds({ trader = true }), "bargain")
	T.eq(kinds({ section = "bar_dolg_leader" }), "bargain")
	T.eq(kinds({ story = true }), "bargain")
	T.eq(kinds({ faction = "stalker" }), "bargain")
	T.eq(kinds({ cfg = { bargain = false } }), "threat")
	T.eq(kinds({ cfg = { threat = false } }), "bargain")
	T.eq(kinds({ cfg = { threat = false, bargain = false } }), "")
	local w = setup()
	w.b.begin("a", 99)
	T.eq(w.kinds(), "", "unknown giver")
end)

T.test("a loss that would make them hostile is not offered, economy factor included", function()
	local function kinds(goodwill, opt)
		local w = setup(opt)
		w.goodwill = goodwill
		w.b.begin("a", 5)
		return w.kinds()
	end
	T.eq(kinds(-849), "bargain,threat")
	T.eq(kinds(-850), "bargain")
	T.eq(kinds(-950), "")
	T.eq(kinds(-800, { eco = 1.5 }), "bargain")
	T.eq(kinds(-950, { cfg = { bargain_loss = 0, threat_loss = 0 } }), "bargain,threat")
end)

T.test("the game's dialogs: the deal opens before the job is handed in", function()
	local w = setup({ cfg = { show_odds = false } })
	w.stubs.axr_task_manager.set_finished_task_complete({ id = function() return 5 end }, true)
	T.ok(w.handed_in)
	T.eq(w.kinds(), "bargain,threat")
	T.eq(w.b.line("bargain"), "st_imt_bargain_say")
	w.cfg.show_odds = true
	T.eq(w.b.line("bargain"), "st_imt_bargain_say: st_imt_odds_risky")
	w.stubs.dialog_manager.dm_init_dynamic_task_completed_dialog({})
	T.eq(table.concat(w.adds, " "), "1>10 1>11 10>12 11>12 12>13")
end)

T.test("a threat ends a saved target's gratitude, won or lost; bargaining doesn't", function()
	for roll, line in pairs({ [0] = "st_imt_threat_ok_saved", [1] = "st_imt_threat_fail_saved" }) do
		local w = setup({ saved = true })
		w.roll = roll
		w.b.begin("a", 5)
		T.eq(w.b.try("threat"), line)
		T.ok(w.over)
	end
	local w = setup({ saved = true })
	w.b.begin("a", 5)
	T.ok(w.b.try("bargain"):find("st_imt_bargain_ok_", 1, true))
	T.eq(w.over, nil)
end)

return T.run()
