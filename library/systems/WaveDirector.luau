--!strict
-- One private wave's bounded spawn reservations and completion accounting.
local W={}
type Entry={kind:string,at:number,health:number}
local function finite(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
local function integer(n:any,lo:number,hi:number):boolean
	return finite(n,lo,hi) and n%1==0
end
function W.new(plan:{Entry},start:number,capacity:number)
	assert(finite(start,0,1e12) and integer(capacity,1,256),"limits")
	assert(type(plan)=="table" and getmetatable(plan)==nil and #plan>=1 and #plan<=256,"plan")
	local queue:{Entry}={}
	local n=0
	for i,e in plan do
		n+=1
		assert(n<=#plan and integer(i,1,#plan) and type(e)=="table" and getmetatable(e)==nil,"entry")
		assert(type(e.kind)=="string" and #e.kind>=1 and #e.kind<=64 and finite(e.at,0,86400) and finite(e.health,1,1e6),"entry fields")
		queue[i]={kind=e.kind,at=e.at,health=e.health}
	end
	assert(n==#plan,"dense plan")
	for i=2,n do assert(queue[i].at>=queue[i-1].at,"ordered plan") end
	local nextIndex,last=1,start
	local active:{[number]:boolean}={}
	local count,killed,escaped,failed=0,0,0,0
	local cancelled=false
	local state={}
	local function advance(now:number):boolean
		if not finite(now,last,1e12) then return false end
		last=now;return true
	end
	function state.take(now:number,budget:number)
		if not integer(budget,1,256) or not advance(now) then return nil end
		local result={}
		if cancelled then return result end
		while nextIndex<=n and count<capacity and #result<budget do
			local e=queue[nextIndex]
			if now-start<e.at then break end
			local id=nextIndex
			nextIndex+=1;count+=1;active[id]=true
			table.insert(result,{id=id,kind=e.kind,health=e.health})
		end
		return result
	end
	function state.resolve(id:number,outcome:string):boolean
		if not integer(id,1,n) or not active[id] or cancelled then return false end
		if outcome=="killed" then killed+=1
		elseif outcome=="escaped" then escaped+=1
		elseif outcome=="spawn-failed" then failed+=1
		else return false end
		active[id]=nil;count-=1
		return true
	end
	function state.snapshot(now:number)
		if not advance(now) then return nil end
		return {phase=if cancelled then "cancelled" elseif nextIndex>n and count==0 then "finished" else "running",
			pending=n-nextIndex+1,active=count,killed=killed,escaped=escaped,failed=failed,total=n}
	end
	function state.cancel():boolean
		if cancelled or (nextIndex>n and count==0) then return false end
		cancelled=true;return true
	end
	return state
end
return W
