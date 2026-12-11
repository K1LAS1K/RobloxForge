--!strict
-- Conservative sampled horizontal motion guard, not proof of legitimate movement.
local M={}
type Point={x:number,z:number}
local function finite(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
local function validPoint(p:any):boolean
	return type(p)=="table" and getmetatable(p)==nil and finite(p.x,-1e6,1e6) and finite(p.z,-1e6,1e6)
end
function M.new(position:Point,start:number,speed:number,burst:number,maxGap:number)
	assert(validPoint(position) and finite(start,0,1e12),"initial")
	assert(finite(speed,1,1000) and finite(burst,0,100) and finite(maxGap,0.1,10),"limits")
	local x,z,last=position.x,position.z,start
	local budget=burst
	local reason="ok"
	local guard={}
	function guard.sample(point:Point,now:number):(boolean,string)
		if reason~="ok" then return false,reason end
		if not validPoint(point) or not finite(now,last,1e12) then reason="invalid";return false,reason end
		local dt=now-last
		if dt>maxGap then reason="gap";return false,reason end
		local dx,dz=point.x-x,point.z-z
		local distance=math.sqrt(dx*dx+dz*dz)
		-- Burst is a bounded carry, not a new free allowance per sample.
		local available=budget+speed*dt
		if distance>available+1e-6 then reason="motion";return false,reason end
		budget=math.min(burst,math.max(0,available-distance))
		x,z,last=point.x,point.z,now
		return true,"ok"
	end
	function guard.snapshot()
		return {x=x,z=z,last=last,budget=budget,reason=reason}
	end
	return guard
end
return M
