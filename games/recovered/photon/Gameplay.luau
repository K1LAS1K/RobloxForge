-- Original bounded laser survival variant; no remote assets or client authority.
local Players=game:GetService("Players")
local rng=Random.new()
local hazards={}
local lastSpawn=0
local lastScore=0
local function score(p)
	local f=p:FindFirstChild("leaderstats")
	if not f then f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p end
	local v=f:FindFirstChild("Survival")
	if not v then v=Instance.new("IntValue");v.Name="Survival";v.Parent=f end
	return v
end
while task.wait(0.1) do
	local now=os.clock()
	if now-lastSpawn>=1.8 and #hazards<8 then
		lastSpawn=now
		local axis=rng:NextInteger(1,2)
		local coord=rng:NextNumber(-40,40)
		local p=Instance.new("Part")
		p.Name="LaserWarning";p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
		p.Size=if axis==1 then Vector3.new(2,5,90) else Vector3.new(90,5,2)
		p.Position=if axis==1 then Vector3.new(coord,2.5,0) else Vector3.new(0,2.5,coord)
		p.Color=Color3.fromRGB(255,180,50);p.Material=Enum.Material.Neon;p.Transparency=0.7;p.Parent=workspace
		table.insert(hazards,{part=p,born=now,hit={}})
	end
	for i=#hazards,1,-1 do
		local d=hazards[i]
		local age=now-d.born
		if age>=2.3 then d.part:Destroy();table.remove(hazards,i)
		elseif age>=1.5 then
			d.part.Name="Laser";d.part.Color=Color3.fromRGB(255,30,60);d.part.Transparency=0.2
			for _,pl in Players:GetPlayers() do
				local c=pl.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
				if h and r and not d.hit[pl] then
					local v=d.part.CFrame:PointToObjectSpace(r.Position);local half=d.part.Size/2+Vector3.new(1,2,1)
					if math.abs(v.X)<=half.X and math.abs(v.Y)<=half.Y and math.abs(v.Z)<=half.Z then d.hit[pl]=true;h:TakeDamage(25) end
				end
			end
		end
	end
	if now-lastScore>=1 then
		lastScore=now
		for _,pl in Players:GetPlayers() do
			local c=pl.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
			if h and h.Health>0 then score(pl).Value+=1 end
		end
	end
end
