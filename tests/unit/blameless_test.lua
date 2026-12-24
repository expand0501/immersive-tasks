local T = require("harness")
local FN = "zzz_dynamic_task_givers_demise"

-- { name, kind, params }
local function call(n, ...) return { n, 3, { ... } } end
local function neg(n, ...) return { n, 4, { ... } } end
-- the real list of penalties and its filter
local core = T.load_script("imt_core", {})
local PEN = call("fail_task_dec_goodwill", 200, "stalker")

local function world(opts)
	opts = opts or {}
	local cfg, records = { blameless_free = true }, {}
	local w = { objects = opts.objects or {}, online = opts.online or {}, vars = opts.vars or {}, infos = {}, now = 1000, cb = {} }
	local CR = {}
	CR.__index = CR
	function CR:task_fail(id)
		local t = self.task_info[id]
		if t.forced_status == "fail" then t.forced_status = nil; t.last_check_task = "fail" end
		return t.last_check_task == "fail"
	end
	w.functors = {}
	for n in ("intercept_artifact_task_status_functor assault_task_status_functor delivery_task spy_task_status_functor measure_task bounty_task"):gmatch("%S+") do
		w.functors[n] = function() return w.result end
	end
	w.tm = setmetatable({ task_info = {} }, CR)
	w.cfg, w.records = cfg, records
	w.env = T.load_script(FN, {
		imt_mcm = { cfg = cfg }, imt_core = { get_state = function() return { tasks = records } end,
			is_penalty = core.is_penalty, without_penalty = core.without_penalty },
		task_manager = { CRandomTask = CR }, task_status_functor = w.functors,
		xr_conditions = { task_giver_alive = function() return w.giver ~= false end, sim_avail = function() return false end,
			squad_exist = function() return false end },
		has_alife_info = function(n) return w.infos[n] == true end,
		db = { actor = {} }, AC_ID = 0, load_var = function(_, id) return w.vars[id] end,
		alife_object = function(id) return w.objects[id] end,
		level = { object_by_id = function(id) return w.online[id] end },
		IsStalker = function(_, c) return c == "stalker" end, time_global = function() return w.now end,
		RegisterScriptCallback = function(n, f) w.cb[n] = f end, printf = function() end,
	})
	w.env.on_game_start()
	function w.add(id, t)
		t.id, t.stage = id, t.stage or 0
		t.on_fail = t.on_fail or { { nil, nil, { PEN, call("cleanup", id) } } }
		w.tm.task_info[id] = t
		return t
	end
	-- what CGeneralTask.check_task does with the functor, then the engine's question
	function w.fail(t, functor, result)
		w.result = result or "fail"
		if functor then t.last_check_task = w.functors[functor](t, t.id) else t.last_check_task = "fail" end
		return w.tm:task_fail(t.id)
	end
	return w
