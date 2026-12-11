--!strict
-- Bounded explicit event windows on a trusted monotonic session clock.
-- No wall-clock conversion, scheduler tasks, callbacks, rewards or persistence.
local E = {}
type Window = {start: number, finish: number}
local function finite(n: any): boolean
	return type(n) == "number" and n == n and n >= 0 and n <= 1e12
end
function E.new(definitions: {[string]: Window})
	local windows: {[string]: Window} = {}
	local ids: {string} = {}
	for id, window in definitions do
		assert(#ids < 128 and type(id) == "string" and #id >= 1 and #id <= 64, "event")
		assert(type(window) == "table" and finite(window.start) and finite(window.finish)
			and window.finish > window.start, "window")
		windows[id] = {start=window.start, finish=window.finish}
		table.insert(ids, id)
	end
	table.sort(ids)
	local last = -math.huge
	local schedule = {}
	local function advance(now: number): boolean
		if not finite(now) or now < last then return false end
		last = now
		return true
	end
	local function phase(window: Window, now: number): string
		if now < window.start then return "upcoming" end
		if now >= window.finish then return "ended" end
		return "active"
	end
	function schedule.status(id: string, now: number): string?
		if type(id) ~= "string" or not windows[id] or not advance(now) then return nil end
		return phase(windows[id], now)
	end
	function schedule.active(now: number): {string}?
		if not advance(now) then return nil end
		local active: {string} = {}
		for _, id in ids do
			if phase(windows[id], now) == "active" then table.insert(active, id) end
		end
		return active
	end
	function schedule.nextBoundary(now: number): number?
		if not advance(now) then return nil end
		local nextTime: number? = nil
		for _, window in windows do
			for _, boundary in {window.start, window.finish} do
				if boundary > now and (nextTime == nil or boundary < nextTime) then nextTime = boundary end
			end
		end
		return nextTime
	end
	return schedule
end
return E
