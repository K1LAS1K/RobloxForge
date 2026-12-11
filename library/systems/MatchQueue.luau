--!strict
-- Bounded, in-server FIFO matchmaking queue. No yields or cross-server coordination.
local Q = {}
local function valid(id: any): boolean
	return type(id) == "number" and id % 1 == 0 and id >= 1 and id <= 2^53 - 1
end
function Q.new(capacity: number)
	assert(type(capacity) == "number" and capacity % 1 == 0 and capacity >= 1 and capacity <= 1000, "capacity")
	local ids: {number} = {}
	local queued: {[number]: boolean} = {}
	local queue = {}
	function queue.count(): number
		return #ids
	end
	function queue.snapshot(): {number}
		return table.clone(ids)
	end
	function queue.join(id: number): boolean
		if not valid(id) or queued[id] or #ids >= capacity then return false end
		queued[id] = true
		table.insert(ids, id)
		return true
	end
	function queue.leave(id: number): boolean
		if not valid(id) or not queued[id] then return false end
		local index = table.find(ids, id)
		assert(index ~= nil)
		table.remove(ids, index)
		queued[id] = nil
		return true
	end
	function queue.take(size: number): {number}?
		if type(size) ~= "number" or size % 1 ~= 0 or size < 1 or size > #ids then return nil end
		local selected: {number} = {}
		for i = 1, size do
			local id = ids[i]
			selected[i] = id
			queued[id] = nil
		end
		local remaining = #ids - size
		for i = 1, remaining do ids[i] = ids[i + size] end
		for i = #ids, remaining + 1, -1 do table.remove(ids, i) end
		return selected
	end
	return queue
end
return Q
