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
local start=Vector3.new(4340,2,-1370)
local stages={};local states={}
local function state(p) if not states[p] then states[p]={next=1,start=0,key=false} end;return states[p] end
for i=1,7 do
 local c=start+Vector3.new(0,(i-1)*45,0);stages[i]=c
 part("New landing",Vector3.new(25,1,25),c-Vector3.new(0,1,0),Color3.fromRGB(92,109,129))
 local k=part("Key "..i,Vector3.new(3,2,3),c+Vector3.new(-7,1,0),Color3.fromRGB(232,187,74));label(k,"Key "..i)
 prompt(k,"Collect key",function(p) local s=state(p);if s.next==i then if i==1 and s.start==0 then s.start=os.clock() end;s.key=true end end)
 local gate=part("Gate "..i,Vector3.new(5,5,2),c+Vector3.new(7,2,0),Color3.fromRGB(75,148,194));label(gate,i==7 and "Finish" or "Unlock next floor")
 prompt(gate,"Unlock",function(p) local s=state(p);if s.next~=i or not s.key then return end;s.key=false;s.next+=1
 if i==7 then local ms=math.floor((os.clock()-s.start)*1000);local best=stat(p,"BestMs");if best.Value==0 or ms<best.Value then best.Value=ms end;stat(p,"Finishes").Value+=1;states[p]=nil;p.Character:PivotTo(CFrame.new(start+Vector3.new(0,4,0))) else p.Character:PivotTo(CFrame.new(stages[i+1]+Vector3.new(0,4,0))) end end)
end
local function setup(p) p.CharacterAdded:Connect(function(c) local s=state(p);local rr=c:WaitForChild("HumanoidRootPart",10);if rr and p.Character==c then rr.CFrame=CFrame.new(stages[math.min(s.next,#stages)]+Vector3.new(0,4,0)) end end) end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
