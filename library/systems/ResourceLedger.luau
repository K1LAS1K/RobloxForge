--!strict
-- In-memory, non-yielding atomic batch mutation; one ledger per server-owned actor.
-- Not a persistence or cross-player transaction system.
local L = {}
local function integer(n: any, min: number, max: number): boolean
	return type(n) == "number" and n % 1 == 0 and n >= min and n <= max
end
function L.new(caps: {[string]: number}, initial: {[string]: number}?)
	local limits: {[string]: number} = {}
	local balances: {[string]: number} = {}
	local n = 0
	for id, cap in caps do
		n += 1
		assert(n <= 128 and type(id) == "string" and #id >= 1 and #id <= 64, "resource")
		assert(integer(cap, 0, 1e9), "cap")
		limits[id] = cap
		balances[id] = 0
	end
	for id, value in initial or {} do
		assert(limits[id] ~= nil and integer(value, 0, limits[id]), "initial")
		balances[id] = value
	end
	local ledger = {}
	function ledger.snapshot(): {[string]: number}
		return table.clone(balances)
	end
	function ledger.apply(raw: any): (boolean, string)
		if type(raw) ~= "table" or getmetatable(raw) ~= nil then return false, "input" end
		local staged: {[string]: number} = {}
		local count = 0
		for id, delta in raw do
			count += 1
			if count > 128 or type(id) ~= "string" or limits[id] == nil or not integer(delta, -1e9, 1e9) then
				return false, "input"
			end
			local nextValue = balances[id] + delta
			if nextValue < 0 then return false, "insufficient" end
			if nextValue > limits[id] then return false, "capacity" end
			staged[id] = nextValue
		end
		if count == 0 then return false, "empty" end
		for id, value in staged do balances[id] = value end
		return true, "ok"
	end
	return ledger
end
return L
