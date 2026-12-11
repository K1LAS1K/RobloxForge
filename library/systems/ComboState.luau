--!strict
-- Only call hit after the server has validated an eligible gameplay event.
local C = {}
local function validTime(now: any): boolean
	return type(now) == "number" and now == now and math.abs(now) <= 1e12
end
function C.new(window: number, maximum: number)
	assert(validTime(window) and window > 0 and window <= 3600, "window")
	assert(type(maximum) == "number" and maximum % 1 == 0 and maximum >= 1 and maximum <= 10000, "maximum")
	local streak = 0
	local lastHit = -math.huge
	local lastSeen = -math.huge
	local combo = {}
	local function advance(now: number): boolean
		if not validTime(now) or now < lastSeen then return false end
		lastSeen = now
		if now - lastHit >= window then streak = 0 end
		return true
	end
	function combo.hit(now: number): number?
		if not advance(now) then return nil end
		streak = math.min(maximum, streak + 1)
		lastHit = now
		return streak
	end
	function combo.get(now: number): number?
		if not advance(now) then return nil end
		return streak
	end
	function combo.reset(now: number): boolean
		if not advance(now) then return false end
		streak = 0
		lastHit = -math.huge
		return true
	end
	return combo
end
return C
