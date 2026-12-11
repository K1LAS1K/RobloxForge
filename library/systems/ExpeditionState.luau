--!strict
-- Example composition; inject original ResourceLedger and ObjectiveSet modules.
-- Finite single-player quest, in memory. No Roblox services or yielding.
local E = {}
function E.new(Ledger: any, Objectives: any)
	local bank = Ledger.new({crystal = 3, ore = 2, coins = 25})
	local quest = Objectives.new({crystal = 3, ore = 2})
	local limits = {crystal = 3, ore = 2}
	local state = {}
	function state.canCollect(kind: string): boolean
		if type(kind) ~= "string" or quest.isClaimed() then return false end
		local cap = limits[kind]
		return cap ~= nil and bank.snapshot()[kind] < cap
	end
	function state.collect(kind: string): boolean
		if not state.canCollect(kind) then return false end
		if not bank.apply({[kind] = 1}) then return false end
		assert(quest.record(kind, 1), "progress invariant")
		return true
	end
	function state.claim(): boolean
		if not quest.complete() or quest.isClaimed() then return false end
		-- Non-yielding, private state and fixed server reward. No external transaction.
		if not bank.apply({crystal = -3, ore = -2, coins = 25}) then return false end
		assert(quest.claim(), "claim invariant")
		return true
	end
	function state.snapshot()
		return {
			balances = bank.snapshot(),
			progress = quest.snapshot(),
			complete = quest.complete(),
			claimed = quest.isClaimed(),
		}
	end
	return state
end
return E
