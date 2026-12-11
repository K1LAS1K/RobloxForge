--!nonstrict
-- Bounded 2D spatial hash; exact circular results, not a 3D authorization check.
local M = {}
local function finite(n)
 return type(n) == "number" and n == n and math.abs(n) <= 1000000
end
local function validId(id)
 return type(id) == "string" and #id > 0 and #id <= 64
end
local function key(x,z)
 return x .. ":" .. z
end
function M.new(cellSize, capacity)
 assert(finite(cellSize) and cellSize >= 1 and cellSize <= 1024, "cellSize")
 assert(finite(capacity) and capacity % 1 == 0 and capacity >= 1 and capacity <= 100000, "capacity")
 return {size=cellSize, capacity=capacity, count=0, entries={}, bins={}}
end
function M.remove(s,id)
 if not validId(id) then return false end
 local old=s.entries[id]
 if not old then return false end
 local bin=s.bins[old.key]
 bin[id]=nil
 if next(bin)==nil then s.bins[old.key]=nil end
 s.entries[id]=nil
 s.count-=1
 return true
end
function M.put(s,id,x,z)
 if not validId(id) or not finite(x) or not finite(z) then return false,"invalid" end
 local k=key(math.floor(x/s.size),math.floor(z/s.size))
 local old=s.entries[id]
 if old and old.key==k then old.x=x;old.z=z;return true end
 if not old and s.count>=s.capacity then return false,"capacity" end
 if old then M.remove(s,id) end
 local bin=s.bins[k] or {}
 s.bins[k]=bin
 bin[id]=true
 s.entries[id]={key=k,x=x,z=z}
 s.count+=1
 return true
end
function M.near(s,x,z,radius)
 if not finite(x) or not finite(z) or not finite(radius) or radius<0 or radius>s.size*16 then return nil,"invalid" end
 local out={}
 local r2=radius*radius
 for cx=math.floor((x-radius)/s.size),math.floor((x+radius)/s.size) do
  for cz=math.floor((z-radius)/s.size),math.floor((z+radius)/s.size) do
   local bin=s.bins[key(cx,cz)]
   if bin then
    for id in pairs(bin) do
     local e=s.entries[id]
     local dx,dz=e.x-x,e.z-z
     if dx*dx+dz*dz<=r2 then table.insert(out,id) end
    end
   end
  end
 end
 table.sort(out)
 return out
end
return M
