-- Offline tests for the rules of Immersive Tasks (tools\lua-test.ps1 -Mod immersive-tasks).
local T = require("harness")

local R = T.load_script("imt_rules")
local function near(a, b) T.ok(math.abs(a - b) < 1e-6, tostring(a) .. " ~= " .. tostring(b)) end

T.test("rumour delay stays between the two MCM values", function()
	near(R.rumour_delay(6, 24, 0), 6)
	near(R.rumour_delay(6, 24, 1), 24)
	near(R.rumour_delay(6, 24, 0.5), 15)
	near(R.rumour_delay(1, 1, 0.7), 1)
end)

T.test("rumour delay: swapped MCM values work the same", function()
	near(R.rumour_delay(24, 6, 0), 6)
	near(R.rumour_delay(24, 6, 1), 24)
end)

T.test("truth check: 6 hours at least", function()
	near(R.check_delay(24, 0), 6)
	near(R.check_delay(24, 1), 24)
	near(R.check_delay(6, 1), 6)
end)

T.test("a lie costs 150, and 50 % of the base more per earlier lie", function()
	near(R.lie_penalty(0, 1), 150)
	near(R.lie_penalty(1, 1), 225)
	near(R.lie_penalty(2, 1), 300)
	near(R.lie_penalty(2, 0), 0)
	near(R.lie_penalty(0, 3), 450)
end)

T.test("report: map first, then the timer; the PDA skips both", function()
	T.eq(R.verdict(false, 99, 2, false), "map")
	T.eq(R.verdict(true, 1.9, 2, false), "early")
	T.eq(R.verdict(true, 2, 2, false), "ok")
	T.eq(R.verdict(true, 0, 0, false), "ok")
	T.eq(R.verdict(false, 0, 2, true), "pda")
end)

T.test("heat and tone", function()
	T.eq(R.heat_amount(0), 40)
	T.eq(R.heat_amount(1), 120)
	T.eq(R.tone(1000), "friend")
	T.eq(R.tone(0), "neutral")
	T.eq(R.tone(-1), "bad")
end)

T.test("the circle holds the target, which is never in its centre", function()
	math.randomseed(1)
	for _ = 1, 2000 do
		local r = 75 + math.random() * 225
		local x, z = R.circle_centre(100, -50, r, math.random(), math.random())
		local d = R.distance_2d(x, z, 100, -50)
		T.ok(d >= r * 0.149 and d <= r * 0.601, "distance " .. d .. " radius " .. r)
	end
end)

T.test("drawn circle: never smaller than asked, at most 4 % bigger", function()
	for size = 8, 500, 0.37 do
		local got = R.ladder_size(R.ladder_index(size))
		T.ok(got >= size * 0.9999 and got <= size * 1.0401, size .. " -> " .. got)
	end
	T.eq(R.ladder_index(1), 1)
	T.eq(R.ladder_index(1e6), R.LADDER_COUNT)
end)

return T.run()
