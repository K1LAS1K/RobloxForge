--!strict
-- Fixed-size recent server request-key window, per authorized actor.
-- Evicted keys may be accepted again; not durable exactly-once processing.
local W = {}
local function valid(id: any): boolean
	return type(id) == "string" and #id >= 1 and #id <= 64
end
function W.new(capacity: number)
	assert(type(capacity) == "number" and capacity % 1 == 0 and capacity >= 1 and capacity <= 1024, "capacity")
	local ring: {string} = {}
	local seen: {[string]: boolean} = {}
	local nextIndex, count = 1, 0
	local window = {}
	function window.contains(id: string): boolean
		return valid(id) and seen[id] == true
	end
	function window.accept(id: string): boolean
		if not valid(id) or seen[id] then return false end
		local evicted = ring[nextIndex]
		if evicted then seen[evicted] = nil else count += 1 end
		ring[nextIndex] = id
		seen[id] = true
		nextIndex = nextIndex % capacity + 1
		return true
	end
	function window.count(): number
		return count
	end
	function window.clear()
		table.clear(ring)
		table.clear(seen)
		nextIndex, count = 1, 0
	end
	return window
end
return W
