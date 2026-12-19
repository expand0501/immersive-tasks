-- Offline tests for the report from the PDA (imt_core.remote_mode / report_remote / answer_text; tools\lua-test.ps1 -Mod immersive-tasks).
local T = require("harness")

-- One running covered task "a" taken at game hour 0; w.now = game hours since the epoch.
local function setup(rec, cfg)
	local w = { now = 0, completed = {}, tips = {}, callbacks = {} }
	w.cfg = cfg or { enabled = true, difficulty = 1, report_timer = 1, check_max = 24, remote_report = true, pda_bonus = 25 }
	w.running = true
	w.env = T.load_script("imt_core", {
		task_status_functor = { assault_task_status_functor = function() end, bounty_task = function() end },
		task_functor = { assault_task_target_functor = function() end, general_bounty_task = function() end },
		imt_mcm = { cfg = w.cfg, MODE_CIRCLE = 1, MODE_SEEN = 2, load_settings = function() end },
		imt_map = {},
		imt_rules = T.load_script("imt_rules"),
		game = {
			translate_string = function(id) return id end,
			CTime = function() return { set = function() end } end,
			get_game_time = function() return { diffSec = function() return w.now * 3600 end } end,
		},
		db = { actor = { get_task = function() return w.running and {} or nil end } },
		task_manager = {
			get_task_manager = function()
				return { task_info = { [rec.id] = {} }, set_task_completed = function(_, id) w.completed[#w.completed + 1] = id end }
			end,
			task_callback = function() end,
		},
		dialogs = { relocate_money = function() end },
		dynamic_news_helper = { send_tip = function(msg, header, _, _, icon) w.tips[#w.tips + 1] = header .. "|" .. msg .. "|" .. tostring(icon) end },
		alife_object = function() return nil end,
		RegisterScriptCallback = function(name, fn) w.callbacks[name] = fn end,
		CreateTimeEvent = function() end,
		printf = function() end,
	})
	w.env.on_game_start()
	w.callbacks.load_state({ imt = { tasks = { [rec.id] = rec } } })
	return w
end

local function bounty() return { id = "a", kind = "bounty", start = 0, faction = "bandit", giver_name = "Wolf", giver_icon = "ico_wolf" } end

T.test("remote_mode: on while the task runs, off with the switch, nil for other tasks and a stopped mod", function()
	local w = setup(bounty())
	T.eq(w.env.remote_mode("a"), "on")
	T.eq(w.env.remote_mode("other"), nil)
	w.cfg.remote_report = false
	T.eq(w.env.remote_mode("a"), "off")
	w.cfg.remote_report = true
	w.cfg.enabled = false
	T.eq(w.env.remote_mode("a"), nil)
	w.cfg.enabled = true
	w.running = false
	T.eq(w.env.remote_mode("a"), nil)
end)

T.test("remote_mode: the same at any moment, whatever the target did", function()
	local w = setup(bounty())
	for _, done in ipairs({ false, true }) do
		w.env.get_state().tasks.a.done = done
		for _, hours in ipairs({ 0, 0.5, 5 }) do
			w.now = hours
			T.eq(w.env.remote_mode("a"), "on")
		end
	end
end)

T.test("report_remote: before the timer the giver refuses, nothing is reported or completed", function()
	local w = setup(bounty())
	w.now = 0.5
	local verdict, answer = w.env.report_remote("a")
	T.eq(verdict, "early")
	T.ok(answer.text:find("^st_imt_refuse_early_%d$"), answer.text)
	T.eq(answer.name, "Wolf")
	T.eq(answer.icon, "ico_wolf")
	T.eq(#w.completed, 0)
	T.eq(w.env.get_state().tasks.a.reported, nil)
	T.eq(#w.env.get_state().checks, 0)
end)

T.test("report_remote: after the timer the task is completed, paid by the game, a bounty gets its truth check, no bonus", function()
	local w = setup(bounty())
	w.now = 2
	local verdict, answer = w.env.report_remote("a")
	T.eq(verdict, "ok")
	T.ok(answer.text:find("^st_imt_accept_%d$"), answer.text)
	T.eq(table.concat(w.completed, ","), "a")
	T.eq(w.env.get_state().tasks.a.reported, "ok")
	T.eq(#w.env.get_state().checks, 1)
end)

T.test("report_remote: a location task has no truth check, and no announcement of one", function()
	local w = setup({ id = "a", kind = "zone", start = 0, faction = "bandit" })
	w.now = 2
	local verdict = w.env.report_remote("a")
	T.eq(verdict, "ok")
	T.eq(#w.env.get_state().checks, 0)
	T.eq(w.env.answer_text("zone", "ok"):find("^st_imt_accept_2$"), nil)
end)

T.test("report_remote: refused with the switch off, with the mod off and for a task that is gone", function()
	local w = setup(bounty())
	w.now = 2
	w.cfg.remote_report = false
	local verdict, answer = w.env.report_remote("a")
	T.eq(verdict, nil)
	T.eq(answer.text, "st_imt_gone")
	T.eq(#w.completed, 0)
	w.cfg.remote_report = true
	w.running = false
	T.eq(w.env.report_remote("a"), nil)
	T.eq(#w.completed, 0)
end)

T.test("report_remote: the target's PDA gives no bonus and no instant trust, it is not checked", function()
	local rec = bounty()
	rec.pda = 99 -- the target's PDA is still in the inventory
	local w = setup(rec)
	w.now = 0.5
	T.eq(w.env.report_remote("a"), "early")
	w.now = 2
	T.eq(w.env.report_remote("a"), "ok")
	T.eq(w.env.get_state().tasks.a.reported, "ok")
end)

T.test("announce: the answer comes as a message of the giver", function()
	local w = setup(bounty())
	w.env.announce({ text = "t", name = "Wolf", icon = "i" })
	w.env.announce({ text = "t2" })
	w.env.announce(nil)
	T.eq(#w.tips, 2)
	T.eq(w.tips[1], "Wolf|t|i")
	T.eq(w.tips[2], "st_imt_client|t2|default")
end)

return T.run()
