-- Original RobloxForge MIT: local-only cosmetic feedback.
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local rotations={}
for _,part in workspace.RewardParts:GetChildren() do
    local v=part:FindFirstChild("Rotate")
    if part:IsA("BasePart") and not part.CanCollide and v and v:IsA("Vector3Value") then
        table.insert(rotations,{part=part,rot=v.Value})
    end
end
local epochs={}
RS:WaitForChild("Effect").OnClientEvent:Connect(function(part)
    if typeof(part)~="Instance" or not part:IsA("BasePart") or not part:IsDescendantOf(workspace) then return end
    if part.Parent==workspace.RewardParts then part.LocalTransparencyModifier=1
    elseif part.Parent==workspace.SpawnParts then
        local original=epochs[part] and epochs[part].original or part.Material
        local token={original=original};epochs[part]=token;part.Material=Enum.Material.Neon
        task.delay(.5,function()
            if part.Parent and epochs[part]==token then part.Material=original;epochs[part]=nil end
        end)
    end
end)
RunService.RenderStepped:Connect(function(dt)
    for _,r in rotations do
        if r.part.Parent then
            local v=r.rot*math.min(dt,.1)*math.pi/180
            r.part.CFrame=r.part.CFrame*CFrame.Angles(v.X,v.Y,v.Z)
        end
    end
end)
