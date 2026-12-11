--!strict
-- Original server-local invitation directory. No remote transport or authentication.
local I={}
local MAX=2^53-1
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
local function finite(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
function I.new(ledger:any,coordinator:any,capacity:number,ttl:number)
	assert(integer(capacity,1,500) and finite(ttl,1,120),"limits")
	type Invite={sender:number,recipient:number,senderGeneration:number,recipientGeneration:number,deadline:number}
	local pending:{[number]:Invite}={}
	local occupied:{[number]:number}={}
	local count,serial,last=0,0,-math.huge
	local inbox={}
	local function drop(id:number,entry:Invite)
		pending[id]=nil
		occupied[entry.sender]=nil
		occupied[entry.recipient]=nil
		count-=1
	end
	local function advance(now:number):boolean
		if not finite(now,0,1e12) or now<last then return false end
		-- Shared monotonic clock with the private coordinator.
		local active=coordinator.activeSnapshot(now)
		if active==nil then return false end
		last=now
		for id,entry in pending do
			if now>=entry.deadline
				or ledger.generation(entry.sender)~=entry.senderGeneration
				or ledger.generation(entry.recipient)~=entry.recipientGeneration
				or active[entry.sender]~=nil
				or active[entry.recipient]~=nil then
				drop(id,entry)
			end
		end
		return true
	end
	local function locate(actor:number,id:number,now:number):Invite?
		if not integer(actor,1,MAX) or not integer(id,1,MAX) or not advance(now) then return nil end
		if occupied[actor]~=id then return nil end
		return pending[id]
	end
	function inbox.send(sender:number,recipient:number,now:number):(number?,string)
		if not integer(sender,1,MAX) or not integer(recipient,1,MAX) or sender==recipient or not advance(now) then return nil,"invalid" end
		if occupied[sender] or occupied[recipient] or coordinator.activeSession(sender,now) or coordinator.activeSession(recipient,now) then return nil,"busy" end
		if count>=capacity or serial>=MAX then return nil,"capacity" end
		local a,b=ledger.generation(sender),ledger.generation(recipient)
		if a==nil or b==nil then return nil,"account" end
		serial+=1
		count+=1
		pending[serial]={sender=sender,recipient=recipient,senderGeneration=a,recipientGeneration=b,deadline=now+ttl}
		occupied[sender],occupied[recipient]=serial,serial
		return serial,"ok"
	end
	function inbox.snapshot(actor:number,now:number)
		if not integer(actor,1,MAX) or not advance(now) then return nil end
		local id=occupied[actor]
		if not id then return nil end
		local e=pending[id]
		return {id=id,sender=e.sender,recipient=e.recipient,deadline=e.deadline}
	end
	function inbox.accept(actor:number,id:number,now:number):(number?,string)
		local e=locate(actor,id,now)
		if not e or actor~=e.recipient then return nil,"invite" end
		-- Consume once, even if session capacity or eligibility changed.
		drop(id,e)
		return coordinator.open(e.sender,e.recipient,now)
	end
	function inbox.decline(actor:number,id:number,now:number):boolean
		local e=locate(actor,id,now)
		if not e or actor~=e.recipient then return false end
		drop(id,e)
		return true
	end
	function inbox.withdraw(actor:number,id:number,now:number):boolean
		local e=locate(actor,id,now)
		if not e or actor~=e.sender then return false end
		drop(id,e)
		return true
	end
	function inbox.disconnect(actor:number,now:number):boolean
		if not integer(actor,1,MAX) or not advance(now) then return false end
		local id=occupied[actor]
		if id then drop(id,pending[id]) end
		local closed=coordinator.disconnect(actor,now)
		return id~=nil or closed
	end
	function inbox.count(now:number):number?
		if not advance(now) then return nil end
		return count
	end
	return inbox
end
return I
