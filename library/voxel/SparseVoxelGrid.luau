--!strict
-- Original RobloxForge MIT. Bounded finite sparse chunk grid, no Roblox API.
local Grid = {}
export type Chunk = {[number]: number}
export type World = {size: number, limit: number, count: number, chunks: {[string]: Chunk}, default: number}
local function integer(n: number, bound: number): boolean
    return type(n) == "number" and n == n and math.abs(n) <= bound and n % 1 == 0
end
function Grid.new(size: number, limit: number, default: number): World
    assert(integer(size,32) and size >= 1 and integer(limit,4096) and limit >= 1 and integer(default,65535) and default >= 0)
    return {size=size,limit=limit,count=0,chunks={},default=default}
end
local function locate(w: World,x: number,y: number,z: number): (string,number)
    assert(integer(x,1000000) and integer(y,1000000) and integer(z,1000000),"invalid coordinates")
    local s=w.size
    local key=string.format("%d:%d:%d",math.floor(x/s),math.floor(y/s),math.floor(z/s))
    return key,1+(x%s)+(y%s)*s+(z%s)*s*s
end
function Grid.get(w: World,x: number,y: number,z: number): number
    local key,index=locate(w,x,y,z)
    local chunk=w.chunks[key]
    if chunk then return chunk[index] or w.default end
    return w.default
end
function Grid.set(w: World,x: number,y: number,z: number,id: number): boolean
    assert(integer(id,65535) and id >= 0,"invalid block id")
    local key,index=locate(w,x,y,z)
    local chunk=w.chunks[key]
    if not chunk then
        if id == w.default then return true end
        if w.count >= w.limit then return false end
        chunk={}; w.chunks[key]=chunk; w.count+=1
    end
    if id == w.default then chunk[index]=nil else chunk[index]=id end
    if next(chunk)==nil then w.chunks[key]=nil; w.count-=1 end
    return true
end
function Grid.chunkCount(w: World): number return w.count end
return Grid
