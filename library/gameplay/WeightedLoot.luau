--!strict
-- Pure weighted selection. Use server-owned catalog, random source and eligibility.
local Loot = {}
export type Entry = {id: string, weight: number}
function Loot.pick(entries: {Entry}, unit: number): (string?, string?)
	if type(unit) ~= "number" or unit ~= unit or unit < 0 or unit >= 1 then return nil, "invalid_random" end
	if #entries == 0 or #entries > 10000 then return nil, "invalid_pool" end
	local total = 0
	local seen: {[string]: boolean} = {}
	for _, item in ipairs(entries) do
		if type(item.id) ~= "string" or #item.id == 0 or #item.id > 64 or seen[item.id]
			or type(item.weight) ~= "number" or item.weight ~= item.weight or item.weight <= 0 or item.weight > 1e9 then
			return nil, "invalid_entry"
		end
		seen[item.id] = true
		total += item.weight
	end
	local target = unit * total
	local acc = 0
	for _, item in ipairs(entries) do
		acc += item.weight
		if target < acc then return item.id, nil end
	end
	-- Floating-point rounding at the upper boundary.
	return entries[#entries].id, nil
end
return Loot
