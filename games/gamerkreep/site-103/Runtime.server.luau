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
local center=Vector3.new(148.853,1,460.147)
local function at(x,y,z) return center+Vector3.new(x,y,z) end
local clearance=setmetatable({},{__mode="k"});local scans=setmetatable({},{__mode="k"})
local choice=part("Security desk",Vector3.new(5,2,4),at(0,1,0),Color3.fromRGB(65,105,156));label(choice,"Get session clearance")
prompt(choice,"Request clearance",function(p) clearance[p]=true;p:SetAttribute("Clearance",1) end)
local door=part("New access gate",Vector3.new(8,8,1),at(0,4,12),Color3.fromRGB(87,113,139));local base=door.CFrame;local busy=false
local reader=part("Access reader",Vector3.new(2,2,2),at(5,1.5,8),Color3.fromRGB(61,153,121))
prompt(reader,"Open gate",function(p) if not clearance[p] or busy then return end;busy=true;door.CanCollide=false;local t=TweenService:Create(door,TweenInfo.new(.7),{CFrame=base*CFrame.new(0,9,0)});t:Play();task.wait(6);local back=TweenService:Create(door,TweenInfo.new(.7),{CFrame=base});back:Play();back.Completed:Wait();door.CanCollide=true;busy=false end)
for i,p0 in ipairs({at(-8,1,-8),at(8,1,-8),at(0,1,20)}) do
 local p=part("Diagnostics "..i,Vector3.new(3,2,3),p0,Color3.fromRGB(83,175,155));label(p,"Scan "..i)
 prompt(p,"Scan",function(pl) if not clearance[pl] then return end;local s=scans[pl] or {};scans[pl]=s;if s[i] then return end;s[i]=true;stat(pl,"Scans").Value+=1;if stat(pl,"Scans").Value==3 then stat(pl,"Complete").Value=1 end end)
end
