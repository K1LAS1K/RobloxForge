-- Original local cooperative tower defense. WavePlan embedded by builder.
local Players=game:GetService("Players")
local route={Vector3.new(-34,2,-17),Vector3.new(-12,2,-17),Vector3.new(-12,2,14),Vector3.new(34,2,14)}
local enemies={}
local slots={}
local accounts={}
local nextAction={}
local wave=0
local core=20
local phase="intermission"
local deadline=os.clock()+15
local schedule={}
local cursor=1
local spawnedAt=0
local runtime=Instance.new("Folder");runtime.Name="DefenseRuntime";runtime.Parent=workspace
local function part(name,size,pos,color)
	local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Anchored=true;p.CanTouch=false;p.CanCollide=false;p.CanQuery=false;p.Parent=runtime;return p
end
local function cash(p,amount)
	accounts[p]=math.clamp((accounts[p] or 0)+amount,0,10000)
end
local function setup(p)
	accounts[p]=60
end
Players.PlayerAdded:Connect(setup);for _,p in Players:GetPlayers() do setup(p) end
local function removeTower(s)
	if s.model then s.model:Destroy() end
	s.model=nil;s.owner=nil;s.level=0;s.nextShot=0
end
Players.PlayerRemoving:Connect(function(p)
	accounts[p]=nil;nextAction[p]=nil
	for _,s in slots do if s.owner==p then removeTower(s) end end
end)
local function hud(p)
	local pg=p:FindFirstChildOfClass("PlayerGui");if not pg then return end
	local g=pg:FindFirstChild("DefenseHUD")
	if not g then
		g=Instance.new("ScreenGui");g.Name="DefenseHUD";g.ResetOnSpawn=false
		local l=Instance.new("TextLabel");l.Name="Status";l.Size=UDim2.new(0.9,0,0,72);l.Position=UDim2.new(0.05,0,0,8);l.BackgroundColor3=Color3.fromRGB(22,32,49);l.TextColor3=Color3.new(1,1,1);l.TextScaled=true;l.TextWrapped=true;l.Parent=g;g.Parent=pg
	end
	g.Status.Text=string.format("Wave %d/10 | Core %d | Coins %d | %s\nBuild: 30 coins. Upgrade: 25 × current level. Defend together!",wave,core,accounts[p] or 0,phase)
end
for _,pad in workspace:WaitForChild("TowerPads"):GetChildren() do
	if not pad:IsA("BasePart") then continue end
	local s={pad=pad,owner=nil,model=nil,level=0,nextShot=0};table.insert(slots,s)
	local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Build / upgrade tower";prompt.MaxActivationDistance=10;prompt.HoldDuration=0.2;prompt.Parent=pad
	prompt.Triggered:Connect(function(p)
		local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid");local now=os.clock()
		if not accounts[p] or not r or not h or h.Health<=0 or (r.Position-pad.Position).Magnitude>12 or (nextAction[p] or 0)>now or phase=="won" or phase=="lost" then return end
		nextAction[p]=now+0.5
		if not s.owner and accounts[p]>=30 then
			cash(p,-30);s.owner=p;s.level=1
			s.model=part("Tower",Vector3.new(3,6,3),pad.Position+Vector3.new(0,3,0),Color3.fromRGB(67,169,219))
		elseif s.owner==p and s.level<3 and accounts[p]>=25*s.level then
			cash(p,-25*s.level);s.level+=1
			s.model.Color=Color3.fromRGB(80+40*s.level,180,100)
			s.model.Size=Vector3.new(3,5+s.level,3)
		end
	end)
end
local function spawn(e)
	local p=part(e.kind,Vector3.new(3,3,3),route[1],if e.kind=="boss" then Color3.fromRGB(155,68,210) elseif e.kind=="fast" then Color3.fromRGB(230,162,46) else Color3.fromRGB(220,70,78))
	if e.kind=="boss" then p.Size=Vector3.new(5,5,5) end
	table.insert(enemies,{part=p,hp=e.health,segment=1,speed=if e.kind=="fast" then 13 elseif e.kind=="boss" then 5 else 8,kind=e.kind})
end
local function reset(now)
	for _,e in enemies do e.part:Destroy() end;table.clear(enemies)
	for _,s in slots do removeTower(s) end
	for p in accounts do accounts[p]=60 end
	core=20;wave=0;phase="intermission";deadline=now+15
end
local function beginWave(now)
	wave+=1;schedule=W.plan(wave);cursor=1;spawnedAt=now;phase="playing"
end
local last=os.clock()
while task.wait(0.1) do
	local now=os.clock();local dt=math.clamp(now-last,0,0.25);last=now
	if phase=="intermission" and now>=deadline and #Players:GetPlayers()>0 then beginWave(now)
	elseif phase=="playing" then
		while cursor<=#schedule and #enemies<30 and now-spawnedAt>=schedule[cursor].at do spawn(schedule[cursor]);cursor+=1 end
		for i=#enemies,1,-1 do
			local e=enemies[i];local target=route[e.segment+1];local delta=target-e.part.Position
			if delta.Magnitude<=e.speed*dt then
				e.part.Position=target;e.segment+=1
				if e.segment==#route then core=math.max(0,core-(if e.kind=="boss" then 4 else 1));e.part:Destroy();table.remove(enemies,i) end
			else e.part.Position+=delta.Unit*e.speed*dt end
		end
		for _,s in slots do
			if s.owner and s.model and now>=s.nextShot then
				local best=nil;local distance=19+s.level*3
				for i,e in enemies do
					local d=(e.part.Position-s.model.Position).Magnitude
					if d<=distance then best=i;distance=d end
				end
				if best then
					s.nextShot=now+0.65
					local e=enemies[best];e.hp-=12*s.level
					if e.hp<=0 then cash(s.owner,if e.kind=="boss" then 20 else 5);e.part:Destroy();table.remove(enemies,best) end
				end
			end
		end
		if core<=0 then phase="lost";deadline=now+10
		elseif cursor>#schedule and #enemies==0 then
			for p in accounts do cash(p,15) end
			if wave>=10 then phase="won";deadline=now+10 else phase="intermission";deadline=now+8 end
		end
	elseif (phase=="won" or phase=="lost") and now>=deadline then reset(now) end
	for p in accounts do hud(p) end
end
