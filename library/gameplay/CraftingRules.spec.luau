local C=require("./CraftingRules")
local bag={wood=4,ore=2}
local recipe={inputs={wood=2,ore=1},outputs={tool=1}}
local nextBag=assert(C.apply(bag,recipe,2,10))
assert(nextBag.wood==nil and nextBag.ore==nil and nextBag.tool==2)
assert(bag.wood==4 and bag.ore==2)
assert(C.apply(bag,recipe,3,10)==nil)
assert(C.apply(bag,recipe,1,1)==nil)
assert(C.apply(bag,recipe,0/0,10)==nil)
assert(C.apply(bag,{inputs={},outputs={tool=1}},1,10)==nil)
