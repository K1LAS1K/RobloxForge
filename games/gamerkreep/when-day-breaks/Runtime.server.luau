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
local Lighting=game:GetService("Lighting");Lighting.ClockTime=13
local center=Vector3.new(-47.929,4,62)
local shelters={}
for i=1,4 do
 local x=-48+i*22;local z=62+(i%2==0 and 12 or -12)
 local p=part("Shelter roof",Vector3.new(15,1,15),Vector3.new(x,9,z),Color3.fromRGB(77,96,114));shelters[i]=Vector3.new(x,1,z)
 for _,dx in ipairs({-6,6}) do part("Pillar",Vector3.new(1,8,1),Vector3.new(x+dx,4,z),Color3.fromRGB(93,113,130)) end
 local q=part("Checkpoint "..i,Vector3.new(5,.3,5),shelters[i],Color3.fromRGB(76,174,129));label(q,"Shelter "..i)
 prompt(q,"Record checkpoint",function(pl) local progress=pl:GetAttribute("ShelterProgress") or 0;if i==progress+1 then pl:SetAttribute("ShelterProgress",i);if i==4 then stat(pl,"Survivals").Value+=1 end end end)
end
local spawnRoof=part("Starting shade",Vector3.new(15,1,20),Vector3.new(-47.929,13,62),Color3.fromRGB(77,96,114))
local exposure={}
local function setup(p) p.CharacterAdded:Connect(function() exposure[p]=0;p:SetAttribute("Exposure",0);p:SetAttribute("ShelterProgress",0) end);exposure[p]=0 end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
Players.PlayerRemoving:Connect(function(p) exposure[p]=nil end)
while world.Parent do
 task.wait(.25)
 for _,p in ipairs(Players:GetPlayers()) do local rr,hum=root(p)
  if rr then
   local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={p.Character}
   local head=p.Character:FindFirstChild("Head");local start=head and head.Position or rr.Position
   local sunlight=workspace:Raycast(start,Lighting:GetSunDirection()*300,params)==nil
   local v=math.clamp((exposure[p] or 0)+(sunlight and 3 or -6),0,100);exposure[p]=v;p:SetAttribute("Exposure",v)
   if v>=100 then hum:TakeDamage(12) end
  end
 end
end
