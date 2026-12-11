-- Original RobloxForge sample; no external assets or dependencies.
local Players=game:GetService("Players")
local world=Instance.new("Folder");world.Name="ForgeDemo";world.Parent=workspace
local function part(name,size,pos,color,parent)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos;p.Color=color;p.Parent=parent or world;return p
end
local function label(p,msg)
 local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(280,70);g.StudsOffset=Vector3.new(0,3,0);g.MaxDistance=80;g.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(18,28,45);t.TextColor3=Color3.new(1,1,1);t.TextWrapped=true;t.TextScaled=true;t.Text=msg;t.Parent=g;return t
end
local function root(p)
 local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 if r and h and h.Health>0 then return r end
end
local function prompt(p,action,fn)
 local q=Instance.new("ProximityPrompt");q.ActionText=action;q.ObjectText=p.Name;q.MaxActivationDistance=10;q.HoldDuration=.15;q.RequiresLineOfSight=true;q.Parent=p
 local last=setmetatable({},{__mode="k"})
 q.Triggered:Connect(function(pl)
  local r=root(pl);local now=os.clock()
  if not r or (r.Position-p.Position).Magnitude>12 or now-(last[pl] or -math.huge)<.8 then return end
  last[pl]=now;fn(pl,r)
 end)
end
local a=part("Blue Gate",Vector3.new(8,8,.5),Vector3.new(-22,4,8),Color3.fromRGB(42,162,255))
local b=part("Gold Gate",Vector3.new(8,8,.5),Vector3.new(22,4,8),Color3.fromRGB(255,155,54));b.CFrame*=CFrame.Angles(0,math.pi/2,0)
for _,p in ipairs({a,b}) do p.CanCollide=false;p.Material=Enum.Material.Neon;p.Transparency=.25;label(p,"Linked portal") end
local last=setmetatable({},{__mode="k"})
local function bind(from,to)
 prompt(from,"Enter",function(pl,r)
  local now=os.clock();if now-(last[pl] or -math.huge)<1.5 then return end;last[pl]=now
  local transform=to.CFrame*CFrame.Angles(0,math.pi,0)*from.CFrame:Inverse()
  local velocity=transform:VectorToWorldSpace(r.AssemblyLinearVelocity)
  local pos=to.Position+to.CFrame.LookVector*5
  pl.Character:PivotTo(CFrame.new(pos)*(transform*r.CFrame).Rotation)
  r.AssemblyLinearVelocity=velocity.Magnitude>45 and velocity.Unit*45 or velocity
 end)
end
bind(a,b);bind(b,a)
