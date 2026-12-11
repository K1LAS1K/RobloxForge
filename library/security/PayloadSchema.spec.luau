local S = require("./PayloadSchema")
local defs = {item={kind="string",min=1,max=16}, quantity={kind="number",min=1,max=10,integer=true},
	confirm={kind="boolean"}, note={kind="string",optional=true}}
local schema = S.compile(defs)
defs.quantity.max = 999
local input = {item="ore",quantity=2,confirm=false}
local out, reason = schema.validate(input)
assert(reason == "ok" and out.confirm == false and out.note == nil)
out.quantity = 9
assert(input.quantity == 2)
assert(schema.validate({item="ore",quantity=11,confirm=true}) == nil)
assert(schema.validate({item="ore",quantity=1.5,confirm=true}) == nil)
assert(schema.validate({item="ore",quantity=0/0,confirm=true}) == nil)
assert(schema.validate({item="ore",quantity=2}) == nil)
assert(schema.validate({item="",quantity=2,confirm=true}) == nil)
assert(schema.validate({item="ore",quantity=2,confirm=true,extra=1}) == nil)
assert(schema.validate({item={},quantity=2,confirm=true}) == nil)
assert(schema.validate(setmetatable(input, {})) == nil)
assert(not pcall(S.compile,{bad={kind="number",min=3,max=1}}))
assert(not pcall(S.compile,{bad={kind="string",max=129}}))
assert(not pcall(S.compile,{bad={kind="boolean",integer=true}}))
assert(S.compile({}).validate({}) ~= nil)
print("PayloadSchema OK")
