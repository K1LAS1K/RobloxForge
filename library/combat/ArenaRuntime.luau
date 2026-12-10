-- Original, standalone server script body. Prepend a local CONFIG declaration.
-- Not a ModuleScript; no client-supplied hit, damage, position, or reward arguments.
local Players=game:GetService("Players")
local rng=Random.new(812)
local center=Vector3.new(0,5000,0)
local mode=CONFIG.mode
local folder=Instance.new("Folder");folder.Name="ForgeCombatArena"
local function block(name,size,pos,color,collide)
	local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos
	p.Color=color;p.CanCollide=collide;p.CanTouch=false;p.Parent=folder;return p
end
block("ArenaFloor",Vector3.new(140,2,140),center-Vector3.new(0,1,0),Color3.fromRGB(72,80,94),true)
block("LobbyFloor",Vector3.new(30,2,30),center+Vector3.new(0,-1,100),Color3.fromRGB(65,115,145),true)
for _,x in ipairs({-70,70}) do block("Boundary",Vector3.new(2,10,142),center+Vector3.new(x,5,0),Color3.fromRGB(91,102,125),true) end
for _,z in ipairs({-70,70}) do block("Boundary",Vector3.new(142,10,2),center+Vector3.new(0,5,z),Color3.fromRGB(91,102,125),true) end
for _,x in ipairs({-24,24}) do
	for _,z in ipairs({-24,24}) do
		block("Cover",Vector3.new(8,6,14),center+Vector3.new(x,3,z),Color3.fromRGB(120,124,140),true)
	end
end
local spawn=Instance.new("SpawnLocation");spawn.Name="ArenaLobbySpawn";spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=0
spawn.Size=Vector3.new(8,1,8);spawn.Position=center+Vector3.new(0,0.5,100);spawn.Parent=folder
folder.Parent=workspace
local states={}
local targets={}
local round={}
local phase="waiting"
local deadline=0
local nextBot=0
local nextZone=0
local roundStart=0
local radius=65
local zone=nil
local function alive(p)
	local c=p.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if h and r and r:IsA("BasePart") and h.Health>0 then return c,h,r end
	return nil,nil,nil
end
local function leader(p,key)
	local f=p:FindFirstChild("leaderstats")
	if not f then f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p end
	local v=f:FindFirstChild(key)
	if not v then v=Instance.new("IntValue");v.Name=key;v.Parent=f end
	return v
end
local function hud(p,text)
	local pg=p:FindFirstChildOfClass("PlayerGui");if not pg then return end
	local g=pg:FindFirstChild("ForgeArenaHUD")
	if not g then
		g=Instance.new("ScreenGui");g.Name="ForgeArenaHUD";g.ResetOnSpawn=false
		local l=Instance.new("TextLabel");l.Name="Status";l.Size=UDim2.new(0.9,0,0,54);l.Position=UDim2.new(0.05,0,0,8)
		l.BackgroundColor3=Color3.fromRGB(22,29,43);l.TextColor3=Color3.new(1,1,1);l.TextScaled=true;l.TextWrapped=true;l.Parent=g;g.Parent=pg
	end
	g.Status.Text=text
end
local function inArena(r)
	local d=r.Position-center
	return math.abs(d.Y)<25 and math.abs(d.X)<70 and math.abs(d.Z)<70
end
local function participating(p,c)
	return mode~="royale" or (phase=="playing" and round[p]==c)
end
local function award(p,key,amount)
	local v=leader(p,key);v.Value=math.min(100000000,v.Value+amount)
end
local function equip(p,c)
	local s=states[p];if not s then return end
	if s.tool then s.tool:Destroy() end
	local tool=Instance.new("Tool");tool.Name=CONFIG.toolName;tool.RequiresHandle=false;tool.CanBeDropped=false
	s.tool=tool
	tool.Activated:Connect(function()
		local char,h,r=alive(p)
		local now=os.clock()
		if not states[p] or states[p]~=s or s.tool~=tool or char~=c or tool.Parent~=c or not h or not inArena(r) or not participating(p,c) or now<s.nextAttack then return end
		s.nextAttack=now+CONFIG.cooldown
		-- The facing direction, origin, damage, range and actual hit are all server-derived.
		local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c};params.IgnoreWater=true
		local result=workspace:Raycast(r.Position+Vector3.new(0,0.5,0),r.CFrame.LookVector*CONFIG.range,params)
		if not result then return end
		local target=targets[result.Instance]
		if target and target.hp>0 and mode~="royale" then
			target.hp-=CONFIG.damage
			if target.hp<=0 then
				targets[result.Instance]=nil;result.Instance:Destroy();award(p,"Eliminations",1)
			else result.Instance.Color=Color3.fromRGB(255,140,80) end
			return
		end
		if mode=="hunt" then return end
		local victim=result.Instance:FindFirstAncestorOfClass("Model")
		local other=victim and Players:GetPlayerFromCharacter(victim)
		local vc,vh,vr
		if other then vc,vh,vr=alive(other) end
		if other and other~=p and vc==victim and vh and inArena(vr) and participating(other,vc) then
			local before=vh.Health;vh:TakeDamage(CONFIG.damage)
			if before>0 and vh.Health<=0 then award(p,"Eliminations",1) end
		end
	end)
	local bag=p:FindFirstChildOfClass("Backpack") or p:WaitForChild("Backpack",5)
	if bag and states[p]==s and p.Character==c then tool.Parent=bag else tool:Destroy() end
