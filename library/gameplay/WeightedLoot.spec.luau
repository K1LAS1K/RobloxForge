local L = require("./WeightedLoot")
local pool = {{id="common",weight=3},{id="rare",weight=1}}
assert(L.pick(pool,0)=="common")
assert(L.pick(pool,0.749)=="common")
assert(L.pick(pool,0.75)=="rare")
assert(L.pick({},0)==nil)
assert(L.pick(pool,0/0)==nil)
assert(L.pick({{id="bad",weight=math.huge}},0)==nil)
assert(L.pick({{id="x",weight=1},{id="x",weight=1}},0)==nil)
