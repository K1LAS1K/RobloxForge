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
print("RewardStore OK")
