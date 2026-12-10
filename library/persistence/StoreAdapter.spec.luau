local A=require("./StoreAdapter")
local P=require("./ProfileState")
local data={}
local reads,waits,writes=0,0,0
local failRead=2
local failWrite=false
local store={}
function store:GetAsync(key)
	reads+=1
	if reads<=failRead then error("unavailable") end
	return data[key]
end
function store:UpdateAsync(key,transform)
	writes+=1
	local value=transform(data[key])
	if value then data[key]=value end
	if failWrite then error("ambiguous") end
	return value
end
local adapter=A.new(P,store,function(seconds) assert(seconds>0);waits+=1 end,3)
local a,status=adapter.load("player_1")
assert(a and status=="ok" and reads==3 and waits==2)
assert(P.replace(a,{coins=20,xp=5,stage=2}))
assert(adapter.save("player_2",a)=="key" and writes==0)
assert(adapter.save("player_1",a)=="saved" and data.player_1.revision==1)
local b=assert(adapter.load("player_1"))
assert(P.replace(a,{coins=25,xp=5,stage=2}))
assert(P.replace(b,{coins=90,xp=0,stage=1}))
assert(adapter.save("player_1",a)=="saved")
assert(adapter.save("player_1",b)=="conflict" and data.player_1.values.coins==25)
assert(P.replace(a,{coins=30,xp=5,stage=2}))
failWrite=true
assert(adapter.save("player_1",a)=="unknown-outcome" and a.phase=="conflict")
assert(adapter.save("player_1",a)=="not-ready")
failRead=100
local failed,reason=adapter.load("player_3")
assert(failed==nil and reason=="read-failed")
