local F = require("./FactionReputation")
local defs = {guild={minimum=-10,maximum=10,initial=0},town={minimum=0,maximum=20,initial=5}}
local r = F.new(defs)
defs.guild.maximum = 100
assert(r.apply({guild=5,town=-2}))
assert(r.get("guild")==5 and r.get("town")==3)
assert(r.meets("guild",5) and not r.meets("guild",6))
assert(not r.apply({guild=6,town=2}))
assert(r.get("town")==3 and r.get("guild")==5)
assert(not r.apply({guild=0/0}) and not r.apply({unknown=1}))
assert(not r.apply({}) and not r.apply({town=-4}))
assert(r.apply({guild=-15,town=17}))
assert(r.get("guild")==-10 and r.get("town")==20)
local copy = r.snapshot()
copy.guild=0
assert(r.get("guild")==-10 and r.get("unknown")==nil)
assert(not pcall(F.new,{bad={minimum=5,maximum=4,initial=4}}))
print("FactionReputation OK")
