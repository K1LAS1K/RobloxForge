--!strict
-- Original bounded four-direction shortest-path search on a static rectangular grid.
-- Pure data, no Roblox physics, PathfindingService or implicit world sampling.
local P = {}
export type Cell = {x: number, z: number}
local function integer(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n >= lo and n <= hi and n % 1 == 0
end
function P.new(width: number, depth: number, blocked: {Cell})
	assert(integer(width,1,64) and integer(depth,1,64), "grid")
	assert(type(blocked) == "table" and #blocked <= width*depth, "blocked")
	local function valid(cell: any): boolean
		return type(cell) == "table" and integer(cell.x,1,width) and integer(cell.z,1,depth)
	end
	local function index(x: number, z: number): number
		return (z-1)*width+x
	end
	local function cellAt(i: number): Cell
		return {x=(i-1)%width+1,z=math.floor((i-1)/width)+1}
	end
	local walls: {[number]: boolean} = {}
	local entries = 0
	for key, cell in blocked do
		entries += 1
		assert(entries <= width*depth and integer(key,1,#blocked) and valid(cell), "blocked cell")
		local i = index(cell.x,cell.z)
		assert(not walls[i],"duplicate blocked cell")
		walls[i] = true
	end
	assert(entries == #blocked,"sparse blocked array")
	local grid = {}
	function grid.find(start: Cell, goal: Cell, budget: number): ({Cell}?, string, number)
		if not valid(start) or not valid(goal) or not integer(budget,1,width*depth) then
			return nil,"invalid",0
		end
		local first,last = index(start.x,start.z),index(goal.x,goal.z)
		if walls[first] or walls[last] then return nil,"blocked",0 end
		local queue: {number} = {first}
		local previous: {[number]: number} = {[first]=0}
		local head,visited = 1,0
		while head <= #queue and visited < budget do
			local current = queue[head]
			head += 1
			visited += 1
			if current == last then
				local reversed: {Cell} = {}
				local cursor = current
				while cursor ~= 0 do
					table.insert(reversed,cellAt(cursor))
					cursor = previous[cursor]
				end
				local path: {Cell} = {}
				for i = #reversed,1,-1 do table.insert(path,reversed[i]) end
				return path,"ok",visited
			end
			local c = cellAt(current)
			-- Stable neighbor order: east, south, west, north.
			for _, pair in {{1,0},{0,1},{-1,0},{0,-1}} do
				local x,z = c.x+pair[1],c.z+pair[2]
				if x>=1 and x<=width and z>=1 and z<=depth then
					local nextIndex = index(x,z)
					if not walls[nextIndex] and previous[nextIndex] == nil then
						previous[nextIndex] = current
						table.insert(queue,nextIndex)
					end
				end
			end
		end
		return nil,if head<=#queue then "budget" else "unreachable",visited
	end
	return grid
end
return P
