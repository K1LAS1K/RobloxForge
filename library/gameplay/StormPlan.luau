--!strict
-- Original bounded circle planner. Caller supplies elapsed server time and validated world positions.
local Storm={}
export type Stage={start:number,finish:number,fromRadius:number,toRadius:number,fromCenter:Vector2,toCenter:Vector2}
local function finite(n:any):boolean
	return type(n)=="number" and n==n and math.abs(n)<math.huge
end
local function point(v:any):boolean
	return typeof(v)=="Vector2" and finite(v.X) and finite(v.Y) and v.Magnitude<=1000000
end
function Storm.stage(start:number,duration:number,center:Vector2,radius:number,target:Vector2,nextRadius:number):Stage
	assert(finite(start) and math.abs(start)<=1e12 and finite(duration) and duration>0 and duration<=3600,"time")
	assert(point(center) and point(target) and finite(radius) and radius>0 and radius<=100000 and finite(nextRadius) and nextRadius>=0 and nextRadius<=radius,"circle")
	local delta=target-center
	local maxMove=radius-nextRadius
	local nextCenter=if delta.Magnitude>maxMove and delta.Magnitude>0 then center+delta.Unit*maxMove else target
	return {start=start,finish=start+duration,fromRadius=radius,toRadius=nextRadius,fromCenter=center,toCenter=nextCenter}
end
function Storm.sample(s:Stage,now:number):(Vector2,number)
	assert(finite(now),"time")
	local t=math.clamp((now-s.start)/(s.finish-s.start),0,1)
	return s.fromCenter:Lerp(s.toCenter,t),s.fromRadius+(s.toRadius-s.fromRadius)*t
end
function Storm.outside(center:Vector2,radius:number,pos:Vector2):boolean
	assert(point(center) and point(pos) and finite(radius) and radius>=0 and radius<=100000,"circle")
	return (pos-center).Magnitude>radius
end
return Storm
