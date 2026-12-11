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
local Teams=game:GetService("Teams")
local teams={};local colors={BrickColor.new("Bright red"),BrickColor.new("Bright blue")};local scores={0,0}
for i=1,2 do local t=Instance.new("Team");t.Name=i==1 and "Red" or "Blue";t.TeamColor=colors[i];t.AutoAssignable=false;t.Parent=Teams;teams[i]=t end
local points={}
for i=1,3 do
 local x=(i-2)*55;local p=part("Objective "..i,Vector3.new(14,1,14),Vector3.new(x,12.5,0),Color3.fromRGB(130,130,130));points[i]={p=p,text=label(p,"Neutral"),owner=0,progress=0}
 for _,z in ipairs({-25,25}) do part("Cover",Vector3.new(20,5,2),Vector3.new(x,14.5,z),Color3.fromRGB(112,100,83)) end
end
for i=1,2 do
 local p=part("Join "..teams[i].Name,Vector3.new(7,1,7),Vector3.new((i-1.5)*18,12.5,-100),colors[i].Color)
 prompt(p,"Join",function(pl) if pl.Team then return end;pl.Team=teams[i];pl.Neutral=false;pl.Character:PivotTo(CFrame.new(0,16,i==1 and -65 or 65)) end)
end
local text=label(part("Score",Vector3.new(10,3,1),Vector3.new(0,15,-88),Color3.fromRGB(60,86,113)),"Join a team")
local function index(p) if p.Team==teams[1] then return 1 elseif p.Team==teams[2] then return 2 end end
while world.Parent do
 task.wait(1)
 local has={false,false};for _,p in ipairs(Players:GetPlayers()) do local t=index(p);if t then has[t]=true end end
 if has[1] and has[2] then
  for _,v in ipairs(points) do
   local n={0,0};for _,p in ipairs(Players:GetPlayers()) do local t=index(p);local rr=root(p);if rr and t and (rr.Position-v.p.Position).Magnitude<10 then n[t]+=1 end end
   if n[1]>0 and n[2]==0 then v.progress=math.min(5,v.progress+1) elseif n[2]>0 and n[1]==0 then v.progress=math.max(-5,v.progress-1) end
   if v.progress==5 then v.owner=1 elseif v.progress==-5 then v.owner=2 end
   v.p.Color=v.owner==0 and Color3.fromRGB(130,130,130) or colors[v.owner].Color
   v.text.Text=("Control %d | %d"):format(v.owner,v.progress)
   if v.owner~=0 then scores[v.owner]+=1 end
  end
  if scores[1]>=100 or scores[2]>=100 then local winner=scores[1]>scores[2] and 1 or 2;for _,p in ipairs(Players:GetPlayers()) do if index(p)==winner and scores[1]~=scores[2] then stat(p,"Wins").Value+=1 end end;text.Text="Round complete";task.wait(5);scores={0,0};for _,v in ipairs(points) do v.owner=0;v.progress=0;v.p.Color=Color3.fromRGB(130,130,130);v.text.Text="Neutral" end end
 end
 text.Text=("Red %d | Blue %d"):format(scores[1],scores[2])
end
