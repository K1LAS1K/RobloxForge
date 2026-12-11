local G = require("./SessionGate")
local S = require("./PayloadSchema")
local R = require("./RemoteRouter")
local B = require("./RemoteBudget")
local gate = G.new(4)
local schema = S.compile({generation={kind="number",min=1,integer=true},
	sequence={kind="number",min=1,integer=true}, item={kind="string",min=1,max=16}})
local grants = 0
local router = R.new(B,{collect={
	validate=function(raw) return schema.validate(raw) ~= nil end,
	handle=function(user, raw)
		-- Example only: actual ownership and distance checks must precede accept.
		if raw.item ~= "ore" then return end
		if gate.accept(user,raw.generation,raw.sequence) then grants += 1 end
	end
}},4)
local generation = gate.open(1)
assert(router.dispatch(1,"collect",{generation=generation,sequence=1,item="ore"},1)=="ok")
assert(router.dispatch(1,"collect",{generation=generation,sequence=1,item="ore"},2)=="ok")
assert(grants==1)
assert(router.dispatch(1,"collect",{generation=generation,sequence=3,item="ore"},3)=="ok")
assert(grants==1)
assert(gate.close(1,generation) and router.remove(1))
local newGeneration = gate.open(1)
assert(router.dispatch(1,"collect",{generation=generation,sequence=2,item="ore"},4)=="ok")
assert(grants==1)
assert(router.dispatch(1,"collect",{generation=newGeneration,sequence=1,item="ore"},5)=="ok")
assert(grants==2)
assert(router.dispatch(1,"collect",{generation=newGeneration,sequence=2,item="ore",price=0},6)=="invalid")
assert(grants==2)
print("SessionComposition OK")
