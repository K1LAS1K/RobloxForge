-- Wishing Castle: local replacements for original regeneration mechanics.
-- Original RobloxForge MIT. No external linked source or old admin model reset.
local Players = game:GetService("Players")
local targets = {{"statues",320},{"Wall4",315},{"Wall3",310},{"Wall1",300},{"Wall2",305}}
local records = {}
for _, entry in ipairs(targets) do
    local object = workspace:FindFirstChild(entry[1])
    if object and object:IsA("Model") and object.Archivable then
        local copy = object:Clone()
        for _, d in ipairs(copy:GetDescendants()) do
            if d:IsA("LuaSourceContainer") then d:Destroy() end
        end
        table.insert(records,{name=entry[1],interval=entry[2],next=os.clock()+entry[2],backup=copy})
    else
        warn("Castle reset target missing: "..entry[1])
    end
end
-- Preserve existing reset intervals with a single bounded loop.
-- Replacing a map section is postponed while a character is in its bounding box.
local function occupied(model)
    local cf, size = model:GetBoundingBox()
    for _, player in ipairs(Players:GetPlayers()) do
        local char=player.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if root then
            local p=cf:PointToObjectSpace(root.Position)
            if math.abs(p.X)<=size.X/2+4 and math.abs(p.Y)<=size.Y/2+4 and math.abs(p.Z)<=size.Z/2+4 then return true end
        end
    end
    return false
end
while true do
    task.wait(2)
    local now=os.clock()
    for _, record in ipairs(records) do
        if now>=record.next then
            local old=workspace:FindFirstChild(record.name)
            if old and not old:IsA("Model") then
                record.next=now+record.interval
            elseif (old and occupied(old)) or occupied(record.backup) then
                record.next=now+5
            else
                local restored=record.backup:Clone()
                if old then old:Destroy() end
                restored.Parent=workspace
                record.next=now+record.interval
            end
        end
    end
end
