-- One bounded local score and active-ball container for original pinball layout.
local Debris=game:GetService("Debris")
local balls=Instance.new("Folder");balls.Name="ForgePinballs";balls.Parent=workspace
local total=Instance.new("IntValue");total.Name="ForgePinballScore";total.Parent=workspace
local Players=game:GetService("Players")
local function sync(p)
	local f=p:FindFirstChild("leaderstats")
	if not f then f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p end
	local v=f:FindFirstChild("TableScore")
	if not v then v=Instance.new("IntValue");v.Name="TableScore";v.Parent=f end
	v.Value=total.Value
end
Players.PlayerAdded:Connect(sync)
total:GetPropertyChangedSignal("Value"):Connect(function() for _,p in Players:GetPlayers() do sync(p) end end)
for _,p in Players:GetPlayers() do sync(p) end
-- Remove balls leaving the physical board, even if they missed the source drain.
while balls:IsDescendantOf(workspace) do
	task.wait(2)
	for _,ball in balls:GetChildren() do
		if ball:IsA("BasePart") and (ball.Position.Y < -300 or ball.Position.Magnitude>100000) then ball:Destroy() end
	end
end
