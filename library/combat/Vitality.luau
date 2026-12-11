--!strict
-- Private non-yielding health/shield state; use after game-specific hit validation.
local V = {}
local function finite(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
function V.new(maxHealth: number, maxShield: number)
	assert(finite(maxHealth, 1, 1e6) and finite(maxShield, 0, 1e6), "capacity")
	local health, shield = maxHealth, maxShield
	local state = {}
	function state.snapshot()
		return {health = health, shield = shield, maxHealth = maxHealth, maxShield = maxShield, dead = health == 0}
	end
	function state.damage(amount: number, resistance: number): (number?, number?, boolean)
		if not finite(amount, 0, 1e6) or not finite(resistance, 0, 1) then return nil, nil, false end
		if health == 0 then return 0, 0, false end
		local effective = amount * (1 - resistance)
		local absorbed = math.min(shield, effective)
		shield -= absorbed
		local lost = math.min(health, effective - absorbed)
		health -= lost
		return lost, absorbed, health == 0
	end
	function state.heal(amount: number): number?
		if not finite(amount, 0, 1e6) then return nil end
		if health == 0 then return 0 end
		local gained = math.min(amount, maxHealth - health)
		health += gained
		return gained
	end
	function state.restoreShield(amount: number): number?
		if not finite(amount, 0, 1e6) then return nil end
		if health == 0 then return 0 end
		local gained = math.min(amount, maxShield - shield)
		shield += gained
		return gained
	end
	-- No revive API: create a new state only after a server-authorized respawn.
	return state
end
return V
