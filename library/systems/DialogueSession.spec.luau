local D = require("./DialogueSession")
local defs = {hello={text="Hello",choices={{id="ask",text="Ask",next="job"},{id="bye",text="Bye"}}},
	job={text="Help?",choices={{id="accept",text="Yes",action="quest-start"},{id="back",text="Back",next="hello"}}}}
local graph = D.compile(defs)
defs.job.choices[1].action = "tamper"
local a = graph.open("hello",4)
local b = graph.open("hello",4)
local s = a.snapshot()
assert(s.revision == 1 and s.choices[1].id == "ask" and s.choices[1].next == nil)
s.choices[1].id = "bad"
assert(not a.choose(1,"bad"))
assert(a.choose(1,"ask"))
assert(not a.choose(1,"accept"))
local ok, action = a.choose(2,"accept")
assert(ok and action == "quest-start" and a.snapshot().closed)
assert(not a.choose(3,"accept"))
assert(b.snapshot().node == "hello")
assert(b.close() and not b.close())
local c = graph.open("hello",2)
assert(c.choose(1,"ask") and c.choose(2,"back") and c.snapshot().closed)
assert(not pcall(D.compile,{x={text="X",choices={{id="go",text="Go",next="missing"}}}}))
assert(not pcall(D.compile,{x={text="X",choices={{id="a",text="A"},{id="a",text="B"}}}}))
assert(not pcall(graph.open,"missing",1))
print("DialogueSession OK")
