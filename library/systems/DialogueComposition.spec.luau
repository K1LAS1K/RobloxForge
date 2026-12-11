local D = require("./DialogueSession")
local F = require("./FactionReputation")
local O = require("./ObjectiveSet")
local graph = D.compile({greet={text="Join?",choices={{id="join",text="Join",action="join-guild"}}}})
local reputation = F.new({guild={minimum=0,maximum=10,initial=0}})
local quest = O.new({talk=1})
local session = graph.open("greet",1)
local function choose(revision,id)
	local ok,action = session.choose(revision,id)
	if not ok then return false end
	if action == "join-guild" and quest.record("talk",1) then
		assert(reputation.apply({guild=1}))
	end
	return true
end
assert(choose(1,"join") and quest.complete())
assert(reputation.meets("guild",1))
assert(not choose(1,"join"))
assert(reputation.get("guild")==1)
print("DialogueComposition OK")
