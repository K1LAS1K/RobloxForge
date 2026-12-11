--!strict
-- Bounded server-owned score table; deterministic ties, no global persistence.
local B={}
local MAX=2^53-1
type Entry={id:number,score:number}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
function B.new(capacity:number)
	assert(integer(capacity,1,1000),"capacity")
	local scores:{[number]:number}={}
	local count=0
	local board={}
	function board.set(id:number,score:number):boolean
		if not integer(id,1,MAX) or not integer(score,-1e9,1e9) then return false end
		if scores[id]==nil then
			if count>=capacity then return false end
			count+=1
		end
		scores[id]=score
		return true
	end
	function board.remove(id:number):boolean
		if not integer(id,1,MAX) or scores[id]==nil then return false end
		scores[id]=nil;count-=1
		return true
	end
	local function ordered():{Entry}
		local rows:{Entry}={}
		for id,score in scores do table.insert(rows,{id=id,score=score}) end
		table.sort(rows,function(a,b)
			if a.score==b.score then return a.id<b.id end
			return a.score>b.score
		end)
		return rows
	end
	function board.top(limit:number):{Entry}?
		if not integer(limit,1,1000) then return nil end
		local rows=ordered()
		for i=#rows,limit+1,-1 do rows[i]=nil end
		return rows
	end
	function board.rank(id:number):number?
		if not integer(id,1,MAX) or scores[id]==nil then return nil end
		for i,row in ordered() do if row.id==id then return i end end
		return nil
	end
	function board.count():number return count end
	return board
end
return B
