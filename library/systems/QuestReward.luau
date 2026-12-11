--!strict
-- Fixed positive rewards, one in-memory claim per injected private objective set.
local Q={}
function Q.new(objectives:any,ledger:any,rewards:{[string]:number})
	local copy:{[string]:number}={}
	local count=0
	for key,value in rewards do
		count+=1
		assert(count<=128 and type(key)=="string" and #key>=1 and #key<=64
			and type(value)=="number" and value%1==0 and value>=1 and value<=1e9,"reward")
		copy[key]=value
	end
	assert(count>0,"empty reward")
	local state={}
	function state.claim():(boolean,string)
		if objectives.isClaimed() then return false,"claimed" end
		if not objectives.complete() then return false,"incomplete" end
		-- Both injected objects are the original private non-yielding modules.
		local ok,reason=ledger.apply(copy)
		if not ok then return false,reason end
		assert(objectives.claim(),"objective contract violated")
		return true,"ok"
	end
	return state
end
return Q
