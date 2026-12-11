-- Original RobloxForge sample; no external assets or dependencies.
local Players=game:GetService("Players")
local world=Instance.new("Folder");world.Name="ForgeDemo";world.Parent=workspace
local function part(name,size,pos,color,parent)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos;p.Color=color;p.Parent=parent or world;return p
end
local function label(p,msg)
 local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(280,70);g.StudsOffset=Vector3.new(0,3,0);g.MaxDistance=80;g.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(18,28,45);t.TextColor3=Color3.new(1,1,1);t.TextWrapped=true;t.TextScaled=true;t.Text=msg;t.Parent=g;return t
end
local function root(p)
 local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 if r and h and h.Health>0 then return r end
end
local function prompt(p,action,fn)
 local q=Instance.new("ProximityPrompt");q.ActionText=action;q.ObjectText=p.Name;q.MaxActivationDistance=10;q.HoldDuration=.15;q.RequiresLineOfSight=true;q.Parent=p
 local last=setmetatable({},{__mode="k"})
 q.Triggered:Connect(function(pl)
  local r=root(pl);local now=os.clock()
  if not r or (r.Position-p.Position).Magnitude>12 or now-(last[pl] or -math.huge)<.8 then return end
  last[pl]=now;fn(pl,r)
 end)
end
local RunService=game:GetService("RunService");local targets,shots={},{};local count=0
for i=-2,2 do local p=part("Target",Vector3.new(4,5,1),Vector3.new(i*9,4,32),Color3.fromRGB(224,91,82));targets[p]={x=i*9,phase=i} end
for i=-2,2 do
 local lane=i*9;local pad=part("Lane "..(i+3),Vector3.new(5,1,5),Vector3.new(lane,.5,-6),Color3.fromRGB(65,135,143))
 prompt(pad,"Launch",function(pl)
  if count>=40 then return end
  local pos=Vector3.new(lane,4,-3);local p=part("Shot",Vector3.new(.7,.7,1.5),pos,Color3.fromRGB(249,207,77));p.Material=Enum.Material.Neon;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
  local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;local list={};for target in pairs(targets) do table.insert(list,target) end;params.FilterDescendantsInstances=list
  shots[p]={owner=pl,pos=pos,life=0,params=params};count+=1
 end)
end
RunService.Heartbeat:Connect(function(dt)
 dt=math.min(dt,.1)
 for p,t in pairs(targets) do p.Position=Vector3.new(t.x+math.sin(os.clock()*1.3+t.phase)*2,4,32) end
 for p,s in pairs(shots) do
  local delta=Vector3.new(0,0,dt*85);local hit=workspace:Raycast(s.pos,delta,s.params);s.pos+=delta;s.life+=dt
  if hit or s.life>=1.5 or not p.Parent then
   if hit and s.owner.Parent==Players then local score=s.owner:GetAttribute("Hits") or 0;s.owner:SetAttribute("Hits",score+1);hit.Instance.Color=Color3.fromRGB(68,202,125);local target=hit.Instance;task.delay(.4,function() if target.Parent then target.Color=Color3.fromRGB(224,91,82) end end) end
   shots[p]=nil;count-=1;p:Destroy()
  else p.Position=s.pos end
 end
end)
