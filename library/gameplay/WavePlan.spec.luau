local W=require("./WavePlan")
assert(#W.plan(1)==6)
local five=W.plan(5)
assert(five[#five].kind=="boss" and five[#five].health==240)
assert(#W.plan(100)==50)
for i,e in W.plan(100) do assert(e.health<=20000 and (i==1 or e.at>0)) end
assert(not pcall(W.plan,0))
assert(not pcall(W.plan,0/0))
