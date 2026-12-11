--!strict
-- Fixed multi-stat milestone definitions; private in-memory unlock and claim markers.
local A={}
type Definition={requires:{[string]:number},rewards:{[string]:number}}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
local function copyAmounts(raw:any,max:number):{[string]:number}
	assert(type(raw)=="table" and getmetatable(raw)==nil,"amounts")
	local result:{[string]:number}={}
	local count=0
	for id,n in raw do
		count+=1
		assert(count<=max and type(id)=="string" and #id>=1 and #id<=64 and integer(n,1,1e9),"amount")
		result[id]=n
	end
	assert(count>0,"empty amounts")
	return result
end
function A.new(definitions:{[string]:Definition},stats:any,ledger:any)
	local rules:{[string]:Definition}={}
	local ids:{string}={}
	local available=stats.snapshot()
	local balances=ledger.snapshot()
	for id,d in definitions do
		assert(#ids<128 and type(id)=="string" and #id>=1 and #id<=64 and type(d)=="table","achievement")
		local requires,rewards=copyAmounts(d.requires,32),copyAmounts(d.rewards,32)
		for key in requires do assert(available[key]~=nil,"unknown stat") end
		for key in rewards do assert(balances[key]~=nil,"unknown reward") end
		rules[id]={requires=requires,rewards=rewards}
		table.insert(ids,id)
	end
	assert(#ids>0,"empty achievements")
	table.sort(ids)
	local unlocked:{[string]:boolean}={}
	local claimed:{[string]:boolean}={}
	local book={}
	function book.evaluate():{string}
		local current=stats.snapshot()
		local fresh:{string}={}
		for _,id in ids do
			if not unlocked[id] then
				local met=true
				for key,threshold in rules[id].requires do
					if current[key]<threshold then met=false; break end
				end
				if met then unlocked[id]=true; table.insert(fresh,id) end
			end
		end
		return fresh
	end
	function book.snapshot()
		return {unlocked=table.clone(unlocked),claimed=table.clone(claimed)}
	end
	function book.claim(id:string):(boolean,string)
		if type(id)~="string" or not rules[id] then return false,"unknown" end
		if not unlocked[id] then return false,"locked" end
		if claimed[id] then return false,"claimed" end
		local ok,reason=ledger.apply(rules[id].rewards)
		if not ok then return false,reason end
		claimed[id]=true
		return true,"ok"
	end
	return book
end
return A
