--!strict
-- Fixed-duration periods on trusted server Unix seconds, not local calendar time.
local P={}
local MAX=1e12
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
function P.new(anchor:number,seconds:number)
	assert(integer(anchor,0,MAX) and integer(seconds,1,31536000),"period")
	local clock={}
	function clock.at(now:number):(number?,number?,number?)
		if not integer(now,anchor,MAX) then return nil,nil,nil end
		local index=math.floor((now-anchor)/seconds)
		local start=anchor+index*seconds
		return index,start,start+seconds
	end
	return clock
end
return P
