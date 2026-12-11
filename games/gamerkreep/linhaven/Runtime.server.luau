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
local Lighting=game:GetService("Lighting");Lighting.ClockTime=10
local center=Vector3.new(838,7,930)
part("New fort terrain",Vector3.new(190,2,200),center-Vector3.new(0,2,0),Color3.fromRGB(92,121,83))
local supplies=setmetatable({},{__mode="k"})
for i=1,4 do
 local p=part("Supply cache "..i,Vector3.new(4,2,4),center+Vector3.new((i%2==0 and 1 or -1)*60,1,(i<=2 and -1 or 1)*65),Color3.fromRGB(189,146,77));local last=setmetatable({},{__mode="k"})
 prompt(p,"Collect supply",function(pl) local now=os.clock();if now-(last[pl] or -math.huge)<20 then return end;last[pl]=now;supplies[pl]=math.min(6,(supplies[pl] or 0)+1);pl:SetAttribute("Supplies",supplies[pl]) end)
end
local med=part("First aid",Vector3.new(5,2,5),center+Vector3.new(0,1,80),Color3.fromRGB(79,160,116))
prompt(med,"Use supply",function(pl) local rr,h=root(pl);if rr and h and (supplies[pl] or 0)>0 and h.Health<h.MaxHealth then supplies[pl]-=1;pl:SetAttribute("Supplies",supplies[pl]);h.Health=math.min(h.MaxHealth,h.Health+35) end end)
local rng=Random.new();local enemies={}
for i=1,8 do local p=part("Wanderer",Vector3.new(3,4,3),center+Vector3.new(rng:NextNumber(-65,65),2,rng:NextNumber(-60,60)),Color3.fromRGB(155,102,82));p.CanCollide=false;enemies[p]={next=0} end
local ticks=0
while world.Parent do
 local dt=math.min(task.wait(.2),.3);ticks+=dt;Lighting.ClockTime=(Lighting.ClockTime+dt*.05)%24;local night=Lighting.ClockTime<6 or Lighting.ClockTime>=19
 for p,v in pairs(enemies) do
  local target,dist=nil,night and 70 or 40
  for _,pl in ipairs(Players:GetPlayers()) do local rr,h=root(pl);if rr and (rr.Position-center).Magnitude<100 then local d=(rr.Position-p.Position).Magnitude;if d<dist then target={r=rr,h=h};dist=d end end end
  if target then
   local delta=Vector3.new(target.r.Position.X-p.Position.X,0,target.r.Position.Z-p.Position.Z)
   if dist>4 and delta.Magnitude>.1 then local step=delta.Unit*math.min((night and 11 or 6)*dt,delta.Magnitude);local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={p,target.r.Parent};if not workspace:Raycast(p.Position,step,params) then p.Position+=step end
   elseif os.clock()>=v.next then v.next=os.clock()+1.2;target.h:TakeDamage(night and 16 or 8) end
  end
 end
 if ticks>=30 then ticks=0;for _,pl in ipairs(Players:GetPlayers()) do local rr=root(pl);if rr and (rr.Position-center).Magnitude<100 then stat(pl,"SurvivalTicks").Value+=1 end end end
end
