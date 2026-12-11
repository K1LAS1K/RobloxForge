--!strict
-- Original on-foot timed checkpoint course, not competitive movement enforcement.
local Players=game:GetService("Players")
local Race=require(script.Parent.RaceProgress)
local Scoreboard=require(script.Parent.Scoreboard)
local Stats=require(script.Parent.PlayerStats)
local Motion=require(script.Parent.RaceMotion)
local Timing=require(script.Parent.RaceGateTiming)
local MAX=32
local gates={Vector3.new(0,2,-38),Vector3.new(38,2,-38),Vector3.new(38,2,38),Vector3.new(-38,2,38),Vector3.new(-38,2,-38),Vector3.new(0,2,-10)}
local LAPS,TIMEOUT=2,150
local SPEED,BURST,MAX_GAP=24,10,2
local function horizontal(v) return {x=v.X,z=v.Z} end
local function minTime(a,b,margin)
	local dx,dz=a.X-b.X,a.Z-b.Z
	return math.max(0.25,(math.sqrt(dx*dx+dz*dz)-margin)/SPEED)
end
local intervals={}
for i,pos in gates do intervals[i]=minTime(gates[if i==1 then #gates else i-1],pos,15) end
local board=Scoreboard.new(MAX)
local entries={}
local owners={}
local serial,count=0,0
local folder=Instance.new("Folder")
folder.Name="RallyCourse";folder.Parent=workspace
local function part(name,position,size,color)
	local p=Instance.new("Part")
	p.Name=name;p.Position=position;p.Size=size;p.Anchored=true;p.Color=color
	p.Material=Enum.Material.Neon;p.Parent=folder
	return p
end
for i,pos in gates do
	local marker=part("Gate"..i,pos,Vector3.new(10,4,10),Color3.fromHSV(i/#gates,0.8,1))
	marker.CanCollide=false;marker.CanTouch=false;marker.Transparency=0.65
	local sign=Instance.new("BillboardGui")
	sign.Size=UDim2.fromOffset(110,40);sign.StudsOffset=Vector3.new(0,5,0);sign.AlwaysOnTop=true;sign.Parent=marker
	local label=Instance.new("TextLabel")
	label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=0.25;label.TextColor3=Color3.new(1,1,1)
	label.TextScaled=true;label.Text="GATE "..i;label.Parent=sign
end
local start=part("Start",Vector3.new(0,0.3,8),Vector3.new(8,0.6,8),Color3.fromRGB(35,220,130))
local prompt=Instance.new("ProximityPrompt")
prompt.ActionText="Start / restart";prompt.ObjectText="Checkpoint Rally"
prompt.MaxActivationDistance=10;prompt.HoldDuration=0.3;prompt.Parent=start
local function root(player)
	local character=player.Character
	local h=character and character:FindFirstChildOfClass("Humanoid")
	local r=character and character:FindFirstChild("HumanoidRootPart")
	if player.Parent==Players and h and h.Health>0 and r and r:IsA("BasePart") and character:IsDescendantOf(workspace) then return r end
	return nil
end
local function admit(player)
	if entries[player] or count>=MAX then return end
	serial+=1;count+=1
	entries[player]={id=serial,race=nil,character=nil,stats=Stats.new({finishes=1000000}),best=nil,lastStart=-math.huge,lastGate=0}
	owners[serial]=player
	player:SetAttribute("RallyPhase","ready")
	player:SetAttribute("RallyBoard","No finishes yet")
end
Players.PlayerAdded:Connect(admit)
Players.PlayerRemoving:Connect(function(player)
	local e=entries[player]
	if not e then return end
	board.remove(e.id);owners[e.id]=nil;entries[player]=nil;count-=1
end)
for _,p in Players:GetPlayers() do admit(p) end
prompt.Triggered:Connect(function(player)
	local e=entries[player]
	local r=root(player)
	local now=time()
	if not e or not r or (r.Position-start.Position).Magnitude>12 or now-e.lastStart<1 then return end
	e.lastStart=now;e.lastGate=now;e.character=player.Character
	e.race=Race.new(#gates,LAPS,now,TIMEOUT)
	e.motion=Motion.new(horizontal(r.Position),now,SPEED,BURST,MAX_GAP)
	e.timing=Timing.new(minTime(r.Position,gates[1],8),intervals,now)
	player:SetAttribute("RallyReason","")
	player:SetAttribute("RallyElapsed",0)
	player:SetAttribute("RallyNextGate",1)
	player:SetAttribute("RallyLaps",0)
	player:SetAttribute("RallyPhase","running")
end)
local function finish(player,e,snap)
	local ms=math.max(0,math.floor(snap.elapsed*1000+0.5))
	e.stats.increment({finishes=1})
	if not e.best or ms<e.best then
		e.best=ms;board.set(e.id,-ms)
	end
	player:SetAttribute("RallyBest",e.best/1000)
	player:SetAttribute("RallyFinishes",e.stats.snapshot().finishes)
end
local function tick(player,e,now)
	if not e.race then return end
	local r=root(player)
	if not r or player.Character~=e.character then
		e.race=nil;player:SetAttribute("RallyPhase","cancelled");player:SetAttribute("RallyReason","Character changed");return
	end
	local snap=e.race.snapshot(now)
	if snap.phase=="running" then
		local ok,reason=e.motion.sample(horizontal(r.Position),now)
		if not ok then
			e.race=nil
			player:SetAttribute("RallyPhase","cancelled")
			player:SetAttribute("RallyReason","Movement sample: "..reason)
			return
		end
		local pos=gates[snap.nextGate]
		local offset=r.Position-pos
		-- Sample only the expected gate. No client-submitted gate or timer.
		if math.abs(offset.X)<=5 and math.abs(offset.Z)<=5 and math.abs(offset.Y)<=4 and now-e.lastGate>=0.25 then
			local allowed,reason=e.timing.pass(snap.nextGate,now)
			if allowed then
				assert(e.race.pass(snap.nextGate,now),"timing/race mismatch")
				e.lastGate=now
			elseif reason=="early" then
				e.race=nil;player:SetAttribute("RallyPhase","cancelled")
				player:SetAttribute("RallyReason","Checkpoint reached too early");return
			end
			snap=e.race.snapshot(now)
		end
	end
	player:SetAttribute("RallyPhase",snap.phase)
	player:SetAttribute("RallyElapsed",math.floor(snap.elapsed*10)/10)
	player:SetAttribute("RallyNextGate",snap.nextGate)
	player:SetAttribute("RallyLaps",snap.completedLaps)
	if snap.phase=="finished" then finish(player,e,snap);e.race=nil
	elseif snap.phase=="timeout" then e.race=nil end
end
task.spawn(function()
	local lastBoard=-math.huge
	while true do
		local now=time()
		for player,e in entries do tick(player,e,now) end
		if now-lastBoard>=1 then
			lastBoard=now
			local lines={}
			for i,row in board.top(5) do
				local p=owners[row.id]
				if p then table.insert(lines,string.format("%d. %s — %.3fs",i,p.Name,-row.score/1000)) end
			end
			local text=if #lines>0 then table.concat(lines,"\n") else "No finishes yet"
			for player in entries do player:SetAttribute("RallyBoard",text) end
		end
		task.wait(0.1)
	end
end)
