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
local route={Vector3.new(1648,99,-255.617),Vector3.new(1850,99,-255.617),Vector3.new(1850,99,-131.617),Vector3.new(1648,99,-131.617),Vector3.new(1648,99,-255.617)}
part("New missing terrain",Vector3.new(500,2,420),Vector3.new(1750,93,-190),Color3.fromRGB(91,125,92))
local truck=part("Cargo truck",Vector3.new(8,4,14),route[1]+Vector3.new(0,1,0),Color3.fromRGB(66,126,177));truck.CanCollide=false
local seat=Instance.new("Seat");seat.Anchored=true;seat.Size=Vector3.new(2,1,2);seat.CFrame=CFrame.new(truck.Position+Vector3.new(0,3,0));seat.Parent=world
local display=label(truck,"Sit to begin")
local fuel=100;local segment=1;local pos=route[1];local driver=nil;local driving=false;local cargo=false
local panel=part("Truck control",Vector3.new(2,1,2),truck.Position+Vector3.new(3,2,0),Color3.fromRGB(77,158,112));panel.CanCollide=false
local function occupant() local h=seat.Occupant;return h and Players:GetPlayerFromCharacter(h.Parent) end
prompt(panel,"Start / stop",function(p) if occupant()==p then if segment==1 and (pos-route[1]).Magnitude<2 and not cargo then cargo=true end;driving=not driving end end)
local pump=part("Fuel",Vector3.new(4,4,4),route[1]+Vector3.new(-7,0,0),Color3.fromRGB(218,171,71))
prompt(pump,"Refuel",function(p) if occupant()==p and (pos-route[1]).Magnitude<12 and not driving then fuel=100 end end)
while world.Parent do
 local dt=math.min(task.wait(.1),.2);local p=occupant()
 if p~=driver then driver=p;driving=false;cargo=false end
 if driving and driver and fuel>0 then
  local dest=route[segment+1];local delta=dest-pos
  if delta.Magnitude<.5 then
   segment+=1
   if segment==#route then if cargo then stat(driver,"Deliveries").Value+=1;stat(driver,"Cash").Value+=150 end;segment=1;cargo=false;driving=false;pos=route[1] end
  else pos+=delta.Unit*math.min(30*dt,delta.Magnitude);fuel=math.max(0,fuel-dt*.8) end
 end
 local direction=route[segment+1]-pos;if direction.Magnitude<.01 then direction=Vector3.new(1,0,0) end
 truck.CFrame=CFrame.lookAt(pos+Vector3.new(0,1,0),pos+Vector3.new(0,1,0)+direction.Unit);seat.CFrame=truck.CFrame*CFrame.new(0,3,0);panel.CFrame=truck.CFrame*CFrame.new(3,2,0)
 display.Text=("Fuel %.0f%% | Stop %d / 4 | %s"):format(fuel,segment,cargo and "Cargo loaded" or "Empty")
end
