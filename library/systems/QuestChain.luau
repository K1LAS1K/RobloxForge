--!strict
-- Original private, sequential in-memory objective/reward track.
local Q={}
type Stage={id:string,targets:{[string]:number},rewards:{[string]:number}}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
local function idValid(id:any):boolean
	return type(id)=="string" and #id>=1 and #id<=64
end
local function amounts(raw:any,maximum:number):{[string]:number}
	assert(type(raw)=="table" and getmetatable(raw)==nil,"amounts")
	local result:{[string]:number}={}
	local count=0
	for id,value in raw do
		count+=1
		assert(count<=32 and idValid(id) and integer(value,1,maximum),"amount")
		result[id]=value
	end
	assert(count>0,"empty amounts")
	return result
end
function Q.new(Objectives:any,Reward:any,ledger:any,definitions:{Stage})
	assert(type(definitions)=="table" and getmetatable(definitions)==nil and #definitions>=1 and #definitions<=32,"stages")
	local stages={}
	local ids:{[string]:boolean}={}
	local available=ledger.snapshot()
	local n=0
	for i,d in definitions do
		n+=1
		assert(n<=#definitions and integer(i,1,#definitions) and type(d)=="table" and getmetatable(d)==nil,"stage")
		assert(idValid(d.id) and not ids[d.id],"stage id")
		ids[d.id]=true
		local targets=amounts(d.targets,1000000)
		local rewards=amounts(d.rewards,1e9)
		for key in rewards do assert(available[key]~=nil,"unknown reward") end
		local objectives=Objectives.new(targets)
		stages[i]={id=d.id,targets=targets,rewards=rewards,objectives=objectives,reward=Reward.new(objectives,ledger,rewards)}
	end
	assert(n==#definitions,"dense stages")
	local index=1
	local state={}
	function state.snapshot()
		local stage=stages[index]
		if not stage then return {phase="finished",index=index,total=n} end
		return {phase=if stage.objectives.complete() then "ready" else "active",index=index,total=n,id=stage.id,
			targets=table.clone(stage.targets),progress=stage.objectives.snapshot(),rewards=table.clone(stage.rewards)}
	end
	function state.record(event:string,amount:number):boolean
		local stage=stages[index]
		if not stage then return false end
		return stage.objectives.record(event,amount)
	end
	function state.claim(expectedIndex:number):(boolean,string)
		if not integer(expectedIndex,1,n+1) or expectedIndex~=index then return false,"stale" end
		local stage=stages[index]
		if not stage then return false,"finished" end
		local ok,reason=stage.reward.claim()
		if not ok then return false,reason end
		index+=1
		return true,"ok"
	end
	return state
end
return Q
