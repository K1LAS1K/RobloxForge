--!strict
-- Dedicated single-key UpdateAsync reward example; no cached balance writes.
local S={}
local function keyValid(key:any):boolean
	return type(key)=="string" and #key>=1 and #key<=50 and key:match("^[%w_%-]+$")~=nil
end
local function same(a:any,b:any):boolean
	return type(a)=="table" and type(b)=="table" and a.schema==b.schema
		and a.coins==b.coins and a.lastPeriod==b.lastPeriod and a.revision==b.revision
end
function S.new(rules:any,clock:any,store:any)
	local busy:{[string]:boolean}={}
	local count=0
	local adapter={}
	function adapter.claim(key:string,expectedPeriod:number,now:number)
		if not keyValid(key) then return nil,"key" end
		local period=clock.at(now)
		if period==nil or expectedPeriod~=period then return nil,"period" end
		if busy[key] or count>=64 then return nil,"busy" end
		busy[key]=true; count+=1
		local candidate:any=nil
		local decision="unknown-outcome"
		local ok,result=pcall(function()
			return store:UpdateAsync(key,function(old:any)
				-- Roblox may retry this callback: no effects outside the record.
				candidate,decision=rules.transform(old,period)
				return candidate
			end)
		end)
		busy[key]=nil; count-=1
		if not ok then return nil,"unknown-outcome" end
		if not candidate then
			if result~=nil then return nil,"unknown-outcome" end
			return nil,decision
		end
		local confirmed=rules.inspect(result)
		if not confirmed or not same(confirmed,candidate) then return nil,"unknown-outcome" end
		return confirmed,"applied"
	end
	return adapter
end
return S
