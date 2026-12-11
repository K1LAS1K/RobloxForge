-- Independently authored server runtime. No imported executable code or external assets.
local Players=game:GetService("Players")
local world=Instance.new("Folder");world.Name="ForgeRuntime";world.Parent=workspace
local function part(name,size,pos,color)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos;p.Color=color;p.Parent=world;return p
end
local function root(p)
 local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return r,h end
end
local function label(p,msg)
 local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(320,72);g.StudsOffset=Vector3.new(0,4,0);g.MaxDistance=120;g.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(20,32,48);t.TextColor3=Color3.new(1,1,1);t.TextScaled=true;t.TextWrapped=true;t.Text=msg;t.Parent=g;return t
end
local function stat(p,name)
 local f=p:FindFirstChild("leaderstats")
 if not f then f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p end
 local v=f:FindFirstChild(name)
 if not v then v=Instance.new("IntValue");v.Name=name;v.Parent=f end
 return v
end
local function prompt(p,action,callback)
 local q=Instance.new("ProximityPrompt");q.ActionText=action;q.ObjectText=p.Name;q.MaxActivationDistance=10;q.RequiresLineOfSight=true;q.Parent=p
 local last=setmetatable({},{__mode="k"})
 q.Triggered:Connect(function(pl)
  local r=root(pl);local now=os.clock()
  if not r or (r.Position-p.Position).Magnitude>12 or now-(last[pl] or -math.huge)<.6 then return end
  last[pl]=now;callback(pl,r)
 end)
end
local origin=Vector3.new(22,0,965)
local routeA={origin,origin+Vector3.new(70,0,0),origin+Vector3.new(70,0,80),origin+Vector3.new(0,0,80),origin}
local routeB={origin,origin+Vector3.new(-70,0,0),origin+Vector3.new(-70,0,-80),origin+Vector3.new(0,0,-80),origin}
local water=part("Practice water",Vector3.new(240,1,240),origin-Vector3.new(0,2,0),Color3.fromRGB(61,132,178));water.CanCollide=false
local deck=part("Dock",Vector3.new(22,2,22),origin-Vector3.new(0,1,0),Color3.fromRGB(95,101,111))
local portal=part("Harbor access",Vector3.new(6,1,6),Vector3.new(22,-176,977),Color3.fromRGB(77,158,111));prompt(portal,"Enter harbor",function(p) p.Character:PivotTo(CFrame.new(origin+Vector3.new(0,4,0))) end)
local votes={};local route=routeA;local active=false;local index=1;local pos=origin;local driver;local start=0
local ship=part("Guided shuttle",Vector3.new(7,2,12),origin+Vector3.new(0,1,0),Color3.fromRGB(65,110,160));ship.CanCollide=false
local seat=Instance.new("Seat");seat.Anchored=true;seat.Size=Vector3.new(2,1,2);seat.CFrame=ship.CFrame*CFrame.new(0,1.5,0);seat.Parent=world
local control=part("Shuttle control",Vector3.new(2,1,2),ship.Position+Vector3.new(3,1,0),Color3.fromRGB(80,164,117));control.CanCollide=false
local display=label(ship,"Vote for route, sit and start")
local function occupant() local h=seat.Occupant;return h and Players:GetPlayerFromCharacter(h.Parent) end
for i=1,2 do local p=part("Route "..i,Vector3.new(5,1,5),origin+Vector3.new((i==1 and -1 or 1)*7,.5,-7),Color3.fromRGB(75,135,173));prompt(p,"Vote",function(pl) votes[pl]=i end) end
local function reset() active=false;index=1;pos=origin end
prompt(control,"Start",function(p)
 if active or occupant()~=p then return end
 local counts={0,0};for _,v in pairs(votes) do counts[v]+=1 end;route=counts[2]>counts[1] and routeB or routeA;index=1;start=os.clock();driver=p;active=true
end)
Players.PlayerRemoving:Connect(function(p) votes[p]=nil;if driver==p then reset();driver=nil end end)
while world.Parent do
 local dt=math.min(task.wait(.1),.2)
 if active then
  if occupant()~=driver then reset() else
   local d=route[index+1]-pos
   if d.Magnitude<.5 then index+=1;if index==#route then stat(driver,"Trips").Value+=1;local ms=math.floor((os.clock()-start)*1000);local best=stat(driver,"BestMs");if best.Value==0 or ms<best.Value then best.Value=ms end;reset() end
   else pos+=d.Unit*math.min(24*dt,d.Magnitude) end
  end
 end
 local d=route[math.min(index+1,#route)]-pos;if d.Magnitude<.01 then d=Vector3.new(1,0,0) end
 ship.CFrame=CFrame.lookAt(pos+Vector3.new(0,1,0),pos+Vector3.new(0,1,0)+d.Unit);seat.CFrame=ship.CFrame*CFrame.new(0,1.5,0);control.CFrame=ship.CFrame*CFrame.new(3,1,0)
 display.Text=active and ("Waypoint %d / 4"):format(index) or "Vote and start"
end
