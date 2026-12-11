--!strict
-- Original bounded per-player faction scores. Trusted server changes only.
local F = {}
type Definition = {minimum: number, maximum: number, initial: number}
local function integer(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n % 1 == 0 and n >= lo and n <= hi
end
function F.new(definitions: {[string]: Definition})
	local rules: {[string]: Definition} = {}
	local scores: {[string]: number} = {}
	local count = 0
	for id, def in definitions do
		count += 1
		assert(count <= 64 and type(id) == "string" and #id >= 1 and #id <= 64, "faction")
		assert(type(def) == "table" and integer(def.minimum,-1000000,1000000)
			and integer(def.maximum,def.minimum,1000000)
			and integer(def.initial,def.minimum,def.maximum), "bounds")
		rules[id] = {minimum=def.minimum,maximum=def.maximum,initial=def.initial}
		scores[id] = def.initial
	end
	assert(count > 0,"empty factions")
	local reputation = {}
	function reputation.get(id: string): number?
		if type(id) ~= "string" then return nil end
		return scores[id]
	end
	function reputation.meets(id: string, threshold: number): boolean
		local score = reputation.get(id)
		return score ~= nil and integer(threshold,-1000000,1000000) and score >= threshold
	end
	function reputation.apply(deltas: {[string]: number}): boolean
		if type(deltas) ~= "table" or getmetatable(deltas) ~= nil then return false end
		local updates: {[string]: number} = {}
		local size = 0
		for id, delta in deltas do
			size += 1
			if size > count or type(id) ~= "string" or rules[id] == nil
				or not integer(delta,-1000000,1000000) then return false end
			local rule = rules[id]
			local value = scores[id] + delta
			if value < rule.minimum or value > rule.maximum then return false end
			updates[id] = value
		end
		if size == 0 then return false end
		for id, value in updates do scores[id] = value end
		return true
	end
	function reputation.snapshot(): {[string]: number}
		return table.clone(scores)
	end
	return reputation
end
return F
