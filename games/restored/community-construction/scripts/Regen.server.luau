-- Community Construction: bounded regeneration, original behavior adapted by RobloxForge.
local original = workspace:FindFirstChild("Balls")
if not original or not original:IsA("Model") or not original.Archivable then
    warn("Community Construction: Balls model unavailable")
    return
end
local backup = original:Clone()
for _, descendant in backup:GetDescendants() do
    if descendant:IsA("LuaSourceContainer") then descendant:Destroy() end
end
while true do
    task.wait(math.random(400, 2000))
    workspace:SetAttribute("CommunityResetInProgress", true)
    local current = workspace:FindFirstChild("Balls")
    if current and current:IsA("Model") then current:Destroy() end
    task.wait(4)
    if not workspace:FindFirstChild("Balls") then
        local restored = backup:Clone()
        restored.Parent = workspace
        restored:MakeJoints()
    end
    workspace:SetAttribute("CommunityResetInProgress", false)
end
