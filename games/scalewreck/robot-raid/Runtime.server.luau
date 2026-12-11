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
local rng=Random.new();local bots={};local wave=0;local count=0
local center=Vector3.new(-175,8,34)
local board=part("Wave status",Vector3.new(6,2,1),Vector3.new(-175,10,14),Color3.fromRGB(61,89,125));local text=label(board,"Waiting")
local function remove(p) if bots[p] then bots[p]=nil;count-=1;p:Destroy() end end
local function setup(pl)
 stat(pl,"Hits");stat(pl,"Robots")
 local function give(c)
  local h=c:WaitForChild("Humanoid",10);local bag=pl:WaitForChild("Backpack",10)
  if not h or not bag or pl.Character~=c then return end
  local tool=Instance.new("Tool");tool.Name="Practice Blaster";tool.RequiresHandle=false;tool.CanBeDropped=false
  local last=-math.huge
  tool.Activated:Connect(function()
   local r=root(pl);local now=os.clock()
   if not r or tool.Parent~=c or pl.Character~=c or now-last<.45 then return end
   last=now;local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c}
   local hit=workspace:Raycast(r.Position+Vector3.new(0,1,0),r.CFrame.LookVector*80,params)
   local bot=hit and bots[hit.Instance]
   if bot then stat(pl,"Hits").Value+=1;bot.hp-=25;if bot.hp<=0 then stat(pl,"Robots").Value+=1;remove(hit.Instance) end end
  end)
  tool.Parent=bag
 end
 pl.CharacterAdded:Connect(give);if pl.Character then task.spawn(give,pl.Character) end
end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
local function eligible()
 local a={};for _,p in ipairs(Players:GetPlayers()) do local r,h=root(p);if r and math.abs(r.Position.X-center.X)<18 and math.abs(r.Position.Z-center.Z)<23 and math.abs(r.Position.Y-center.Y)<12 then table.insert(a,{r=r,h=h}) end end;return a
end
local nextWave=0
while world.Parent do
 local dt=math.min(task.wait(.15),.3);local now=os.clock();local targets=eligible()
 if #targets==0 then for p in pairs(bots) do remove(p) end;wave=0;nextWave=now+3;text.Text="Enter factory room"
 else
  if count==0 and now>=nextWave then
   wave+=1;local n=math.min(4+wave,14)
   for i=1,n do local p=part("Robot",Vector3.new(3,3,3),center+Vector3.new(rng:NextNumber(-14,14),0,rng:NextNumber(-19,19)),Color3.fromRGB(225,99,76));p.CanCollide=false;p.CanTouch=false;bots[p]={hp=math.min(50+wave*10,250),attack=0,born=now};count+=1 end
  end
  for p,b in pairs(bots) do
   if now-b.born>100 then remove(p) else
    local target,dist=nil,math.huge;for _,t in ipairs(targets) do local d=(t.r.Position-p.Position).Magnitude;if d<dist then target,dist=t,d end end
    if target then
     if dist>4 then local d=Vector3.new(target.r.Position.X-p.Position.X,0,target.r.Position.Z-p.Position.Z);if d.Magnitude>.1 then local step=d.Unit*math.min(7*dt,d.Magnitude);local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={world,target.r.Parent};if not workspace:Raycast(p.Position,step,params) then p.Position+=step end end
     elseif now>=b.attack then b.attack=now+1;target.h:TakeDamage(10) end
    end
   end
  end
  if count==0 then if nextWave<=now then nextWave=now+4 end;text.Text=("Wave %d complete"):format(wave) else text.Text=("Wave %d | %d robots"):format(wave,count) end
 end
end
