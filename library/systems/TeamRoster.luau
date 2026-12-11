--!strict
-- Server-owned team assignment, bounded membership and deterministic balancing.
local T = {}
local function validId(id: any): boolean
	return type(id) == "number" and id % 1 == 0 and id ~= 0 and math.abs(id) <= 2^53 - 1
end
local function validCapacity(n: any): boolean
	return type(n) == "number" and n % 1 == 0 and n >= 1 and n <= 100
end
function T.new(definitions: {[string]: number})
	local limits: {[string]: number} = {}
	local counts: {[string]: number} = {}
	local members: {[number]: string} = {}
	local names: {string} = {}
	for name, cap in definitions do
		assert(#names < 16 and type(name) == "string" and #name >= 1 and #name <= 32, "team")
		assert(validCapacity(cap), "capacity")
		limits[name], counts[name] = cap, 0
		table.insert(names, name)
	end
	assert(#names >= 2, "at least two teams")
	table.sort(names)
	local roster = {}
	function roster.teamOf(id: number): string?
		if not validId(id) then return nil end
		return members[id]
	end
	function roster.assign(id: number, name: string): boolean
		if not validId(id) or type(name) ~= "string" or not limits[name] then return false end
		local old = members[id]
		if old == name then return true end
		if counts[name] >= limits[name] then return false end
		if old then counts[old] -= 1 end
		members[id] = name
		counts[name] += 1
		return true
	end
	function roster.autoAssign(id: number): string?
		if not validId(id) then return nil end
		if members[id] then return members[id] end
		local best: string? = nil
		for _, name in names do
			if counts[name] < limits[name] then
				-- Lowest fill fraction; stable alphabetical tie-break.
				if best == nil or counts[name] * limits[best] < counts[best] * limits[name] then best = name end
			end
		end
		if best and roster.assign(id, best) then return best end
		return nil
	end
	function roster.remove(id: number): boolean
		if not validId(id) then return false end
		local old = members[id]
		if not old then return false end
		members[id] = nil
		counts[old] -= 1
		return true
	end
	function roster.snapshot()
		return {members = table.clone(members), counts = table.clone(counts)}
	end
	return roster
end
return T
