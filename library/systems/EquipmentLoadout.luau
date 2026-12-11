--!strict
-- Server-owned selection only, not inventory or stat mutation.
local E = {}
local function validId(id: any): boolean
	return type(id) == "string" and #id >= 1 and #id <= 64 and id:match("^[%w_%-]+$") ~= nil
end
function E.new(slots: {string}, itemSlots: {[string]: string})
	assert(type(slots) == "table" and #slots >= 1 and #slots <= 32, "slots")
	local allowed: {[string]: boolean} = {}
	for _, slot in ipairs(slots) do
		assert(validId(slot) and not allowed[slot], "slot")
		allowed[slot] = true
	end
	local catalog: {[string]: string} = {}
	local count = 0
	for item, slot in itemSlots do
		count += 1
		assert(count <= 512 and validId(item) and validId(slot) and allowed[slot], "item")
		catalog[item] = slot
	end
	local selected: {[string]: string} = {}
	local loadout = {}
	function loadout.snapshot(): {[string]: string}
		return table.clone(selected)
	end
	function loadout.equip(item: string, owned: {[string]: number}): boolean
		if type(item) ~= "string" or type(owned) ~= "table" or getmetatable(owned) ~= nil then return false end
		local slot = catalog[item]
		local n = owned[item]
		if not slot or type(n) ~= "number" or n % 1 ~= 0 or n < 1 or n > 1e9 then return false end
		selected[slot] = item
		return true
	end
	function loadout.unequip(slot: string): boolean
		if type(slot) ~= "string" or not selected[slot] then return false end
		selected[slot] = nil
		return true
	end
	function loadout.reconcile(owned: {[string]: number}): number
		assert(type(owned) == "table" and getmetatable(owned) == nil, "owned")
		local removed = 0
		for slot, item in selected do
			local n = owned[item]
			if type(n) ~= "number" or n % 1 ~= 0 or n < 1 or n > 1e9 then
				selected[slot] = nil
				removed += 1
			end
		end
		return removed
	end
	return loadout
end
return E
