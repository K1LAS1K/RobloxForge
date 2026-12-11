--!strict
-- One private in-memory plot. The game must authorize ownership, seed cost,
-- distance and delivery of harvest output. No offline progress or persistence.
local C = {}
local function finite(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
type Crop = {duration: number, yield: number}
function C.new(definitions: {[string]: Crop})
	local rules: {[string]: Crop} = {}
	local n = 0
	for id, rule in definitions do
		n += 1
		assert(n <= 128 and type(id) == "string" and #id >= 1 and #id <= 64, "crop")
		assert(type(rule) == "table" and finite(rule.duration, 0.1, 86400), "duration")
		assert(finite(rule.yield, 1, 10000) and rule.yield % 1 == 0, "yield")
		rules[id] = {duration = rule.duration, yield = rule.yield}
	end
	local planted: string? = nil
	local readyAt = 0
	local last = -math.huge
	local plot = {}
	local function advance(now: number): boolean
		if not finite(now, 0, 1e12) or now < last then return false end
		last = now
		return true
	end
	function plot.plant(id: string, now: number): boolean
		if type(id) ~= "string" or not rules[id] or not advance(now) or planted ~= nil then return false end
		planted = id
		readyAt = now + rules[id].duration
		return true
	end
	function plot.snapshot(now: number)
		if not advance(now) then return nil end
		if planted == nil then return {phase = "empty", remaining = 0} end
		local left = math.max(0, readyAt - now)
		return {phase = if left == 0 then "ready" else "growing", crop = planted, remaining = left}
	end
	-- Trusted caller supplies a configured reduction, not a client time or amount.
	function plot.accelerate(seconds: number, now: number): boolean
		if not finite(seconds,0.1,86400) or not advance(now) or planted==nil or now>=readyAt then return false end
		readyAt=math.max(now,readyAt-seconds)
		return true
	end
	function plot.harvest(now: number): (string?, number?)
		if not advance(now) or planted == nil or now < readyAt then return nil, nil end
		local id = planted
		local amount = rules[id].yield
		planted = nil
		readyAt = 0
		return id, amount
	end
	return plot
end
return C
