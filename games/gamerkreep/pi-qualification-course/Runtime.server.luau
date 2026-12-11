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
local checkpoints={{57.5,1,-247.5},{57.5,1,-333},{57.5,1,-418.5},{57.5,42,-529},{57.5,42,-624.5},{57.5,42,-750.5},{57.5,42,-851},{57.5,42,-951.5}}
local states={}
local function point(i) local p=checkpoints[i];return Vector3.new(p[1],p[2],p[3]) end
local function reset(pl) states[pl]={next=1,start=0,last=1};pl:SetAttribute("Checkpoint",0) end
local function setup(pl)
 reset(pl);pl.CharacterAdded:Connect(function(c) local s=states[pl];if not s then return end;local rr=c:WaitForChild("HumanoidRootPart",10);if rr and pl.Character==c then rr.CFrame=CFrame.new(point(s.last)+Vector3.new(0,4,0)) end end)
end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
for i=1,#checkpoints-1 do
 local a,b=point(i),point(i+1)
 -- New side access at x+15 avoids the original incomplete obstacle paths.
 local x=a.X+17;local z=(a.Z+b.Z)/2
 part("Side route",Vector3.new(6,1,math.abs(a.Z-b.Z)+8),Vector3.new(x,a.Y-.5,z),Color3.fromRGB(65,105,137))
 for _,v in ipairs({a,b}) do part("Connector",Vector3.new(23,1,6),Vector3.new(v.X+8.5,v.Y-.5,v.Z),Color3.fromRGB(65,105,137)) end
 if b.Y>a.Y then
  local ladder=Instance.new("TrussPart");ladder.Size=Vector3.new(2,b.Y-a.Y+2,2);ladder.Anchored=true;ladder.Position=Vector3.new(x,(a.Y+b.Y)/2,b.Z);ladder.Parent=world
  part("Upper landing",Vector3.new(8,1,8),Vector3.new(x,b.Y-.5,b.Z),Color3.fromRGB(65,105,137))
 end
end
for i=1,#checkpoints do
 local q=part("Checkpoint "..i,Vector3.new(5,1,5),point(i)+Vector3.new(0,.5,0),Color3.fromRGB(66,170,116));label(q,i==1 and "Start timer" or i==#checkpoints and "Finish" or "Checkpoint "..i)
 prompt(q,"Record",function(pl)
  local s=states[pl];if not s or s.next~=i then return end
  if i==1 then s.start=os.clock() end;s.last=i;s.next=i+1;pl:SetAttribute("Checkpoint",i)
  if i==#checkpoints then local ms=math.floor((os.clock()-s.start)*1000);local best=stat(pl,"BestMs");if best.Value==0 or ms<best.Value then best.Value=ms end;stat(pl,"Finishes").Value+=1;reset(pl);pl.Character:PivotTo(CFrame.new(point(1)+Vector3.new(0,4,0))) end
 end)
end
