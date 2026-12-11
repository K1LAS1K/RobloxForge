local T = require("./SkillTree")
local defs = {base = {cost = 2, requires = {}}, advanced = {cost = 3, requires = {"base"}},
	mastery = {cost = 1, requires = {"base", "advanced"}}}
local t = T.new(defs, 3, 10)
defs.advanced.requires[1] = "missing"
assert(not t.unlock("advanced"))
assert(t.unlock("base") and t.snapshot().points == 1)
assert(not t.unlock("base") and not t.unlock("advanced"))
assert(not t.grant(10) and not t.grant(0/0))
assert(t.grant(3))
assert(t.unlock("advanced"))
assert(t.unlock("mastery") and t.snapshot().points == 0)
local snapshot = t.snapshot()
snapshot.unlocked.base = false
assert(t.snapshot().unlocked.base)
assert(not t.unlock("missing"))
assert(not pcall(T.new, {a = {cost = 1, requires = {"b"}}}, 1, 2))
assert(not pcall(T.new, {a = {cost = 1, requires = {"b"}}, b = {cost = 1, requires = {"a"}}}, 1, 2))
assert(not pcall(T.new, {a = {cost = 1, requires = {"a"}}}, 1, 2))
assert(not pcall(T.new, {a = {cost = 1, requires = {}}, b = {cost = 1, requires = {"a", "a"}}}, 1, 2))
print("SkillTree OK")
