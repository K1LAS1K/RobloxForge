-- Studio or Luau host with Roblox Vector3 and a supported relative require.
local L = require("./LaunchPadRules")
assert(L.velocity(Vector3.new(3,-1,4),80,true)==Vector3.new(3,80,4))
assert(L.velocity(Vector3.new(3,90,4),80,true)==Vector3.new(3,90,4))
assert(L.velocity(Vector3.zero,0,true)==nil)
assert(L.velocity(Vector3.zero,80,false)==nil)
assert(L.velocity(Vector3.zero,0/0,true)==nil)
