--!strict
-- Bounded per-player action budget, server-defined action names only.
local B={}
export type Bucket={tokens:number,last:number}
export type State={rate:number,burst:number,maxPlayers:number,actions:{[string]:boolean},players:{[number]:{[string]:Bucket}},count:number}
local function finite(x:any):boolean return type(x)=="number" and x==x and math.abs(x)<math.huge end
function B.new(rate:number,burst:number,maxPlayers:number,actions:{string}):State
	assert(finite(rate) and rate>0 and rate<=100 and finite(burst) and burst>=1 and burst<=100 and burst%1==0,"budget")
	assert(finite(maxPlayers) and maxPlayers>=1 and maxPlayers<=1000 and maxPlayers%1==0,"players")
	assert(#actions>=1 and #actions<=32,"actions")
	local allowed:{[string]:boolean}={}
	for _,name in ipairs(actions) do
		assert(type(name)=="string" and #name>=1 and #name<=64 and not allowed[name],"action")
		allowed[name]=true
	end
	return {rate=rate,burst=burst,maxPlayers=maxPlayers,actions=allowed,players={},count=0}
end
function B.allow(s:State,userId:number,action:string,now:number):boolean
	if not finite(userId) or userId%1~=0 or type(action)~="string" or not s.actions[action] or not finite(now) then return false end
	local p=s.players[userId]
	if not p then
		if s.count>=s.maxPlayers then return false end
		p={};s.players[userId]=p;s.count+=1
	end
	local bucket=p[action]
	if not bucket then bucket={tokens=s.burst,last=now};p[action]=bucket end
	if now<bucket.last then return false end
	bucket.tokens=math.min(s.burst,bucket.tokens+(now-bucket.last)*s.rate);bucket.last=now
	if bucket.tokens<1 then return false end
	bucket.tokens-=1;return true
end
function B.remove(s:State,userId:number)
	if finite(userId) and s.players[userId] then s.players[userId]=nil;s.count-=1 end
end
return B
