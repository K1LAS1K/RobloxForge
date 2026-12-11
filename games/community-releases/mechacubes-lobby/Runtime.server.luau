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
local center=Vector3.new(33.384,41,-10)
part("New hub deck",Vector3.new(75,2,75),center-Vector3.new(0,1,0),Color3.fromRGB(67,86,107))
local board=label(part("Match status",Vector3.new(8,3,1),center+Vector3.new(0,3,-14),Color3.fromRGB(66,100,139)),"Join queue")
local queue={};local votes={};local deadline=nil
local function display()
 local n=0;for _ in pairs(queue) do n+=1 end
 local counts={0,0};for p,v in pairs(votes) do if queue[p] then counts[v]+=1 end end
 board.Text=("Ready %d | Basic %d | Desert %d | %s"):format(n,counts[1],counts[2],deadline and math.ceil(math.max(0,deadline-os.clock())).."s" or "Waiting")
end
prompt(part("Ready",Vector3.new(6,1,6),center+Vector3.new(-10,.5,0),Color3.fromRGB(75,160,116)),"Toggle ready",function(p) if queue[p] then queue[p]=nil else queue[p]=true end;display() end)
for i=1,2 do prompt(part(i==1 and "Basic Breeze" or "Desert Oasis",Vector3.new(6,1,6),center+Vector3.new((i-1.5)*16,.5,12),Color3.fromRGB(68,133,176)),"Vote",function(p) if queue[p] then votes[p]=i;display() end end) end
Players.PlayerRemoving:Connect(function(p) queue[p]=nil;votes[p]=nil end)
while world.Parent do task.wait(.5);local n=0;for _ in pairs(queue) do n+=1 end
 if n>=2 and not deadline then deadline=os.clock()+10 elseif n<2 then deadline=nil end
 if deadline and os.clock()>=deadline then local counts={0,0};for p in pairs(queue) do if votes[p] then counts[votes[p]]+=1 end;stat(p,"ReadyMatches").Value+=1 end;board.Text=counts[2]>counts[1] and "Selected Desert Oasis" or "Selected Basic Breeze";queue={};votes={};deadline=nil;task.wait(3) end;display()
end
