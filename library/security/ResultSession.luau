--!strict
-- Server-only. Never expose record or finish directly to a RemoteEvent.
local Session = {}
local MAX = 1000000000
type State = {score: number, attempts: number, correct: number, streak: number, bestStreak: number, closed: boolean}
export type Result = {score: number, attempts: number, correct: number, bestStreak: number}
local function valid(n: any): boolean
	return type(n) == "number" and n >= 0 and n <= MAX and n % 1 == 0
end
function Session.new(): State
	return {score=0, attempts=0, correct=0, streak=0, bestStreak=0, closed=false}
end
function Session.record(s: State, correct: boolean, points: number): boolean
	if s.closed or type(correct) ~= "boolean" or not valid(points) or (not correct and points ~= 0) then return false end
	if s.attempts >= MAX then return false end
	s.attempts += 1
	if correct then
		s.correct += 1
		s.streak += 1
		s.bestStreak = math.max(s.bestStreak, s.streak)
		s.score = math.min(MAX, s.score + points)
	else
		s.streak = 0
	end
	return true
end
function Session.finish(s: State): Result?
	if s.closed then return nil end
	s.closed = true
	return {score=s.score, attempts=s.attempts, correct=s.correct, bestStreak=s.bestStreak}
end
return Session
