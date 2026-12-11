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
local trackX=-44;local z=-10;local speed=0;local fuel=100;local driver=nil;local running=false;local lights=false
part("New connecting lane",Vector3.new(40,.2,180),Vector3.new(trackX,.09,80),Color3.fromRGB(25,25,25))
local cart=part("Test shuttle",Vector3.new(7,2,12),Vector3.new(trackX,1.6,z),Color3.fromRGB(65,125,178));cart.CanCollide=false
local lamp=Instance.new("SpotLight");lamp.Face=Enum.NormalId.Back;lamp.Range=35;lamp.Brightness=2;lamp.Enabled=false;lamp.Parent=cart
local seat=Instance.new("Seat");seat.Name="Driver";seat.Anchored=true;seat.CanCollide=false;seat.Size=Vector3.new(2,1,2);seat.CFrame=CFrame.new(cart.Position+Vector3.new(0,1.5,0));seat.Parent=world
local status=label(cart,"Sit to drive")
local signal=part("Crossing signal",Vector3.new(2,4,2),Vector3.new(-23,3,134.5),Color3.fromRGB(70,180,100));signal.CanCollide=false
local controls=part("Shuttle control",Vector3.new(3,1,3),cart.Position+Vector3.new(3,1,0),Color3.fromRGB(70,145,111));controls.CanCollide=false
local lightControl=part("Lights",Vector3.new(2,1,2),cart.Position+Vector3.new(-3,1,0),Color3.fromRGB(218,181,68));lightControl.CanCollide=false
local function occupant()
 local h=seat.Occupant;return h and Players:GetPlayerFromCharacter(h.Parent)
end
prompt(controls,"Start / stop",function(pl) if occupant()==pl then running=not running end end)
prompt(lightControl,"Toggle lights",function(pl) if occupant()==pl then lights=not lights;lamp.Enabled=lights end end)
local pump=part("Refuel",Vector3.new(5,4,4),Vector3.new(trackX+10,2,-10),Color3.fromRGB(69,155,111));label(pump,"Refuel near start")
prompt(pump,"Refuel",function(pl) if math.abs(z+10)<20 and speed<1 and occupant()==pl then fuel=100 end end)
local elapsed=0
while world.Parent do
 local dt=math.min(task.wait(.1),.2);elapsed+=dt;local p=occupant()
 if p~=driver then driver=p;running=false end
 local red=math.floor(elapsed/9)%2==0;signal.Color=red and Color3.fromRGB(210,65,65) or Color3.fromRGB(70,180,100)
 local blocked=red and z>=100 and z<135
 local target=driver and running and fuel>0 and not blocked and z<285 and 24 or 0
 speed=math.max(0,speed+math.clamp(target-speed,-30*dt,12*dt));z=math.min(285,z+speed*dt);fuel=math.max(0,fuel-speed*dt*.04)
 cart.Position=Vector3.new(trackX,1.6,z);seat.CFrame=CFrame.new(cart.Position+Vector3.new(0,1.5,0));controls.Position=cart.Position+Vector3.new(3,1,0);lightControl.Position=cart.Position+Vector3.new(-3,1,0)
 status.Text=("Speed %.0f | Fuel %.0f%% | %s"):format(speed,fuel,blocked and "Red signal" or running and "Running" or "Stopped")
 if z>=285 and speed<1 then if driver then stat(driver,"Trips").Value+=1 end;running=false;z=-10;fuel=math.max(fuel,10) end
end
