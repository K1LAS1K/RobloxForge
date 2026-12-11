--!strict
-- Multi-objective progress. Reward delivery/persistence belongs to the caller.
local O = {}
local function integer(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n % 1 == 0 and n >= lo and n <= hi
end
function O.new(targets: {[string]: number})
	local limits: {[string]: number} = {}
	local values: {[string]: number} = {}
	local total = 0
	local completed = 0
	local claimed = false
	for id, target in targets do
		total += 1
		assert(total <= 64 and type(id) == "string" and #id >= 1 and #id <= 64, "objective")
		assert(integer(target, 1, 1000000), "target")
		limits[id] = target
		values[id] = 0
	end
	assert(total > 0, "empty objectives")
	local state = {}
	function state.snapshot(): {[string]: number}
		return table.clone(values)
	end
	function state.complete(): boolean
		return completed == total
	end
	function state.isClaimed(): boolean
		return claimed
	end
	function state.record(id: string, amount: number): boolean
		if claimed or type(id) ~= "string" or limits[id] == nil or not integer(amount, 1, 1000000) then
			return false
		end
		local old = values[id]
		local target = limits[id]
		if old == target then return false end
		values[id] = math.min(target, old + amount)
		if values[id] == target then completed += 1 end
		return true
	end
	function state.claim(): boolean
		if claimed or not state.complete() then return false end
		claimed = true
		return true
	end
	return state
end
return O
