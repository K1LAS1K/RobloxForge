--!strict
-- Original deterministic, bounded world layout. No Roblox services or instance creation.
local Grid = {}
export type Cell = {x:number, z:number, kind:string}
local function integer(n:any, lo:number, hi:number):boolean
	return type(n)=="number" and n>=lo and n<=hi and n%1==0
end
function Grid.generate(width:number, depth:number, seed:number):{Cell}
	assert(integer(width,1,64) and integer(depth,1,64) and width*depth<=1024,"invalid size")
	assert(integer(seed,1,2147483646),"invalid seed")
	local state=seed
	local cells:{Cell}={}
	for z=1,depth do
		for x=1,width do
			state=(state*16807)%2147483647
			local r=state/2147483647
			local kind=if r<0.40 then "forest" elseif r<0.46 then "tower" else "grass"
			if x==math.ceil(width/2) and z==math.ceil(depth/2) then kind="grass" end
			table.insert(cells,{x=x-1,z=z-1,kind=kind})
		end
	end
	return cells
end
return Grid
