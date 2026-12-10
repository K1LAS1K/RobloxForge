local T=require("./DesertTrip")
local s=T.new(100)
assert(not T.step(s,0/0,0))
assert(not T.step(s,.1,math.huge))
assert(not T.step(s,-1,0))
assert(T.step(s,10,0) and s.elapsed<=.250001)
for _=1,400 do
    T.step(s,1/60,math.clamp(-s.lateral*.2-s.velocity*.1-.12,-1,1))
end
assert(s.phase=="finished" and s.distance==100)
local c=T.new(10000)
for _=1,300 do T.step(c,.05,1) end
assert(c.phase=="crashed")
local d=c.distance
assert(not T.step(c,.1,0) and c.distance==d)
assert(not pcall(T.new,0))
print("DesertTrip passed")
