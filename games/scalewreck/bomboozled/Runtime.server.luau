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
local rng=Random.new()
local board=part("Lobby status",Vector3.new(8,2,1),Vector3.new(2,37,-5),Color3.fromRGB(50,90,125))
local lobbyText=label(board,"Waiting for 2 players")
local arenaBoard=part("Arena status",Vector3.new(8,2,1),Vector3.new(2,2,-50),Color3.fromRGB(50,90,125))
local arenaText=label(arenaBoard,"Waiting")
local function status(s) lobbyText.Text=s;arenaText.Text=s end
for _,x in ipairs({-25,0,25}) do for _,z in ipairs({-18,18}) do part("New cover",Vector3.new(6,5,6),Vector3.new(x,2,z),Color3.fromRGB(124,132,141)) end end
local function available() local a={};for _,p in ipairs(Players:GetPlayers()) do if root(p) then table.insert(a,p) end end;return a end
local function setHolder(p,enabled)
 local c=p and p.Character;if not c then return end
 local old=c:FindFirstChild("ForgeTag");if old then old:Destroy() end
 if enabled then local h=Instance.new("Highlight");h.Name="ForgeTag";h.FillColor=Color3.fromRGB(250,100,60);h.OutlineColor=Color3.new(1,1,1);h.Parent=c end
end
while world.Parent do
 while #available()<2 do status("Waiting for 2 players");task.wait(1) end
 for t=15,1,-1 do status("Intermission "..t);task.wait(1) end
 local active={};local all=available()
 for i,p in ipairs(all) do local r=root(p);if r then local angle=i*math.pi*2/#all;r.CFrame=CFrame.new(2+38*math.cos(angle),4,3.5+38*math.sin(angle));active[p]=p.Character end end
 local function live()
  local a={};for p,c in pairs(active) do local r=root(p);if p.Parent~=Players or p.Character~=c or not r or r.Position.Y< -12 or r.Position.Y>30 then active[p]=nil;setHolder(p,false) else table.insert(a,p) end end;return a
 end
 while #live()>1 do
  local a=live();local holder=a[rng:NextInteger(1,#a)];setHolder(holder,true)
  local deadline=os.clock()+25;local nextTag=os.clock()+1
  while os.clock()<deadline do
   a=live();if #a<=1 then break end
   if not active[holder] then setHolder(holder,false);holder=a[rng:NextInteger(1,#a)];setHolder(holder,true);nextTag=os.clock()+1 end
   local r=root(holder)
   if r and os.clock()>=nextTag then
    for _,p in ipairs(a) do if p~=holder then local other=root(p);if other and (r.Position-other.Position).Magnitude<=5 then setHolder(holder,false);holder=p;setHolder(holder,true);nextTag=os.clock()+1.2;break end end end
   end
   status(("Tagged: %s | %ds | %d left"):format(holder.Name,math.max(0,math.ceil(deadline-os.clock())),#a))
   task.wait(.15)
  end
  setHolder(holder,false)
  if #live()>1 and active[holder] then local _,h=root(holder);active[holder]=nil;if h then h.Health=0 end;task.wait(1) end
 end
 local a=live();if #a==1 then stat(a[1],"Wins").Value+=1;status(a[1].Name.." wins!") else status("No winner") end
 task.wait(3)
 for _,p in ipairs(all) do setHolder(p,false);local r=root(p);if r then r.CFrame=CFrame.new(2,39,3.5) end end
end
