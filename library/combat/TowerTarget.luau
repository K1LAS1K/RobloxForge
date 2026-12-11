--!strict
-- Deterministic selection from bounded server-built eligible candidates.
local T={}
local MAX=2^53-1
type Point={x:number,z:number}
type Candidate={id:number,x:number,z:number,progress:number,health:number}
local function finite(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
local function point(p:any):boolean
	return type(p)=="table" and getmetatable(p)==nil and finite(p.x,-1e6,1e6) and finite(p.z,-1e6,1e6)
end
function T.select(origin:Point,radius:number,mode:string,candidates:{Candidate}):(number?,string)
	if not point(origin) or not finite(radius,0,10000) or (mode~="first" and mode~="last" and mode~="nearest" and mode~="strongest") then return nil,"input" end
	if type(candidates)~="table" or getmetatable(candidates)~=nil or #candidates>1000 then return nil,"input" end
	local best:number?=nil
	local bestScore=-math.huge
	local seen:{[number]:boolean}={}
	local n=0
	for i,c in candidates do
		n+=1
		if n>#candidates or not finite(i,1,#candidates) or i%1~=0 or not point(c)
			or not finite(c.id,1,MAX) or c.id%1~=0 or seen[c.id]
			or not finite(c.progress,0,1e9) or not finite(c.health,0,1e6) then return nil,"input" end
		seen[c.id]=true
		local dx,dz=c.x-origin.x,c.z-origin.z
		local d2=dx*dx+dz*dz
		if c.health>0 and d2<=radius*radius then
			local score=if mode=="first" then c.progress elseif mode=="last" then -c.progress elseif mode=="nearest" then -d2 else c.health
			if best==nil or score>bestScore or (score==bestScore and c.id<best) then best,bestScore=c.id,score end
		end
	end
	if n~=#candidates then return nil,"input" end
	return best,if best then "ok" else "none"
end
return T
