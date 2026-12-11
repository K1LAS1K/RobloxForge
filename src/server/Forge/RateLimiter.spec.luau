local R = require("./RateLimiter")
local now = 10
local limiter = R.new(2, 2, function() return now end)
assert(limiter:allow(1, "attack") and limiter:allow(1, "attack"))
assert(not limiter:allow(1, "attack"))
assert(limiter:allow(1, "jump") and limiter:allow(2, "attack"))
now = 10.25
assert(not limiter:allow(1, "attack"))
now = 10.5
assert(limiter:allow(1, "attack"))
now = 9
assert(not limiter:allow(1, "attack"))
now = 10.75
assert(not limiter:allow(1, "attack"))
now = 11
assert(limiter:allow(1, "attack"))
limiter:clear(1)
assert(limiter:allow(1, "attack"))
assert(not pcall(R.new, 0, 2))
print("RateLimiter OK")
