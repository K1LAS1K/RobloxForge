--!strict
-- Bounded, deterministic secondary targets from trusted server candidates.
local S={}
type Point={x:number,z:number}
type Candidate={id:number,x:number,z:number,health:number}
local function finite(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
local function integer(n:any,lo:number,hi:number):boolean
	return finite(n,lo,hi) and n%1==0
end
local function point(p:any):boolean
	return type(p)=="table" and getmetatable(p)==nil and finite(p.x,-1e6,1e6) and finite(p.z,-1e6,1e6)
end
function S.select(center:Point,radius:number,primary:number,limit:number,candidates:{Candidate}):({number}?,string)
	if not point(center) or not finite(radius,0,10000) or not integer(primary,1,2^53-1)
		or not integer(limit,1,64) or type(candidates)~="table" or getmetatable(candidates)~=nil
		or #candidates>1000 then return nil,"input" end
	local seen:{[number]:boolean}={}
	local rows:{ {id:number,d2:number} }={}
	local count=0
	for i,c in candidates do
		count+=1
		if count>#candidates or not integer(i,1,#candidates) or not point(c)
			or not integer(c.id,1,2^53-1) or seen[c.id] or not finite(c.health,0,1e6) then return nil,"input" end
		seen[c.id]=true
		local dx,dz=c.x-center.x,c.z-center.z
		local d2=dx*dx+dz*dz
		if c.id~=primary and c.health>0 and d2<=radius*radius then
			table.insert(rows,{id=c.id,d2=d2})
		end
	end
	if count~=#candidates then return nil,"input" end
	table.sort(rows,function(a,b)
		if a.d2==b.d2 then return a.id<b.id end
		return a.d2<b.d2
	end)
	local result:{number}={}
	for i=1,math.min(limit,#rows) do result[i]=rows[i].id end
	return result,"ok"
end
return S
