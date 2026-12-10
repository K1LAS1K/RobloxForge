--!strict
-- Pure server-side rule checks. Caller supplies server-observed distance and time.
local Rules = {}
local function finite(x:any):boolean
	return type(x)=="number" and x==x and math.abs(x)<math.huge
end
function Rules.canAttack(now:number, nextAttack:number, distance:number, range:number, ownsTool:boolean, eligible:boolean, unobstructed:boolean):boolean
	return ownsTool==true and eligible==true and unobstructed==true
		and finite(now) and finite(nextAttack) and now>=nextAttack
		and finite(distance) and distance>=0 and finite(range) and range>0 and range<=500 and distance<=range
end
function Rules.damage(base:number, multiplier:number, health:number):number
	if not finite(base) or not finite(multiplier) or not finite(health) or base<0 or base>100 or multiplier<0 or multiplier>3 or health<=0 then return 0 end
	return math.min(health,base*multiplier)
end
return Rules
