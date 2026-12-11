--!strict
-- Two-party consent state, revision checked. Inject one private TradeLedger.
local T={}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
function T.new(ledger:any,a:number,b:number)
	assert(integer(a,1,2^53-1) and integer(b,1,2^53-1) and a~=b,"participants")
	local generationA,generationB=ledger.generation(a),ledger.generation(b)
	assert(generationA~=nil and generationB~=nil,"accounts")
	local offers:{[number]:{[string]:number}}={[a]={},[b]={}}
	local approvals:{[number]:boolean}={}
	local revision=1
	local phase="open"
	local function participant(id:any):boolean return id==a or id==b end
	local session={}
	local function current():boolean
		if phase~="open" then return false end
		if ledger.generation(a)~=generationA or ledger.generation(b)~=generationB then
			phase="cancelled"
			table.clear(approvals)
			return false
		end
		return true
	end
	function session.snapshot()
		current()
		return {phase=phase,revision=revision,offers={[a]=table.clone(offers[a]),[b]=table.clone(offers[b])},approved=table.clone(approvals)}
	end
	function session.setOffer(id:number,expected:number,raw:any):(boolean,string)
		if not participant(id) or not current() or expected~=revision then return false,"stale" end
		if type(raw)~="table" or getmetatable(raw)~=nil then return false,"offer" end
		local copy:{[string]:number}={}
		local count=0
		local owned=ledger.snapshot(id)
		if not owned then return false,"account" end
		for key,n in raw do
			count+=1
			if count>128 or type(key)~="string" or #key>64 or owned[key]==nil or not integer(n,1,owned[key]) then return false,"offer" end
			copy[key]=n
		end
		-- Explicit upper bound for one in-memory negotiation.
		if revision>=10000 then phase="cancelled"; table.clear(approvals); return false,"limit" end
		offers[id]=copy
		revision+=1
		table.clear(approvals)
		return true,"ok"
	end
	function session.accept(id:number,expected:number):(boolean,string)
		if not participant(id) or not current() or expected~=revision then return false,"stale" end
		if next(offers[a])==nil and next(offers[b])==nil then return false,"empty" end
		approvals[id]=true
		if not approvals[a] or not approvals[b] then return true,"waiting" end
		-- No yield between checking both approvals and atomic ledger mutation.
		local ok,reason=ledger.exchange(a,b,offers[a],offers[b])
		if ok then phase="completed"
		else
			-- A changed balance or invalid capacity invalidates the entire session.
			phase="cancelled"
			table.clear(approvals)
		end
		return ok,reason
	end
	function session.cancel(id:number):boolean
		if phase~="open" or not participant(id) then return false end
		phase="cancelled"
		table.clear(approvals)
		return true
	end
	return session
end
return T