end
local function names(c) local o = {} for _, e in ipairs(c[1][3]) do o[#o + 1] = e[1] end return table.concat(o, ",") end
local function npc(alive) return { clsid = function() return "stalker" end, alive = function() return alive end } end

T.test("intercept: container gone before pickup is free, cleanup kept", function()
	local w = world(); local t = w.add("a", {})
	T.ok(w.fail(t, "intercept_artifact_task_status_functor"))
	T.ok(t.cancelled_by_actor); T.eq(names(t.on_cancel), "cleanup"); T.eq(names(t.on_fail), "fail_task_dec_goodwill,cleanup")
end)
T.test("intercept: lost by the player keeps the price", function()
	for _, stage in ipairs({ 1, 2 }) do
		local w = world(); local t = w.add("a", { stage = stage })
		T.ok(w.fail(t, "intercept_artifact_task_status_functor")); T.eq(t.cancelled_by_actor, nil)
	end
end)
T.test("abandoned or scripted failure keeps the price", function()
	local w = world(); w.giver = false
	local t = w.add("a", { forced_status = "fail", condlist = { { { "fail", { neg("task_giver_alive", "a") } } } } })
	T.ok(w.tm:task_fail("a")); T.eq(t.cancelled_by_actor, nil)
end)
T.test("dead giver, closed location, Fanatic", function()
	local w = world(); w.giver = false
	local t = w.add("a", { condlist = { { { "fail", { neg("task_giver_alive", "a") } } } } })
	w.fail(t); T.ok(t.cancelled_by_actor)
	t = w.add("b", { condlist = { { { "fail", { neg("sim_avail", "x") } } } } })
	w.fail(t); T.ok(t.cancelled_by_actor)
	t = w.add("c", { condlist = { { { "fail", { { "esc_2_12_stalker_fanat_death", 1 } } } } } })
	w.fail(t); T.eq(t.cancelled_by_actor, nil)
	w.infos.esc_2_12_stalker_fanat_death = true
	w.fail(t); T.ok(t.cancelled_by_actor)
end)
T.test("lost escort keeps the price, also with a world functor", function()
	local w = world(); local t = w.add("a", { condlist = { { { "fail", { neg("squad_exist", "s") } } } } })
	w.functors.assault_task_status_functor(t, "a")
	w.result = nil; w.functors.assault_task_status_functor(t, "a")
	w.fail(t); T.eq(t.cancelled_by_actor, nil)
end)
T.test("a task without a penalty is left alone", function()
	local w = world(); local t = w.add("a", { on_fail = { { nil, nil, { call("cleanup") } } } })
	w.fail(t, "assault_task_status_functor"); T.eq(t.cancelled_by_actor, nil)
end)
T.test("delivery: receiver dead, killed by the player, package lost", function()
	local function run(obj, killer)
		local w = world({ objects = { [7] = obj }, vars = { a = { target_id = 7 } } })
		if killer then w.cb.npc_on_death_callback({ id = function() return 7 end }, { id = function() return killer end }) end
		local t = w.add("a", { on_fail = { { nil, nil, { { "a_received", 2 }, call("decrease_rep", 350), call("pstor_reset", "a") } } },
			on_cancel = { { nil, nil, { call("remove_delivery_item", "a") } } } })
		w.fail(t, "delivery_task")
		return t
	end
	T.eq(names(run(nil).on_cancel), "remove_delivery_item,a_received,pstor_reset")
	T.ok(run(npc(false)).cancelled_by_actor)
	T.ok(run(npc(false), 55).cancelled_by_actor)
	T.eq(run(npc(false), 0).cancelled_by_actor, nil)
	T.eq(run(npc(true)).cancelled_by_actor, nil)
end)
T.test("spy: gone while away is free, dead nearby is not", function()
	for _, near in ipairs({ true, false }) do
		local w = world({ vars = { a = { spy_id = 9 } }, online = { [9] = near and {} or nil } })
		local t = w.add("a", {}); w.fail(t, "spy_task_status_functor")
		T.eq(t.cancelled_by_actor or false, not near)
	end
end)
T.test("measure: anomaly gone is free, lost device is not", function()
	local w = world({ vars = { a = { target_id = 3 } } }); local t = w.add("a", {})
	w.fail(t, "measure_task"); T.ok(t.cancelled_by_actor)
	w = world({ vars = { a = { target_id = 3 } }, objects = { [3] = {} } }); t = w.add("a", {})
	w.fail(t, "measure_task"); T.eq(t.cancelled_by_actor, nil)
end)
T.test("own on_cancel: its penalty goes, no effect runs twice", function()
	local w = world()
	local t = w.add("a", { on_fail = { { nil, nil, { call("rm", "s"), PEN, call("free", "a") } } },
		on_cancel = { { nil, nil, { call("rm", "s"), PEN } } } })
	w.fail(t, "bounty_task"); T.eq(names(t.on_cancel), "rm,free")
end)
T.test("switched off in MCM: the price stays", function()
	local w = world(); w.cfg.blameless_free = false
	local t = w.add("a", {}); w.fail(t, "assault_task_status_functor")
	T.eq(t.cancelled_by_actor, nil)
end)
T.test("covered task: a stale status reason is ignored, a dead giver is marked", function()
	local w = world(); w.records.a = {}
	local t = w.add("a", { dtgd_reason = "stale" }); w.fail(t)
	T.eq(t.cancelled_by_actor, nil)
	w.giver = false
	t.condlist = { { { "fail", { neg("task_giver_alive", "a") } } } }
	w.fail(t); T.ok(t.cancelled_by_actor); T.ok(t.imt_blameless)
end)
T.test("nobody's fault without a penalty: marked for the advance, the cancel is left alone", function()
	local w = world()
	local t = w.add("a", { on_fail = { { nil, nil, { call("rm", "s") } } } })
	w.fail(t, "assault_task_status_functor")
	T.ok(t.imt_blameless)
	T.eq(t.cancelled_by_actor, nil)
end)
return T.run()
