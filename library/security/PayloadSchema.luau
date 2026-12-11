--!strict
-- Compile trusted flat-field rules once; validate and copy untrusted payloads.
local S = {}
type Rule = {kind: string, optional: boolean?, min: number?, max: number?, integer: boolean?}
local function finite(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
local function nameValid(n: any): boolean
	return type(n) == "string" and #n >= 1 and #n <= 32 and n:match("^[%w_%-]+$") ~= nil
end
function S.compile(definitions: {[string]: Rule})
	assert(type(definitions) == "table" and getmetatable(definitions) == nil, "definitions")
	local rules: {[string]: Rule} = {}
	local count = 0
	for name, rule in definitions do
		count += 1
		assert(count <= 16 and nameValid(name), "field")
		assert(type(rule) == "table" and getmetatable(rule) == nil, "rule")
		assert(rule.optional == nil or type(rule.optional) == "boolean", "optional")
		local low, high = rule.min, rule.max
		if rule.kind == "number" then
			low, high = low or -1e9, high or 1e9
			assert(finite(low, -1e9, 1e9) and finite(high, low, 1e9), "number bounds")
			assert(rule.integer == nil or type(rule.integer) == "boolean", "integer")
		elseif rule.kind == "string" then
			low, high = low or 0, high or 128
			assert(finite(low, 0, 128) and finite(high, low, 128)
				and low % 1 == 0 and high % 1 == 0 and rule.integer == nil, "string bounds")
		else
			assert(rule.kind == "boolean" and low == nil and high == nil and rule.integer == nil, "boolean rule")
		end
		rules[name] = {kind=rule.kind, optional=rule.optional, min=low, max=high, integer=rule.integer}
	end
	local schema = {}
	function schema.validate(raw: any): ({[string]: any}?, string)
		if type(raw) ~= "table" or getmetatable(raw) ~= nil then return nil, "payload" end
		local out: {[string]: any} = {}
		local seen = 0
		for name, value in raw do
			seen += 1
			if seen > count or type(name) ~= "string" or not rules[name] then return nil, "unknown-field" end
			local rule = rules[name]
			if type(value) ~= rule.kind then return nil, "type" end
			if rule.kind == "number" then
				if not finite(value, rule.min :: number, rule.max :: number)
					or (rule.integer and value % 1 ~= 0) then return nil, "bounds" end
			elseif rule.kind == "string" then
				if #value < (rule.min :: number) or #value > (rule.max :: number) then return nil, "bounds" end
			end
			out[name] = value
		end
		for name, rule in rules do
			if not rule.optional and out[name] == nil then return nil, "missing-field" end
		end
		return out, "ok"
	end
	return schema
end
return S
