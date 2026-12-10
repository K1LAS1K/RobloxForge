--!strict
-- Server-owned, in-memory stack inventory. Capacity counts individual units.
local Inventory = {}
Inventory.__index = Inventory

type State = {capacity: number, total: number, items: {[string]: number}}
export type Inventory = typeof(setmetatable({} :: State, Inventory))

local function positiveInteger(value: any): boolean
	return type(value) == "number" and value >= 1 and value <= 1e9 and value % 1 == 0
end

local function validItem(id: any): boolean
	return type(id) == "string" and #id >= 1 and #id <= 64 and string.match(id, "^[%w_%-]+$") ~= nil
end

function Inventory.new(capacity: number): Inventory
	assert(positiveInteger(capacity), "invalid capacity")
	return setmetatable({capacity = capacity, total = 0, items = {}}, Inventory)
end

function Inventory.add(self: Inventory, id: string, amount: number): (boolean, string?)
	if not validItem(id) or not positiveInteger(amount) then return false, "invalid_input" end
	if amount > self.capacity - self.total then return false, "capacity" end
	self.items[id] = (self.items[id] or 0) + amount
	self.total += amount
	return true, nil
end

function Inventory.remove(self: Inventory, id: string, amount: number): (boolean, string?)
	if not validItem(id) or not positiveInteger(amount) then return false, "invalid_input" end
	local count = self.items[id] or 0
	if count < amount then return false, "insufficient" end
	if count == amount then self.items[id] = nil else self.items[id] = count - amount end
	self.total -= amount
	return true, nil
end

function Inventory.snapshot(self: Inventory): {[string]: number}
	return table.clone(self.items)
end

return Inventory
