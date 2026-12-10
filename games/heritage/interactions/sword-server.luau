-- Local practice combat on the existing map; no legacy linked tools.
local Players=game:GetService("Players")
local states={}
local function score(p)
	local f=p:FindFirstChild("leaderstats")
	if not f then f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p end
	local v=f:FindFirstChild("Eliminations")
	if not v then v=Instance.new("IntValue");v.Name="Eliminations";v.Parent=f end
	return v
end
local function setup(p)
	if states[p] then return end
	local state={nextHit=0};states[p]=state;score(p)
	local function character(c)
		local bag=p:WaitForChild("Backpack",10)
		if not bag or states[p]~=state or p.Character~=c then return end
		if state.tool then state.tool:Destroy() end
		local tool=Instance.new("Tool");tool.Name="Practice Sword";tool.RequiresHandle=false;tool.CanBeDropped=false
		state.tool=tool;tool.Parent=bag
		tool.Activated:Connect(function()
			if states[p]~=state or state.tool~=tool or p.Character~=c or tool.Parent~=c or os.clock()<state.nextHit then return end
			local h=c:FindFirstChildOfClass("Humanoid");local root=c:FindFirstChild("HumanoidRootPart")
			if not h or h.Health<=0 or not root or not root:IsA("BasePart") then return end
			state.nextHit=os.clock()+0.65
			local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c}
			local result=workspace:Raycast(root.Position,root.CFrame.LookVector*8,params)
			local target=result and result.Instance:FindFirstAncestorOfClass("Model")
			local other=target and Players:GetPlayerFromCharacter(target)
			local victim=target and target:FindFirstChildOfClass("Humanoid")
			if not other or other==p or other.Character~=target or not victim or victim.Health<=0 then return end
			victim:TakeDamage(20)
			if victim.Health<=0 then local v=score(p);v.Value=math.min(1000000,v.Value+1) end
		end)
	end
	p.CharacterAdded:Connect(character)
	if p.Character then task.spawn(character,p.Character) end
end
Players.PlayerAdded:Connect(setup)
for _,p in Players:GetPlayers() do setup(p) end
Players.PlayerRemoving:Connect(function(p) local s=states[p];if s and s.tool then s.tool:Destroy() end;states[p]=nil end)
