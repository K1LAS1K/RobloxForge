--!strict
-- Pure atomic inventory transformation. Server selects the trusted recipe.
local Craft={}
export type Bag={[string]:number}
export type Recipe={inputs:Bag,outputs:Bag}
local function count(n:any,lo:number,hi:number):boolean
	return type(n)=="number" and n==n and n%1==0 and n>=lo and n<=hi
end
local function validId(id:any):boolean
	return type(id)=="string" and #id>=1 and #id<=64 and id:match("^[%w_%-]+$")~=nil
end
local function valid(b:Bag,positive:boolean):boolean
	if type(b)~="table" then return false end
	local n=0
	for id,v in b do
		n+=1
		if n>256 or not validId(id) or not count(v,if positive then 1 else 0,1000000) then return false end
	end
	return not positive or n>0
end
function Craft.apply(bag:Bag,recipe:Recipe,quantity:number,capacity:number):(Bag?,string)
	if not valid(bag,false) or type(recipe)~="table" or not valid(recipe.inputs,true) or not valid(recipe.outputs,true)
		or not count(quantity,1,100) or not count(capacity,1,1000000) then return nil,"invalid" end
	local copy:Bag=table.clone(bag)
	for id,n in recipe.inputs do
		local remaining=(copy[id] or 0)-n*quantity
		if remaining<0 then return nil,"ingredients" end
		if remaining==0 then copy[id]=nil else copy[id]=remaining end
	end
	for id,n in recipe.outputs do
		copy[id]=(copy[id] or 0)+n*quantity
		if copy[id]>1000000 then return nil,"capacity" end
	end
	local total,keys=0,0
	for _,n in copy do total+=n;keys+=1 end
	if total>capacity or keys>256 then return nil,"capacity" end
	return copy,"ok"
end
return Craft
