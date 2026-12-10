--!strict
-- Original RobloxForge MIT. Server-owned sequential checkpoint state.
local State = {}
export type Progress = {last: number, maximum: number, completed: boolean}
local function valid(n: number): boolean
    return type(n) == "number" and n == n and n >= 0 and n <= 100000 and n % 1 == 0
end
function State.new(maximum: number, last: number?): Progress
    local start = last or 0
    assert(valid(maximum) and maximum > 0 and valid(start) and start <= maximum, "invalid progress")
    return {last = start, maximum = maximum, completed = start == maximum}
end
function State.advance(progress: Progress, checkpoint: number): (boolean, boolean)
    if not valid(checkpoint) or progress.completed or checkpoint ~= progress.last + 1 or checkpoint > progress.maximum then
        return false, false
    end
    progress.last = checkpoint
    progress.completed = checkpoint == progress.maximum
    return true, progress.completed
end
function State.reset(progress: Progress)
    progress.last = 0
    progress.completed = false
end
return State
