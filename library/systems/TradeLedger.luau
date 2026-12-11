--!strict
-- Original single-server shared ledger. Atomic within this object, not durable.
local L={}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
local function validId(id:any):boolean return integer(id,1,2^53-1) end
function L.new(caps:{[string]:number},capacity:number)
	assert(integer(capacity,1,1000),"capacity")
	local limits:{[string]:number}={}
	local count=0
	for id,cap in caps do
		count+=1
		assert(count<=128 and type(id)=="string" and #id>=1 and #id<=64 and integer(cap,0,1e9),"resource")
		limits[id]=cap
	end
	assert(count>0,"resources")
	local accounts:{[number]:{[string]:number}}={}
	local generations:{[number]:number}={}
	local serial=0
	local total=0
	local ledger={}
	function ledger.open(id:number,initial:{[string]:number}):boolean
		if not validId(id) or accounts[id] or total>=capacity or serial>=2^53-1 or type(initial)~="table" or getmetatable(initial)~=nil then return false end
		local values:{[string]:number}={}
		for key in limits do values[key]=0 end
		local n=0
		for key,value in initial do
			n+=1
			if n>count or type(key)~="string" or limits[key]==nil or not integer(value,0,limits[key]) then return false end
			values[key]=value
		end
		accounts[id]=values
		serial+=1
		generations[id]=serial
		total+=1
		return true
	end
	function ledger.snapshot(id:number):{[string]:number}?
		if not validId(id) or not accounts[id] then return nil end
		return table.clone(accounts[id])
	end
	function ledger.generation(id:number):number?
		if not validId(id) then return nil end
		return generations[id]
	end
	function ledger.remove(id:number):boolean
		if not validId(id) or not accounts[id] then return false end
		accounts[id]=nil
		generations[id]=nil
		total-=1
		return true
	end
	local function offer(raw:any):{[string]:number}?
		if type(raw)~="table" or getmetatable(raw)~=nil then return nil end
		local copy:{[string]:number}={}
		local n=0
		for key,value in raw do
			n+=1
			if n>count or type(key)~="string" or limits[key]==nil or not integer(value,1,1e9) then return nil end
			copy[key]=value
		end
		return copy
	end
	function ledger.exchange(a:number,b:number,fromA:any,fromB:any):(boolean,string)
		if not validId(a) or not validId(b) or a==b or not accounts[a] or not accounts[b] then return false,"account" end
		local left,right=offer(fromA),offer(fromB)
		if not left or not right or (next(left)==nil and next(right)==nil) then return false,"offer" end
		local av,bv=accounts[a],accounts[b]
		local nextA,nextB=table.clone(av),table.clone(bv)
		for key,cap in limits do
			local giveA,giveB=left[key] or 0,right[key] or 0
			-- Gross outgoing quantities must be owned before the trade.
			if av[key]<giveA or bv[key]<giveB then return false,"insufficient" end
			local x,y=av[key]-giveA+giveB,bv[key]-giveB+giveA
			if x>cap or y>cap then return false,"capacity" end
			nextA[key],nextB[key]=x,y
		end
		accounts[a],accounts[b]=nextA,nextB
		return true,"ok"
	end
	return ledger
end
return L
