--!strict
-- Original deterministic single-actor decision state; no engine actions or damage.
local N = {}
export type Observation = {alive: boolean, homeDistance: number, targetId: number?,
	targetDistance: number?, visible: boolean}
local function finite(n: any,lo: number,hi: number): boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
local function validId(id: any): boolean
	return finite(id,1,2^53-1) and id%1==0
end
function N.new(aggro: number, attack: number, leash: number, forgetSeconds: number)
	assert(finite(aggro,0.1,10000) and finite(attack,0.1,aggro)
		and finite(leash,aggro,100000) and finite(forgetSeconds,0,60),"rules")
	local phase="patrol"
	local target: number?=nil
	local seenAt: number?=nil
	local last=-math.huge
	local brain={}
	function brain.snapshot()
		return {phase=phase,targetId=target}
	end
	function brain.step(obs: Observation,now: number): (string?,number?)
		if type(obs)~="table" or getmetatable(obs)~=nil or type(obs.alive)~="boolean"
			or type(obs.visible)~="boolean" or not finite(obs.homeDistance,0,1e6)
			or not finite(now,0,1e12) or now<last then return nil,nil end
		if obs.targetId~=nil then
			if not validId(obs.targetId) or not finite(obs.targetDistance,0,1e6) then return nil,nil end
		elseif obs.targetDistance~=nil or obs.visible then
			return nil,nil
		end
		last=now
		if phase=="dead" or not obs.alive then
			phase,target,seenAt="dead",nil,nil
			return phase,target
		end
		if obs.homeDistance>leash then
			phase,target,seenAt="return",nil,nil
			return phase,target
		end
		-- Return to home before acquiring again. Home threshold is one tenth of leash, capped at 2 studs.
		if phase=="return" and obs.homeDistance>math.min(2,leash*0.1) then return phase,nil end
		if phase=="return" then phase="patrol" end
		if obs.targetId and obs.visible and (obs.targetDistance :: number)<=aggro then
			target,seenAt=obs.targetId,now
			phase=if (obs.targetDistance :: number)<=attack then "attack" else "chase"
		elseif target~=nil and seenAt~=nil and now-seenAt<forgetSeconds
			and (obs.targetId==nil or obs.targetId==target) then
			-- Caller may follow last known position; never attack an invisible target.
			phase="search"
		else
			phase,target,seenAt="patrol",nil,nil
		end
		return phase,target
	end
	return brain
end
return N
