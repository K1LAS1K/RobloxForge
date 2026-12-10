--!strict
-- Pure server-owned elimination round state. No networking, yields or rewards.
local Round = {}
export type State = {phase: string, generation: number, deadline: number, players: {[number]: boolean}, count: number, winner: number?}
local function finite(n: any): boolean
	return type(n) == "number" and n == n and math.abs(n) < math.huge
end
function Round.new(): State
	return {phase="idle", generation=0, deadline=0, players={}, count=0, winner=nil}
end
function Round.start(s: State, ids: {number}, now: number, seconds: number, minimum: number, spawnCount: number): boolean
	if s.phase ~= "idle" or not finite(now) or not finite(seconds) or seconds <= 0 or seconds > 86400
		or not finite(now + seconds) or not finite(minimum) or minimum < 2 or minimum % 1 ~= 0
		or not finite(spawnCount) or spawnCount % 1 ~= 0 or #ids < minimum or #ids > spawnCount or #ids > 1000 then
		return false
	end
	local players: {[number]: boolean} = {}
	for _, id in ipairs(ids) do
		if not finite(id) or id % 1 ~= 0 or players[id] then return false end
		players[id] = true
	end
	s.generation += 1
	s.players = players
	s.count = #ids
	s.deadline = now + seconds
	s.winner = nil
	s.phase = "playing"
	return true
end
function Round.eliminate(s: State, generation: number, id: number): boolean
	if s.phase ~= "playing" or generation ~= s.generation or not finite(id) or not s.players[id] then return false end
	s.players[id] = nil
	s.count -= 1
	return true
end
-- Returns true exactly once when the round ends. Timeout is a draw.
function Round.tick(s: State, now: number): boolean
	if s.phase ~= "playing" or not finite(now) then return false end
	if now < s.deadline and s.count > 1 then return false end
	if now < s.deadline and s.count == 1 then
		for id in pairs(s.players) do s.winner = id end
	end
	s.phase = "results"
	return true
end
function Round.reset(s: State): boolean
	if s.phase ~= "results" then return false end
	s.phase = "idle"
	s.players = {}
	s.count = 0
	s.winner = nil
	return true
end
return Round
