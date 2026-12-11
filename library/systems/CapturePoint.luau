--!strict
-- Pure server-owned control point. Caller verifies actual team occupancy.
-- Captures and score require uninterrupted, exclusive presence.
local C = {}
local function finite(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
function C.new(teams: {string}, captureSeconds: number, scoreSeconds: number)
	assert(type(teams) == "table" and #teams >= 2 and #teams <= 16, "teams")
	assert(finite(captureSeconds, 0.1, 60) and finite(scoreSeconds, 0.1, 60), "duration")
	local allowed: {[string]: boolean} = {}
	local names: {string} = {}
	for _, team in ipairs(teams) do
		assert(type(team) == "string" and #team >= 1 and #team <= 32 and not allowed[team], "team")
		allowed[team] = true
		table.insert(names, team)
	end
	local owner: string? = nil
	local challenger: string? = nil
	local progress, carry = 0, 0
	local phase = "empty"
	local point = {}
	function point.snapshot()
		return {owner=owner, challenger=challenger, progress=progress, phase=phase}
	end
	function point.step(occupancy: {[string]: number}, dt: number): (string?, number, string)
		if type(occupancy) ~= "table" or getmetatable(occupancy) ~= nil
			or not finite(dt, 0, 1) then return nil, 0, "invalid" end
		local fields = 0
		for team, count in occupancy do
			fields += 1
			if fields > #names or type(team) ~= "string" or not allowed[team]
				or not finite(count, 0, 1000) or count % 1 ~= 0 then return nil, 0, "invalid" end
		end
		local present: string? = nil
		local contested = false
		for _, team in names do
			if (occupancy[team] or 0) > 0 then
				if present ~= nil then contested = true end
				present = team
			end
		end
		if contested or present == nil then
			challenger, progress, carry = nil, 0, 0
			phase = if contested then "contested" else "empty"
			return nil, 0, phase
		end
		if present == owner then
			challenger, progress = nil, 0
			phase = "held"
			carry += dt
			local points = math.floor(carry / scoreSeconds)
			carry -= points * scoreSeconds
			return owner, points, phase
		end
		carry = 0
		if challenger ~= present then challenger, progress = present, 0 end
		progress = math.min(captureSeconds, progress + dt)
		phase = "capturing"
		if progress >= captureSeconds then
			owner, challenger, progress = present, nil, 0
			phase = "held"
			-- No score on the capture step.
		end
		return nil, 0, phase
	end
	return point
end
return C
