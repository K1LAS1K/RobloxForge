--!strict
-- One finite server-owned team match. No rewards or external score inputs.
local S = {}
local function finite(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n == n and n >= lo and n <= hi
end
function S.new(teams: {string}, target: number, start: number, duration: number)
	assert(finite(target, 1, 1e6) and target % 1 == 0, "target")
	assert(finite(start, 0, 1e12) and finite(duration, 0.1, 86400) and start + duration <= 1e12, "time")
	assert(type(teams) == "table" and #teams >= 2 and #teams <= 16, "teams")
	local scores: {[string]: number} = {}
	for _, team in ipairs(teams) do
		assert(type(team) == "string" and #team >= 1 and #team <= 32 and scores[team] == nil, "team")
		scores[team] = 0
	end
	local last = start
	local deadline = start + duration
	local phase = "playing"
	local winner: string? = nil
	local ended: number? = nil
	local match = {}
	local function advance(now: number): boolean
		if not finite(now, 0, 1e12) or now < last then return false end
		last = now
		if phase == "playing" and now >= deadline then
			local highest = -1
			local tied = false
			for team, score in scores do
				if score > highest then
					highest, winner, tied = score, team, false
				elseif score == highest then
					tied = true
				end
			end
			if tied then winner = nil end
			phase, ended = "finished", deadline
		end
		return true
	end
	function match.add(team: string, points: number, now: number): boolean
		if not advance(now) or phase ~= "playing" or type(team) ~= "string" or scores[team] == nil
			or not finite(points, 1, 1000) or points % 1 ~= 0 then return false end
		scores[team] = math.min(target, scores[team] + points)
		if scores[team] == target then
			winner, phase, ended = team, "finished", now
		end
		return true
	end
	function match.snapshot(now: number)
		if not advance(now) then return nil end
		return {phase=phase, winner=winner, scores=table.clone(scores), elapsed=(ended or now)-start,
			remaining=if phase == "finished" then 0 else deadline-now}
	end
	return match
end
return S
