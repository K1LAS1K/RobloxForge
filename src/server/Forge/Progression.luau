--!strict
local Progression = {}
local MAX_XP = 1e9
local XP_PER_LEVEL = 100

local function valid(value: any): boolean
	return type(value) == "number" and value >= 0 and value <= MAX_XP and value % 1 == 0
end

function Progression.levelForXP(xp: number): number
	assert(valid(xp), "invalid XP")
	return math.floor(xp / XP_PER_LEVEL) + 1
end

function Progression.grant(xp: number, amount: number): (number, number)
	assert(valid(xp) and valid(amount), "invalid XP grant")
	local nextXP = math.min(MAX_XP, xp + amount)
	return nextXP, Progression.levelForXP(nextXP)
end

return Progression
