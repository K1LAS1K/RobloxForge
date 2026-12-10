--!strict
local RateLimiter = {}
RateLimiter.__index = RateLimiter

type Bucket = {tokens: number, at: number}
type State = {rate: number, burst: number, clock: () -> number, users: {[number]: {[string]: Bucket}}}
export type RateLimiter = typeof(setmetatable({} :: State, RateLimiter))

function RateLimiter.new(rate: number, burst: number, clock: (() -> number)?): RateLimiter
	assert(rate > 0 and rate < math.huge and burst >= 1 and burst < math.huge, "invalid limits")
	return setmetatable({rate = rate, burst = burst, clock = clock or os.clock, users = {}}, RateLimiter)
end

-- action must be a fixed server-defined identifier, never raw client input.
function RateLimiter.allow(self: RateLimiter, userId: number, action: string): boolean
	local now = self.clock()
	local actions = self.users[userId]
	if not actions then
		actions = {}
		self.users[userId] = actions
	end
	local bucket = actions[action]
	if not bucket then
		bucket = {tokens = self.burst, at = now}
		actions[action] = bucket
	end
	local elapsed = math.max(0, now - bucket.at)
	bucket.at = math.max(bucket.at, now)
	bucket.tokens = math.min(self.burst, bucket.tokens + elapsed * self.rate)
	if bucket.tokens < 1 then return false end
	bucket.tokens -= 1
	return true
end

function RateLimiter.clear(self: RateLimiter, userId: number)
	self.users[userId] = nil
end

return RateLimiter
