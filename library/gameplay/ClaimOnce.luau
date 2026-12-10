--!strict
-- Server-only primitive for pickups/rewards. No remote handlers or grants.
-- Validate player ownership, distance, eligibility, and character state separately.
local Claim = {}
export type State = {claimed: boolean, userId: number?}
function Claim.new(): State
	return {claimed=false, userId=nil}
end
function Claim.tryClaim(state: State, userId: number): boolean
	if state.claimed or type(userId) ~= "number" or userId ~= userId
		or math.abs(userId) == math.huge or userId % 1 ~= 0 then
		return false
	end
	-- No yields between eligibility check and state write.
	state.claimed = true
	state.userId = userId
	return true
end
return Claim
