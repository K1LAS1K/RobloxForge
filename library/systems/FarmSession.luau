--!strict
-- One private actor, fixed plot slots, verified server-selected crop and shop IDs.
local F={}
local function integer(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n%1==0 and n>=lo and n<=hi
end
function F.new(FarmPlot:any,CropPlot:any,ledger:any,shop:any,definitions:any,capacity:number)
	assert(integer(capacity,1,32),"plot capacity")
	local plots={}
	for i=1,capacity do plots[i]=FarmPlot.new(CropPlot,ledger,definitions) end
	local state={}
	local function validSlot(slot:any):boolean return integer(slot,1,capacity) end
	function state.snapshot(now:number)
		local rows={}
		for i,p in plots do
			local snap=p.snapshot(now)
			if not snap then return nil end
			rows[i]=snap
		end
		return {plots=rows,balances=ledger.snapshot()}
	end
	function state.plant(slot:number,id:string,expectedRevision:number,now:number):(boolean,string)
		if not validSlot(slot) then return false,"slot" end
		return plots[slot].plant(id,expectedRevision,now)
	end
	function state.water(slot:number,expectedRevision:number,now:number):(boolean,string)
		if not validSlot(slot) then return false,"slot" end
		return plots[slot].water(expectedRevision,now)
	end
	function state.harvest(slot:number,expectedRevision:number,now:number):(boolean,string)
		if not validSlot(slot) then return false,"slot" end
		return plots[slot].harvest(expectedRevision,now)
	end
	function state.exchange(id:string,side:string,quantity:number):(boolean,string)
		return shop.exchange(ledger,id,side,quantity)
	end
	return state
end
return F
