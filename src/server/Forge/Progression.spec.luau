local P = require("./Progression")
assert(P.levelForXP(0) == 1 and P.levelForXP(99) == 1)
assert(P.levelForXP(100) == 2)
local xp, level = P.grant(99, 1)
assert(xp == 100 and level == 2)
xp, level = P.grant(999999999, 100)
assert(xp == 1e9 and level == 10000001)
for _, invalid in {-1, 0.1, math.huge, 0/0} do
	assert(not pcall(P.levelForXP, invalid))
	assert(not pcall(P.grant, 0, invalid))
end
print("Progression OK")
