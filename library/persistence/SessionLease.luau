--!nonstrict
-- Pure ownership lease for use INSIDE UpdateAsync. No I/O or implicit recovery.
-- A missing record may be new; a malformed record must never be overwritten.
local M={}
local function time(n)
 return type(n)=="number" and n==n and n>=0 and n<=1e12
end
local function tokenValid(t)
 return type(t)=="string" and #t>=1 and #t<=128
end
local function recordValid(r)
 return type(r)=="table" and getmetatable(r)==nil
end
local function leaseValid(l)
 return recordValid(l) and tokenValid(l.owner) and time(l.expires)
end
local function validTTL(ttl)
 return time(ttl) and ttl>=1 and ttl<=3600
end
local function stamped(record,token,now,ttl)
 local out=table.clone(record)
 out._lease={owner=token,expires=now+ttl}
 return out
end
function M.acquire(record,token,now,ttl)
 if not tokenValid(token) or not time(now) or not validTTL(ttl) or now+ttl>1e12 then return nil,"invalid" end
 if record==nil then record={} end
 if not recordValid(record) then return nil,"invalid-record" end
 local old=record._lease
 if old~=nil and not leaseValid(old) then return nil,"invalid-lease" end
 if old and old.expires>now and old.owner~=token then return nil,"owned" end
 return stamped(record,token,now,ttl)
end
function M.owns(record,token,now)
 if not recordValid(record) or not tokenValid(token) or not time(now) then return false end
 local l=record._lease
 return leaseValid(l) and l.owner==token and now<l.expires
end
function M.renew(record,token,now,ttl)
 if not M.owns(record,token,now) or not validTTL(ttl) or now+ttl>1e12 then return nil,"not-owned" end
 return stamped(record,token,now,ttl)
end
function M.release(record,token,now)
 if not M.owns(record,token,now) then return nil,"not-owned" end
 local out=table.clone(record)
 out._lease=nil
 return out
end
function M.canMutate(record,token,now,margin)
 return time(margin) and M.owns(record,token,now) and now+margin<record._lease.expires
end
return M
