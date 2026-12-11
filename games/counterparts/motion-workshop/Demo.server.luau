-- Independently authored RobloxForge demonstration.
local Players=game:GetService("Players")
local world=Instance.new("Folder");world.Name="ForgeDemo";world.Parent=workspace
local function part(name,size,position,color)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=position;p.Color=color;p.Parent=world;return p
end
local function label(p,msg)
 local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(240,68);g.StudsOffset=Vector3.new(0,3,0);g.MaxDistance=70;g.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(20,32,48);t.TextColor3=Color3.new(1,1,1);t.TextScaled=true;t.TextWrapped=true;t.Text=msg;t.Parent=g;return t
end
local function root(player)
 local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return r,h end
end
local function prompt(p,action,callback)
 local q=Instance.new("ProximityPrompt");q.ActionText=action;q.ObjectText=p.Name;q.MaxActivationDistance=9;q.RequiresLineOfSight=true;q.Parent=p
 local last=setmetatable({},{__mode="k"})
 q.Triggered:Connect(function(player)
  local r=root(player);local now=os.clock()
  if not r or (r.Position-p.Position).Magnitude>11 or now-(last[player] or -math.huge)<.5 then return end
  last[player]=now;callback(player,r)
 end)
end
local TweenService=game:GetService("TweenService")
local wave=part("Oscillator",Vector3.new(4,4,4),Vector3.new(-24,6,4),Color3.fromRGB(58,177,211));wave.CanCollide=false
local door=part("Button door",Vector3.new(8,8,1),Vector3.new(-8,4,8),Color3.fromRGB(85,112,155))
local button=part("Door control",Vector3.new(5,1,4),Vector3.new(-8,.5,-5),Color3.fromRGB(56,159,111));local closed=door.CFrame;local open=false;local tween
local function moveDoor(p,cf,opening)
 local t=TweenService:Create(p,TweenInfo.new(.6),{CFrame=cf});if opening then p.CanCollide=false end
 t:Play();return t
end
prompt(button,"Toggle",function()
 open=not open;if tween then tween:Cancel() end
 tween=moveDoor(door,closed*CFrame.new(open and 9 or 0,0,0),open)
 local current=tween;current.Completed:Once(function(s) if current==tween and not open and s==Enum.PlaybackState.Completed then door.CanCollide=true end end)
end)
local auto=part("Proximity door",Vector3.new(8,8,1),Vector3.new(8,4,8),Color3.fromRGB(90,125,155))
local base=auto.CFrame;local autoOpen=false;local autoTween
local lift=part("Elevator platform",Vector3.new(10,1,10),Vector3.new(28,.5,10),Color3.fromRGB(218,170,82))
label(lift,"Automatic lift");part("Upper landing",Vector3.new(10,1,8),Vector3.new(28,14,20),Color3.fromRGB(109,124,141))
task.spawn(function()
 while lift.Parent do
  task.wait(4);local up=TweenService:Create(lift,TweenInfo.new(5,Enum.EasingStyle.Linear),{Position=Vector3.new(28,14,10)});up:Play();up.Completed:Wait()
  task.wait(4);local down=TweenService:Create(lift,TweenInfo.new(5,Enum.EasingStyle.Linear),{Position=Vector3.new(28,.5,10)});down:Play();down.Completed:Wait()
 end
end)
while world.Parent do
 wave.Position=Vector3.new(-24,6+math.sin(os.clock()*2)*3,4)
 local occupied=false
 for _,p in ipairs(Players:GetPlayers()) do local r=root(p);if r and (r.Position-base.Position).Magnitude<10 then occupied=true;break end end
 if occupied~=autoOpen then autoOpen=occupied;if autoTween then autoTween:Cancel() end;autoTween=moveDoor(auto,base*CFrame.new(autoOpen and 9 or 0,0,0),autoOpen);local current=autoTween;current.Completed:Once(function(s) if current==autoTween and not autoOpen and s==Enum.PlaybackState.Completed then auto.CanCollide=true end end) end
 task.wait(.1)
end
