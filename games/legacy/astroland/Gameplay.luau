-- Original bounded meteor shower. No explosions, external models or unbounded spawn cycle.
local active={}
local lastSpawn=0
local lastSurvival=0
local last=os.clock()
while task.wait(0.05) do
	local now=os.clock(); local dt=math.clamp(now-last,0,0.15); last=now
	if now-lastSpawn>=0.35 and #active<32 then
		lastSpawn=now
		local size=rng:NextNumber(4,12)
		local x,z=rng:NextNumber(-78,78),rng:NextNumber(-78,78)
		local p=part("Meteor",Vector3.new(size,size,size),Vector3.new(x,65,z),Color3.fromRGB(255,104,36),Enum.PartType.Ball)
		p.Material=Enum.Material.Neon
		local mark=part("ImpactWarning",Vector3.new(size*1.8,0.1,size*1.8),Vector3.new(x,0.15,z),Color3.fromRGB(255,55,55))
		mark.Transparency=0.35
		table.insert(active,{part=p,mark=mark,speed=rng:NextNumber(22,40),born=now})
	end
	for i=#active,1,-1 do
		local d=active[i];local p=d.part
		p.Position-=Vector3.new(0,d.speed*dt,0)
		local landed=p.Position.Y<=p.Size.Y/2
		if landed then
			for _,pl in Players:GetPlayers() do
				local h,r=alive(pl)
				if h and (Vector3.new(r.Position.X,0,r.Position.Z)-Vector3.new(p.Position.X,0,p.Position.Z)).Magnitude<=p.Size.X*0.9 and r.Position.Y<15 then h:TakeDamage(40) end
			end
		end
		if landed or now-d.born>8 then p:Destroy(); d.mark:Destroy(); table.remove(active,i) end
	end
	lastSurvival=survivalTick(lastSurvival)
	for _,p in Players:GetPlayers() do hud(p,"Meteor shower! Avoid red impact zones | Survival: "..score(p,"Survival").Value.."s") end
end
