--!strict
-- Bounded single-rank unlock graph and private in-memory point balance.
local T = {}
type Rule = {cost: number, requires: {string}}
local function validId(id: any): boolean
	return type(id) == "string" and #id >= 1 and #id <= 64 and id:match("^[%w_%-]+$") ~= nil
end
local function integer(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n % 1 == 0 and n >= lo and n <= hi
end
function T.new(definitions: {[string]: Rule}, initial: number, cap: number)
	assert(integer(cap, 0, 1000000) and integer(initial, 0, cap), "points")
	local rules: {[string]: Rule} = {}
	local n = 0
	for id, rule in definitions do
		n += 1
		assert(n <= 128 and validId(id), "skill")
		assert(type(rule) == "table" and integer(rule.cost, 1, 1000000), "cost")
		assert(type(rule.requires) == "table" and #rule.requires <= 32, "prerequisites")
		local seen: {[string]: boolean} = {}
		local deps: {string} = {}
		local entries = 0
		for key, dep in rule.requires do
			entries += 1
			assert(entries <= 32 and integer(key, 1, #rule.requires), "prerequisite array")
			assert(validId(dep) and not seen[dep], "prerequisite id")
			seen[dep] = true
			deps[key] = dep
		end
		assert(entries == #rule.requires, "sparse prerequisites")
		rules[id] = {cost = rule.cost, requires = deps}
	end
	local visiting: {[string]: boolean} = {}
	local checked: {[string]: boolean} = {}
	local function visit(id: string)
		assert(rules[id] ~= nil, "unknown prerequisite")
		assert(not visiting[id], "cycle")
		if checked[id] then return end
		visiting[id] = true
		for _, dep in ipairs(rules[id].requires) do visit(dep) end
		visiting[id] = nil
		checked[id] = true
	end
	for id in rules do visit(id) end
	local points = initial
	local unlocked: {[string]: boolean} = {}
	local state = {}
	function state.snapshot()
		return {points = points, unlocked = table.clone(unlocked)}
	end
	function state.grant(amount: number): boolean
		if not integer(amount, 1, 1000000) or points + amount > cap then return false end
		points += amount
		return true
	end
	function state.unlock(id: string): (boolean, string)
		if type(id) ~= "string" or not rules[id] then return false, "unknown" end
		if unlocked[id] then return false, "already-unlocked" end
		local rule = rules[id]
		for _, dep in ipairs(rule.requires) do
			if not unlocked[dep] then return false, "prerequisite" end
		end
		if points < rule.cost then return false, "points" end
		points -= rule.cost
		unlocked[id] = true
		return true, "ok"
	end
	return state
end
return T
