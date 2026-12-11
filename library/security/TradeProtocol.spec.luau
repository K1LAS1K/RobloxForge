local P=require("./TradeProtocol")
local function valid(...)
	local result,reason=P.parse(...)
	assert(result and reason=="ok")
	return result
end
assert(valid("refresh").kind=="refresh")
for _,kind in {"invite","join","decline","withdraw","cancel"} do
	assert(valid(kind,1).token==1)
	assert(P.parse(kind,1,nil)==nil)
	assert(P.parse(kind,0)==nil)
end
assert(valid("confirm",1,10000).revision==10000)
local offer=valid("offer",2,3,100,1000)
assert(offer.ore==100 and offer.coins==1000)
assert(valid("offer",2,3,0,0).coins==0)
for _,bad in {math.huge,0/0,-1,1.5,"1",{},true} do
	assert(P.parse("offer",1,1,bad,0)==nil)
end
assert(P.parse("offer",1,1,101,0)==nil)
assert(P.parse("offer",1,1,0,1001)==nil)
assert(P.parse("offer",1,1,0)==nil)
assert(P.parse("offer",1,1,0,0,1)==nil)
assert(P.parse("confirm",1,10001)==nil)
assert(P.parse("refresh",nil)==nil)
assert(P.parse("unknown",1)==nil)
assert(P.parse({},1)==nil)
assert(P.parse("invite",2^53)==nil)
print("TradeProtocol OK")
