--!strict
-- Original bounded 2D spatial hash of server-supplied entity positions.
-- Query returns deterministic distance-ordered copies, not engine instances.
local S = {}
type Position = {x: number,z: number,key: string}
export type Hit = {id: number,distanceSquared: number}
local function finite(n: any,lo: number,hi: number): boolean
	return type(n)=="number" and n==n and n>=lo and n<=hi
end
local function idValid(id: any): boolean
	return finite(id,1,2^53-1) and id%1==0
end
function S.new(cellSize: number,capacity: number)
	assert(finite(cellSize,1,1024),"cell size")
	assert(finite(capacity,1,4096) and capacity%1==0,"capacity")
	local entities: {[number]: Position} = {}
	local buckets: {[string]: {[number]: boolean}} = {}
	local total=0
	local function key(x: number,z: number): string
		return string.format("%d:%d",x,z)
	end
	local function removeBucket(id: number,oldKey: string)
		local bucket=buckets[oldKey]
		bucket[id]=nil
		if next(bucket)==nil then buckets[oldKey]=nil end
	end
	local index={}
	function index.upsert(id: number,x: number,z: number): boolean
		if not idValid(id) or not finite(x,-1e6,1e6) or not finite(z,-1e6,1e6) then return false end
		local old=entities[id]
		if not old and total>=capacity then return false end
		local k=key(math.floor(x/cellSize),math.floor(z/cellSize))
		if old and old.key~=k then removeBucket(id,old.key) end
		if not old then total+=1 end
		if not buckets[k] then buckets[k]={} end
		buckets[k][id]=true
		entities[id]={x=x,z=z,key=k}
		return true
	end
	function index.remove(id: number): boolean
		if not idValid(id) or not entities[id] then return false end
		removeBucket(id,entities[id].key)
		entities[id]=nil
		total-=1
		return true
	end
	function index.count(): number return total end
	function index.query(x: number,z: number,radius: number,limit: number): ({Hit}?,string)
		if not finite(x,-1e6,1e6) or not finite(z,-1e6,1e6)
			or not finite(radius,0,cellSize*8) or not finite(limit,1,capacity) or limit%1~=0 then
			return nil,"invalid"
		end
		local hits: {Hit}={}
		local r2=radius*radius
		for cx=math.floor((x-radius)/cellSize),math.floor((x+radius)/cellSize) do
			for cz=math.floor((z-radius)/cellSize),math.floor((z+radius)/cellSize) do
				local bucket=buckets[key(cx,cz)]
				if bucket then
					for id in bucket do
						local p=entities[id]
						local dx,dz=p.x-x,p.z-z
						local d2=dx*dx+dz*dz
						if d2<=r2 then table.insert(hits,{id=id,distanceSquared=d2}) end
					end
				end
			end
		end
		table.sort(hits,function(a,b)
			return a.distanceSquared<b.distanceSquared or (a.distanceSquared==b.distanceSquared and a.id<b.id)
		end)
		while #hits>limit do table.remove(hits) end
		return hits,"ok"
	end
	return index
end
return S
