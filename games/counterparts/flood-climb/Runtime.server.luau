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
local water=part("Rising water",Vector3.new(82,1,82),Vector3.new(0,-2,10),Color3.fromRGB(49,139,206));water.Transparency=.4;water.CanCollide=false
local board=part("Course status",Vector3.new(8,3,1),Vector3.new(0,3,-25),Color3.fromRGB(63,97,133));local text=label(board,"Flood course")
for i=1,10 do
 local x=(i%2==0 and 5 or -5);local z=-16+i*5
 part("Step "..i,Vector3.new(11,1,7),Vector3.new(x,2+i*2,z),Color3.fromRGB(93,127,151))
end
local finish=part("Finish",Vector3.new(16,1,12),Vector3.new(0,24,40),Color3.fromRGB(68,171,119))
local active={};local done={};local bridges={};local round=0;local running=false
local function clear(p) local list=bridges[p] or {};for _,v in ipairs(list) do v:Destroy() end;bridges[p]=nil end
local function give(p,c)
 local bag=p:WaitForChild("Backpack",10);if not bag or p.Character~=c then return end
 local tool=Instance.new("Tool");tool.Name="Temporary step";tool.RequiresHandle=false;tool.CanBeDropped=false;local last=-math.huge
 tool.Activated:Connect(function()
  local r=root(p);local now=os.clock();if not running or active[p]~=c or p.Character~=c or tool.Parent~=c or not r or now-last<2 then return end;last=now
  local list=bridges[p] or {};bridges[p]=list
  while #list>=3 do table.remove(list,1):Destroy() end
  local v=part("Temporary step",Vector3.new(6,.5,6),r.Position-Vector3.new(0,3,0)+r.CFrame.LookVector*5,Color3.fromRGB(130,217,235));v.Transparency=.3;table.insert(list,v)
  task.delay(8,function() if v.Parent then v:Destroy() end end)
 end)
 tool.Parent=bag
end
local function setup(p) p.CharacterAdded:Connect(function(c) clear(p);give(p,c) end);if p.Character then task.spawn(give,p,p.Character) end end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
Players.PlayerRemoving:Connect(function(p) clear(p);active[p]=nil;done[p]=nil end)
prompt(finish,"Finish",function(p) if running and active[p]==p.Character and not done[p] then done[p]=true;stat(p,"Escapes").Value+=1;p.Character:PivotTo(CFrame.new(0,4,-32)) end end)
while world.Parent do
 running=false;water.Position=Vector3.new(0,-2,10);text.Text="Next round in 10 seconds";task.wait(10)
 active={};done={};round+=1
 for _,p in ipairs(Players:GetPlayers()) do local r=root(p);if r then active[p]=p.Character;r.CFrame=CFrame.new(0,4,-22);clear(p) end end
 running=true
 for i=1,100 do
  local height=-2+i*.24;water.Position=Vector3.new(0,height,10);text.Text=("Round %d | Water %.0f"):format(round,height)
  for p,c in pairs(active) do local r,hum=root(p);if r and p.Character==c and not done[p] and r.Position.Y<height+1 and math.abs(r.Position.Z-10)<41 and math.abs(r.Position.X)<41 then hum:TakeDamage(20) end end
  task.wait(.5)
 end
 for p in pairs(active) do clear(p);local r=root(p);if r then r.CFrame=CFrame.new(0,4,-32) end end
end
