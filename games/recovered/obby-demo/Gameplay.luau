-- Original server-only adaptation of the Packt ObbyDemo group mechanics.
-- Source geometry and numeric Damage/Stage/Reward values are retained.
local Players=game:GetService("Players")
local states={}
local function setup(p)
	local s={stage=0,coins=0,claimed={},lastDamage=0,checkpoint=nil}
	states[p]=s
	local f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p
	for _,n in {"Stage","Coins"} do local v=Instance.new("IntValue");v.Name=n;v.Parent=f end
	p.CharacterAdded:Connect(function(c)
		local r=c:WaitForChild("HumanoidRootPart",10)
		if r and p.Character==c and s.checkpoint then c:PivotTo(s.checkpoint.CFrame+Vector3.new(0,4+s.checkpoint.Size.Y/2,0)) end
	end)
end
Players.PlayerAdded:Connect(setup)
for _,p in Players:GetPlayers() do setup(p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
local function numeric(part,name)
	local v=part:FindFirstChild(name)
	return if v and v:IsA("IntValue") then v.Value else nil
end
for _,groupName in {"KillParts","DamageParts","SpawnParts","RewardParts"} do
	local group=workspace:FindFirstChild(groupName)
	if group then
		for _,part in group:GetChildren() do
			if not part:IsA("BasePart") then continue end
			part.CanTouch=true
			part.Touched:Connect(function(hit)
				local char=hit:FindFirstAncestorOfClass("Model")
				local p=char and Players:GetPlayerFromCharacter(char)
				local h=char and char:FindFirstChildOfClass("Humanoid")
				local r=char and char:FindFirstChild("HumanoidRootPart")
				local s=p and states[p]
				if not s or not h or not r or h.Health<=0 or p.Character~=char then return end
				local localPos=part.CFrame:PointToObjectSpace(r.Position)
				local half=part.Size/2+Vector3.new(4,5,4)
				if math.abs(localPos.X)>half.X or math.abs(localPos.Y)>half.Y or math.abs(localPos.Z)>half.Z then return end
				if groupName=="KillParts" then h.Health=0
				elseif groupName=="DamageParts" then
					local damage=numeric(part,"Damage")
					if damage and os.clock()-s.lastDamage>=0.5 then s.lastDamage=os.clock();h:TakeDamage(math.clamp(damage,1,100)) end
				elseif groupName=="SpawnParts" then
					local stage=numeric(part,"Stage")
					if stage and stage==s.stage+1 then s.stage=stage;s.checkpoint=part;p.leaderstats.Stage.Value=stage end
				elseif groupName=="RewardParts" then
					local reward=numeric(part,"Reward")
					if reward and not s.claimed[part] then s.claimed[part]=true;s.coins+=reward;p.leaderstats.Coins.Value=s.coins end
				end
			end)
		end
	end
end
-- Badge, purchase and shop pads are deliberately inert; no external transactions.
