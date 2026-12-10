--!strict
-- Server-owned active-instance cap. Reserve before spawn; release on failure/destruction.
local B={}
export type State={limit:number,count:number,nextId:number,active:{[number]:boolean}}
function B.new(limit:number):State
	assert(type(limit)=="number" and limit>=1 and limit<=1000 and limit%1==0,"invalid limit")
	return {limit=limit,count=0,nextId=0,active={}}
end
function B.reserve(s:State):number?
	if s.count>=s.limit or s.nextId>=9007199254740990 then return nil end
	s.nextId+=1
	s.active[s.nextId]=true
	s.count+=1
	return s.nextId
end
function B.release(s:State,id:number):boolean
	if type(id)~="number" or id~=id or not s.active[id] then return false end
	s.active[id]=nil
	s.count-=1
	return true
end
return B
