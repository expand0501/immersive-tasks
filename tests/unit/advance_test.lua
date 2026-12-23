-- Offline tests for the advance payment and for jobs called off (imt_advance, imt_core; tools\lua-test.ps1 -Mod immersive-tasks).
local T = require("harness")

-- One running bounty "a" of giver 5 (faction csky); hour(h) moves the clock and runs the mod's tick.
local function setup(kind)
	local w = { now = 10, money = 1000, goodwill = 1200, tips = {}, cb = {}, events = {}, ran = {}, cancelled = {}, giver = true, target = true }
	w.cfg = { enabled = true, difficulty = 1, report_timer = 1, check_max = 24, remote_report = true, pda_bonus = 25, rumour_min = 1,
		rumour_max = 24, goodwill_mult = 1, refuse_work = true, advance = true, advance_share = 40, advance_fee = 20, advance_days = 3 }
	w.tsk = { id = "a", stage = 0, status = "selected", task_giver_id = 5, status_functor = "bounty_task",
		on_fail = { { true, {}, { { "fail_task_dec_goodwill", 3, { "50" } }, { "drx_sl_unregister_task_giver", 3, { "a" } } } } } }
	w.info = { a = w.tsk }
	local callback = function(tsk, st)
		if st == 1 then
			w.env.dialogs.relocate_money(nil, 8000, "in")
		else
			w.by_actor = w.tsk.cancelled_by_actor
			for _, e in ipairs(((w.by_actor and w.tsk.on_cancel or not w.by_actor and w.tsk.on_fail) or { { 0, 0, {} } })[1][3]) do w.ran[#w.ran + 1] = e[1] end
		end
		w.info.a = nil
	end
	local person = function(alive, name)
		return { id = 5, section_name = function() return name end, clsid = function() return 1 end, alive = alive,
			character_name_str = function() return name end, character_name = function() return name end }
	end
	local giver, target = person(function() return w.giver end, "giver"), person(function() return w.target end, "target")
	local money = function(_, sum) w.money = w.money + sum end
	local actor = { get_task = function(_, id) return w.info[id] and {} or nil end, give_money = money, money = function() return w.money end }
	local stubs
	stubs = {
		task_status_functor = { assault_task_status_functor = function() end, bounty_task = function() end },
		task_functor = { assault_task_target_functor = function() end, general_bounty_task = function() end },
		imt_mcm = { cfg = w.cfg, MODE_CIRCLE = 1, MODE_SEEN = 2, load_settings = function() end },
		imt_map = { drop_marker = function() end, empty_trash = function() end, show_circle = function() end },
		imt_rules = T.load_script("imt_rules"),
		game = {
			translate_string = function(id) return id:find("^st_imt_adv_offer") and id .. " $sum/$owed" or id end,
			CTime = function() return { set = function() end } end,
			get_game_time = function() return { diffSec = function() return w.now * 3600 end } end,
		},
		AC_ID = 0,
		clsid = { online_offline_group_s = "squad" },
		db = { actor = actor, storage = {} },
		task = { completed = 1, fail = 2 },
		task_manager = {
			task_callback = callback,
			task_ini = { r_string_ex = function(_, _, key) return key == "on_complete" and "%=reward_random_money(8000:8500)%" or key end },
			get_task_manager = function()
				return { task_info = w.info, set_task_completed = function() end,
					set_task_cancelled = function(_, id) w.cancelled[#w.cancelled + 1] = id w.tsk.cancelled_by_actor = true end }
			end,
		},
		axr_task_manager = { is_task_giver_valid = function() return w.giver end },
		dialogs = { relocate_money = function(_, sum) money(nil, sum) end },
		news_manager = { relocate_money = function() end },
		dynamic_news_helper = { send_tip = function(msg) w.tips[#w.tips + 1] = msg end },
		relation_registry = { community_goodwill = function() return w.goodwill end },
		game_difficulties = { get_eco_factor = function() return 1 end },
		xr_effects = { fail_task_dec_goodwill = function(_, _, p) w.goodwill = w.goodwill - p[1] end },
		coh_contracts = {},
		alife_object = function(id) return id == 5 and giver or id == 9 and target or nil end,
		IsStalker = function() return true end,
		RegisterScriptCallback = function(name, fn) w.cb[name] = fn end,
		CreateTimeEvent = function(_, name, _, fn) w.events[name] = fn end,
		ResetTimeEvent = function() end,
		printf = function() end,
	}
	w.stubs = stubs
	w.core = T.load_script("imt_core", stubs)
	stubs.imt_core = w.core
	w.adv = T.load_script("imt_advance", stubs)
	stubs.imt_advance = w.adv
	w.env = w.core
	w.core.on_game_start()
	w.rec = { id = "a", kind = kind or "bounty", start = 0, faction = "csky", giver = 5, giver_sec = "giver", giver_name = "Wolf",
		name = "Vasya", name_id = "target", target = 9, target_sec = "target" }
	w.cb.load_state({ imt = { tasks = { a = w.rec } } })
	w.cb.actor_on_first_update()
	w.hour = function(h) w.now = h w.events.tick() end
	w.finish = function(st)
		stubs.task_manager.task_callback({ get_id = function() return "a" end }, st)
		if w.events.bonus then w.events.bonus() w.events.bonus = nil end
	end
	w.last = function() return (w.tips[#w.tips] or ""):gsub("_%d.*$", "") end
	return w
end

T.test("offer and money: 3200 now, 3840 held back from the pay", function()
	local w = setup()
	T.eq(w.adv.remote_mode("a"), "ask")
	local ok, text = w.adv.offer_text("a")
	T.ok(ok and text:find("3200/3840", 1, true), text)
	T.eq(w.money, 1000, "nothing before the player agrees")
	T.ok(w.adv.take("a"))
	T.eq(w.money, 4200)
	T.eq(w.adv.remote_mode("a"), nil)
	T.eq(w.adv.take("a"), false, "once per task")
	w.finish(1)
	T.eq(w.money, 4200 + 8000 - 3840)
	T.eq(#w.core.get_state().debts, 0)
end)

T.test("target PDA: the bonus is counted on the full pay", function()
	local w = setup()
	w.adv.take("a")
	w.rec.reported = "pda"
	w.finish(1)
	T.eq(w.money, 4200 + 8000 + 2000 - 3840)
end)

T.test("refusals: goodwill, a lie, another open advance, switch off", function()
	local w = setup()
	local function why() return select(2, w.adv.offer_text("a")) end
	w.goodwill = -1
	T.eq(why(), "st_imt_adv_no_goodwill")
	w.goodwill = 0
	T.ok(w.adv.offer_text("a"))
	w.core.get_state().lies.csky = 1
	T.eq(why(), "st_imt_adv_no_lies")
	w.core.get_state().lies.csky = nil
	w.core.get_state().debts[1] = { n = 1, faction = "csky" }
	T.eq(why(), "st_imt_adv_no_open")
	w.core.get_state().debts[1] = nil
	w.cfg.advance = false
	T.eq(w.adv.remote_mode("a"), nil)
	T.eq(w.adv.take("a"), false)
	w.cfg.advance, w.cfg.remote_report = true, false
	T.eq(w.adv.remote_mode("a"), nil)
end)

T.test("missed deadline: a demand, then paid back; the job goes on without another advance", function()
	local w = setup()
	w.adv.take("a")
	w.hour(81)
	T.eq(#w.tips, 0)
	w.hour(82)
	T.eq(w.last(), "st_imt_adv_late")
	T.eq(w.adv.remote_mode("a"), "pay")
	w.money = 3839
	T.eq(w.adv.pay("a"), false)
	w.money = 4000
	T.ok(w.adv.pay("a"))
	T.eq(w.money, 160)
	T.eq(w.adv.remote_mode("a"), nil)
	w.hour(500)
	T.eq(#w.cancelled, 0)
	w.finish(1)
	T.eq(w.money, 8160)
end)

T.test("never paid back: counts as a lie, once, without the game's own penalty", function()
	local w = setup()
	w.adv.take("a")
	w.hour(82)
	w.hour(106)
	T.eq(w.last(), "st_imt_adv_default")
	T.eq(w.goodwill, 1050)
	T.eq(w.core.get_state().lies.csky, 1)
	T.eq(#w.cancelled, 1)
	w.hour(107)
	T.eq(w.goodwill, 1050)
	w.finish(2)
	T.eq(table.concat(w.ran, ","), "drx_sl_unregister_task_giver")
	T.eq(#w.core.get_state().debts, 0)
	T.eq(w.core.get_state().tasks.a, nil)
end)

T.test("the demand is the same for a dead target; afterwards the advance is kept", function()
	local w = setup()
	w.adv.take("a")
	w.target = false
	w.rec.done = true
	w.hour(82)
	T.eq(w.last(), "st_imt_adv_late")
	w.hour(106)
	T.eq(w.last(), "st_imt_adv_keep")
	T.eq(w.goodwill, 1200)
	T.eq(w.money, 4200)
end)

T.test("cancelled by the player: a debt that is paid, forgotten or punished", function()
	for _, how in ipairs({ "paid", "giver", "dead", "default" }) do
		local w = setup()
		w.adv.take("a")
		w.tsk.cancelled_by_actor = true
		w.finish(2)
		T.eq(w.last(), "st_imt_adv_cancelled")
		local list = w.adv.remote_debts()
		T.eq(#list, 1)
		T.eq(list[1].person, 5)
		if how == "paid" then
			T.ok(w.adv.pay(list[1].ref))
			T.eq(w.money, 4200 - 3840)
		elseif how == "giver" then
			w.giver = false
		elseif how == "dead" then
			w.target = false
		end
		w.hour(34)
		T.eq(#w.core.get_state().debts, 0, how)
		T.eq(w.goodwill, how == "default" and 1050 or 1200, how)
	end
end)

T.test("failed job: the same debt as a cancel, unless it was nobody's fault", function()
	for _, blameless in ipairs({ false, true }) do
		local w = setup()
		w.adv.take("a")
		w.tsk.imt_blameless = blameless or nil
		w.finish(2)
		T.eq(#w.core.get_state().debts, blameless and 0 or 1)
		if not blameless then T.eq(w.last(), "st_imt_adv_failed") end
	end
end)

T.test("cancelled location task: clear before the cancel or not", function()
	for _, done in ipairs({ true, false }) do
		local w = setup("zone")
		w.adv.take("a")
		w.rec.done = done
		w.tsk.cancelled_by_actor = true
		w.finish(2)
		w.hour(34)
		T.eq(w.goodwill, done and 1200 or 1050)
	end
end)

T.test("cancelled without an advance: the game's own rules", function()
	local w = setup()
	w.tsk.cancelled_by_actor = true
	w.finish(2)
	T.eq(#w.tips, 0)
	T.eq(#w.ran, 0)
end)

T.test("someone else killed the target: the giver calls the job off, the advance is kept", function()
	for _, case in ipairs({ { nil, false }, { "dolg", false }, { "dolg", true } }) do
		local w = setup()
		if case[2] then w.adv.take("a") end
		w.rec.done, w.rec.rumour, w.rec.killer = true, 20, case[1]
		w.hour(19)
		T.eq(#w.tips, 0)
		w.hour(20)
		T.ok(w.tips[1]:find(case[1] and "^st_imt_late_by_%d" or "^st_imt_late_%d"), w.tips[1])
		T.eq(w.tips[1]:find("st_imt_late_adv_", 1, true) ~= nil, case[2])
		T.eq(#w.cancelled, 1)
		T.eq(w.core.remote_mode("a"), nil, "can't be reported any more")
		w.hour(21)
		T.eq(#w.tips, 1)
		w.finish(2)
		T.eq(table.concat(w.ran, ","), "drx_sl_unregister_task_giver")
		T.eq(#w.core.get_state().debts, 0)
		T.eq(w.goodwill, 1200)
	end
end)

T.test("giver dead: the task ends without a penalty, no debt, no message", function()
	for _, kind in ipairs({ "bounty", "zone" }) do
		local w = setup(kind)
		w.adv.take("a")
		w.giver = false
		local name = kind == "bounty" and "bounty_task" or "assault_task_status_functor"
		T.eq(w.stubs.task_status_functor[name](w.tsk, "a"), nil)
		T.eq(#w.cancelled, 1)
		w.finish(2)
		T.eq(table.concat(w.ran, ","), "drx_sl_unregister_task_giver")
		T.eq(#w.core.get_state().debts + #w.tips, 0)
		T.eq(w.goodwill, 1200)
	end
	local w = setup() -- the engine fails it by the task's own condition
	w.giver = false
	w.finish(2)
	T.eq(w.by_actor, true)
	T.eq(table.concat(w.ran, ","), "drx_sl_unregister_task_giver")
	T.eq(w.tsk.on_cancel, nil, "put back")
end)

T.test("saves: a closed task is cancelled again after a load; a save of 1.1.0 has no debts", function()
	local w = setup()
	w.rec.closed = "late"
	w.cb.actor_on_first_update()
	T.eq(#w.cancelled, 1)
	T.eq(w.core.get_state().debt_n, 0)
	T.eq(#w.core.get_state().debts, 0)
end)

T.test("mod switched off: debts are written off", function()
	local w = setup()
	w.adv.take("a")
	w.tsk.cancelled_by_actor = true
	w.finish(2)
	w.cfg.enabled = false
	w.hour(11)
	w.cfg.enabled = true
	w.hour(50)
	T.eq(#w.core.get_state().debts, 0)
	T.eq(w.goodwill, 1200)
end)

T.test("the question at the deadline comes 24 hours before the job is closed; a report still gets the full pay", function()
	local w = setup()
	w.adv.take("a")
	w.target, w.rec.done = false, true
	w.hour(82)
	T.eq(w.last(), "st_imt_adv_late")
	w.hour(105)
	T.eq(#w.tips, 1)
	T.eq(#w.cancelled, 0)
	w.finish(1)
	T.eq(w.money, 4200 + 8000 - 3840)
	w.hour(200)
	T.eq(#w.tips, 1)
	T.eq(w.goodwill, 1200)
end)

return T.run()
