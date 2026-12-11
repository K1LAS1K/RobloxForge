--!strict
-- Fixed-period objective rotation. Caller verifies events and owns persistence.
local R={}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
function R.new(clock:any,Objectives:any,Reward:any,ledger:any,targets:{[string]:number},rewards:{[string]:number})
	local goals:{[string]:number}={}
	local prizes:{[string]:number}={}
	local n=0
	for id,amount in targets do
		n+=1
		assert(n<=64 and type(id)=="string" and #id>=1 and #id<=64 and integer(amount,1,1000000),"target")
		goals[id]=amount
	end
	assert(n>0,"empty targets")
	n=0
	for id,amount in rewards do
		n+=1
		assert(n<=128 and type(id)=="string" and #id>=1 and #id<=64 and integer(amount,1,1e9),"reward")
		prizes[id]=amount
	end
	assert(n>0,"empty rewards")
	local period=-1
	local objectives:any=nil
	local claim:any=nil
	local state={}
	local function advance(now:number):boolean
		local current=clock.at(now)
		if current==nil or current<period then return false end
		if current>period then
			objectives=Objectives.new(goals)
			claim=Reward.new(objectives,ledger,prizes)
			period=current
		end
		return true
	end
	function state.snapshot(now:number)
		if not advance(now) then return nil end
		return {period=period,progress=objectives.snapshot(),complete=objectives.complete(),claimed=objectives.isClaimed()}
	end
	function state.record(expectedPeriod:number,id:string,amount:number,now:number):boolean
		if not advance(now) or expectedPeriod~=period then return false end
		return objectives.record(id,amount)
	end
	function state.claim(expectedPeriod:number,now:number):(boolean,string)
		if not advance(now) or expectedPeriod~=period then return false,"period" end
		return claim.claim()
	end
	return state
end
return R
