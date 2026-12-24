-- Offline tests for 1.7: client personality (tools\lua-test.ps1 -Mod immersive-tasks).
local T = require("harness")

local rules = T.load_script("imt_rules")
local nature = "ordinary"
rules.nature = function(key) T.eq(key, "giver|g") return nature end

local function world(data)
	local w = { now = 0, roll = 0, money = 0, lost = {}, tips = {}, heat = {}, items = {}, released = {}, callbacks = {},
		alive = true, gui = {}, conf = { threshold = 100, heat_mult = 2 } }
	w.cfg = { enabled = true, difficulty = 1, goodwill_mult = 1, check_max = 6, second_chance = true, report_timer = 1,
		refuse_work = true, angry_clients = true, deal = true, bribe = 100, fake_found = 50, contract_chance = 50,
		personality = true, location_check = true, loc_found = 60 }
	local target = { clsid = function() return 1 end, section_name = function() return "sim" end, alive = function() return w.alive end,
		character_name_str = function() return "n" end }
	local giver = { clsid = function() return 1 end, section_name = function() return "giver" end, alive = function() return true end,
		character_name_str = function() return "g" end }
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


local function world_of(name, kind)
	nature = name
	local w = world()
	w.state.tasks.a.kind = kind or "bounty"
	w.env.watch_place = function() end
	return w
end

T.test("switch off, or a giver who is no person: ordinary", function()
	local w = world_of("vengeful")
	T.eq(w.env.nature_of(w.state.tasks.a), "vengeful")
	w.cfg.personality = false
	T.eq(w.env.nature_of(w.state.tasks.a), "ordinary")
	w.cfg.personality = true
	T.eq(w.env.nature_of({ giver = 77, giver_sec = "x" }), "ordinary")
	T.eq(w.env.nature_of({}), "ordinary")
	w.env.IsStalker = function() return false end
	w.env.IsTrader = function() return true end
	T.eq(w.env.nature_of(w.state.tasks.a), "vengeful")
	w.env.IsTrader = function() return false end
	T.eq(w.env.nature_of(w.state.tasks.a), "ordinary")
end)

T.test("report timer: half for the trusting, double for the suspicious", function()
	for name, hours in pairs({ ordinary = 1, trusting = 0.5, suspicious = 2, vengeful = 1 }) do
		local w = world_of(name)
		w.now = hours - 0.01
		T.eq(w.env.report("a", false), "early")
		w.now = hours
		T.eq(w.env.report("a", false), "ok")
	end
end)

T.test("check delay: 6 h x1.5 and x0.5", function()
	for name, hours in pairs({ ordinary = 6, trusting = 9, suspicious = 3, vengeful = 6 }) do
		local w = world_of(name)
		w.now = 10
		w.env.report("a", false)
		T.eq(w.state.checks[1].due, 10 + hours)
	end
end)

T.test("false location report: 40 / 60 / 80 %", function()
	for name, chance in pairs({ trusting = 0.4, ordinary = 0.6, suspicious = 0.8 }) do
		for _, side in ipairs({ -0.01, 0.01 }) do
			local w = world_of(name, "zone")
			w.now, w.roll = 10, chance + side
			w.env.report("a", false)
			T.eq(w.state.checks[1].found, side < 0)
		end
	end
end)

