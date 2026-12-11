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
local start=part("Travel board",Vector3.new(7,2,6),Vector3.new(0,1,-15),Color3.fromRGB(67,108,144));label(start,"Choose a platform to teleport")
local levels={}
for i=1,4 do
 local p=part("Platform "..i,Vector3.new(10,1,10),Vector3.new(-30+i*12,i*3,10),Color3.fromRGB(82,140,167));levels[i]=p
 local q=part("Destination "..i,Vector3.new(5,1,5),Vector3.new((i-2.5)*7,.5,-7),Color3.fromRGB(64,158,119));prompt(q,"Travel",function(pl) local rr=root(pl);if rr then pl.Character:PivotTo(CFrame.new(p.Position+Vector3.new(0,4,0)));rr.AssemblyLinearVelocity=Vector3.zero end end)
 prompt(p,"Return",function(pl,rr) pl.Character:PivotTo(CFrame.new(0,4,-20));rr.AssemblyLinearVelocity=Vector3.zero end)
end
for i=1,4 do
 local p=part("Moving panel",Vector3.new(7,1,7),Vector3.new((i-2.5)*10,1,35),Color3.fromRGB(199,158,74))
 local tween=TweenService:Create(p,TweenInfo.new(3+i*.4,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=p.Position+Vector3.new(0,5,0)});tween:Play()
end
