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

T.test("report: the timer decides; the PDA skips it", function()
	T.eq(R.verdict(1.9, 2, false), "early")
	T.eq(R.verdict(2, 2, false), "ok")
	T.eq(R.verdict(0, 0, false), "ok")
	T.eq(R.verdict(0, 2, true), "pda")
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

local LEVEL = { x1 = -200, z1 = -400, x2 = 200, z2 = 400 }

T.test("the circle stays inside the level and holds the target", function()
	math.randomseed(2)
	for _ = 1, 5000 do
		local full = 75 + math.random() * 225
		local x, z = -190 + math.random() * 380, -390 + math.random() * 780
		local cx, cz, r = R.place_circle(x, z, full, LEVEL, math.random)
		local d = R.distance_2d(cx, cz, x, z)
		T.ok(d <= r * 0.9001, "distance " .. d .. " radius " .. r)
		T.ok(r <= full and r >= full * 0.4999, "radius " .. r .. " of " .. full)
		-- cut only when it is already as small as allowed
		T.ok(R.circle_fits(cx, cz, r * 0.9999, LEVEL) or r < full * 0.5001, "cut at " .. x .. " " .. z .. " radius " .. r)
	end
end)

T.test("circle: full size far from the border and beside one, smaller in a corner, cut only at the very edge", function()
	math.randomseed(3)
	local function place(x, z, full)
		local cx, cz, r = R.place_circle(x, z, full, LEVEL, math.random)
		return r / full, R.circle_fits(cx, cz, r * 0.9999, LEVEL)
	end
	for _ = 1, 200 do
		local share, fits = place(0, 0, 125)
		T.ok(share == 1 and fits)
		share, fits = place(-180, 0, 125)
		T.ok(share == 1 and fits, "20 m from one border")
		share, fits = place(-170, -370, 125)
		T.ok(share < 1 and fits, "30 m from two borders")
		share, fits = place(0, 0, 300)
		T.ok(share < 1 and fits, "wider than the level")
		share, fits = place(-200, -400, 125)
		T.ok(math.abs(share - 0.5) < 1e-6 and not fits, "in the corner itself")
	end
end)

T.test("circle: unknown borders keep the full radius", function()
	local _, _, r = R.place_circle(10, 20, 125, nil, math.random)
	T.eq(r, 125)
end)

T.test("drawn circle: never smaller than asked, at most 4 % bigger", function()
	for size = 8, 500, 0.37 do
		local got = R.ladder_size(R.ladder_index(size))
		T.ok(got >= size * 0.9999 and got <= size * 1.0401, size .. " -> " .. got)
	end
	T.eq(R.ladder_index(1), 1)
	T.eq(R.ladder_index(1e6), R.LADDER_COUNT)
end)

T.test("lowest pay: rounding, economy factor, branches, nothing to read", function()
	T.eq(R.lowest_pay("%=reward_random_money(7000:8000) =reward_stash(true)%", 1), 7000)
	T.eq(R.lowest_pay("%=reward_random_money(7000:8000)%", 0.51), 3600)
	T.eq(R.lowest_pay("%=reward_money(7000)%", 0.5), 3500)
	T.eq(R.lowest_pay("{+a} %=reward_random_money(9000:9500)%, %=reward_random_money(4000:5000)%", 1), 4000)
	T.eq(R.lowest_pay("{+a} %=reward_money(500)%, %+b%", 1), 500)
	T.eq(R.lowest_pay("%=reward_stash(true)%", 1), 0)
	T.eq(R.lowest_pay(nil, 1), 0)
end)

T.test("advance: full share for a friend, half for a neutral, nothing below 0", function()
	local function both(...) return table.concat({ R.advance(...) }, "/") end
	T.eq(both(8000, 1000, 40, 20), "3200/640")
	T.eq(both(8000, 999, 40, 20), "1600/320")
	T.eq(both(8000, 0, 40, 0), "1600/0")
	T.eq(both(8000, -1, 40, 20), "0/0")
	T.eq(both(100, 0, 40, 20), "0/0")
	local sum, fee = R.advance(8000, 5000, 50, 50)
	T.ok(sum + fee < 8000, "always less than the pay")
end)

T.test("date of a game hour", function()
	T.eq(R.date_text(0), "01.01, 00:00")
	T.eq(R.date_text(59 * 24 + 5.5), "29.02, 05:30")
	T.eq(R.date_text(366 * 24), "01.01, 00:00")
	T.eq(R.date_text((366 + 59) * 24), "01.03, 00:00")
	T.eq(R.date_text(23.9999), "02.01, 00:00")
end)

T.test("natures: shares add up, the same key gives the same nature, all four appear about as often as planned", function()
	local sum, count = 0, {}
	for _, n in pairs(R.NATURES) do sum = sum + n.share end
	near(sum, 1)
	for i = 1, 10000 do
		local name = R.nature("sim_default_stalker_1|name_" .. i)
		T.eq(name, R.nature("sim_default_stalker_1|name_" .. i))
		count[name] = (count[name] or 0) + 1
	end
	for name, n in pairs(R.NATURES) do
		T.ok(math.abs((count[name] or 0) / 10000 - n.share) < 0.03, name .. " " .. tostring(count[name]))
	end
end)

T.test("a nature moves a chance within 5 to 95 %; never and always stay", function()
	near(R.shift_chance(0.6, -0.2), 0.4)
	near(R.shift_chance(0.1, -0.2), 0.05)
	near(R.shift_chance(0.9, 0.2), 0.95)
	near(R.shift_chance(0.02, 0), 0.02)
	near(R.shift_chance(0, 0.2), 0)
	near(R.shift_chance(1, -0.2), 1)
end)

return T.run()
