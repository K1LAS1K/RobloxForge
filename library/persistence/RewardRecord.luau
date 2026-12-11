--!strict
-- Original dedicated reward record. Not the existing ProfileState schema.
local R={}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
local function plain(t:any):boolean
	return type(t)=="table" and getmetatable(t)==nil
end
local function valid(raw:any,cap:number):boolean
	if not plain(raw) or raw.schema~="forge-reward-1"
		or not integer(raw.coins,0,cap) or not integer(raw.lastPeriod,-1,1e12)
		or not integer(raw.revision,0,1e9) then return false end
	for key in raw do
		if key~="schema" and key~="coins" and key~="lastPeriod" and key~="revision" then return false end
	end
	return true
end
function R.new(cap:number,amount:number)
	assert(integer(cap,1,1e9) and integer(amount,1,cap),"reward rules")
	local rules={}
	function rules.inspect(raw:any)
		if raw==nil then return {schema="forge-reward-1",coins=0,lastPeriod=-1,revision=0},"new" end
		if not valid(raw,cap) then return nil,"schema" end
		return {schema=raw.schema,coins=raw.coins,lastPeriod=raw.lastPeriod,revision=raw.revision},"ok"
	end
	function rules.transform(raw:any,period:number)
		if not integer(period,0,1e12) then return nil,"period" end
		local record,reason=rules.inspect(raw)
		if not record then return nil,reason end
		if period<=record.lastPeriod then return nil,"claimed-or-stale" end
		if record.revision>=1e9 then return nil,"revision" end
		if record.coins+amount>cap then return nil,"capacity" end
		return {schema=record.schema,coins=record.coins+amount,lastPeriod=period,revision=record.revision+1},"applied"
	end
	return rules
end
return R
