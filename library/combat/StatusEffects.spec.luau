local S = require("./StatusEffects")
local rules = {slow = {duration = 5, maxStacks = 2, speedPerStack = -0.25},
	haste = {duration = 2, maxStacks = 1, speedPerStack = 0.5}}
local s = S.new(rules)
rules.slow.duration = 100
assert(s.speedMultiplier(0) == 1)
assert(s.apply("slow", 1) and s.apply("slow", 2) and s.apply("slow", 3))
assert(s.snapshot(3).slow.stacks == 2 and s.snapshot(3).slow.expires == 8)
assert(s.speedMultiplier(3) == 0.5)
assert(s.apply("haste", 4) and s.speedMultiplier(4) == 1)
assert(s.speedMultiplier(6) == 0.5)
local copy = s.snapshot(6)
copy.slow.stacks = 99
assert(s.snapshot(6).slow.stacks == 2)
assert(not s.apply("slow", 5) and not s.apply("missing", 6))
assert(s.snapshot(0/0) == nil)
assert(s.speedMultiplier(8) == 1)
assert(s.apply("haste", 9) and s.remove("haste", 9))
assert(not s.remove("haste", 9))
assert(not pcall(S.new, {bad = {duration = 0, maxStacks = 1, speedPerStack = 0}}))
local extreme = S.new({stop = {duration = 1, maxStacks = 2, speedPerStack = -1}})
assert(extreme.apply("stop", 0) and extreme.apply("stop", 0))
assert(extreme.speedMultiplier(0) == 0)
print("StatusEffects OK")
