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
local lobby=Vector3.new(34.9,149,-865.5)
local center=Vector3.new(0,150,-590)
local platform=part("Practice arena",Vector3.new(100,2,100),center-Vector3.new(0,2,0),Color3.fromRGB(63,87,108))
local board=part("Round board",Vector3.new(12,3,1),Vector3.new(34.9,150,-882),Color3.fromRGB(51,90,130));local text=label(board,"Vote for a round")
local modes={"Hill","Collect","Race"};local votes={};local pads={}
for i,name in ipairs(modes) do local p=workspace.RecoveredGeometry:FindFirstChild("VotePad"..i);label(p,name);prompt(p,"Vote",function(pl) votes[pl]=i end) end
local arenaBoard=part("Arena board",Vector3.new(12,3,1),center+Vector3.new(0,4,-46),Color3.fromRGB(51,90,130));local arenaText=label(arenaBoard,"Waiting")
local hill=part("Hill",Vector3.new(14,.4,14),center-Vector3.new(0,.8,0),Color3.fromRGB(218,178,74))
local score,active={},{};local roundMode,roundLive=1,false;local pickups={};local rng=Random.new()
for i=1,8 do
 local p=part("Token "..i,Vector3.new(2,2,2),center+Vector3.new((i%4-1.5)*18,1,math.floor((i-1)/4)*30-15),Color3.fromRGB(73,206,151));p.CanCollide=false;pickups[i]=p
 prompt(p,"Collect",function(pl) if roundLive and roundMode==2 and active[pl]==pl.Character and p.Transparency==0 then score[pl]+=1;p.Transparency=1;task.delay(5,function() if p.Parent then p.Transparency=0 end end) end end)
end
local gates={}
for i=1,5 do
 local p=part("Gate "..i,Vector3.new(9,1,9),center+Vector3.new(i%2==0 and 12 or -12,-.5,(i-3)*14),Color3.fromRGB(73,146,202));gates[i]=p;label(p,"Gate "..i)
 p.Touched:Connect(function(hit)
  local c=hit:FindFirstAncestorOfClass("Model");local pl=c and Players:GetPlayerFromCharacter(c)
  if roundLive and roundMode==3 and pl and active[pl]==c and score[pl]==i-1 then score[pl]=i end
 end)
end
Players.PlayerRemoving:Connect(function(p) votes[p]=nil;active[p]=nil;score[p]=nil end)
local function status(s) text.Text=s;arenaText.Text=s end
while world.Parent do
 while #Players:GetPlayers()==0 do task.wait(1) end
 for t=15,1,-1 do status("Vote: "..t);task.wait(1) end
 local counts={0,0,0};for p,i in pairs(votes) do if p.Parent==Players then counts[i]+=1 end end
 roundMode=1;for i=2,3 do if counts[i]>counts[roundMode] then roundMode=i end end
 active={};score={}
 for i,p in ipairs(Players:GetPlayers()) do local rr=root(p);if rr then active[p]=p.Character;score[p]=0;rr.CFrame=CFrame.new(center+Vector3.new((i%7-3)*6,4,-40)) end end
 for _,p in ipairs(pickups) do p.Transparency=roundMode==2 and 0 or 1 end
 roundLive=true
 for t=60,1,-1 do
  local leader,high=nil,-1
  for p,c in pairs(active) do local rr=root(p);if p.Character==c and rr then
   if roundMode==1 and (Vector3.new(rr.Position.X,center.Y,rr.Position.Z)-center).Magnitude<7 and math.abs(rr.Position.Y-center.Y)<8 then score[p]+=1 end
   if score[p]>high then leader=p;high=score[p] end
  end end
  status(("%s | %ds | best %d"):format(modes[roundMode],t,math.max(0,high)));task.wait(1)
 end
 roundLive=false;local high=-1;local winners={}
 for p,n in pairs(score) do if p.Parent==Players then if n>high then high=n;winners={p} elseif n==high then table.insert(winners,p) end end end
 if high>0 then for _,p in ipairs(winners) do stat(p,"Wins").Value+=1 end end
 status("Round complete");for p in pairs(active) do local rr=root(p);if rr then rr.CFrame=CFrame.new(lobby) end end
 task.wait(5)
end
