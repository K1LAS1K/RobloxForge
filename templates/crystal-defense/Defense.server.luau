--!strict
-- Original cooperative fixed-pad defense. One private match per server.
local Players=game:GetService("Players")
local Wave=require(script.Parent.WavePlan)
local Director=require(script.Parent.WaveDirector)
local Target=require(script.Parent.TowerTarget)
local Vitality=require(script.Parent.Vitality)
local Ledger=require(script.Parent.ResourceLedger)
local Cooldowns=require(script.Parent.Cooldowns)
local TowerUpgrade=require(script.Parent.TowerUpgrade)
local EnemyProfile=require(script.Parent.EnemyProfile)
local SplashTargets=require(script.Parent.SplashTargets)
local MAX_WAVES,MAX_ENEMIES=5,24
local LENGTH=110
local TIERS={{cost=35,damage=18,radius=27},{cost=45,damage=28,radius=31},{cost=65,damage=42,radius=36}}
local world=Instance.new("Folder")
world.Name="CrystalDefense";world.Parent=workspace
local function block(name,pos,size,color,parent)
	local p=Instance.new("Part")
	p.Name=name;p.Anchored=true;p.Position=pos;p.Size=size;p.Color=color
	p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent
	return p
end
local road=block("EnemyLane",Vector3.new(0,0.15,0),Vector3.new(LENGTH,0.3,10),Color3.fromRGB(65,72,85),world)
road.CanCollide=false
local base=block("Crystal",Vector3.new(59,4,0),Vector3.new(6,8,6),Color3.fromRGB(70,210,255),world)
base.Material=Enum.Material.Neon
local runtime=Instance.new("Folder")
runtime.Name="Actors";runtime.Parent=world
local pads={}
local towers={}
local enemies={}
local lastRequest={}
local ledger=Ledger.new({coins=10000},{coins=105})
local director=nil
local wave,lives=0,20
local phase="waiting"
local deadline=0
local function publish()
	world:SetAttribute("Phase",phase)
	world:SetAttribute("Wave",wave)
	world:SetAttribute("Lives",lives)
	world:SetAttribute("Coins",ledger.snapshot().coins)
	world:SetAttribute("Towers",#towers)
	local upgraded=0
	for _,tower in towers do upgraded+=tower.state.snapshot().level-1 end
	world:SetAttribute("Upgrades",upgraded)
	world:SetAttribute("Seconds",if phase=="building" or phase=="victory" or phase=="defeat" then math.max(0,math.ceil(deadline-time())) else 0)
	world:SetAttribute("Active",if director then director.snapshot(time()).active else 0)
end
local function reset()
	if director then director.cancel() end
	runtime:ClearAllChildren()
	table.clear(towers);table.clear(enemies)
	ledger=Ledger.new({coins=10000},{coins=105})
	for _,pad in pads do
		pad.state=TowerUpgrade.new(ledger,TIERS);pad.turret=nil
		pad.prompt.Enabled=true;pad.prompt.ActionText="Build (35 coins)"
		pad.prompt.ObjectText="Team turret";pad.modePrompt.Enabled=false;pad.sellPrompt.Enabled=false
		pad.part.Color=Color3.fromRGB(75,145,100)
	end
	director=nil;wave=0;lives=20;phase="waiting";deadline=0
end
local function aliveNear(player,part)
	local c=player.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local root=c and c:FindFirstChild("HumanoidRootPart")
	return player.Parent==Players and h and h.Health>0 and root and root:IsA("BasePart")
		and c:IsDescendantOf(workspace) and (root.Position-part.Position).Magnitude<=12
end
for i=1,8 do
	local x=-42+((i-1)%4)*28
	local z=if i<=4 then -13 else 13
	local pad=block("Pad"..i,Vector3.new(x,0.5,z),Vector3.new(7,1,7),Color3.fromRGB(75,145,100),world)
	local prompt=Instance.new("ProximityPrompt")
	prompt.ActionText="Build (35 coins)";prompt.ObjectText="Team turret"
	prompt.MaxActivationDistance=10;prompt.HoldDuration=0.25;prompt.Parent=pad
	local modePrompt=Instance.new("ProximityPrompt")
	modePrompt.ActionText="Cycle target";modePrompt.ObjectText="first"
	modePrompt.KeyboardKeyCode=Enum.KeyCode.Q;modePrompt.GamepadKeyCode=Enum.KeyCode.ButtonY
	modePrompt.MaxActivationDistance=10;modePrompt.HoldDuration=0.25;modePrompt.Enabled=false
	-- Separate prompt keys so both actions can be presented.
	modePrompt.Exclusivity=Enum.ProximityPromptExclusivity.AlwaysShow
	prompt.Exclusivity=Enum.ProximityPromptExclusivity.AlwaysShow
	modePrompt.UIOffset=Vector2.new(0,64)
	modePrompt.Parent=pad
	local sellPrompt=Instance.new("ProximityPrompt")
	sellPrompt.ActionText="Sell";sellPrompt.ObjectText="Team turret"
	sellPrompt.KeyboardKeyCode=Enum.KeyCode.R;sellPrompt.GamepadKeyCode=Enum.KeyCode.ButtonX
	sellPrompt.MaxActivationDistance=10;sellPrompt.HoldDuration=0.6
	sellPrompt.Exclusivity=Enum.ProximityPromptExclusivity.AlwaysShow
	sellPrompt.UIOffset=Vector2.new(0,128);sellPrompt.Enabled=false;sellPrompt.Parent=pad
	local info={part=pad,prompt=prompt,modePrompt=modePrompt,sellPrompt=sellPrompt,state=TowerUpgrade.new(ledger,TIERS),turret=nil}
	table.insert(pads,info)
	local function permitted(player)
		if phase~="building" and phase~="wave" then return false end
		local now=time()
		if not aliveNear(player,pad) or now-(lastRequest[player] or -math.huge)<0.5 then return false end
		lastRequest[player]=now
		return true
	end
	local function refresh()
		local s=info.state.snapshot()
		prompt.Enabled=s.nextCost~=nil
		prompt.ActionText=if s.nextCost then "Upgrade ("..s.nextCost.." coins)" else "Max level"
		prompt.ObjectText="Turret Lv."..s.level
		modePrompt.Enabled=true;modePrompt.ObjectText=s.mode
		sellPrompt.Enabled=phase=="building";sellPrompt.ActionText="Sell (+"..s.sellValue.." coins)"
		if info.turret then
			info.turret.Color=Color3.fromHSV(0.58-(s.level-1)*0.08,0.75,1)
			info.turret.Size=Vector3.new(4+s.level-1,5+s.level-1,4+s.level-1)
			info.turret:SetAttribute("Level",s.level)
			info.turret:SetAttribute("TargetMode",s.mode)
		end
	end
	prompt.Triggered:Connect(function(player)
		if not permitted(player) or not prompt.Enabled then return end
		local previous=info.state.snapshot()
		local level=previous.level
		if not info.state.upgrade(level,previous.revision) then return end
		if level==0 then
			pad.Color=Color3.fromRGB(60,90,140)
			local turret=block("Turret"..i,pad.Position+Vector3.new(0,3,0),Vector3.new(4,5,4),Color3.fromRGB(70,160,255),runtime)
			turret.CanCollide=false;info.turret=turret
			local flash=block("Shot",turret.Position,Vector3.new(0.2,0.2,1),Color3.fromRGB(130,220,255),turret)
			flash.CanCollide=false;flash.CanTouch=false;flash.CanQuery=false
			flash.Material=Enum.Material.Neon;flash.Transparency=1
			table.insert(towers,{part=turret,clock=Cooldowns.new({fire=0.65}),state=info.state,flash=flash,flashUntil=0})
		end
		refresh();publish()
	end)
	modePrompt.Triggered:Connect(function(player)
		if not permitted(player) or not modePrompt.Enabled then return end
		if info.state.cycleMode() then refresh() end
	end)
	sellPrompt.Triggered:Connect(function(player)
		if phase~="building" or not sellPrompt.Enabled or not permitted(player) then return end
		local current=info.state.snapshot()
		if not info.state.sell(current.level,current.revision) then return end
		for index,tower in ipairs(towers) do
			if tower.state==info.state then table.remove(towers,index);break end
		end
		if info.turret then info.turret:Destroy();info.turret=nil end
		pad.Color=Color3.fromRGB(75,145,100)
		prompt.Enabled=true;prompt.ActionText="Build (35 coins)";prompt.ObjectText="Team turret"
		modePrompt.Enabled=false;sellPrompt.Enabled=false
		publish()
	end)
end
Players.PlayerRemoving:Connect(function(player) lastRequest[player]=nil end)
local function spawn(spec)
	local pos=Vector3.new(-LENGTH/2,2,0)
	local profile=assert(EnemyProfile.get(spec.kind),"enemy profile")
	local color=if spec.kind=="armored" then Color3.fromRGB(95,110,125) elseif spec.kind=="boss" then Color3.fromRGB(190,70,210) elseif spec.kind=="fast" then Color3.fromRGB(245,165,50) else Color3.fromRGB(220,70,80)
	local p=block("Enemy"..spec.id,pos,Vector3.new(3,3,3),color,runtime)
	p.CanCollide=false;p.CanTouch=false;p.Material=Enum.Material.SmoothPlastic
	local hp=Vitality.new(spec.health,0)
	p:SetAttribute("Health",spec.health)
	p:SetAttribute("MaxHealth",spec.health)
	p:SetAttribute("Kind",spec.kind)
	local bar=Instance.new("BillboardGui")
	bar.Name="HealthBar";bar.Size=UDim2.fromOffset(72,25);bar.StudsOffset=Vector3.new(0,3,0)
	bar.AlwaysOnTop=true;bar.MaxDistance=90;bar.Parent=p
	local label=Instance.new("TextLabel")
	label.Size=UDim2.new(1,0,0,14);label.BackgroundTransparency=1;label.TextSize=11
	label.TextColor3=Color3.new(1,1,1);label.TextStrokeTransparency=0.3;label.Text=spec.kind;label.Parent=bar
	local back=Instance.new("Frame")
	back.Position=UDim2.fromOffset(0,15);back.Size=UDim2.new(1,0,0,8)
	back.BackgroundColor3=Color3.fromRGB(45,48,60);back.BorderSizePixel=0;back.Parent=bar
	local fill=Instance.new("Frame")
	fill.Size=UDim2.fromScale(1,1);fill.BackgroundColor3=Color3.fromRGB(75,230,120)
	fill.BorderSizePixel=0;fill.Parent=back
	enemies[spec.id]={part=p,health=hp,progress=0,profile=profile,fill=fill}
end
local function resolve(id,outcome)
	local e=enemies[id]
	if not e then return end
	assert(director.resolve(id,outcome),"wave reservation mismatch")
	e.part:Destroy();enemies[id]=nil
	if outcome=="escaped" then lives=math.max(0,lives-e.profile.baseDamage)
	else
		local cash=ledger.snapshot().coins
		if cash<10000 then ledger.apply({coins=math.min(e.profile.reward,10000-cash)}) end
	end
end
local function hit(id,amount)
	local e=enemies[id]
	if not e then return end
	local _,_,dead=e.health.damage(amount,e.profile.resistance)
	if dead then resolve(id,"killed");return end
	local hp=e.health.snapshot()
	e.part:SetAttribute("Health",hp.health)
	local ratio=math.clamp(hp.health/hp.maxHealth,0,1)
	e.fill.Size=UDim2.fromScale(ratio,1)
	e.fill.BackgroundColor3=Color3.fromHSV(ratio*0.33,0.8,1)
end
local function flashShot(tower,target,now)
	local from=tower.part.Position+Vector3.new(0,2,0)
	local distance=(target-from).Magnitude
	if distance<0.01 then return end
	tower.flash.Size=Vector3.new(0.24,0.24,distance)
	tower.flash.CFrame=CFrame.lookAt((from+target)/2,target)
	tower.flash.Transparency=0.12;tower.flashUntil=now+0.12
end
local function endMatch(result,now)
	if director then director.cancel() end
	for _,e in enemies do e.part:Destroy() end
	table.clear(enemies)
	director=nil;phase=result;deadline=now+12
	for _,pad in pads do pad.prompt.Enabled=false;pad.modePrompt.Enabled=false;pad.sellPrompt.Enabled=false end
end
local function step(now,dt)
	for _,tower in towers do
		if now>=tower.flashUntil and tower.flash.Transparency<1 then tower.flash.Transparency=1 end
	end
	if #Players:GetPlayers()==0 then
		if phase~="waiting" then reset() end
		return
	end
	if phase=="waiting" then phase="building";deadline=now+15 end
	if phase=="victory" or phase=="defeat" then
		if now>=deadline then reset() end
		return
	end
	if phase=="building" then
		if now<deadline then return end
		wave+=1
		local plan=Wave.plan(wave)
		if wave>=4 then
			for index,entry in ipairs(plan) do
				if entry.kind=="normal" and index%3==0 then entry.kind="armored" end
			end
		end
		director=Director.new(plan,now,MAX_ENEMIES);phase="wave"
		for _,pad in pads do pad.sellPrompt.Enabled=false end
	end
	for _,spec in director.take(now,4) do spawn(spec) end
	local escaped={}
	for id,e in enemies do
		e.progress=math.min(LENGTH,e.progress+e.profile.speed*dt)
		e.part.Position=Vector3.new(-LENGTH/2+e.progress,2,0)
		if e.progress>=LENGTH then table.insert(escaped,id) end
	end
	for _,id in escaped do resolve(id,"escaped") end
	if lives<=0 then endMatch("defeat",now);return end
	-- Rebuild eligible candidates for each shot to exclude already defeated enemies.
	for _,tower in towers do
		local candidates={}
		for id,e in enemies do
			local p=e.part.Position
			table.insert(candidates,{id=id,x=p.X,z=p.Z,progress=e.progress,health=e.health.snapshot().health})
		end
		local p=tower.part.Position
		local stats=tower.state.snapshot()
		local id=Target.select({x=p.X,z=p.Z},stats.radius,stats.mode,candidates)
		if id and tower.clock.tryUse("fire",now) then
			local e=enemies[id]
			local impact=e.part.Position
			-- Select secondary targets before resolving the primary hit.
			local splash={}
			if stats.level>=3 then
				splash=assert(SplashTargets.select({x=impact.X,z=impact.Z},8,id,3,candidates))
			end
			flashShot(tower,impact,now)
			hit(id,stats.damage)
			for _,other in splash do hit(other,stats.damage*0.5) end
		end
	end
	if director.snapshot(now).phase=="finished" then
		director=nil
		if wave>=MAX_WAVES then endMatch("victory",now)
		else
			phase="building";deadline=now+8;ledger.apply({coins=20})
			for _,pad in pads do pad.sellPrompt.Enabled=pad.state.snapshot().level>0 end
		end
	end
end
publish()
task.spawn(function()
	local last=time()
	while true do
		local now=time()
		step(now,math.clamp(now-last,0,0.25));last=now
		publish()
		task.wait(0.1)
	end
end)
