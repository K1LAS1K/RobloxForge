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
local TweenService=game:GetService("TweenService")
part("New deck",Vector3.new(118,1,36),Vector3.new(207,-8.75,0),Color3.fromRGB(47,61,79))
for _,z in ipairs({-19,19}) do part("Hull",Vector3.new(118,12,1),Vector3.new(207,-2,z),Color3.fromRGB(65,83,104)) end
local left=part("Airlock left",Vector3.new(1,10,8),Vector3.new(220,-3,-4),Color3.fromRGB(94,139,163))
local right=part("Airlock right",Vector3.new(1,10,8),Vector3.new(220,-3,4),Color3.fromRGB(94,139,163))
local bases={left.CFrame,right.CFrame};local tweens={};local opened=false
local visited=setmetatable({},{__mode="k"})
for i=1,4 do
 local p=part("Diagnostics "..i,Vector3.new(4,3,3),Vector3.new(167+i*20,-6,i%2==0 and 12 or -12),Color3.fromRGB(71,180,158));label(p,"Scan station "..i)
 prompt(p,"Scan",function(pl)
  local s=visited[pl] or {};visited[pl]=s;if s[i] then return end;s[i]=true;stat(pl,"Scans").Value+=1
  if stat(pl,"Scans").Value==4 then stat(pl,"Complete").Value=1 end
 end)
end
while world.Parent do
 local occupied=false
 for _,p in ipairs(Players:GetPlayers()) do local rr=root(p);if rr and (rr.Position-Vector3.new(220,-3,0)).Magnitude<13 then occupied=true;break end end
 if opened~=occupied then
  opened=occupied
  for i,p in ipairs({left,right}) do
   if tweens[i] then tweens[i]:Cancel() end
   if opened then p.CanCollide=false end
   local t=TweenService:Create(p,TweenInfo.new(.65),{CFrame=bases[i]*CFrame.new(0,0,opened and (i==1 and -8 or 8) or 0)});tweens[i]=t
   t.Completed:Once(function(state) if tweens[i]==t and not opened and state==Enum.PlaybackState.Completed then p.CanCollide=true end end);t:Play()
  end
 end
 task.wait(.2)
end
