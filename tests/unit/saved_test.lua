-- Offline tests for 2.1: saved targets remember the player (tools\lua-test.ps1 -Mod immersive-tasks).
local T = require("harness")

local rules = T.load_script("imt_rules")

local function world(data)
	local w = { now = 0, roll = 0, money = 0, lost = {}, tips = {}, heat = {}, items = {}, released = {}, callbacks = {},
		alive = true, gui = {}, conf = { threshold = 100, heat_mult = 2 } }
	w.cfg = { enabled = true, difficulty = 1, goodwill_mult = 1, check_max = 6, second_chance = true, report_timer = 1,
		refuse_work = true, angry_clients = true, deal = true, bribe = 100, fake_found = 50, contract_chance = 50,
		grateful = true, personality = true, personality_change = true, location_check = true,
		advance = true, advance_share = 40, advance_fee = 20, advance_days = 3 }
	local target = { id = 2, clsid = function() return 1 end, section_name = function() return "sim" end, alive = function() return w.alive end,
		character_name_str = function() return "n" end }
	local giver = { id = 3, character_name_str = function() return "g" end, clsid = function() return 1 end, section_name = function() return "giver" end, alive = function() return true end }
	local heat_list = {}
	w.env = T.load_script("imt_core", {
		math = setmetatable({ random = function(n) return n and 1 or w.roll end }, { __index = math }),
		task_status_functor = { assault_task_status_functor = function() end, bounty_task = function() end },
		task_functor = { assault_task_target_functor = function() end, general_bounty_task = function() end },
		imt_mcm = { cfg = w.cfg, MODE_CIRCLE = 1, MODE_SEEN = 2, load_settings = function() end },
		imt_rules = rules,
		imt_map = { level_of = function() end, empty_trash = function() end, drop_marker = function() end,
			create_marker = function() end },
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

local function job(id, giver, target)
	return { id = id, kind = "bounty", start = 0, faction = "dolg", enemy = "bandit", name = "n", target = target, target_sec =
		target == 2 and "sim" or "giver", name_id = target == 2 and "n" or "g", giver = giver, giver_sec = giver == 2 and "sim" or "giver" }
end

-- A world in which the deal with person 2 held (hour 73).
local function saved_world(nature)
	rules.nature = function() return nature or "ordinary" end
	local w = world()
	w.roll = 0.9
	w.env.make_deal("a")
	T.eq(w.env.grateful(2), nil, "not before the second part")
	w.env.report("a", true)
	w.state.tasks.a = nil
	check(w, 200)
	T.ok(w.env.grateful(2), "after it")
	return w
end

local npc = { id = function() return 2 end }

T.test("a saved target is a trusting client, whatever they were; a lie moves them to ordinary", function()
	local w = saved_world("vengeful")
	w.state.clients["sim|n"] = { nature = "suspicious", honest = 0 }
	local rec = job("b", 2, 3)
	T.eq(w.env.nature_of(rec), "trusting")
	w.env.remember(rec, false)
	T.eq(w.env.nature_of(rec), "trusting")
	w.env.remember(rec, true)
	T.eq(w.env.nature_of(rec), "ordinary")
	w.env.remember(rec, true)
	T.eq(w.env.nature_of(rec), "suspicious")
	T.ok(w.env.grateful(2), "the rest stays")
end)

T.test("switches: personality off = ordinary; grateful off = like anyone", function()
	local w = saved_world("vengeful")
	local rec = job("b", 2, 3)
	w.cfg.personality = false
	T.eq(w.env.nature_of(rec), "ordinary")
	T.ok(w.env.grateful(2))
	w.cfg.personality, w.cfg.grateful = true, false
	T.eq(w.env.nature_of(rec), "vengeful")
	T.eq(w.env.grateful(2), nil)
end)

T.test("words of thanks: once in 72 h, other lines between", function()
	local w = saved_world()
	T.eq(w.env.answer_text("bounty", "ok", "trusting", 2), "st_imt_accept_saved_1")
	T.eq(w.env.answer_text("bounty", "ok", "trusting", 2), "st_imt_accept_trusting_1")
	w.now = w.now + 71
	T.eq(w.env.may_thank(2), false)
	w.now = w.now + 1
	T.eq(w.env.answer_text("bounty", "early", "trusting", 2), "st_imt_refuse_early_trusting_1")
	T.eq(w.env.may_thank(2), true)
	T.eq(w.env.answer_text("bounty", "ok", "trusting", nil), "st_imt_accept_trusting_1")
	T.eq(w.env.answer_text("bounty", "ok", "trusting", 3), "st_imt_accept_trusting_1")
end)

T.test("asking: 75 percent, also about their own faction", function()
	T.eq(rules.ask_chance(false, true), 0.75)
	T.eq(rules.ask_chance(true, true), 0.75)
	T.eq(rules.ask_chance(true, nil), 0.6)
	T.eq(rules.ask_chance(false, nil), 0.35)
	local w = saved_world()
	w.cfg.difficulty = 2 -- no circle to compute
	w.state.tasks.b = job("b", 3, 3)
	w.state.tasks.b.marker = 1
	w.roll = 0.74
	T.eq(w.env.ask(npc, "b"), true)
	w.roll = 0.75
	T.eq(w.env.ask(npc, "b"), false)
	w.roll = 0.74
	w.env.end_gratitude(2)
	T.eq(w.env.ask(npc, "b"), false)
end)

local function second_deal(w)
	w.state.tasks.a = job("a", 3, 2)
	return w.env.deal_offer("a")
end

T.test("sent after them again: half the bribe, also after a threat; full when switched off", function()
	local w = saved_world()
	T.eq(second_deal(w), 500)
	T.eq(select(2, second_deal(w)), 1000)
	w.env.end_gratitude(2)
	T.eq(second_deal(w), 500)
	T.eq(w.env.grateful(2), nil)
	w.cfg.grateful = false
	T.eq(second_deal(w), 1000)
end)

T.test("a second deal that comes out ends it; a third that holds doesn't bring it back", function()
	local w = saved_world()
	second_deal(w)
	w.env.make_deal("a")
	w.roll = 0
	w.env.report("a", true)
	w.state.tasks.a = nil
	check(w, 400)
	T.eq(w.env.grateful(2), nil)
	T.ok(w.env.saved_target(2))
	second_deal(w)
	w.env.make_deal("a")
	w.roll = 0.9
	w.env.report("a", true)
	check(w, 600)
	T.eq(w.env.grateful(2), nil)
end)

T.test("a first deal that came out: nothing owed; a later one that holds counts", function()
	rules.nature = function() return "ordinary" end
	local w = world()
	w.env.make_deal("a")
	w.env.report("a", true)
	check(w, 200)
	T.eq(w.env.saved_target(2), nil)
	second_deal(w)
	w.env.make_deal("a")
	w.roll = 0.9
	w.env.report("a", true)
	check(w, 400)
	T.ok(w.env.grateful(2))
end)

T.test("a threat or a known lie before the second part, or with the switch off, counts too", function()
	rules.nature = function() return "ordinary" end
	for _, what in ipairs({ "threat", "lie" }) do
		local w = world()
		w.roll = 0.9
		w.env.make_deal("a")
		if what == "threat" then w.env.end_gratitude(2) else w.env.remember(job("b", 2, 3), true) end
		w.env.report("a", true)
		check(w, 200)
		T.ok(w.env.saved_target(2))
		T.eq(w.env.grateful(2) ~= nil, what == "lie")
		T.eq(w.env.nature_of(job("b", 2, 3)), what == "lie" and "suspicious" or "ordinary")
	end
	local w = saved_world()
	w.cfg.grateful = false
	w.env.end_gratitude(2)
	w.cfg.grateful = true
	T.eq(w.env.grateful(2), nil)
end)

T.test("save and load keep it; a dead person is forgotten; old saves have none", function()
	local w = saved_world()
	local m = {}
	w.callbacks.save_state(m)
	w.callbacks.load_state(m)
	T.ok(w.env.grateful(2))
	w.alive = false
	w.callbacks.save_state(m)
	T.eq(#m.imt.spared, 0)
	w = world({ version = 2, tasks = {}, spared = { { target = 2, target_sec = "sim", name_id = "n", faction = "bandit" } } })
	T.eq(w.env.grateful(2), nil)
end)

T.test("advance: no fee; thanks once, then the line that names no cost", function()
	local w = saved_world()
	w.state.tasks.a = job("a", 2, 3)
	w.state.lies.dolg = nil
	local adv = T.load_script("imt_advance", {
		imt_core = w.env, imt_rules = rules, imt_mcm = { cfg = w.cfg }, AC_ID = 0,
		math = setmetatable({ random = function(n) return n end }, { __index = math }),
		game = { translate_string = function(id) return id == "st_imt_gone" and id or id .. "|$sum|$owed" end },
		relation_registry = { community_goodwill = function() return 1000 end },
		game_difficulties = { get_eco_factor = function() return 1 end },
		task_manager = { task_ini = { r_string_ex = function() return "=reward_money(3000)" end } },
		dialogs = { relocate_money = function() end }, db = { actor = {} }, printf = function() end,
	})
	local text = function(id, v) return id .. "|" .. v.sum .. "|" .. v.owed end
	w.env.text = text
	T.eq(select(2, adv.offer_text("a")), "st_imt_adv_offer_saved_1|1200|1200")
	T.eq(select(2, adv.offer_text("a")), "st_imt_adv_offer_1|1200|1200")
	adv.take("a")
	T.eq(w.state.tasks.a.adv.fee, 0)
	w.state.tasks.a.adv = nil
	w.env.end_gratitude(2)
	T.eq(select(2, adv.offer_text("a")), "st_imt_adv_offer_3|1200|1440")
end)

T.test("the remark: once, after the second part, counts as thanks; not when it is over", function()
	local w = world()
	w.roll = 0.9
	w.env.make_deal("a")
	T.eq(w.env.owes_remark(2), false)
	w = saved_world()
	T.eq(w.env.owes_remark(2), true)
	w.env.remark_made(2)
	T.eq(w.env.owes_remark(2), false)
	T.eq(w.env.may_thank(2), false)
	w = saved_world()
	w.env.end_gratitude(2)
	T.eq(w.env.owes_remark(2), false)
end)

-- The game's own dialog_manager with a small engine: phrases in the order they were added, asked in that order.
T.test("greeting: exactly the remark once, then the game's greetings; never nothing", function()
	local w = saved_world()
	local wounded, G = false, {}
	local graph
	local dm = {}
	function dm.add_dialog(parent, id, text, cond, act) graph[#graph + 1] = { parent = parent, id = id, cond = cond, act = act } return {} end
	function dm.add_script_dialog(...) dm.add_dialog(...) end
	function dm.init_hello_dialogs()
		dm.add_dialog(0, 1, "")
		dm.add_dialog(1, 5, "a", "dialog_manager.precondition_hello_dialogs")
		dm.add_dialog(1, 6, "b", "dialog_manager.precondition_hello_dialogs")
	end
	function dm.precondition_hello_dialogs() return true end
	local original = dm.precondition_hello_dialogs
	local function load_dialogs()
		dm.precondition_hello_dialogs = original
		G.dialog_manager = dm
		G.imt_dialog = T.load_script("imt_dialog", { this = {}, dialog_manager = dm, imt_core = w.env, imt_bargain = {}, imt_advance = {},
			dialogs = { who_is_npc = function(a, b) return a:id() == 0 and b or a end, is_wounded = function() return wounded end },
			game = { translate_string = function(id) return id end }, RegisterScriptCallback = function() end, printf = function() end })
		G.imt_dialog.on_game_start()
	end
	local actor = { id = function() return 0 end }
	local function call(name) local m, f = name:match("(.+)%.(.+)") return G[m][f] end
	local function greet(who)
		local ids, acts = {}, {}
		for _, p in ipairs(graph) do
			if p.parent == 1 and (not p.cond or call(p.cond)(who, actor, "hello_dialog", "1", p.id)) then
				ids[#ids + 1] = tostring(p.id)
				if p.act then acts[#acts + 1] = p.act end
			end
		end
		for _, act in ipairs(acts) do call(act)(who, actor) end
		return table.concat(ids, ",")
	end
	local other = { id = function() return 3 end }
	graph = {}
	load_dialogs()
	local add = dm.add_dialog
	dm.init_hello_dialogs()
	T.eq(dm.add_dialog, add, "add_dialog is put back")
	T.eq(greet(other), "5,6")
	wounded = true
	T.eq(greet(npc), "5,6")
	wounded = false
	T.eq(greet(npc), "imt_remark")
	T.eq(greet(npc), "5,6")
	-- a save loaded in the same session: new scripts, the old graph
	w.state.spared[1].met = nil
	load_dialogs()
	T.eq(greet(npc), "imt_remark")
	T.eq(greet(npc), "5,6")
	-- a graph built without us
	w.state.spared[1].met = nil
	graph = { { parent = 1, id = 5, cond = "dialog_manager.precondition_hello_dialogs" } }
	T.eq(greet(npc), "5")
	T.eq(G.imt_dialog.remark_text(), "st_imt_remark_saved_1")
end)

return T.run()
