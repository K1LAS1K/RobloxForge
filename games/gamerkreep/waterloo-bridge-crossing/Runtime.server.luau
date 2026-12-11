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
local centers={Vector3.new(1010,4,1570),Vector3.new(1080,4,1100),Vector3.new(1080,4,580)}
local teams={};local points={};local scores={1000,1000};local round=0;local locked=false
local colors={Color3.fromRGB(202,80,75),Color3.fromRGB(70,135,205)}
for i,c in ipairs(centers) do
 part("New connecting deck",Vector3.new(170,2,200),c-Vector3.new(0,1,0),Color3.fromRGB(100,118,98))
 local p=part("Relay "..i,Vector3.new(8,1,8),c+Vector3.new(0,.5,0),Color3.fromRGB(130,130,130));local text=label(p,"Neutral relay");points[i]={p=p,text=text,owner=0}
 prompt(p,"Capture",function(pl) if locked or not teams[pl] then return end;local v=points[i];v.owner=teams[pl];v.p.Color=colors[v.owner];v.text.Text=v.owner==1 and "Red relay" or "Blue relay" end)
 for j,d in ipairs(centers) do if j~=i then local q=part("Travel to relay "..j,Vector3.new(5,1,5),c+Vector3.new((j-2)*8,.5,-12),Color3.fromRGB(73,132,166));prompt(q,"Travel",function(pl) pl.Character:PivotTo(CFrame.new(d+Vector3.new(0,4,-12))) end) end end
end
local board=label(part("Ticket board",Vector3.new(8,3,1),centers[1]+Vector3.new(0,3,-20),Color3.fromRGB(45,75,104)),"Join a team")
for i=1,2 do local p=part("Join "..i,Vector3.new(5,1,5),centers[1]+Vector3.new((i==1 and -1 or 1)*15,.5,-20),colors[i]);prompt(p,"Join",function(pl) if not teams[pl] then teams[pl]=i;pl:SetAttribute("RelayTeam",i) end end) end
Players.PlayerRemoving:Connect(function(p) teams[p]=nil end)
while world.Parent do
 task.wait(1);local has={false,false};for _,t in pairs(teams) do has[t]=true end
 if has[1] and has[2] then
  for _,p in ipairs(points) do if p.owner~=0 then scores[3-p.owner]=math.max(0,scores[3-p.owner]-5) end end
  if scores[1]==0 or scores[2]==0 then
   locked=true;local winner=scores[1]>scores[2] and 1 or 2;for p,t in pairs(teams) do if t==winner and scores[1]~=scores[2] then stat(p,"Wins").Value+=1 end end
   board.Text="Round finished";task.wait(5);scores={1000,1000};round+=1;for _,v in ipairs(points) do v.owner=0;v.p.Color=Color3.fromRGB(130,130,130);v.text.Text="Neutral relay" end;locked=false
  end
 end
 board.Text=("Round %d | Red %d | Blue %d"):format(round+1,scores[1],scores[2])
end
