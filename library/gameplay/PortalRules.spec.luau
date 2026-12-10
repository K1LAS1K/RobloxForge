local P = require("./PortalRules")
local def = {origin={x=0,y=0,z=0},destination={x=10,y=0,z=0},radius=5,enabled=true}
assert(P.resolve(def,{x=3,y=4,z=0},true).x == 10)
assert(P.resolve(def,{x=6,y=0,z=0},true)==nil)
assert(P.resolve(def,{x=0/0,y=0,z=0},true)==nil)
assert(P.resolve(def,{x=0,y=0,z=0},false)==nil)
local dest=P.resolve(def,{x=0,y=0,z=0},true)
dest.x=99
assert(def.destination.x==10)
def.enabled=false
assert(P.resolve(def,{x=0,y=0,z=0},true)==nil)
