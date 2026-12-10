-- Original bounded debris-dodging game; deterministic server hit checks.
local active={}
local lastSpawn=0
local lastSurvival=0
local last=os.clock()
while task.wait(0.05) do
	local now=os.clock(); local dt=math.clamp(now-last,0,0.15); last=now
	if now-lastSpawn>=0.65 and #active<24 then
		lastSpawn=now
		local x=rng:NextNumber(-33,33)
		local size=rng:NextNumber(4,10)
		local p=part("FallingDebris",Vector3.new(size,size,size),Vector3.new(x,45+size,120),Color3.fromRGB(192,100,62))
		table.insert(active,{part=p,speed=rng:NextNumber(28,50),born=now})
	end
	for i=#active,1,-1 do
		local d=active[i]; local p=d.part
		local z=p.Position.Z-d.speed*dt
		local y=math.max(1,z/4)+p.Size.Y/2
		p.Position=Vector3.new(p.Position.X,y,z)
		local remove=z < -20 or now-d.born>10
		for _,pl in Players:GetPlayers() do
			local h,r=alive(pl)
			if not remove and h and (r.Position-p.Position).Magnitude<=p.Size.X*0.6+2 then h:TakeDamage(35); remove=true end
		end
		if remove then p:Destroy(); table.remove(active,i) end
	end
	lastSurvival=survivalTick(lastSurvival)
	for _,p in Players:GetPlayers() do
		local _,r=alive(p)
		if r then
			local v=score(p,"BestProgress"); v.Value=math.max(v.Value,math.clamp(math.floor(r.Position.Z),0,120))
		end
		hud(p,"Climb the slope and dodge falling debris | Best progress: "..score(p,"BestProgress").Value.."/120")
	end
end
