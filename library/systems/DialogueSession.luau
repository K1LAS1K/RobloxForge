--!strict
-- Original finite server-owned dialogue graph; no reward execution or network.
local D = {}
type Choice = {id: string, text: string, next: string?, action: string?}
type Node = {text: string, choices: {Choice}}
local function idValid(id: any): boolean
	return type(id) == "string" and #id >= 1 and #id <= 64 and id:match("^[%w_%-]+$") ~= nil
end
local function textValid(value: any): boolean
	return type(value) == "string" and #value >= 1 and #value <= 512
end
function D.compile(definitions: {[string]: Node})
	assert(type(definitions) == "table" and getmetatable(definitions) == nil, "definitions")
	local nodes: {[string]: Node} = {}
	local count = 0
	for id, node in definitions do
		count += 1
		assert(count <= 128 and idValid(id) and type(node) == "table" and textValid(node.text), "node")
		assert(type(node.choices) == "table" and #node.choices <= 8, "choices")
		local choices: {Choice} = {}
		local seen: {[string]: boolean} = {}
		local size = 0
		for key, choice in node.choices do
			size += 1
			assert(size <= 8 and type(key) == "number" and key % 1 == 0 and key >= 1 and key <= #node.choices, "choice array")
			assert(type(choice) == "table" and idValid(choice.id) and not seen[choice.id] and textValid(choice.text), "choice")
			assert(choice.next == nil or idValid(choice.next), "next")
			assert(choice.action == nil or idValid(choice.action), "action")
			seen[choice.id] = true
			choices[key] = {id=choice.id,text=choice.text,next=choice.next,action=choice.action}
		end
		assert(size == #node.choices, "sparse choices")
		nodes[id] = {text=node.text,choices=choices}
	end
	assert(count > 0, "empty dialogue")
	for _, node in nodes do
		for _, choice in node.choices do
			assert(choice.next == nil or nodes[choice.next] ~= nil, "unknown next node")
		end
	end
	local graph = {}
	function graph.open(start: string, maxSteps: number)
		assert(idValid(start) and nodes[start] ~= nil, "start")
		assert(type(maxSteps) == "number" and maxSteps % 1 == 0 and maxSteps >= 1 and maxSteps <= 128, "steps")
		local current: string? = start
		local revision, remaining = 1, maxSteps
		local session = {}
		function session.snapshot()
			if current == nil then return {closed=true,revision=revision,remaining=remaining} end
			local node = nodes[current]
			local choices = {}
			for _, choice in node.choices do
				table.insert(choices,{id=choice.id,text=choice.text})
			end
			return {closed=false,revision=revision,remaining=remaining,node=current,text=node.text,choices=choices}
		end
		function session.choose(expectedRevision: number, id: string): (boolean, string?, string)
			if current == nil then return false,nil,"closed" end
			if expectedRevision ~= revision then return false,nil,"stale" end
			if not idValid(id) then return false,nil,"invalid" end
			for _, choice in nodes[current].choices do
				if choice.id == id then
					remaining -= 1
					revision += 1
					current = if remaining > 0 then choice.next else nil
					return true,choice.action,"ok"
				end
			end
			return false,nil,"unknown-choice"
		end
		function session.close(): boolean
			if current == nil then return false end
			current = nil
			revision += 1
			return true
		end
		return session
	end
	return graph
end
return D
