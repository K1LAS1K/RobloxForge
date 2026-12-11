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
local rng=Random.new();local bots={};local count=0;local wave=0;local integrity=100;local nextWave=0
part("Bridge",Vector3.new(35,2,100),Vector3.new(0,1,8),Color3.fromRGB(100,119,140))
local line=part("Defense line",Vector3.new(36,.4,3),Vector3.new(0,2.2,-22),Color3.fromRGB(65,182,130))
local text=label(line,"Protect the line")
local function remove(p)
 if not bots[p] then return end
 bots[p]=nil;count-=1;p:Destroy()
end
local function setup(pl)
 stat(pl,"Points")
 local function give(c)
  local bag=pl:WaitForChild("Backpack",10);if not bag or pl.Character~=c then return end
  local t=Instance.new("Tool");t.Name="Defense blaster";t.RequiresHandle=false;t.CanBeDropped=false;local last=-math.huge
  t.Activated:Connect(function()
   local r=root(pl);local now=os.clock();if not r or t.Parent~=c or pl.Character~=c or now-last<.4 then return end;last=now
   local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c}
   local hit=workspace:Raycast(r.Position+Vector3.new(0,1,0),r.CFrame.LookVector*90,params);local b=hit and bots[hit.Instance];if not b then return end
   local damage=math.min(25,b.hp);b.hp-=damage;b.contributions[pl]=(b.contributions[pl] or 0)+damage
   if b.hp<=0 then for p,d in pairs(b.contributions) do if p.Parent==Players then stat(p,"Points").Value+=math.ceil(10*d/b.max) end end;remove(hit.Instance) end
  end)
  t.Parent=bag
 end
 pl.CharacterAdded:Connect(give);if pl.Character then task.spawn(give,pl.Character) end
end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
Players.PlayerRemoving:Connect(function(p) for _,b in pairs(bots) do b.contributions[p]=nil end end)
while world.Parent do
 local dt=math.min(task.wait(.12),.25);local now=os.clock()
 if #Players:GetPlayers()==0 or integrity<=0 then
  for p in pairs(bots) do remove(p) end;wave=0;integrity=100;nextWave=now+5
 end
 if count==0 and #Players:GetPlayers()>0 and now>=nextWave then
  wave+=1
  for i=1,math.min(3+wave,18) do
   local hp=math.min(50+wave*10,220);local p=part("Robot",Vector3.new(3,4,3),Vector3.new(rng:NextNumber(-14,14),4,45+i*.4),Color3.fromRGB(218,104,74));p.CanCollide=false
   bots[p]={hp=hp,max=hp,contributions={}};count+=1
  end
 end
 for p,v in pairs(bots) do p.Position-=Vector3.new(0,0,dt*math.min(6+wave*.3,12));if p.Position.Z<=-22 then integrity=math.max(0,integrity-10);remove(p) end end
 if count==0 and nextWave<=now then nextWave=now+5 end
 text.Text=("Wave %d | Robots %d | Defense %d"):format(wave,count,integrity)
end
