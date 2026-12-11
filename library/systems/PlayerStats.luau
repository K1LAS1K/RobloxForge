--!strict
-- Original bounded monotonic statistics, one private server actor.
local S={}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
function S.new(caps:{[string]:number},initial:{[string]:number}?)
	local limits:{[string]:number}={}
	local values:{[string]:number}={}
	local count=0
	for id,cap in caps do
		count+=1
		assert(count<=128 and type(id)=="string" and #id>=1 and #id<=64 and integer(cap,1,1e9),"stat")
		limits[id]=cap; values[id]=0
	end
	assert(count>0,"empty stats")
	for id,n in initial or {} do
		assert(limits[id]~=nil and integer(n,0,limits[id]),"initial")
		values[id]=n
	end
	local stats={}
	function stats.snapshot():{[string]:number}
		return table.clone(values)
	end
	function stats.increment(deltas:any):(boolean,string)
		if type(deltas)~="table" or getmetatable(deltas)~=nil then return false,"input" end
		local staged:{[string]:number}={}
		local n=0
		for id,delta in deltas do
			n+=1
			if n>count or type(id)~="string" or limits[id]==nil or not integer(delta,1,1e9) then return false,"input" end
			staged[id]=math.min(limits[id],values[id]+delta)
		end
		if n==0 then return false,"empty" end
		for id,value in staged do values[id]=value end
		return true,"ok"
	end
	return stats
end
return S
