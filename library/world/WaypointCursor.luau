--!strict
-- Original private route cursor. No Roblox physics writes or teleportation.
local W = {}
export type Point = {x: number, z: number}
local function finite(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
local function valid(p: any): boolean
	return type(p) == "table" and finite(p.x,-1e6,1e6) and finite(p.z,-1e6,1e6)
end
local function distanceSquared(a: Point,b: Point): number
	local dx,dz = a.x-b.x,a.z-b.z
	return dx*dx+dz*dz
end
function W.new(points: {Point}, tolerance: number, stallSeconds: number)
	assert(type(points) == "table" and #points >= 1 and #points <= 4096, "route")
	assert(finite(tolerance,0.001,10) and finite(stallSeconds,0.1,120), "limits")
	local route: {Point} = {}
	local count = 0
	for i,p in points do
		count += 1
		assert(count <= 4096 and type(i)=="number" and i%1==0 and i>=1 and i<=#points and valid(p),"point")
		route[i] = {x=p.x,z=p.z}
	end
	assert(count == #points,"sparse route")
	local cursor = 1
	local last: number? = nil
	local improvedAt: number? = nil
	local best = math.huge
	local stalled = false
	local r2 = tolerance*tolerance
	local state = {}
	function state.snapshot()
		local target = route[cursor]
		return {index=cursor,count=count,finished=target==nil,stalled=stalled,
			target=if target then {x=target.x,z=target.z} else nil}
	end
	function state.update(position: Point, now: number): string
		if not valid(position) or not finite(now,0,1e12) or (last ~= nil and now < last) then return "invalid" end
		last = now
		if cursor > count then return "finished" end
		-- Advance at most one waypoint per call. Caller verifies actual movement.
		local distance = distanceSquared(position,route[cursor])
		if distance <= r2 then
			cursor += 1
			best,improvedAt,stalled = math.huge,now,false
			return if cursor>count then "finished" else "advanced"
		end
		-- Measure improvement in actual distance, not just squared distance.
		local d = math.sqrt(distance)
		if improvedAt == nil or d < best-0.01 then
			best,improvedAt,stalled = d,now,false
		elseif now-improvedAt >= stallSeconds then
			stalled = true
		end
		return if stalled then "stalled" else "moving"
	end
	return state
end
return W
