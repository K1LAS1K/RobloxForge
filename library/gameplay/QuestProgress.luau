--!strict
-- Server-only one-objective quest primitive. Caller validates events and reward transaction.
local Quest={}
export type State={target:number,progress:number,claimed:boolean}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n%1==0 and n>=lo and n<=hi
end
function Quest.new(target:number):State
	assert(integer(target,1,100000),"target")
	return {target=target,progress=0,claimed=false}
end
function Quest.record(s:State,amount:number):boolean
	if s.claimed or not integer(amount,1,1000) then return false end
	s.progress=math.min(s.target,s.progress+amount)
	return true
end
function Quest.claim(s:State):boolean
	if s.claimed or s.progress<s.target then return false end
	s.claimed=true;return true
end
return Quest
