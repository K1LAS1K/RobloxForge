local G=require("./GridPlan")
local a,b=G.generate(10,10,42),G.generate(10,10,42)
assert(#a==100 and #b==100)
for i,c in ipairs(a) do
	assert(c.kind==b[i].kind and c.x==b[i].x and c.z==b[i].z)
	assert(c.x>=0 and c.x<10 and c.z>=0 and c.z<10)
end
assert(a[45].kind=="grass")
assert(not pcall(G.generate,64,64,42))
assert(not pcall(G.generate,1,1,0))
assert(not pcall(G.generate,0/0,1,42))
