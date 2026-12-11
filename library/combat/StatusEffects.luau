--!strict
-- One private server-owned effect set per actor. No scheduler or engine calls.
local S = {}
type Rule = {duration: number, maxStacks: number, speedPerStack: number}
type Active = {stacks: number, expires: number}
local function finite(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
function S.new(definitions: {[string]: Rule})
	local rules: {[string]: Rule} = {}
	local count = 0
	for id, rule in definitions do
		count += 1
		assert(count <= 64 and type(id) == "string" and #id >= 1 and #id <= 64, "effect")
		assert(type(rule) == "table" and finite(rule.duration, 0.1, 3600), "duration")
		assert(finite(rule.maxStacks, 1, 16) and rule.maxStacks % 1 == 0, "stacks")
		assert(finite(rule.speedPerStack, -1, 1), "speed")
		rules[id] = {duration = rule.duration, maxStacks = rule.maxStacks, speedPerStack = rule.speedPerStack}
	end
	local active: {[string]: Active} = {}
	local last = -math.huge
	local effects = {}
	local function advance(now: number): boolean
		if not finite(now, 0, 1e12) or now < last then return false end
		last = now
		for id, entry in active do
			if now >= entry.expires then active[id] = nil end
		end
		return true
	end
	function effects.apply(id: string, now: number): boolean
		if type(id) ~= "string" or not rules[id] or not advance(now) then return false end
		local rule = rules[id]
		local previous = active[id]
		active[id] = {
			stacks = math.min(rule.maxStacks, if previous then previous.stacks + 1 else 1),
			expires = now + rule.duration,
		}
		return true
	end
	function effects.remove(id: string, now: number): boolean
		if type(id) ~= "string" or not advance(now) or not active[id] then return false end
		active[id] = nil
		return true
	end
	function effects.snapshot(now: number): {[string]: Active}?
		if not advance(now) then return nil end
		local copy: {[string]: Active} = {}
		for id, entry in active do copy[id] = table.clone(entry) end
		return copy
	end
	function effects.speedMultiplier(now: number): number?
		if not advance(now) then return nil end
		local total = 1
		-- Stable accumulation order for fractional modifiers.
		local ids = {}
		for id in active do table.insert(ids, id) end
		table.sort(ids)
		for _, id in ids do total += rules[id].speedPerStack * active[id].stacks end
		return math.clamp(total, 0, 3)
	end
	return effects
end
return S
