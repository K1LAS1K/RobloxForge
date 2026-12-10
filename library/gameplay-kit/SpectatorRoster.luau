--!strict
-- Original RobloxForge MIT. Pure cyclic roster selection; camera wiring stays client-side.
local Roster = {}
function Roster.normalize(ids: {number}, selfId: number?): {number}
    local result: {number} = {}
    local seen: {[number]: boolean} = {}
    for _, id in ipairs(ids) do
        if type(id) == "number" and id == id and id > -math.huge and id < math.huge and id % 1 == 0 and id ~= selfId and not seen[id] then
            seen[id] = true
            table.insert(result, id)
            if #result >= 1000 then break end
        end
    end
    return result
end
function Roster.step(ids: {number}, current: number?, direction: number): number?
    if #ids == 0 then return nil end
    assert(direction == 1 or direction == -1, "direction must be +/-1")
    local index = if current == nil then nil else table.find(ids, current)
    if index == nil then return if direction == 1 then ids[1] else ids[#ids] end
    return ids[((index - 1 + direction) % #ids) + 1]
end
return Roster
