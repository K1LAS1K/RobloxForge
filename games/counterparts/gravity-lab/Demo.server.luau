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
local center=Vector3.new(0,18,8);local bodies={};local mass={1600,1,2,3,4};local radii={0,12,21,31,43};local G=3
for i,m in ipairs(mass) do
 local s=i==1 and 6 or 2.5
 local p=part("Body "..i,Vector3.new(s,s,s),center,Color3.fromHSV(i/5,.65,.95));p.Shape=Enum.PartType.Ball;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 bodies[i]={p=p,m=m,pos=Vector3.zero,vel=Vector3.zero}
end
local function reset()
 for i,b in ipairs(bodies) do local r=radii[i];b.pos=Vector3.new(r,0,0);b.vel=i==1 and Vector3.zero or Vector3.new(0,0,math.sqrt(G*mass[1]/r));b.p.Position=center+b.pos end
end
reset();local paused=false
local p=part("Pause",Vector3.new(6,2,5),Vector3.new(-5,1,-20),Color3.fromRGB(67,105,147));local text=label(p,"Running")
prompt(p,"Pause / resume",function() paused=not paused;text.Text=paused and "Paused" or "Running" end)
prompt(part("Reset",Vector3.new(6,2,5),Vector3.new(5,1,-20),Color3.fromRGB(73,136,114)),"Reset",reset)
while world.Parent do
 task.wait(.04)
 if not paused then
  for step=1,4 do
   local accel={}
   for i,b in ipairs(bodies) do local a=Vector3.zero;for j,c in ipairs(bodies) do if i~=j then local d=c.pos-b.pos;local d2=d:Dot(d)+4;a+=d*(G*c.m/(d2*math.sqrt(d2))) end end;accel[i]=a end
   for i,b in ipairs(bodies) do b.vel+=accel[i]*.012;b.pos+=b.vel*.012 end
  end
  local escaped=false;for _,b in ipairs(bodies) do if b.pos.Magnitude>75 then escaped=true;break end;b.p.Position=center+b.pos end
  if escaped then reset() end
 end
end
