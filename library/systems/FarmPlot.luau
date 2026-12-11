--!strict
-- Private, non-yielding crop transaction using original CropPlot and ResourceLedger.
local F={}
type Definition={duration:number,yield:number,seed:string,product:string}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
local function finite(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
local function idValid(id:any):boolean
	return type(id)=="string" and #id>=1 and #id<=64
end
function F.new(CropPlot:any,ledger:any,definitions:{[string]:Definition})
	assert(type(definitions)=="table" and getmetatable(definitions)==nil,"definitions")
	local available=ledger.snapshot()
	local rules:{[string]:Definition}={}
	local crops={}
	local n=0
	for id,d in definitions do
		n+=1
		assert(n<=128 and idValid(id) and type(d)=="table" and getmetatable(d)==nil,"crop")
		assert(finite(d.duration,0.1,86400) and integer(d.yield,1,10000),"growth")
		assert(idValid(d.seed) and idValid(d.product) and d.seed~=d.product
			and available[d.seed]~=nil and available[d.product]~=nil,"resources")
		rules[id]={duration=d.duration,yield=d.yield,seed=d.seed,product=d.product}
		crops[id]={duration=d.duration,yield=d.yield}
	end
	assert(n>0,"empty crops")
	local crop=CropPlot.new(crops)
	local revision=0
	local state={}
	function state.snapshot(now:number)
		local snap=crop.snapshot(now)
		if not snap then return nil end
		snap.revision=revision
		return snap
	end
	function state.plant(id:string,expectedRevision:number,now:number):(boolean,string)
		if type(id)~="string" or not rules[id] then return false,"crop" end
		if not integer(expectedRevision,0,1e9) or expectedRevision~=revision then return false,"stale" end
		if revision>=1e9 then return false,"revision" end
		local snap=crop.snapshot(now)
		if not snap then return false,"time" end
		if snap.phase~="empty" then return false,"occupied" end
		local ok,reason=ledger.apply({[rules[id].seed]=-1})
		if not ok then return false,reason end
		assert(crop.plant(id,now),"private crop contract")
		revision+=1
		return true,"ok"
	end
	function state.harvest(expectedRevision:number,now:number):(boolean,string)
		if not integer(expectedRevision,0,1e9) or expectedRevision~=revision then return false,"stale" end
		if revision>=1e9 then return false,"revision" end
		local snap=crop.snapshot(now)
		if not snap then return false,"time" end
		if snap.phase~="ready" then return false,"not-ready" end
		local rule=rules[snap.crop]
		local ok,reason=ledger.apply({[rule.product]=rule.yield})
		if not ok then return false,reason end
		local id,amount=crop.harvest(now)
		assert(id==snap.crop and amount==rule.yield,"private crop contract")
		revision+=1
		return true,"ok"
	end
	return state
end
return F
