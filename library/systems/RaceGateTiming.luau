--!strict
-- Minimum elapsed interval per expected gate; one instance per attempt.
local G={}
local function finite(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
function G.new(first:number,intervals:{number},start:number)
	assert(finite(first,0,120) and finite(start,0,1e12),"time")
	assert(type(intervals)=="table" and getmetatable(intervals)==nil and #intervals>=2 and #intervals<=128,"gates")
	local copy:{number}={}
	local n=0
	for id,value in intervals do
		n+=1
		assert(n<=#intervals and finite(id,1,#intervals) and id%1==0 and finite(value,0,120),"interval")
		copy[id]=value
	end
	assert(n==#intervals,"sparse gates")
	local nextGate,last,lastSeen,firstPass=1,start,start,true
	local gate={}
	function gate.pass(id:number,now:number):(boolean,string)
		if not finite(now,lastSeen,1e12) then return false,"time" end
		lastSeen=now
		if id~=nextGate then return false,"order" end
		local required=if firstPass then first else copy[id]
		if now-last+1e-9<required then return false,"early" end
		last=now;firstPass=false
		nextGate=if id==#copy then 1 else id+1
		return true,"ok"
	end
	function gate.snapshot()
		return {nextGate=nextGate,last=last,earliest=last+(if firstPass then first else copy[nextGate])}
	end
	return gate
end
return G
