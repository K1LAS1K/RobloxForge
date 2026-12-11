--!strict
-- Example pure migration to ProfileState schema 1.
-- Legacy schema 0 is explicitly defined here, not inferred from unknown records.
local M = {}
local function integer(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n % 1 == 0 and n >= lo and n <= hi
end
local function plain(value: any): boolean
	return type(value) == "table" and getmetatable(value) == nil
end
local function exact(value: any, fields: {[string]: boolean}): boolean
	if not plain(value) then return false end
	for k in value do if type(k) ~= "string" or not fields[k] then return false end end
	for k in fields do if value[k] == nil then return false end end
	return true
end
function M.convert(record: any): (any, string)
	if record == nil then return nil, "new" end
	if not plain(record) or not integer(record.revision, 0, 1e9) then return nil, "invalid" end
	local values
	if record.schema == 0 then
		if not exact(record, {schema=true, revision=true, coins=true, xp=true}) then return nil, "invalid" end
		values = {coins=record.coins, xp=record.xp, stage=1}
	elseif record.schema == 1 then
		if not exact(record, {schema=true, revision=true, values=true})
			or not exact(record.values, {coins=true, xp=true, stage=true}) then return nil, "invalid" end
		values = record.values
	else
		return nil, "unsupported"
	end
	if not integer(values.coins, 0, 1e9) or not integer(values.xp, 0, 1e9)
		or not integer(values.stage, 1, 100000) then return nil, "invalid" end
	-- Pure preview: preserve revision; durable conversion needs a separate
	-- UpdateAsync transaction that verifies the original schema and revision.
	return {schema=1, revision=record.revision, values={
		coins=values.coins, xp=values.xp, stage=values.stage}},
		if record.schema == 0 then "migrated" else "current"
end
return M
