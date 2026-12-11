--!nonstrict
-- Pure two-party in-memory barter. Only trusted server balances and times.
-- Cross-profile durability is NOT provided. Do not yield during settlement.
local M={}
local function integer(n,lo,hi)
 return type(n)=="number" and n==n and n%1==0 and n>=lo and n<=hi
end
local function time(n)
 return type(n)=="number" and n==n and n>=0 and n<=1e12
end
local function validId(id)
 return type(id)=="string" and #id>=1 and #id<=64
end
function M.new(a,b,catalog,now,ttl)
 assert(integer(a,1,1e15) and integer(b,1,1e15) and a~=b,"participants")
 assert(time(now) and integer(ttl,1,600),"time")
 local caps={}
 local count=0
 for item,cap in pairs(catalog) do
  count+=1
  assert(count<=64 and validId(item) and integer(cap,1,1e9),"catalog")
  caps[item]=cap
 end
 assert(count>0,"catalog")
 return {a=a,b=b,caps=caps,offers={[a]={},[b]={}},ready={},revision=0,expires=now+ttl,closed=false}
end
local function active(s,who,now)
 return not s.closed and time(now) and now<s.expires and (who==s.a or who==s.b)
end
function M.offer(s,who,item,amount,now)
 if not active(s,who,now) or not validId(item) or not s.caps[item] or not integer(amount,0,s.caps[item]) then return false end
 local offer=s.offers[who]
 if (offer[item] or 0)==amount then return true end
 if s.revision>=1e9 then return false end
 offer[item]=if amount>0 then amount else nil
 s.revision+=1
 s.ready={}
 return true
end
function M.accept(s,who,revision,now)
 if not active(s,who,now) or revision~=s.revision then return false end
 s.ready[who]=true
 return true,s.ready[s.a]==true and s.ready[s.b]==true
end
function M.cancel(s,who)
 if s.closed or (who~=s.a and who~=s.b) then return false end
 s.closed=true
 return true
end
function M.settle(s,a,b,now)
 if not active(s,s.a,now) or not s.ready[s.a] or not s.ready[s.b] then return false,"not-ready" end
 if type(a)~="table" or type(b)~="table" or a==b or getmetatable(a)~=nil or getmetatable(b)~=nil or table.isfrozen(a) or table.isfrozen(b) then return false,"balances" end
 local oa,ob=s.offers[s.a],s.offers[s.b]
 if next(oa)==nil or next(ob)==nil then return false,"empty" end
 local nextA,nextB={},{}
 for item,cap in pairs(s.caps) do
  local av,bv=a[item],b[item]
  if av==nil then av=0 end
  if bv==nil then bv=0 end
  local x,y=oa[item] or 0,ob[item] or 0
  if not integer(av,0,cap) or not integer(bv,0,cap) or av<x or bv<y or av-x+y>cap or bv-y+x>cap then
   s.ready={}
   return false,"balance-changed"
  end
  if x~=0 or y~=0 then nextA[item]=av-x+y;nextB[item]=bv-y+x end
 end
 for item,v in pairs(nextA) do a[item]=v;b[item]=nextB[item] end
 s.closed=true
 return true,"settled"
end
return M
