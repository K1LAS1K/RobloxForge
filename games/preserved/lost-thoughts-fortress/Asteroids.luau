-- Original replacement for the source's uncapped decorative asteroid loop.
-- No remote assets, gameplay damage or interaction. Bounded lifetime and count.
local rng=Random.new()
local folder=Instance.new("Folder")
folder.Name="LocalAsteroids"
folder.Parent=workspace
local active={}
local last=os.clock()
local nextSpawn=last
while task.wait(0.1) do
	local now=os.clock()
	local dt=math.clamp(now-last,0,0.25)
	last=now
	if now>=nextSpawn and #active<16 then
		nextSpawn=now+2
		local p=Instance.new("Part")
		p.Name="Asteroid"
		local size=rng:NextNumber(8,36)
		p.Size=Vector3.new(size,size,size)
		p.Shape=Enum.PartType.Ball
		p.Material=Enum.Material.Slate
		p.Color=Color3.fromRGB(90,88,92)
		p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
		p.Position=Vector3.new(1500,400+rng:NextNumber(-20,20),rng:NextNumber(-900,900))
		p.Parent=folder
		table.insert(active,{part=p,born=now})
	end
	for i=#active,1,-1 do
		local a=active[i]
		a.part.Position-=Vector3.new(90*dt,0,0)
		if a.part.Position.X<-1500 or now-a.born>40 then
			a.part:Destroy();table.remove(active,i)
		end
	end
end
