--!strict
-- One server-owned instance per actor. Pass a monotonic server clock.
local C = {}
local function finite(n: any): boolean
	return type(n) == "number" and n == n and math.abs(n) <= 1e12
end
function C.new(durations: {[string]: number})
	local rules: {[string]: number} = {}
	local count = 0
	for id, duration in durations do
		count += 1
		assert(count <= 128 and type(id) == "string" and #id >= 1 and #id <= 64, "ability")
		assert(finite(duration) and duration >= 0 and duration <= 86400, "duration")
		rules[id] = duration
	end
	local deadlines: {[string]: number} = {}
	local last = -math.huge
	local gate = {}
	function gate.remaining(id: string, now: number): number?
		if type(id) ~= "string" or rules[id] == nil or not finite(now) or now < last then return nil end
		return math.max(0, (deadlines[id] or now) - now)
	end
	function gate.tryUse(id: string, now: number): (boolean, number?)
		local left = gate.remaining(id, now)
		if left == nil then return false, nil end
		last = now
		if left > 0 then return false, left end
		deadlines[id] = now + rules[id]
		return true, 0
	end
	return gate
end
return C
