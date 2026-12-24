-- Offline tests for 1.6: deal with the target (tools\lua-test.ps1 -Mod immersive-tasks).
local T = require("harness")

local rules = T.load_script("imt_rules")

local function world(data)
	local w = { now = 0, roll = 0, money = 0, lost = {}, tips = {}, heat = {}, items = {}, released = {}, callbacks = {},
		alive = true, gui = {}, conf = { threshold = 100, heat_mult = 2 } }
	w.cfg = { enabled = true, difficulty = 1, goodwill_mult = 1, check_max = 6, second_chance = true, report_timer = 1,
		refuse_work = true, angry_clients = true, deal = true, bribe = 100, fake_found = 50, contract_chance = 50, }
	local target = { clsid = function() return 1 end, section_name = function() return "sim" end, alive = function() return w.alive end,
		character_name_str = function() return "n" end }
	local giver = { clsid = function() return 1 end, section_name = function() return "giver" end, alive = function() return true end }
	local heat_list = {}
	w.env = T.load_script("imt_core", {
		math = setmetatable({ random = function(n) return n and 1 or w.roll end }, { __index = math }),
		task_status_functor = { assault_task_status_functor = function() end, bounty_task = function() end },
		task_functor = { assault_task_target_functor = function() end, general_bounty_task = function() end },
		imt_mcm = { cfg = w.cfg, MODE_CIRCLE = 1, MODE_SEEN = 2, load_settings = function() end },
		imt_rules = rules,
		imt_map = { level_of = function() end, empty_trash = function() end, drop_marker = function() end },
		imt_advance = {},
		game = { translate_string = function(id) return id end, CTime = function() return { set = function() end } end,
			get_game_time = function() return { diffSec = function() return w.now * 3600 end } end },
		db = { actor = { get_task = function() return {} end, position = function()
			return { distance_to_sqr = function(_, d) return d * d end } end }, storage = {} },
		task_manager = { task_callback = function() end, task_ini = { r_string_ex = function() return "=reward_money(3000)" end },
			get_task_manager = function() return { task_info = { a = {} }, set_task_completed = function() end } end },
		game_difficulties = { get_eco_factor = function() return 1 end },
		dialogs = { relocate_money = function(_, sum) w.money = w.money + sum end },
		news_manager = { relocate_item = function() end },
		alife_create_item = function(section) w.items[#w.items + 1] = section return { id = 100 + #w.items } end,
		alife_release = function() end,
		ui_mutant_loot = { GUI = w.gui },
		dynamic_news_helper = { send_tip = function(msg) w.tips[#w.tips + 1] = msg end },
		xr_effects = { fail_task_dec_goodwill = function(_, _, p) w.lost[#w.lost + 1] = p[1] end },
		relation_registry = { community_goodwill = function() return 0 end },
		coh_contracts = { api = { cfg = w.conf, heat = function() return heat_list end,
			add_heat = function(_, amount) w.heat[#w.heat + 1] = amount end } },
		alife_storage_manager = { get_state = function() return {} end },
		level = { object_by_id = function(id) return { section = function() return "imt_target_pda" end,
			parent = function() return { id = function() return 0 end } end } end },
		alife_object = function(id) return id == 2 and target or id == 3 and giver or nil end,
		IsStalker = function() return true end,
		character_community = function() return "stalker" end,
		clsid = { online_offline_group_s = 99 },
		AC_ID = 0,
		RegisterScriptCallback = function(name, fn) w.callbacks[name] = fn end,
		CreateTimeEvent = function() end, ResetTimeEvent = function() end, printf = function() end,
	})
	w.env.on_game_start()
	w.callbacks.load_state({ imt = data or { version = 2, tasks = { a = { id = "a", kind = "bounty", start = 0,
		faction = "dolg", enemy = "bandit", name = "n", target = 2, target_sec = "sim", name_id = "n", giver = 3,
		giver_sec = "giver" } } } })
	w.state = w.env.get_state()
	return w
end

local function check(w, hour)
	w.now = hour
	w.env.run_checks()
end

local function kill(w)
	w.callbacks.npc_on_death_callback({ id = function() return 2 end }, { id = function() return 0 end })
	w.alive = false
end

T.test("bribe: a third now, the rest later, in steps of 50", function()
	local first, second = rules.bribe(3000, 100)
	T.eq(first, 1000)
	T.eq(second, 2000)
	T.eq(rules.bribe(100, 50), 0)
end)

T.test("deal: PDA is proof without the timer; the second part is paid when nothing comes out", function()
	local w = world()
	w.roll = 0.9
	T.eq(w.env.make_deal("a"), true)
	T.eq(w.money, 1000)
	T.eq(w.env.make_deal("a"), false)
	T.eq(w.env.report("a", true), "pda")
	check(w, 23)
	T.eq(w.money, 1000)
	check(w, 73)
	T.eq(w.money, 3000)
	T.eq(#w.lost, 0)
end)

T.test("deal found out: double loss, no work, heat over the threshold", function()
	local w = world()
	w.env.make_deal("a")
	w.env.report("a", true)
	check(w, 73)
	T.eq(w.money, 1000)
	T.eq(w.tips[#w.tips], "st_imt_deal_caught_1")
	T.eq(w.lost[1], 300)
	T.eq(w.state.lies.dolg, 1)
	T.eq(w.state.refuse[3], 73 + 72)
	T.eq(w.heat[1], 65) -- (100 + 30) / heat_mult
	w = world()
	w.env.make_deal("a")
	w.cfg.contract_chance = 0
	w.env.report("a", true)
	check(w, 73)
	T.eq(w.heat[1], 80)
end)

T.test("deal then kill: the target's faction takes 100 once, no second part, no lie", function()
	local w = world()
	w.env.make_deal("a")
	w.env.report("a", true)
	kill(w)
	kill(w)
	T.eq(#w.lost, 1)
	T.eq(w.lost[1], 100)
	check(w, 73)
	T.eq(w.money, 1000)
	T.eq(w.state.lies.dolg, nil)
end)

T.test("deal, kill, then the PDA: a true report makes up for a lie; a kill after the report doesn't", function()
	for _, before in ipairs({ true, false }) do
		local w = world()
		w.state.lies.dolg = 2
		w.env.make_deal("a")
		if before then kill(w) end
		w.env.report("a", true)
		if not before then kill(w) end
		check(w, 73)
		T.eq(w.state.lies.dolg, before and 1 or 2)
		T.eq(w.money, 1000)
	end
end)

T.test("deal: killing the target after the second part is paid still costs 100", function()
	local w = world()
	w.roll = 0.9
	w.env.make_deal("a")
	w.env.report("a", true)
	check(w, 73)
	kill(w)
	kill(w)
	T.eq(#w.lost, 1)
	T.eq(w.lost[1], 100)
end)
T.test("two deals with one target: killing them costs the goodwill once", function()
	local rec = { kind = "bounty", start = 0, faction = "dolg", enemy = "bandit", name = "n", target = 2,
		target_sec = "sim", name_id = "n", giver = 3, giver_sec = "giver" }
	local a, b = { id = "a" }, { id = "b" }
	for k, v in pairs(rec) do a[k], b[k] = v, v end
	local w = world({ version = 2, tasks = { a = a, b = b } })
	w.env.task_manager.get_task_manager = function() return { task_info = { a = {}, b = {} }, set_task_completed = function() end } end
	T.eq(w.env.make_deal("a"), true)
	T.eq(w.env.make_deal("b"), true)
	kill(w)
	T.eq(#w.lost, 1)
end)
return T.run()