T.test("vengeful: no second chance, 1.5 times the loss", function()
	local w = world_of("vengeful")
	w.now = 10
	w.env.report("a", false)
	check(w, 17)
	T.eq(w.tips[1], "st_imt_lie_bounty_vengeful_1")
	T.eq(w.lost[1], 225)
	T.eq(#w.state.checks, 0)
end)

T.test("suspicious: second chance, and its end has the ordinary lines", function()
	local w = world_of("suspicious")
	w.now = 10
	w.env.report("a", false)
	check(w, 14)
	T.eq(w.tips[1], "st_imt_second_1")
	check(w, 39)
	T.eq(w.tips[2], "st_imt_lie_bounty_neutral_1")
	T.eq(w.lost[1] + w.lost[2], 150)
end)

T.test("fake proof: the vengeful client's contract chance is 70 %", function()
	for roll, heat in pairs({ [0.69] = 65, [0.71] = 80 }) do
		local w = world_of("vengeful")
		w.env.make_deal("a")
		w.env.report("a", true)
		w.roll = roll
		check(w, 73)
		T.eq(w.tips[1], "st_imt_fake_vengeful_1")
		T.eq(w.lost[1], 450)
		T.eq(w.heat[1], heat)
	end
end)

T.test("lines: proof has no nature; an unchecked location announces no check", function()
	local w = world_of("suspicious")
	T.eq(w.env.answer_text("bounty", "early", "suspicious"), "st_imt_refuse_early_suspicious_1")
	T.eq(w.env.answer_text("bounty", "pda", "suspicious"), "st_imt_accept_pda_1")
	T.eq(w.env.answer_text("zone", "ok", "suspicious"), "st_imt_accept_suspicious_1")
	w.cfg.location_check = false
	T.eq(w.env.answer_text("zone", "ok", "suspicious"), "st_imt_accept_zone_suspicious_1")
	T.eq(w.env.answer_text("bounty", nil, "suspicious"), "st_imt_gone")
end)

T.test("every line of every nature exists in both languages", function()
	for _, lang in ipairs({ "eng", "rus" }) do
		local f = assert(io.open("mods/immersive-tasks/src/gamedata/configs/text/" .. lang .. "/st_imt.xml", "rb"))
		local xml = f:read("*a")
		f:close()
		for name in pairs(rules.NATURES) do
			for _, base in ipairs({ "report_which", "adv_taken", "refuse_early", "accept", "accept_zone", "lie_bounty", "lie_zone", "fake" }) do
				for n = 1, name == "ordinary" and 0 or 2 do
					local id = string.format("st_imt_%s_%s_%d", base, name, n)
					T.ok(xml:find('id="' .. id .. '"', 1, true), lang .. " " .. id)
				end
			end
		end
	end
end)
local function changing(name)
	local w = world_of(name)
	w.cfg.personality_change = true
	return w
end

T.test("history: a lie is a step worse, three true reports a step better, within the scale", function()
	local function step(nature, honest, lied) local a, b = rules.client_history(nature, honest, lied) return a .. " " .. b end
	T.eq(step("ordinary", 2, true), "suspicious 0")
	T.eq(step("vengeful", 0, true), "vengeful 0")
	T.eq(step("ordinary", nil, false), "ordinary 1")
	T.eq(step("ordinary", 2, false), "trusting 0")
	T.eq(step("trusting", 2, false), "trusting 0")
end)

T.test("a caught lie: judged by who they were, then a step worse", function()
	local w = changing("ordinary")
	w.now = 10
	w.cfg.second_chance = false
	w.env.report("a", false)
	check(w, 17)
	T.eq(w.lost[1], 150)
	T.eq(w.env.nature_of({ giver = 3, giver_sec = "giver" }), "suspicious")
	T.eq(w.tips[2], "st_imt_turn_worse_1")
end)

T.test("second chance: one step, and the second half costs what the first did", function()
	local w = changing("suspicious")
	w.now = 10
	w.env.report("a", false)
	check(w, 14)
	check(w, 39)
	T.eq(w.lost[1], w.lost[2])
	T.eq(w.state.clients["giver|g"].nature, "vengeful")
end)

T.test("third true report in a row wins a step; off: nothing is kept or used", function()
	local w = changing("ordinary")
	w.state.clients["giver|g"] = { honest = 2 }
	w.now = 10
	w.env.remember(w.state.tasks.a, false)
	T.eq(w.state.clients["giver|g"].nature, "trusting")
	T.eq(w.tips[1], "st_imt_turn_better_1")
	w.cfg.personality_change = false
	T.eq(w.env.nature_of(w.state.tasks.a), "ordinary")
	w.env.remember(w.state.tasks.a, true)
	T.eq(w.state.clients["giver|g"].nature, "trusting")
end)

T.test("an earlier lie: only a true report or a kept second chance takes it off", function()
	-- lied: the target is alive at the report; old: a check saved before the report's truth was kept
	for _, case in ipairs({ { lied = true, left = 1 }, { lied = false }, { lied = true, old = true } }) do
		local w = changing("ordinary")
		w.state.lies.dolg = 1
		w.now = 10
		w.alive = case.lied
		w.env.report("a", false)
		if case.old then w.state.checks[1].lied = nil end
		w.alive = false
		check(w, 17)
		T.eq(w.state.lies.dolg, case.left)
		T.eq(#w.lost, 0)
	end
	local w = changing("ordinary")
	w.now = 10
	w.env.report("a", false)
	check(w, 17) -- caught, second chance
	T.eq(w.state.lies.dolg, 1)
	w.alive = false
	check(w, 60)
	T.eq(w.state.lies.dolg, nil)
end)

T.test("a lie that someone else made true wins no trust", function()
	local w = changing("ordinary")
	w.state.clients["giver|g"] = { honest = 2 }
	w.now = 10
	w.env.report("a", false)
	w.alive = false
	check(w, 17)
	T.eq(w.state.clients["giver|g"].honest, 2)
end)

T.test("deal, then dead: wins trust only when dead at the report", function()
	for _, before in ipairs({ true, false }) do
		local w = world_of("ordinary")
		w.cfg.personality_change = true
		w.state.clients["giver|g"] = { honest = 2 }
		w.env.make_deal("a")
		if before then kill(w) end
		T.eq(w.env.report("a", true), "pda")
		if not before then kill(w) end
		check(w, 73)
		T.eq(w.state.clients["giver|g"].nature, before and "trusting" or nil)
		T.eq(w.state.clients["giver|g"].honest, before and 0 or 2)
	end
end)

T.test("lines for a change exist in both languages", function()
	for _, lang in ipairs({ "eng", "rus" }) do
		local f = assert(io.open("mods/immersive-tasks/src/gamedata/configs/text/" .. lang .. "/st_imt.xml", "rb"))
		local xml = f:read("*a")
		f:close()
		for _, way in ipairs({ "worse", "better" }) do
			for n = 1, 2 do T.ok(xml:find('id="st_imt_turn_' .. way .. "_" .. n .. '"', 1, true), lang .. " " .. way) end
		end
	end
end)

return T.run()
