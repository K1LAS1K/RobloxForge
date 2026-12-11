--!strict
-- Original bounded private single-server trade session directory.
local C={}
local MAX=2^53-1
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
local function finite(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
function C.new(ledger:any,Session:any,capacity:number,ttl:number)
	assert(integer(capacity,1,500) and finite(ttl,1,600),"limits")
	type Entry={a:number,b:number,deadline:number,session:any}
	local entries:{[number]:Entry}={}
	local active:{[number]:number}={}
	local serial,count,last=0,0,-math.huge
	local directory={}
	local function drop(id:number,entry:Entry)
		entries[id]=nil
		active[entry.a]=nil
		active[entry.b]=nil
		count-=1
	end
	local function advance(now:number):boolean
		if not finite(now,0,1e12) or now<last then return false end
		last=now
		for id,entry in entries do
			if now>=entry.deadline or entry.session.snapshot().phase~="open" then
				entry.session.cancel(entry.a)
				drop(id,entry)
			end
		end
		return true
	end
	local function locate(actor:number,id:number,now:number):Entry?
		if not integer(actor,1,MAX) or not integer(id,1,MAX) or not advance(now) then return nil end
		local entry=entries[id]
		if not entry or active[actor]~=id then return nil end
		return entry
	end
	function directory.open(a:number,b:number,now:number):(number?,string)
		if not integer(a,1,MAX) or not integer(b,1,MAX) or a==b or not advance(now) then return nil,"invalid" end
		if active[a] or active[b] then return nil,"busy" end
		if count>=capacity or serial>=MAX then return nil,"capacity" end
		if ledger.generation(a)==nil or ledger.generation(b)==nil then return nil,"account" end
		local session=Session.new(ledger,a,b)
		serial+=1
		count+=1
		entries[serial]={a=a,b=b,deadline=now+ttl,session=session}
		active[a],active[b]=serial,serial
		return serial,"ok"
	end
	function directory.snapshot(actor:number,id:number,now:number)
		local entry=locate(actor,id,now)
		if not entry then return nil end
		local snap=entry.session.snapshot()
		snap.id=id
		snap.deadline=entry.deadline
		return snap
	end
	function directory.setOffer(actor:number,id:number,revision:number,offer:any,now:number):(boolean,string)
		local entry=locate(actor,id,now)
		if not entry then return false,"session" end
		local ok,reason=entry.session.setOffer(actor,revision,offer)
		if entry.session.snapshot().phase~="open" then drop(id,entry) end
		return ok,reason
	end
	function directory.accept(actor:number,id:number,revision:number,now:number):(boolean,string)
		local entry=locate(actor,id,now)
		if not entry then return false,"session" end
		local ok,reason=entry.session.accept(actor,revision)
		if entry.session.snapshot().phase~="open" then drop(id,entry) end
		return ok,reason
	end
	function directory.cancel(actor:number,id:number,now:number):boolean
		local entry=locate(actor,id,now)
		if not entry then return false end
		entry.session.cancel(actor)
		drop(id,entry)
		return true
	end
	function directory.disconnect(actor:number,now:number):boolean
		if not integer(actor,1,MAX) or not advance(now) then return false end
		local id=active[actor]
		if not id then return false end
		local entry=entries[id]
		entry.session.cancel(actor)
		drop(id,entry)
		return true
	end
	function directory.activeSnapshot(now:number):{[number]:number}?
		if not advance(now) then return nil end
		return table.clone(active)
	end
	function directory.activeSession(actor:number,now:number):number?
		if not integer(actor,1,MAX) or not advance(now) then return nil end
		return active[actor]
	end
	function directory.count(now:number):number?
		if not advance(now) then return nil end
		return count
	end
	return directory
end
return C
