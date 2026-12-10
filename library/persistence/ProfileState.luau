--!strict
-- Pure optimistic-concurrency profile state. No DataStore calls. Server-owned only.
local P={}
export type Values={coins:number,xp:number,stage:number}
export type Record={schema:number,revision:number,values:Values}
export type State={phase:string,revision:number,values:Values,dirty:boolean,generation:number,nextTicket:number,inFlight:number?}
export type Ticket={id:number,generation:number,expectedRevision:number,record:Record}
local function int(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n%1==0 and n>=lo and n<=hi
end
local function valid(v:any):boolean
	return type(v)=="table" and int(v.coins,0,1000000000) and int(v.xp,0,1000000000) and int(v.stage,1,100000)
end
local function copy(v:Values):Values return {coins=v.coins,xp=v.xp,stage=v.stage} end
local function recordValid(r:any):boolean
	return type(r)=="table" and r.schema==1 and int(r.revision,0,1000000000) and valid(r.values)
end
function P.fromRead(success:boolean,record:any):State?
	-- A failed read is NOT a new player. Never create a writable fallback.
	if success~=true then return nil end
	if record~=nil and not recordValid(record) then return nil end
	return {phase="ready",revision=if record then record.revision else 0,values=if record then copy(record.values) else {coins=0,xp=0,stage=1},dirty=false,generation=0,nextTicket=0,inFlight=nil}
end
function P.replace(s:State,v:Values):boolean
	if s.phase~="ready" or not valid(v) or s.generation>=1000000000 then return false end
	s.values=copy(v);s.generation+=1;s.dirty=true
	return true
end
function P.begin(s:State):Ticket?
	if s.phase~="ready" or not s.dirty or s.inFlight or s.revision>=1000000000 or s.nextTicket>=1000000000 then return nil end
	s.nextTicket+=1
	local t:Ticket={id=s.nextTicket,generation=s.generation,expectedRevision=s.revision,record={schema=1,revision=s.revision+1,values=copy(s.values)}}
	s.inFlight=t.id;return t
end
function P.transform(t:Ticket,stored:any):Record?
	-- Intended for UpdateAsync callback: pure, idempotent and non-yielding.
	if stored==nil then
		if t.expectedRevision~=0 then return nil end
	elseif not recordValid(stored) or stored.revision~=t.expectedRevision then return nil end
	return {schema=1,revision=t.record.revision,values=copy(t.record.values)}
end
function P.finish(s:State,t:Ticket,result:string):boolean
	if s.phase~="ready" or s.inFlight~=t.id or s.revision~=t.expectedRevision then return false end
	if result~="saved" and result~="retry" and result~="conflict" then return false end
	s.inFlight=nil
	if result=="conflict" then s.phase="conflict";return true end
	if result=="saved" then s.revision=t.record.revision;s.dirty=s.generation~=t.generation end
	return true
end
return P
