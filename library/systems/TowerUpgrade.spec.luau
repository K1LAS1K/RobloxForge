local L=require("./ResourceLedger")
local T=require("./TowerUpgrade")
local l=L.new({coins=100},{coins=50})
local tiers={{cost=35,damage=18,radius=27},{cost=25,damage=28,radius=32},{cost=30,damage=40,radius=36}}
local t=T.new(l,tiers)
tiers[1].cost=1
assert(t.snapshot().level==0 and t.snapshot().nextCost==35)
assert(not t.cycleMode())
assert(not t.upgrade(1) and l.snapshot().coins==50)
assert(t.upgrade(0) and l.snapshot().coins==15)
assert(select(2,t.upgrade(0))=="stale")
assert(select(2,t.upgrade(1))=="insufficient" and t.snapshot().level==1)
assert(l.apply({coins=40}))
assert(t.upgrade(1) and t.snapshot().damage==28)
assert(t.upgrade(2) and t.snapshot().nextCost==nil and l.snapshot().coins==0)
assert(select(2,t.upgrade(3))=="max-level")
for _,mode in {"last","nearest","strongest","first"} do assert(select(2,t.cycleMode())==mode) end
local snap=t.snapshot();snap.level=0
assert(t.snapshot().level==3)
assert(not pcall(T.new,l,{{cost=0,damage=1,radius=1}}))
print("TowerUpgrade OK")
