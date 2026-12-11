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
local c=Vector3.new(-385,-154,115)
part("New puzzle deck",Vector3.new(70,2,40),c-Vector3.new(0,2,0),Color3.fromRGB(78,96,117))
local crate=part("Crate",Vector3.new(4,4,4),c+Vector3.new(-20,1,0),Color3.fromRGB(172,120,74))
local goal=part("Goal",Vector3.new(6,.3,6),c+Vector3.new(20,-.8,0),Color3.fromRGB(74,172,113));local text=label(goal,"Push crate here")
local start=crate.Position;local completed=false
prompt(crate,"Push away",function(p,rr)
 if completed then return end
 local d=crate.Position-rr.Position
 local step=math.abs(d.X)>math.abs(d.Z) and Vector3.new(d.X>=0 and 4 or -4,0,0) or Vector3.new(0,0,d.Z>=0 and 4 or -4)
 local dest=crate.Position+step;if math.abs(dest.X-c.X)>29 or math.abs(dest.Z-c.Z)>15 then return end
 local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Exclude;op.FilterDescendantsInstances={crate,goal,p.Character}
 for _,v in ipairs(workspace:GetPartBoundsInBox(CFrame.new(dest),crate.Size-Vector3.new(.15,.15,.15),op)) do if v.CanCollide then return end end
 crate.Position=dest
 if (Vector3.new(dest.X,0,dest.Z)-Vector3.new(goal.Position.X,0,goal.Position.Z)).Magnitude<3 then completed=true;stat(p,"Deliveries").Value+=1;text.Text="Solved";task.delay(3,function() crate.Position=start;completed=false;text.Text="Push crate here" end) end
end)
prompt(part("Reset",Vector3.new(5,1,5),c+Vector3.new(0,0,-12),Color3.fromRGB(65,135,167)),"Reset crate",function() if not completed then crate.Position=start end end)
