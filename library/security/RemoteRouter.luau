--!strict
-- Server-side dispatch for trusted routes. Inject RemoteBudget; never accept callbacks from clients.
local R={}
export type Scalar=string|number|boolean
export type Payload={[string]:Scalar}
export type Route={validate:(Payload)->boolean,handle:(number,Payload)->()}
local function clean(raw:any):Payload?
	if type(raw)~="table" or getmetatable(raw)~=nil then return nil end
	local out:Payload={}
	local n=0
	for key,value in raw do
		n+=1
		if n>16 or type(key)~="string" or #key<1 or #key>32 then return nil end
		local kind=type(value)
		if kind=="number" then
			if value~=value or math.abs(value)>1e9 then return nil end
		elseif kind=="string" then
			if #value>128 then return nil end
		elseif kind~="boolean" then return nil end
		out[key]=value
	end
	return out
end
function R.new(Budget:any,routes:{[string]:Route},maxPlayers:number)
	local actions={"__all"}
	local owned:{[string]:Route}={}
	for name,route in routes do
		assert(type(name)=="string" and #name>=1 and #name<=32 and name~="__all","route")
		assert(type(route.validate)=="function" and type(route.handle)=="function","callbacks")
		table.insert(actions,name)
		assert(#actions<=32,"route count")
		owned[name]=table.clone(route)
	end
	local global=Budget.new(12,16,maxPlayers,{"__all"})
	local perRoute=Budget.new(4,5,maxPlayers,actions)
	local busy:{[number]:boolean}={}
	local router={}
	function router.dispatch(userId:number,action:any,raw:any,now:number):string
		if not Budget.allow(global,userId,"__all",now) then return "rate" end
		if type(action)~="string" or #action>32 or not owned[action] then return "route" end
		if not Budget.allow(perRoute,userId,action,now) then return "rate" end
		if busy[userId] then return "busy" end
		local payload=clean(raw)
		if not payload then return "payload" end
		local route=owned[action]
		busy[userId]=true
		local ok,valid=pcall(route.validate,payload)
		if not ok or valid~=true then busy[userId]=nil;return "invalid" end
		local handled=pcall(route.handle,userId,payload)
		busy[userId]=nil
		return if handled then "ok" else "handler-error"
	end
	function router.remove(userId:number):boolean
		-- Caller retries removal after an active yielding handler finishes.
		if busy[userId] then return false end
		Budget.remove(global,userId);Budget.remove(perRoute,userId)
		return true
	end
	return router
end
return R
