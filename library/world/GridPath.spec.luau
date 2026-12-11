local P = require("./GridPath")
local walls = {{x=2,z=1},{x=2,z=2}}
local g = P.new(4,3,walls)
walls[1].x=1
local path,reason,visited = g.find({x=1,z=1},{x=4,z=1},12)
assert(reason=="ok" and #path==8 and visited<=12)
assert(path[1].x==1 and path[1].z==1 and path[#path].x==4 and path[#path].z==1)
for i=2,#path do
	assert(math.abs(path[i].x-path[i-1].x)+math.abs(path[i].z-path[i-1].z)==1)
	assert(not (path[i].x==2 and path[i].z<=2))
end
local no,why,used = g.find({x=1,z=1},{x=4,z=1},2)
assert(no==nil and why=="budget" and used==2)
assert(select(2,g.find({x=2,z=1},{x=4,z=1},12))=="blocked")
assert(select(2,g.find({x=0,z=1},{x=4,z=1},12))=="invalid")
local same = g.find({x=1,z=1},{x=1,z=1},1)
assert(#same==1)
same[1].x=99
assert(g.find({x=1,z=1},{x=1,z=1},1)[1].x==1)
local split=P.new(3,2,{{x=2,z=1},{x=2,z=2}})
assert(select(2,split.find({x=1,z=1},{x=3,z=1},6))=="unreachable")
assert(not pcall(P.new,65,1,{}))
assert(not pcall(P.new,2,2,{{x=1,z=1},{x=1,z=1}}))
print("GridPath OK")
