--!strict
-- One server-owned party. Membership changes must be authorized by the caller.
local P = {}
local function idValid(id: any): boolean
	return type(id) == "number" and id % 1 == 0 and id >= 1 and id <= 2^53 - 1
end
function P.new(owner: number, capacity: number)
	assert(idValid(owner), "owner")
	assert(type(capacity) == "number" and capacity % 1 == 0 and capacity >= 1 and capacity <= 100, "capacity")
	local ids: {number} = {owner}
	local members: {[number]: boolean} = {[owner] = true}
	local leader: number? = owner
	local party = {}
	function party.snapshot(): {number}
		return table.clone(ids)
	end
	function party.leader(): number?
		return leader
	end
	function party.contains(id: number): boolean
		return idValid(id) and members[id] == true
	end
	function party.add(actor: number, id: number): boolean
		if not idValid(actor) or actor ~= leader or not idValid(id) or members[id] or #ids >= capacity then
			return false
		end
		members[id] = true
		table.insert(ids, id)
		return true
	end
	function party.transfer(actor: number, id: number): boolean
		if not idValid(actor) or actor ~= leader or not party.contains(id) then return false end
		leader = id
		return true
	end
	function party.remove(actor: number, id: number): boolean
		if not idValid(actor) or not party.contains(id) or (actor ~= leader and actor ~= id) then return false end
		members[id] = nil
		local index = table.find(ids, id)
		assert(index ~= nil)
		table.remove(ids, index)
		if leader == id then leader = ids[1] end
		return true
	end
	return party
end
return P
