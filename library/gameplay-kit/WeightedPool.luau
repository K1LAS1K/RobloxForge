--!strict
-- Original RobloxForge MIT. Pure weighted choice; inject the random source.
local Pool = {}
export type Entry = {id: string, weight: number}
export type Pool = {entries: {Entry}, total: number}
local function finite(n: number): boolean
    return n == n and n > -math.huge and n < math.huge
end
function Pool.new(entries: {Entry}): Pool
    assert(#entries > 0 and #entries <= 10000, "invalid pool size")
    local copy: {Entry} = {}
    local seen: {[string]: boolean} = {}
    local total = 0
    for _, item in ipairs(entries) do
        assert(type(item.id) == "string" and #item.id > 0 and not seen[item.id], "duplicate or invalid id")
        assert(type(item.weight) == "number" and finite(item.weight) and item.weight > 0, "invalid weight")
        seen[item.id] = true
        total += item.weight
        assert(finite(total), "weight overflow")
        table.insert(copy, table.freeze({id = item.id, weight = item.weight}))
    end
    return table.freeze({entries = table.freeze(copy), total = total})
end
function Pool.pick(pool: Pool, unit: number): string
    assert(type(unit) == "number" and finite(unit) and unit >= 0 and unit < 1, "expected random value in [0,1)")
    local point = unit * pool.total
    local cumulative = 0
    for _, item in ipairs(pool.entries) do
        cumulative += item.weight
        if point < cumulative then return item.id end
    end
    return pool.entries[#pool.entries].id
end
return Pool
