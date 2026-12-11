local L = require("./ResourceLedger")
local caps = {coins = 100, ore = 10}
local a = L.new(caps, {coins = 20, ore = 1})
caps.coins = 0
assert(a.apply({coins = -5, ore = 2}))
assert(a.snapshot().coins == 15 and a.snapshot().ore == 3)
assert(not a.apply({coins = -16, ore = 1}))
assert(not a.apply({coins = -1, ore = 8}))
assert(not a.apply({unknown = 1}))
assert(not a.apply({coins = 0/0}))
assert(not a.apply({}))
assert(not a.apply(setmetatable({}, {})))
assert(a.snapshot().coins == 15 and a.snapshot().ore == 3)
local copy = a.snapshot()
copy.ore = 99
assert(a.snapshot().ore == 3)
assert(not pcall(L.new, {coins = 1}, {coins = 2}))
print("ResourceLedger OK")
