--!strict
-- Fixed scalar wire decoder; no authorization or effects.
local P={}
local MAX=2^53-1
export type Request={kind:string,token:number?,revision:number?,ore:number?,coins:number?}
local function integer(value:any,lo:number,hi:number):boolean
	return type(value)=="number" and value%1==0 and value>=lo and value<=hi
end
function P.parse(kind:any,...:any):(Request?,string)
	if type(kind)~="string" or #kind>16 then return nil,"action" end
	local count=select("#",...)
	local token,revision,ore,coins=...
	if kind=="refresh" then
		if count~=0 then return nil,"arity" end
		return {kind=kind},"ok"
	end
	local expected=if kind=="offer" then 4 elseif kind=="confirm" then 2
		elseif kind=="invite" or kind=="join" or kind=="decline" or kind=="withdraw" or kind=="cancel" then 1 else nil
	if expected==nil then return nil,"action" end
	if count~=expected then return nil,"arity" end
	if not integer(token,1,MAX) then return nil,"token" end
	if kind=="offer" or kind=="confirm" then
		if not integer(revision,1,10000) then return nil,"revision" end
	end
	if kind=="offer" then
		if not integer(ore,0,100) or not integer(coins,0,1000) then return nil,"quantity" end
		return {kind=kind,token=token,revision=revision,ore=ore,coins=coins},"ok"
	end
	if kind=="confirm" then return {kind=kind,token=token,revision=revision},"ok" end
	return {kind=kind,token=token},"ok"
end
return P
