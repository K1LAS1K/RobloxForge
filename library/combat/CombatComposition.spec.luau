local V = require("./Vitality")
local S = require("./StatusEffects")
local T = require("./ThreatTable")
local R = require("./CombatRules")
local health = V.new(100, 10)
local status = S.new({slow = {duration = 2, maxStacks = 1, speedPerStack = -0.5}})
local threat = T.new(8, 5)
local function hit(attacker, distance, now)
	if not R.canAttack(now, 0, distance, 10, true, true, true) then return false end
	local lost, absorbed = health.damage(20, 0)
	if lost + absorbed > 0 then
		assert(threat.add(attacker, lost + absorbed, now))
		assert(status.apply("slow", now))
	end
	return true
end
assert(not hit(1, 11, 1))
assert(health.snapshot().health == 100 and next(threat.snapshot(1)) == nil)
assert(hit(2, 8, 2))
assert(health.snapshot().health == 90 and health.snapshot().shield == 0)
assert(status.speedMultiplier(2) == 0.5)
assert(threat.best(2, {[2] = true}) == 2)
assert(status.speedMultiplier(4) == 1)
assert(threat.best(7, {[2] = true}) == nil)
print("CombatComposition OK")
