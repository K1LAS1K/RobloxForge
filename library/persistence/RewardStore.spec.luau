local R=require("./RewardRecord")
local S=require("./RewardStore")
local P=require("../systems/PeriodClock")
local records={}
local mode="normal"
local store={}
function store:UpdateAsync(key,callback)
	local nextValue=callback(records[key])
	if mode=="retry" then nextValue=callback(records[key]) end
	if nextValue==nil then return nil end
	records[key]=nextValue
	if mode=="lost" then error("response lost") end
	return nextValue
end
local clock=P.new(0,86400)
local a=S.new(R.new(100,5),clock,store)
local b=S.new(R.new(100,5),clock,store)
assert(select(2,a.claim("u1",1,0))=="period")
mode="retry"
local record,status=a.claim("u1",0,0)
assert(status=="applied" and record.coins==5)
assert(select(2,b.claim("u1",0,0))=="claimed-or-stale")
mode="lost"
assert(select(2,a.claim("u1",1,86400))=="unknown-outcome")
assert(records.u1.coins==10)
mode="normal"
assert(select(2,b.claim("u1",1,86400))=="claimed-or-stale")
assert(records.u1.coins==10)
assert(select(2,a.claim("../u1",2,172800))=="key")
records.bad={schema=1}
assert(select(2,a.claim("bad",2,172800))=="schema")
local reads=0
local readerMode="normal"
local reader=function(key)
	reads+=1
	if readerMode=="error" then error("unavailable") end
	return records[key]
end
local verified=S.new(R.new(100,5),clock,store,reader)
assert(select(2,a.read("u1"))=="reader-unconfigured")
assert(select(2,verified.read("../u1"))=="key" and reads==0)
assert(select(2,verified.reconcile("u1",0/0))=="period" and reads==0)
local observed,decision=verified.reconcile("u1",1)
assert(decision=="period-present" and observed.coins==10)
observed.coins=0
assert(records.u1.coins==10)
assert(select(2,verified.reconcile("u1",0))=="later-period")
assert(select(2,verified.reconcile("u1",2))=="earlier-period")
assert(select(2,verified.read("missing"))=="absent")
assert(select(2,verified.read("bad"))=="schema")
readerMode="error"
assert(select(2,verified.read("u1"))=="read-failed")
readerMode="normal"
assert(select(2,verified.read("u1"))=="ok")
-- A read and claim on the same key cannot overlap in one adapter.
local locked
locked=S.new(R.new(100,5),clock,store,function(key)
	assert(select(2,locked.claim(key,2,172800))=="busy")
	return records[key]
end)
assert(select(2,locked.read("u1"))=="ok")
-- 64 outstanding reads exhaust the shared local operation budget.
local pending={}
local suspended=S.new(R.new(100,5),clock,store,function(key)
	coroutine.yield()
	return records[key]
end)
for i=1,64 do
	local co=coroutine.create(function() suspended.read("key"..i) end)
	assert(coroutine.resume(co))
	pending[i]=co
end
assert(select(2,suspended.claim("u1",2,172800))=="busy")
assert(select(2,suspended.read("u1"))=="busy")
for _,co in pending do assert(coroutine.resume(co)) end
assert(suspended.claim("u1",2,172800))
print("RewardStore OK")
