--!nonstrict
-- Compute from live server-observed character and target positions only.
local M={}
local function finite(n)
 return type(n)=="number" and n==n and math.abs(n)<=1e7
end
function M.near(ready,health,dx,dy,dz,range)
 if ready~=true or not finite(health) or health<=0 or not finite(range) or range<=0 or not finite(dx) or not finite(dy) or not finite(dz) then return false end
 return dx*dx+dy*dy+dz*dz<=range*range
end
return M