end
local function setup(p)
	if states[p] then return end
	states[p]={nextAttack=0,tool=nil}
	p.RespawnLocation=spawn
	leader(p,"Eliminations");leader(p,"Wins")
	local function character(c)
		local r=c:WaitForChild("HumanoidRootPart",10)
		if not r or p.Character~=c or not states[p] then return end
		if mode=="royale" then c:PivotTo(CFrame.new(spawn.Position+Vector3.new(0,4,0)))
		else c:PivotTo(CFrame.new(center+Vector3.new(rng:NextNumber(-50,50),4,rng:NextNumber(-50,50)))) end
		equip(p,c)
	end
	p.CharacterAdded:Connect(character)
	if p.Character then task.spawn(character,p.Character) end
end
Players.PlayerAdded:Connect(setup);for _,p in Players:GetPlayers() do setup(p) end
Players.PlayerRemoving:Connect(function(p)
	local s=states[p];if s and s.tool then s.tool:Destroy() end
	states[p]=nil;round[p]=nil
end)
local function botCount() local n=0;for _ in targets do n+=1 end;return n end
local function addBot()
	local x,z=rng:NextNumber(-52,52),rng:NextNumber(-52,52)
	local p=block("TrainingEnemy",Vector3.new(4,5,4),center+Vector3.new(x,2.5,z),Color3.fromRGB(218,76,90),false)
	p.CanQuery=true;targets[p]={hp=CONFIG.botHealth,born=os.clock(),nextHit=0}
end
local function finish(winner)
	if winner then award(winner,"Wins",1) end
	for p,c in round do
		if p.Character==c and c.Parent then c:PivotTo(CFrame.new(spawn.Position+Vector3.new(0,4,0))) end
	end
	table.clear(round);phase="results";deadline=os.clock()+5
	if zone then zone:Destroy();zone=nil end
end
local function startRound(now)
	local list={}
	for _,p in Players:GetPlayers() do local c=alive(p);if c and #list<16 then table.insert(list,p) end end
	if #list<2 then phase="waiting";return end
	table.clear(round);phase="playing";roundStart=now;deadline=now+CONFIG.roundSeconds;radius=65;nextZone=now+1
	for i,p in ipairs(list) do
		local c,h=alive(p)
		if c and h then
			round[p]=c
			h.Health=h.MaxHealth
			local angle=(i-1)*2*math.pi/#list
			c:PivotTo(CFrame.new(center+Vector3.new(math.cos(angle)*45,4,math.sin(angle)*45),center+Vector3.new(0,4,0)))
		end
	end
	zone=block("Zone",Vector3.new(0.2,130,130),center+Vector3.new(0,0.2,0),Color3.fromRGB(90,160,230),false)
	zone.Shape=Enum.PartType.Cylinder;zone.CFrame=CFrame.new(center+Vector3.new(0,0.2,0))*CFrame.Angles(0,0,math.pi/2);zone.Transparency=0.85;zone.CanQuery=false
end
local last=os.clock()
while task.wait(0.15) do
	local now=os.clock();local dt=math.clamp(now-last,0,0.3);last=now
	if mode=="royale" then
		if phase=="waiting" and #Players:GetPlayers()>=2 then phase="intermission";deadline=now+5
		elseif phase=="intermission" and now>=deadline then startRound(now)
		elseif phase=="results" and now>=deadline then phase="waiting"
		elseif phase=="playing" then
			radius=math.max(12,65-(now-roundStart)/CONFIG.roundSeconds*53)
			if zone then zone.Size=Vector3.new(0.2,radius*2,radius*2) end
			local zoneTick=now>=nextZone
			if zoneTick then nextZone=now+1 end
			local remaining=0;local lastPlayer=nil
			for p,c in round do
				local cur,h,r=alive(p)
				if cur~=c or not h or not inArena(r) then round[p]=nil
				else
					local d=r.Position-center
					if zoneTick and Vector2.new(d.X,d.Z).Magnitude>radius then h:TakeDamage(10) end
					if h.Health>0 then remaining+=1;lastPlayer=p else round[p]=nil end
				end
			end
			if remaining<=1 or now>=deadline then finish(if remaining==1 then lastPlayer else nil) end
		end
	else
		if now>=nextBot and botCount()<CONFIG.maxBots then nextBot=now+1.5;addBot() end
		for bot,rec in targets do
			if now-rec.born>80 then targets[bot]=nil;bot:Destroy();continue end
			if mode=="hunt" then
				local closest=nil;local best=math.huge
				for _,p in Players:GetPlayers() do
					local _,h,r=alive(p)
					if h and inArena(r) then
						local d=(Vector3.new(r.Position.X,bot.Position.Y,r.Position.Z)-bot.Position).Magnitude
						if d<best then best=d;closest=r end
					end
				end
				if closest and best>0.1 then
					local delta=Vector3.new(closest.Position.X,bot.Position.Y,closest.Position.Z)-bot.Position
					-- Check walls before advancing; stationary if blocked.
					local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={bot,closest.Parent}
					local step=delta.Unit*math.min(best,6*dt)
					if not workspace:Raycast(bot.Position,step,params) then bot.Position+=step end
				end
				if closest and best<5 and now>=rec.nextHit then
					rec.nextHit=now+1
					local hum=closest.Parent:FindFirstChildOfClass("Humanoid");if hum then hum:TakeDamage(8) end
				end
			end
		end
	end
	for _,p in Players:GetPlayers() do
		if mode=="royale" then
			hud(p,phase=="playing" and ("Last survivor | Zone "..math.floor(radius).." | "..math.max(0,math.ceil(deadline-now)).."s") or (phase=="waiting" and "Waiting for two players" or phase.." | "..math.max(0,math.ceil(deadline-now)).."s"))
		else hud(p,CONFIG.title.." | Equip "..CONFIG.toolName..", face a target and activate | Eliminations "..leader(p,"Eliminations").Value) end
	end
end
