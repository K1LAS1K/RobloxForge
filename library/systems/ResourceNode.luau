--!strict
-- Bounded shared resource node; replenish lazily after depletion.
local N = {}
local function finite(n: any): boolean
	return type(n) == "number" and n == n and math.abs(n) <= 1e12
end
function N.new(capacity: number, refillSeconds: number)
	assert(finite(capacity) and capacity % 1 == 0 and capacity >= 1 and capacity <= 10000, "capacity")
	assert(finite(refillSeconds) and refillSeconds >= 0.1 and refillSeconds <= 86400, "refill")
	local remaining = capacity
	local deadline: number? = nil
	local last = -math.huge
	local node = {}
	local function advance(now: number): boolean
		if not finite(now) or now < last then return false end
		last = now
		if deadline ~= nil and now >= deadline then
			remaining = capacity
			deadline = nil
		end
		return true
	end
	function node.snapshot(now: number): (number?, number?)
		if not advance(now) then return nil, nil end
		return remaining, if deadline then math.max(0, deadline - now) else 0
	end
	function node.take(now: number): boolean
		if not advance(now) or remaining == 0 then return false end
		remaining -= 1
		if remaining == 0 then deadline = now + refillSeconds end
		return true
	end
	return node
end
return N
