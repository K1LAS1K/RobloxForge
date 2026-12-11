--!strict
-- Original fixed-period reward claim; one private actor and original ResourceLedger.
local D={}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
function D.new(clock:any,ledger:any,rewards:{[string]:number},lastPeriod:number?)
	assert(lastPeriod==nil or integer(lastPeriod,0,1e12),"last period")
	local copy:{[string]:number}={}
	local count=0
	for id,n in rewards do
		count+=1
		assert(count<=128 and type(id)=="string" and #id>=1 and #id<=64 and integer(n,1,1e9),"reward")
		copy[id]=n
	end
	assert(count>0,"empty rewards")
	local claimed=lastPeriod
	local observed=lastPeriod or -1
	local reward={}
	function reward.snapshot(now:number)
		local period,_,finish=clock.at(now)
		if period==nil or period<observed then return nil end
		observed=period
		return {period=period,nextAt=finish,eligible=claimed==nil or period>claimed,lastClaimed=claimed}
	end
	function reward.claim(expectedPeriod:number,now:number):(boolean,string)
		local state=reward.snapshot(now)
		if not state or expectedPeriod~=state.period then return false,"period" end
		if not state.eligible then return false,"claimed" end
		local ok,reason=ledger.apply(copy)
		if not ok then return false,reason end
		claimed=state.period
		return true,"ok"
	end
	return reward
end
return D
