--!strict
-- Original deterministic wave planner for tower defense, survival and raid games.
local W={}
export type Entry={kind:string,at:number,health:number}
local function integer(n:any,lo:number,hi:number):boolean return type(n)=="number" and n==n and n%1==0 and n>=lo and n<=hi end
function W.plan(wave:number):{Entry}
	assert(integer(wave,1,100),"wave")
	local count=math.min(50,4+wave*2)
	local interval=math.max(0.35,1.4-wave*0.025)
	local out:{Entry}={}
	for i=1,count do
		local kind=if wave%5==0 and i==count then "boss" elseif wave>=3 and i%4==0 then "fast" else "normal"
		local hp=math.min(5000,20+wave*8)
		if kind=="boss" then hp*=4 elseif kind=="fast" then hp=math.floor(hp*0.65) end
		table.insert(out,{kind=kind,at=(i-1)*interval,health=hp})
	end
	return out
end
return W
