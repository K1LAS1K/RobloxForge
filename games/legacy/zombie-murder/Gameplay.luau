-- Original bounded chasing enemy game. Simplified non-humanoid enemies ignore walls.
local enemies={}
local lastSpawn=0
local lastSurvival=0
local last=os.clock()
local nextHit={}
Players.PlayerRemoving:Connect(function(p) nextHit[p]=nil end)
local function nearest(pos)
	local closest=nil; local distance=math.huge
	for _,p in Players:GetPlayers() do
		local h,r=alive(p)
		if h and math.abs(r.Position.Y-pos.Y)<8 then
			local d=(Vector3.new(r.Position.X,pos.Y,r.Position.Z)-pos).Magnitude
			if d<distance then closest=r; distance=d end
		end
	end
	return closest,distance
end
while task.wait(0.10) do
	local now=os.clock();local dt=math.clamp(now-last,0,0.25);last=now
	if now-lastSpawn>=2 and #enemies<18 then
		lastSpawn=now
		local a=rng:NextNumber(0,2*math.pi)
		local p=part("Enemy",Vector3.new(4,4,4),Vector3.new(math.cos(a)*120,2,math.sin(a)*120),Color3.fromRGB(82,175,70),Enum.PartType.Ball)
		local record={part=p,born=now,dead=false}
		local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Defeat";prompt.ObjectText="Enemy";prompt.HoldDuration=0.25
		prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=false;prompt.Parent=p
		prompt.Triggered:Connect(function(pl)
			local h,r=alive(pl)
			if record.dead or not h or (r.Position-p.Position).Magnitude>8 or (nextHit[pl] or 0)>os.clock() then return end
			nextHit[pl]=os.clock()+0.6;record.dead=true
			local v=score(pl,"Defeated");v.Value+=1
		end)
		table.insert(enemies,record)
	end
	for i=#enemies,1,-1 do
		local e=enemies[i];local p=e.part
		if not e.dead then
			local r,d=nearest(p.Position)
			if r and d>0.1 then
				local delta=Vector3.new(r.Position.X,p.Position.Y,r.Position.Z)-p.Position
				p.Position+=delta.Unit*math.min(d,8*dt)
			end
			for _,pl in Players:GetPlayers() do
				local h,root=alive(pl)
				if h and (root.Position-p.Position).Magnitude<4 and (nextHit[pl] or 0)<=now then
					nextHit[pl]=now+1.2;h:TakeDamage(12)
				end
			end
		end
		if e.dead or now-e.born>90 then p:Destroy();table.remove(enemies,i) end
	end
	lastSurvival=survivalTick(lastSurvival)
	for _,p in Players:GetPlayers() do hud(p,"Survive! Use the nearby enemy prompt to defeat it | Defeated: "..score(p,"Defeated").Value) end
end
