--!nonstrict
-- Single-use server-owned delayed action. All time values use the same monotonic clock.
local M = {}
local function finite(v)
 return type(v) == "number" and v == v and math.abs(v) <= 1e12
end
function M.new()
 return {active = nil}
end
function M.begin(state, now, windup, grace)
 if not finite(now) or not finite(windup) or not finite(grace) or windup < 0 or windup > 60 or grace < 0 or grace > 5 then
  return nil, "invalid"
 end
 local ticket = table.freeze({due = now + windup, deadline = now + windup + grace})
 state.active = ticket
 return ticket
end
function M.cancel(state)
 state.active = nil
end
function M.consume(state, ticket, now)
 if ticket == nil or state.active ~= ticket then return "stale" end
 if not finite(now) then return "invalid" end
 if now < ticket.due then return "wait" end
 state.active = nil
 if now > ticket.deadline then return "expired" end
 return "resolve"
end
return M
