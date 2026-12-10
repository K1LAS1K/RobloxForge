--!strict
if not game:GetService("RunService"):IsStudio() then return end
local forge = script.Parent.Forge
local Inventory = require(forge.Inventory)
local Progression = require(forge.Progression)
local RateLimiter = require(forge.RateLimiter)

local inv = Inventory.new(5)
assert(inv:add("wood", 3))
assert(not inv:add("stone", 3))
assert(not inv:add("wood", -1))
assert(not inv:add("wood", 0/0))
assert(not inv:remove("wood", 4))
local view = inv:snapshot()
view.wood = 99
assert(inv:snapshot().wood == 3)
assert(inv:remove("wood", 3))
assert(inv:snapshot().wood == nil)
assert(inv:add("stone", 5))
local xp, level = Progression.grant(95, 10)
assert(xp == 105 and level == 2)
assert(Progression.levelForXP(0) == 1)
assert(not pcall(Progression.grant, 0, -1))
local now = 0
local limiter = RateLimiter.new(2, 2, function() return now end)
assert(limiter:allow(1, "mine"))
assert(limiter:allow(1, "mine"))
assert(not limiter:allow(1, "mine"))
assert(limiter:allow(2, "mine"))
assert(limiter:allow(1, "craft"))
now = 0.5
assert(limiter:allow(1, "mine"))
assert(not limiter:allow(1, "mine"))
limiter:clear(1)
assert(limiter:allow(1, "mine"))
print("[RobloxForge] Studio smoke test passed")
