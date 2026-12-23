-- Offline tests for imt_core: end of a location task, text for other mods, rumours (tools\lua-test.ps1 -Mod immersive-tasks).
local T = require("harness")

-- Loads imt_core with one record, as after a load, and returns what the tests look at.
local function setup(rec, squad)
	local w = { callbacks = {}, order = {}, vars = { [rec.id] = { squad_id = 7, smart_id = 3 } } }
	w.cfg = { enabled = true, difficulty = 1, pda_bonus = 25 }
	local task = { completed = 1, fail = 2 }
	local squad_clsid = {}
	if squad then
		squad.id = 7
		squad.clsid = function() return squad_clsid end
	end
	local task_manager = { task_callback = function(tsk)
		w.order[#w.order + 1] = squad and squad.force_online or "free"
		w.vars[tsk:get_id()] = nil -- the game clears the task's saved data here
		return "original"
	end, get_task_manager = function() return { task_info = {} } end }
	-- the game's status function: it clears the task's squad and sets it again for the squad that holds the place
	local function orig_status(tsk)
		local var = w.vars[tsk.id]
		if var then var.squad_id = w.next_squad end
		if w.cancel then tsk.forced_status, tsk.cancelled_by_actor = "fail", true end
	end
	w.status = { assault_task_status_functor = orig_status, bounty_task = function() end }
	w.env = T.load_script("imt_core", {
		task_status_functor = w.status,
		task_functor = { assault_task_target_functor = function() end, general_bounty_task = function() end },
		imt_mcm = { cfg = w.cfg, MODE_CIRCLE = 1, MODE_SEEN = 2, load_settings = function() end },
		imt_map = { drop_marker = function() end },
		imt_rules = {},
		game = { translate_string = function(id)
			if id == "st_imt_descr_zone" then return "Somewhere in $place." end
			if id == "st_imt_descr_circle" then return "$name, $faction, $place." end
			return id
		end },
		clsid = { online_offline_group_s = squad_clsid },
		db = { actor = {} },
		task = task,
		task_manager = task_manager,
		dialogs = { relocate_money = function() end },
		load_var = function(_, id) return w.vars[id] end,
		alife_object = function(id) return id == 7 and squad or nil end,
		RegisterScriptCallback = function(name, fn) w.callbacks[name] = fn end,
		CreateTimeEvent = function() end,
		printf = function() end,
	})
	w.env.on_game_start()
	w.callbacks.load_state({ imt = { tasks = { [rec.id] = rec } } })
	w.finish = function(state)
		return task_manager.task_callback({ get_id = function() return rec.id end }, state)
	end
	w.task = task
	w.check = function(squad_id) -- one status check of the location task; squad_id = what the original leaves (nil = none)
		w.next_squad = squad_id
		return w.status.assault_task_status_functor({ id = rec.id, stage = 0 }, rec.id)
	end
	return w
end

T.test("location task over: its squad is no longer forced online, before the game's own callback", function()
	for _, how in ipairs({ "completed", "fail" }) do
		local squad = { force_online = true }
		local w = setup({ id = "a", kind = "zone" }, squad)
		T.eq(w.finish(w.task[how]), "original")
		T.eq(squad.force_online, nil)
		T.eq(w.order[1], "free")
		T.eq(w.env.get_state().tasks.a, nil)
	end
end)

T.test("other task states and bounties leave the squad alone", function()
	local squad = { force_online = true }
	local w = setup({ id = "a", kind = "zone" }, squad)
	w.finish(99)
	T.eq(squad.force_online, true)
	w = setup({ id = "a", kind = "bounty" }, squad)
	w.finish(w.task.completed)
	T.eq(squad.force_online, true)
end)

T.test("location task over: squad gone, no saved squad, no saved data", function()
	local w = setup({ id = "a", kind = "zone" })
	T.eq(w.finish(w.task.completed), "original")
	for _, var in ipairs({ {}, false }) do
		w = setup({ id = "a", kind = "zone" })
		w.vars.a = var or nil
		T.eq(w.finish(w.task.completed), "original")
	end
end)

T.test("location task: a squad that is replaced or gone is freed at once", function()
	local seven, eight = { force_online = true, id = 7 }, { force_online = true, id = 8 }
	local w = setup({ id = "a", kind = "zone" }, seven)
	w.vars.a = { smart_id = 3 }
	w.check(7)
	T.eq(seven.force_online, true)
	w.check(nil) -- the squad left, nobody holds the place
	T.eq(seven.force_online, nil)

	seven.force_online = true
	w = setup({ id = "a", kind = "zone" }, seven)
	w.vars.a = { smart_id = 3 }
	w.check(7)
	w.check(8) -- another squad takes over (alife_object knows only squad 7 here; 8 stays untouched)
	T.eq(seven.force_online, nil)
	T.eq(eight.force_online, true)
end)

T.test("task_info: the search text, nil when there is nothing to show", function()
	local w = setup({ id = "a", kind = "zone", marker = 5, level = "Cordon" })
	T.eq(w.env.task_info("a"), "Somewhere in Cordon.")
	T.eq(w.env.task_info("other"), nil)
	w.cfg.enabled = false
	T.eq(w.env.task_info("a"), nil)
	w = setup({ id = "a", kind = "zone", level = "Cordon" })
	T.eq(w.env.task_info("a"), nil, "no marker yet")
	w = setup({ id = "a", kind = "bounty", marker = 5, level = "Cordon", name = "Vasya", enemy = "bandit" })
	T.eq(w.env.task_info("a"), "Vasya, bandit, Cordon.")
end)

-- Circles from saves of 1.1.0 and older: only one that sticks out of its level is placed again, once.
T.test("old save: a cut circle is placed again, a whole one stays; a new MCM radius places it again", function()
	for _, case in ipairs({ { x = -150, moved = true }, { x = 0, moved = false } }) do
		local rec = { id = "a", kind = "zone", marker = 5, mode = 1, level = "L", plevel = "L",
			x = case.x, z = 0, px = case.x, py = 0, pz = 0 }
		local w = setup(rec)
		local env, created, shown = w.env, 0, nil
		env.imt_map.level_map = function() return { k = 1, x1 = -200, z1 = -200, x2 = 200, z2 = 200 } end
		env.imt_map.create_marker = function() created = created + 1 return 5 + created end
		env.imt_map.show_circle = function(_, radius) shown = radius end
		for k, v in pairs(T.load_script("imt_rules")) do env.imt_rules[k] = v end
		w.cfg.radius = 125
		env.game.get_game_time = function() return { get = function() return 2012, 1, 1, 0, 0 end } end
		env.db.actor.get_task = function() return true end
		env.task_manager.get_task_manager = function() return { task_info = { a = true } } end
		w.callbacks.actor_on_first_update()
		T.eq(rec.radius, 125, "drawn as before until it is placed again")

		local tsk = { id = "a", status_functor = "assault_task_status_functor", status = "x", stage = 0 }
		local target = env.task_functor.assault_task_target_functor
		target("a", "target", nil, tsk)
		target("a", "target", nil, tsk)
		T.eq(created, case.moved and 1 or 0)
		T.ok(env.imt_rules.circle_fits(rec.x, rec.z, rec.radius * 0.9999, env.imt_map.level_map()))

		w.cfg.radius = 75
		target("a", "target", nil, tsk)
		target("a", "target", nil, tsk)
		T.eq(created, case.moved and 2 or 1)
		T.eq(shown, 75)
	end
end)

-- Kills a bounty target and tells whether a rumour follows. tagged = the player hit it earlier; killer = "actor",
-- "companion", "npc", "monster", "self" (the victim reported as its own killer), "none" or nil (no death callback).
local function rumour_after(tagged, killer)
	local rec = { id = "b", kind = "bounty", target = 50 }
	local callbacks = {}
	local status = { assault_task_status_functor = function() end, bounty_task = function() end }
	local env = T.load_script("imt_core", {
		task_status_functor = status,
		task_functor = { assault_task_target_functor = function() end, general_bounty_task = function() end },
		imt_mcm = { cfg = { enabled = true, difficulty = 1, rumour_min = 6, rumour_max = 24 }, MODE_CIRCLE = 1, MODE_SEEN = 2,
			load_settings = function() end },
		imt_map = {},
		imt_rules = { rumour_delay = function() return 6 end },
		game = {
			translate_string = function(id) return id end,
			CTime = function() return { set = function() end } end,
			get_game_time = function() return { diffSec = function() return 3600 end } end,
		},
		AC_ID = 0,
		db = { actor = {}, storage = { [50] = { tagged_by_actor = tagged } } },
		axr_task_manager = { is_task_giver_valid = function() return true end },
		task_manager = { task_callback = function() end },
		dialogs = { relocate_money = function() end },
		alife_object = function() return nil end,
		IsStalker = function(obj) return obj.stalker end,
		character_community = function() return "csky" end,
		RegisterScriptCallback = function(name, fn) callbacks[name] = fn end,
		CreateTimeEvent = function() end,
		printf = function() end,
	})
	env.on_game_start()
	callbacks.load_state({ imt = { tasks = { b = rec } } })
	if killer then
		local ids = { actor = 0, self = 50 }
		local who = killer ~= "none" and {
			id = function() return ids[killer] or 77 end,
			stalker = killer ~= "monster",
			has_info = function() return killer == "companion" end,
		} or nil
		callbacks.npc_on_death_callback({ id = function() return 50 end }, who)
	end
	status.bounty_task({ id = "b", stage = 1 }, "b")
	T.ok(rec.done)
	return rec.rumour ~= nil
end

T.test("someone else's kill is reported to the giver, but not when the player hit the target before", function()
	for _, killer in ipairs({ "npc", "monster" }) do
		T.eq(rumour_after(true, killer), false, killer)
		T.eq(rumour_after(nil, killer), true, killer)
	end
end)

T.test("rumour: none after a kill by the player or a companion", function()
	T.eq(rumour_after(nil, "actor"), false)
	T.eq(rumour_after(nil, "companion"), false)
end)

T.test("rumour: killer unknown, the player's earlier hit decides", function()
	for _, killer in ipairs({ "self", "none", false }) do
		T.eq(rumour_after(true, killer), false, tostring(killer))
		T.eq(rumour_after(nil, killer), true, tostring(killer))
	end
end)

-- GAMMA's repick_or_cancel: the status function itself saves another place, or cancels the task.
local function repick_world()
	local rec = { id = "a", kind = "zone", smart = 3, marker = 5, level = "L", plevel = "L", start = 0, adv = { sum = 1, fee = 0 },
		factions = {}, squads = { [1] = "s" }, kills = 2, leader = 9, narrow = 1 }
	local w = setup(rec)
	local env = w.env
	local place = { m_level_vertex_id = 1, m_game_vertex_id = 1, position = { x = 10, y = 0, z = 20 } }
	env.alife_object = function(id) return id == 4 and place or nil end
	env.imt_map.level_of = function() return "M" end
	env.imt_map.level_map = function() end
	env.imt_map.create_marker = function() return 6 end
	env.imt_map.show_circle = function() end
	env.imt_rules.place_circle = function(x, z, r) return x, z, r end
	env.level = { map_has_object_spot = function() return 0 end }
	env.parse_list = function() return {} end
	env.is_squad_monster = {}
	env.game_relations = { is_factions_enemies = function() return false end }
	env.task_manager.task_ini = {}
	env.game.get_game_time = function() return { get = function() return 2012, 1, 1, 0, 0 end } end
	return w, rec
end

T.test("location task moved by the game: the record follows to the new place", function()
	local w, rec = repick_world()
	w.vars.a = { smart_id = 4 }
	w.status.assault_task_status_functor({ id = "a", stage = 0 }, "a")
	T.eq(rec.smart, 4)
	T.eq(rec.plevel, "M")
	T.eq(rec.marker, 6)
	T.eq(rec.squads, nil)
	T.eq(rec.kills, nil)
	T.eq(rec.leader, nil)
	T.eq(rec.narrow, nil)
	T.eq(rec.closed, nil)
end)

local function cancel_check(tsk)
	local w, rec = repick_world()
	local debts = 0
	w.env.imt_advance = { open_debt = function() debts = debts + 1 end }
	w.cancel = true
	w.status.assault_task_status_functor(tsk, "a")
	w.env.task_manager.get_task_manager = function() return { task_info = { a = tsk } } end
	local closed = rec.closed
	w.finish(w.task.fail)
	return closed, debts
end

T.test("location task cancelled by the game: no debt, no second cleanup", function()
	local tsk = { id = "a", stage = 0, on_cancel = "own" }
	local closed, debts = cancel_check(tsk)
	T.eq(closed, "moved")
	T.eq(debts, 0)
	T.eq(tsk.on_cancel, "own")
end)

T.test("location task cancelled by the player before the check: the debt opens", function()
	local closed, debts = cancel_check({ id = "a", stage = 0, forced_status = "fail", cancelled_by_actor = true })
	T.eq(closed, nil)
	T.eq(debts, 1)
end)

T.test("done while a newcomer holds the place: the newcomer is let go", function()
	local squad = { force_online = true, npc_count = function() return 1 end }
	local rec = { id = "a", kind = "zone", smart = 3, squads = { [1] = "s" }, squad = 7 }
	local w = setup(rec, squad)
	w.cfg.location_check = true
	w.env.SIMBOARD = { smarts = { [3] = { squads = {} } } }
	local place = {}
	w.env.alife_object = function(id) return id == 7 and squad or id == 3 and place or nil end
	w.env.save_var = function(_, id, var) w.vars[id] = var end
	w.env.watch_place(rec)
	T.eq(rec.done, true)
	T.eq(squad.force_online, nil)
	T.eq(rec.squad, nil)
	T.eq(w.vars.a.squad_id, nil)
end)

return T.run()
