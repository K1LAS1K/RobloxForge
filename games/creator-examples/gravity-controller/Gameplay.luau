-- Original low-gravity practice zone; NOT the original directional wall-walking controller.
-- Preserve the source geometry below an independent local physics exercise.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local origin=Vector3.new(0,1000,0)
local folder=Instance.new("Folder");folder.Name="GravityPractice";folder.Parent=workspace
local function part(name,size,position,color)
	local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=position;p.Color=color;p.Parent=folder;return p
end
part("Floor",Vector3.new(90,2,50),origin-Vector3.new(0,1,0),Color3.fromRGB(72,82,100))
local pad=part("LowGravityZone",Vector3.new(36,0.2,46),origin+Vector3.new(16,0.1,0),Color3.fromRGB(65,155,220));pad.CanCollide=false;pad.CanTouch=false
for i=1,3 do part("JumpStep"..i,Vector3.new(8,1,10),origin+Vector3.new(7+i*10,i*5,0),Color3.fromRGB(100,165,190)) end
local spawn=Instance.new("SpawnLocation");spawn.Name="PracticeSpawn";spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=0;spawn.Size=Vector3.new(6,1,6);spawn.Position=origin+Vector3.new(-30,0.5,0);spawn.Parent=folder
local states={}
local function clear(s)
	if s.force then s.force:Destroy();s.force=nil end
	if s.attachment then s.attachment:Destroy();s.attachment=nil end
end
local function setup(p)
	if states[p] then return end
	local s={};states[p]=s;p.RespawnLocation=spawn
	local function character(c)
		clear(s)
		local r=c:WaitForChild("HumanoidRootPart",10)
		if not r or p.Character~=c or states[p]~=s then return end
		c:PivotTo(CFrame.new(spawn.Position+Vector3.new(0,4,0)))
	end
	p.CharacterAdded:Connect(character)
	if p.Character then task.spawn(character,p.Character) end
end
Players.PlayerAdded:Connect(setup)
for _,p in Players:GetPlayers() do setup(p) end
Players.PlayerRemoving:Connect(function(p) local s=states[p];if s then clear(s);states[p]=nil end end)
local accumulated=0
RunService.Heartbeat:Connect(function(dt)
	accumulated+=dt;if accumulated<0.1 then return end;accumulated=0
	for p,s in states do
		local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
		local inside=false
		if r and r:IsA("BasePart") and h and h.Health>0 then
			local d=r.Position-pad.Position
			inside=math.abs(d.X)<=18 and math.abs(d.Z)<=23 and d.Y>=0 and d.Y<=45
		end
		if not inside then clear(s);continue end
		if not s.force or s.force.Parent~=r then
			clear(s)
			local a=Instance.new("Attachment");a.Name="ForgeGravityAttachment";a.Parent=r
			local force=Instance.new("VectorForce");force.Name="ForgeGravityAssist";force.Attachment0=a;force.RelativeTo=Enum.ActuatorRelativeTo.World;force.ApplyAtCenterOfMass=true;force.Parent=r
			s.attachment=a;s.force=force
		end
		local mass=r.AssemblyMass
		if mass>0 and mass<10000 then s.force.Force=Vector3.new(0,mass*math.clamp(workspace.Gravity,0,500)*0.65,0) else clear(s) end
	end
end)
