--!strict
-- One server-owned race attempt per participant. Gate identity and overlap
-- must be verified by the caller; this is not vehicle or teleport validation.
local R = {}
local function finite(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
function R.new(gates: number, laps: number, start: number, timeout: number)
	assert(finite(gates, 2, 128) and gates % 1 == 0, "gates")
	assert(finite(laps, 1, 100) and laps % 1 == 0, "laps")
	assert(finite(start, 0, 1e12) and finite(timeout, 0.1, 86400), "time")
	local nextGate, completedLaps = 1, 0
	local phase = "running"
	local last = start
	local finished: number? = nil
	local race = {}
	local function advance(now: number): boolean
		if not finite(now, 0, 1e12) or now < last then return false end
		last = now
		if phase == "running" and now >= start + timeout then phase = "timeout" end
		return true
	end
	function race.pass(gate: number, now: number): boolean
		if not advance(now) or phase ~= "running" or gate ~= nextGate then return false end
		if nextGate == gates then
			completedLaps += 1
			nextGate = 1
			if completedLaps == laps then
				phase = "finished"
				finished = now - start
			end
		else
			nextGate += 1
		end
		return true
	end
	function race.snapshot(now: number)
		if not advance(now) then return nil end
		return {phase = phase, nextGate = nextGate, completedLaps = completedLaps,
			elapsed = finished or math.min(now - start, timeout)}
	end
	return race
end
return R
