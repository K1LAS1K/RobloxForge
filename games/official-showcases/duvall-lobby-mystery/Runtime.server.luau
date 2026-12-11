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
local center=Vector3.new(-6520.017,1.401,35.372)
local function at(x,y,z) return center+Vector3.new(x,y,z) end
local board=part("Mission board",Vector3.new(8,3,1),at(0,3,-18),Color3.fromRGB(75,58,91));local text=label(board,"Restore three seals")
local door=part("Ritual door",Vector3.new(12,10,2),at(0,5,55),Color3.fromRGB(104,78,59))
local base=door.CFrame;local sealed={};local count=0;local phase=0;local completed=false;local busy=false
local colors={Color3.fromRGB(221,95,78),Color3.fromRGB(89,163,210),Color3.fromRGB(143,192,106)}
for i=1,3 do
 local altar=part("Seal "..i,Vector3.new(5,2,5),at((i-2)*24,1,-2+i*13),colors[i]);label(altar,"Recover seal "..i)
 prompt(altar,"Recover",function(pl)
  if sealed[i] or completed or busy then return end
  sealed[i]=true;count+=1;altar.Material=Enum.Material.Neon;stat(pl,"Seals").Value+=1;text.Text=("Seals recovered %d / 3"):format(count)
  if count==3 then completed=true;door.CanCollide=false;TweenService:Create(door,TweenInfo.new(1),{CFrame=base*CFrame.new(0,12,0)}):Play();text.Text="Ritual complete: enter exit" end
 end)
end
local exit=part("Exit",Vector3.new(8,1,6),at(0,.5,62),Color3.fromRGB(91,151,119))
local credited=setmetatable({},{__mode="k"})
prompt(exit,"Finish",function(pl) if completed and credited[pl]~=phase then credited[pl]=phase;stat(pl,"Mysteries").Value+=1 end end)
local reset=part("Reset ritual",Vector3.new(6,1,6),at(-24,.5,-20),Color3.fromRGB(104,110,126))
prompt(reset,"Reset",function()
 if not completed or busy then return end;busy=true;phase+=1;sealed={};count=0;completed=false;text.Text="Restore three seals"
 for _,p in ipairs(world:GetChildren()) do if p:IsA("BasePart") and p.Name:match("^Seal ") then p.Material=Enum.Material.Plastic end end
 local t=TweenService:Create(door,TweenInfo.new(1),{CFrame=base});t:Play();t.Completed:Wait();door.CanCollide=true;busy=false
end)
