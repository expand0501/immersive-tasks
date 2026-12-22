-- Offline tests for imt_rewards.
local T = require("harness")

local function setup(on)
	local w = { calls = {} }
	local function log(name) return function(...) w.calls[#w.calls + 1] = { name, ... } end end
	local xr = { inc_faction_goodwill_to_actor = log("orig") }
	local env = T.load_script("imt_rewards", {
		imt_mcm = { cfg = { no_side_goodwill = on } }, xr_effects = xr,
		game_relations = { change_factions_community_num = log("goodwill") },
		dialogs_mlr = { show_goodwill_change_message = log("message") }, printf = function() end,
	})
	env.on_game_start()
	xr.inc_faction_goodwill_to_actor({ id = function() return 0 end }, nil, { "dolg", "50", true })
	return w
end

T.test("on: only the paying faction, with its message", function()
	local c = setup(true).calls
	T.eq(#c, 2); T.eq(c[1][1], "goodwill"); T.eq(c[1][2], "dolg"); T.eq(c[1][4], 50); T.eq(c[2][1], "message")
end)
T.test("off: the game's own effect", function()
	local c = setup(false).calls
	T.eq(#c, 1); T.eq(c[1][1], "orig")
end)
return T.run()
