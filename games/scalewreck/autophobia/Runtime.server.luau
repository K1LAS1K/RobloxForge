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
local Lighting=game:GetService("Lighting");Lighting.ClockTime=18;Lighting.FogEnd=160;Lighting.FogColor=Color3.fromRGB(62,72,84)
local template=workspace:FindFirstChild("RecoveredGeometry");local center=template.Road.Position
for x=-2,2 do for z=-2,2 do
 if x~=0 or z~=0 then
  local m=template:Clone();m:PivotTo(template:GetPivot()+Vector3.new(x*116,0,z*116));m.Parent=world
  if math.max(math.abs(x),math.abs(z))==2 then for _,v in ipairs(m:GetDescendants()) do if v:IsA("BasePart") then v.Color=v.Color:Lerp(Color3.fromRGB(86,78,72),.6) end end end
  if (x+z)%2==0 then
   local p=part("Lost note",Vector3.new(2,.2,1.2),center+Vector3.new(x*116,1.1,z*116),Color3.fromRGB(240,229,182))
   local key=("Note_%d_%d"):format(x+2,z+2)
   prompt(p,"Read note",function(pl) if not pl:GetAttribute(key) then pl:SetAttribute(key,true);stat(pl,"Notes").Value+=1 end end)
  end
 end
end end
while world.Parent do task.wait(1);Lighting.ClockTime=(Lighting.ClockTime+.05)%24 end
