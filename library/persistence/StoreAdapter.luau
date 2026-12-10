--!strict
-- Server-only adapter. Inject ProfileState, a DataStore-compatible object, and a wait function.
-- No automatic service calls, loops, or retries of ambiguous writes.
local A={}
local function keyValid(key:any):boolean
	return type(key)=="string" and #key>=1 and #key<=50 and key:match("^[%w_%-]+$")~=nil
end
local function same(a:any,b:any):boolean
	return type(a)=="table" and a.schema==b.schema and a.revision==b.revision
		and type(a.values)=="table" and a.values.coins==b.values.coins
		and a.values.xp==b.values.xp and a.values.stage==b.values.stage
end
function A.new(profile:any,store:any,waitFor:(number)->(),attempts:number?)
	local limit=attempts or 3
	assert(type(limit)=="number" and limit%1==0 and limit>=1 and limit<=5,"attempts")
	local adapter={}
	function adapter.load(key:string)
		if not keyValid(key) then return nil,"key" end
		for i=1,limit do
			local ok,value=pcall(function() return store:GetAsync(key) end)
			if ok then
				local state=profile.fromRead(true,value)
				if not state then return nil,"schema" end
				return state,"ok"
			end
			if i<limit then waitFor(0.5*2^(i-1)) end
		end
		return nil,"read-failed"
	end
	function adapter.save(key:string,state:any):string
		if not keyValid(key) then return "key" end
		-- A state returned by this adapter is bound to its original key.
		if state.storeKey~=key then return "key" end
		local ticket=profile.begin(state)
		if not ticket then return "not-ready" end
		local accepted=false
		local ok,result=pcall(function()
			return store:UpdateAsync(key,function(old:any)
				local nextRecord=profile.transform(ticket,old)
				accepted=nextRecord~=nil
				return nextRecord
			end)
		end)
		if not ok then
			-- The service may have committed before returning an error.
			-- Freeze instead of risking a blind overwrite or double grant.
			profile.finish(state,ticket,"conflict")
			return "unknown-outcome"
		end
		if not accepted or not same(result,ticket.record) then
			profile.finish(state,ticket,"conflict")
			return "conflict"
		end
		assert(profile.finish(state,ticket,"saved"),"unexpected ticket state")
		return "saved"
	end
	local rawLoad=adapter.load
	adapter.load=function(key:string)
		local state,status=rawLoad(key)
		if state then state.storeKey=key end
		return state,status
	end
	return adapter
end
return A
