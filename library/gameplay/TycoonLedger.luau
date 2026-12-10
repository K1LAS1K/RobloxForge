--!strict
-- Original server-owned passive production ledger; no wall-clock or persistence calls.
local T={}
export type State={coins:number,level:number,rate:number,carry:number,last:number}
local function finite(n:any):boolean return type(n)=="number" and n==n and math.abs(n)<math.huge end
function T.new(now:number):State
	assert(finite(now),"time")
	return {coins=0,level=1,rate=2,carry=0,last=now}
end
function T.tick(s:State,now:number):boolean
	if not finite(now) or now<s.last then return false end
	local earned=math.min(now-s.last,5)*s.rate+s.carry
	s.last=now
	local whole=math.floor(earned)
	s.coins=math.min(1000000,s.coins+whole);s.carry=earned-whole
	return true
end
function T.upgrade(s:State,now:number):boolean
	if not T.tick(s,now) or s.level>=20 then return false end
	local cost=s.level*15
	if s.coins<cost then return false end
	s.coins-=cost;s.level+=1;s.rate=s.level*2
	return true
end
return T
