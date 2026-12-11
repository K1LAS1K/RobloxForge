--!strict
-- Private per-pad tower state; original non-yielding ResourceLedger injection.
local T={}
type Tier={cost:number,damage:number,radius:number}
local MODES={"first","last","nearest","strongest"}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
function T.new(ledger:any,tiers:{Tier})
	assert(type(tiers)=="table" and getmetatable(tiers)==nil and #tiers>=1 and #tiers<=8,"tiers")
	assert(ledger.snapshot().coins~=nil,"coins ledger")
	local rules:{Tier}={}
	local count=0
	for i,t in tiers do
		count+=1
		assert(count<=#tiers and integer(i,1,#tiers) and type(t)=="table" and getmetatable(t)==nil,"tier")
		assert(integer(t.cost,1,1e9) and integer(t.damage,1,1e6) and integer(t.radius,1,10000),"tier values")
		rules[i]={cost=t.cost,damage=t.damage,radius=t.radius}
	end
	assert(count==#tiers,"dense tiers")
	local level,mode=0,1
	local state={}
	function state.snapshot()
		local current=rules[level]
		local nextTier=rules[level+1]
		return {level=level,maxLevel=count,mode=MODES[mode],damage=if current then current.damage else 0,
			radius=if current then current.radius else 0,nextCost=if nextTier then nextTier.cost else nil}
	end
	function state.upgrade(expectedLevel:number):(boolean,string)
		if not integer(expectedLevel,0,count) or expectedLevel~=level then return false,"stale" end
		local nextTier=rules[level+1]
		if not nextTier then return false,"max-level" end
		local ok,reason=ledger.apply({coins=-nextTier.cost})
		if not ok then return false,reason end
		level+=1
		return true,"ok"
	end
	function state.cycleMode(): (boolean,string)
		if level==0 then return false,"unbuilt" end
		mode=mode%#MODES+1
		return true,MODES[mode]
	end
	return state
end
return T
