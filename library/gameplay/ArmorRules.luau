--!strict
-- Original pure server-owned armor rules. Fractional values supported.
local A={}
export type State={armor:number,capacity:number,lastDamage:number}
local function finite(n:any):boolean return type(n)=="number" and n==n and math.abs(n)<math.huge end
function A.new(capacity:number,now:number):State
	assert(finite(capacity) and capacity>=0 and capacity<=150 and finite(now),"invalid armor")
	return {armor=capacity,capacity=capacity,lastDamage=now}
end
function A.absorb(s:State,amount:number,now:number):number
	assert(finite(amount) and amount>=0 and amount<=10000 and finite(now) and now>=s.lastDamage,"damage")
	if amount==0 then return 0 end
	local used=math.min(s.armor,amount)
	s.armor-=used;s.lastDamage=now
	return amount-used
end
function A.regenerate(s:State,now:number,dt:number):number
	assert(finite(now) and now>=s.lastDamage and finite(dt) and dt>=0 and dt<=1,"time")
	local eligible=math.clamp(now-math.max(s.lastDamage+15,now-dt),0,dt)
	s.armor=math.min(s.capacity,s.armor+eligible*10)
	return s.armor
end
return A
