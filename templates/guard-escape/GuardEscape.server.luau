--!strict
-- Original kinematic drone example, server-owned decisions and tag damage.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Grid=require(script.Parent:WaitForChild("GridPath"))
local Cursor=require(script.Parent:WaitForChild("WaypointCursor"))
local Brain=require(script.Parent:WaitForChild("NpcDecision"))
local SIZE=10
local folder=Instance.new("Folder")
folder.Name="GuardEscape"
folder.Parent=workspace
local function part(name,size,position,color)
	local p=Instance.new("Part")
	p.Name=name; p.Size=size; p.Position=position; p.Color=color
	p.Anchored=true; p.Parent=folder
	return p
end
local function center(cell)
	return Vector3.new((cell.x-5)*SIZE,2,(cell.z-5)*SIZE)
end
local function cellAt(p)
	local x,z=math.floor(p.X/SIZE+5.5),math.floor(p.Z/SIZE+5.5)
	if x<1 or x>9 or z<1 or z>9 then return nil end
	return {x=x,z=z}
end
local blocked={}
local walls=Instance.new("Folder")
walls.Name="Walls"; walls.Parent=folder
for _,c in {{x=4,z=2},{x=4,z=3},{x=4,z=4},{x=6,z=6},{x=6,z=7},{x=6,z=8},{x=3,z=7},{x=7,z=3}} do
	table.insert(blocked,c)
	local wall=part("Obstacle",Vector3.new(9,9,9),center(c)+Vector3.new(0,2.5,0),Color3.fromRGB(66,77,100))
	wall.Parent=walls
end
local grid=Grid.new(9,9,blocked)
local home={x=2,z=2}
local patrol={{x=2,z=6},{x=5,z=5},{x=8,z=2},home}
local patrolIndex=1
local drone=part("Sentinel",Vector3.new(2,2,2),center(home),Color3.fromRGB(70,190,240))
drone.Shape=Enum.PartType.Ball; drone.Material=Enum.Material.Neon
drone.CanCollide=false; drone.CanTouch=false; drone.CanQuery=false
local exit=part("Exit",Vector3.new(8,0.4,8),Vector3.new(40,0.2,-40),Color3.fromRGB(60,220,120))
exit.Material=Enum.Material.Neon
local prompt=Instance.new("ProximityPrompt")
prompt.ActionText="Escape"; prompt.ObjectText="Safe zone"; prompt.MaxActivationDistance=7
prompt.RequiresLineOfSight=true; prompt.Parent=exit
local nextId=0
local ids={}
local escaped={}
local function add(player)
	if ids[player] then return end
	nextId+=1
	ids[player]=nextId
	player:SetAttribute("ForgeEscapeCount",0)
end
Players.PlayerAdded:Connect(add)
Players.PlayerRemoving:Connect(function(player) ids[player]=nil; escaped[player]=nil end)
for _,p in Players:GetPlayers() do add(p) end
local function live(player)
	local character=player.Character
	if not character or not character:IsDescendantOf(workspace) then return nil,nil end
	local root=character:FindFirstChild("HumanoidRootPart")
	local humanoid=character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health<=0 then return nil,nil end
	return root,humanoid
end
prompt.Triggered:Connect(function(player)
	local root=live(player)
	if player.Parent~=Players or not ids[player] or not root or (root.Position-exit.Position).Magnitude>8 then return end
	if escaped[player]==player.Character then return end
	escaped[player]=player.Character
	player:SetAttribute("ForgeEscapeCount",(player:GetAttribute("ForgeEscapeCount") or 0)+1)
end)
local rays=RaycastParams.new()
rays.FilterType=Enum.RaycastFilterType.Include
rays.FilterDescendantsInstances={walls}
local function visible(position)
	return workspace:Raycast(drone.Position,position-drone.Position,rays)==nil
end
local brain=Brain.new(35,7,65,3)
local route=nil
local planned=nil
local lastSeen=nil
local lastAttack=-math.huge
local phase="patrol"
local elapsed=0
local nextPlan=0
local function same(a,b)
	return a~=nil and b~=nil and a.x==b.x and a.z==b.z
end
local function choose(now)
	local bestPlayer,bestRoot,bestHumanoid=nil,nil,nil
	local bestDistance=35
	for _,player in Players:GetPlayers() do
		local root,humanoid=live(player)
		if ids[player] and root and humanoid and escaped[player]~=player.Character and cellAt(root.Position) then
			local distance=(root.Position-drone.Position).Magnitude
			if distance<=bestDistance and visible(root.Position)
				and (not bestPlayer or distance<bestDistance or ids[player]<ids[bestPlayer]) then
				bestPlayer,bestRoot,bestHumanoid,bestDistance=player,root,humanoid,distance
			end
		end
	end
	local previous=phase
	phase=brain.step({alive=true,homeDistance=(drone.Position-center(home)).Magnitude,
		targetId=if bestPlayer then ids[bestPlayer] else nil,
		targetDistance=if bestPlayer then bestDistance else nil,visible=bestPlayer~=nil},now)
	local goal=nil
	if (phase=="chase" or phase=="attack") and bestRoot then
		lastSeen=cellAt(bestRoot.Position)
		goal=lastSeen
	elseif phase=="search" then goal=lastSeen
	elseif phase=="return" then goal=home
	else
		lastSeen=nil
		if previous=="patrol" and route and route.snapshot().finished then patrolIndex=patrolIndex%#patrol+1 end
		goal=patrol[patrolIndex]
	end
	if phase=="attack" and bestRoot and bestHumanoid and now-lastAttack>=1.2
		and (bestRoot.Position-drone.Position).Magnitude<=7 and visible(bestRoot.Position) then
		lastAttack=now
		bestHumanoid:TakeDamage(12)
	end
	if phase=="attack" then route=nil; planned=nil
	elseif goal and (not same(goal,planned) or not route or route.snapshot().stalled) and now>=nextPlan then
		nextPlan=now+0.5
		local start=cellAt(drone.Position)
		route=nil; planned=goal
		if start then
			local cells=grid.find(start,goal,81)
			if cells then
				local points={}
				for _,cell in cells do
					local p=center(cell)
					table.insert(points,{x=p.X,z=p.Z})
				end
				route=Cursor.new(points,0.1,2)
			end
		end
	end
	workspace:SetAttribute("ForgeGuardPhase",phase)
	drone.Color=if phase=="attack" then Color3.fromRGB(255,70,70)
		elseif phase=="chase" or phase=="search" then Color3.fromRGB(255,170,50)
		else Color3.fromRGB(70,190,240)
end
RunService.Heartbeat:Connect(function(dt)
	local now=time()
	elapsed+=dt
	if elapsed>=0.2 then elapsed=0; choose(now) end
	if not route then return end
	local position=drone.Position
	route.update({x=position.X,z=position.Z},now)
	local target=route.snapshot().target
	if not target then return end
	local delta=Vector3.new(target.x-position.X,0,target.z-position.Z)
	local distance=delta.Magnitude
	if distance>0 then
		-- Fixed-height kinematic motion, never a full waypoint teleport.
		drone.Position=position+delta.Unit*math.min(distance,11*math.clamp(dt,0,0.1))
	end
end)
