--!strict
-- Bounded server-owned session generation and ordered request sequence.
-- A generation is NOT a secret, authentication or a durable idempotency key.
local G = {}
local MAX = 2^53 - 1
type Entry = {generation: number, sequence: number}
local function integer(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n % 1 == 0 and n >= lo and n <= hi
end
function G.new(capacity: number)
	assert(integer(capacity, 1, 1000), "capacity")
	local entries: {[number]: Entry} = {}
	local count, serial = 0, 0
	local gate = {}
	function gate.open(userId: number): number?
		if not integer(userId, -MAX, MAX) or userId == 0 or entries[userId]
			or count >= capacity or serial >= MAX then return nil end
		serial += 1
		count += 1
		entries[userId] = {generation=serial, sequence=0}
		return serial
	end
	function gate.close(userId: number, generation: number): boolean
		if not integer(userId, -MAX, MAX) then return false end
		local entry = entries[userId]
		if not entry or entry.generation ~= generation then return false end
		entries[userId] = nil
		count -= 1
		return true
	end
	function gate.accept(userId: number, generation: number, sequence: number): (boolean, string)
		if not integer(userId, -MAX, MAX) or not integer(generation, 1, MAX)
			or not integer(sequence, 1, MAX) then return false, "invalid" end
		local entry = entries[userId]
		if not entry or entry.generation ~= generation then return false, "session" end
		if sequence <= entry.sequence then return false, "replay" end
		if sequence ~= entry.sequence + 1 then return false, "order" end
		entry.sequence = sequence
		return true, "ok"
	end
	function gate.snapshot(userId: number): Entry?
		if not integer(userId, -MAX, MAX) or not entries[userId] then return nil end
		return table.clone(entries[userId])
	end
	function gate.count(): number
		return count
	end
	return gate
end
return G
