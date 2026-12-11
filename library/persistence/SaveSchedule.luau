--!strict
-- Pure bounded autosave scheduling. No DataStore calls, callbacks or retries.
local S = {}
type Entry = {due: number, token: number?}
local function number(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
local function validId(id: any): boolean
	return type(id) == "string" and #id >= 1 and #id <= 50
end
function S.new(capacity: number, interval: number)
	assert(number(capacity, 1, 1000) and capacity % 1 == 0, "capacity")
	assert(number(interval, 1, 86400), "interval")
	local entries: {[string]: Entry} = {}
	local count, sequence = 0, 0
	local last = -math.huge
	local scheduler = {}
	local function advance(now: number): boolean
		if not number(now, 0, 1e12) or now < last then return false end
		last = now
		return true
	end
	function scheduler.add(id: string, now: number): boolean
		if not validId(id) or entries[id] or count >= capacity or not advance(now) then return false end
		entries[id] = {due = now + interval, token = nil}
		count += 1
		return true
	end
	function scheduler.remove(id: string): boolean
		if not validId(id) or not entries[id] or entries[id].token ~= nil then return false end
		entries[id] = nil
		count -= 1
		return true
	end
	function scheduler.take(now: number, budget: number)
		if not number(budget, 0, 1000) or budget % 1 ~= 0 or not advance(now) then return nil end
		local candidates = {}
		for id, entry in entries do
			if entry.token == nil and entry.due <= now then table.insert(candidates, id) end
		end
		table.sort(candidates, function(a, b)
			local x, y = entries[a].due, entries[b].due
			return if x == y then a < b else x < y
		end)
		local tickets = {}
		for i = 1, math.min(budget, #candidates) do
			if sequence >= 2^53 - 1 then break end
			sequence += 1
			local id = candidates[i]
			entries[id].token = sequence
			table.insert(tickets, {id = id, token = sequence})
		end
		return tickets
	end
	function scheduler.finish(id: string, token: number, now: number, result: string): boolean
		if not validId(id) or not entries[id] or entries[id].token == nil
			or entries[id].token ~= token or (result ~= "saved" and result ~= "clean"
				and result ~= "deferred" and result ~= "freeze") or not advance(now) then return false end
		if result == "freeze" then
			entries[id] = nil
			count -= 1
		else
			entries[id].token = nil
			entries[id].due = now + interval
		end
		return true
	end
	function scheduler.count(): number
		return count
	end
	return scheduler
end
return S
