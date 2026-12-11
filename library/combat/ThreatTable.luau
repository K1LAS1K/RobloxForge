--!strict
-- Bounded NPC threat roster. Caller supplies verified attacker and eligibility.
local T = {}
local function validId(id: any): boolean
	return type(id) == "number" and id % 1 == 0 and id >= 1 and id <= 2^53 - 1
end
local function finite(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
function T.new(capacity: number, lifetime: number)
	assert(finite(capacity, 1, 256) and capacity % 1 == 0, "capacity")
	assert(finite(lifetime, 0.1, 3600), "lifetime")
	type Entry = {score: number, expires: number}
	local entries: {[number]: Entry} = {}
	local count = 0
	local last = -math.huge
	local threat = {}
	local function advance(now: number): boolean
		if not finite(now, 0, 1e12) or now < last then return false end
		last = now
		for id, entry in entries do
			if now >= entry.expires then entries[id] = nil; count -= 1 end
		end
		return true
	end
	function threat.add(id: number, amount: number, now: number): boolean
		if not validId(id) or not finite(amount, 0.001, 1e6) or not advance(now) then return false end
		local entry = entries[id]
		if not entry then
			if count >= capacity then return false end
			entry = {score = 0, expires = 0}
			entries[id] = entry
			count += 1
		end
		entry.score = math.min(1e9, entry.score + amount)
		entry.expires = now + lifetime
		return true
	end
	function threat.remove(id: number): boolean
		if not validId(id) or not entries[id] then return false end
		entries[id] = nil
		count -= 1
		return true
	end
	function threat.best(now: number, eligible: {[number]: boolean}): (number?, number?)
		if type(eligible) ~= "table" or getmetatable(eligible) ~= nil or not advance(now) then return nil, nil end
		local bestId: number? = nil
		local bestScore = 0
		for id, entry in entries do
			if eligible[id] == true and (entry.score > bestScore or
				(entry.score == bestScore and (bestId == nil or id < bestId))) then
				bestId = id
				bestScore = entry.score
			end
		end
		if bestId == nil then return nil, nil end
		return bestId, bestScore
	end
	function threat.snapshot(now: number): {[number]: number}?
		if not advance(now) then return nil end
		local copy: {[number]: number} = {}
		for id, entry in entries do copy[id] = entry.score end
		return copy
	end
	function threat.clear()
		table.clear(entries)
		count = 0
	end
	return threat
end
return T
