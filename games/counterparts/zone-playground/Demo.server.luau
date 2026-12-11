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
local TweenService=game:GetService("TweenService")
local zones={{"Meadow",-25,Color3.fromRGB(78,170,108)},{"Ice",0,Color3.fromRGB(65,159,221)},{"Amber",25,Color3.fromRGB(219,145,65)}}
for _,z in ipairs(zones) do label(part(z[1],Vector3.new(22,.2,24),Vector3.new(z[2],.1,5),z[3]),z[1]) end
local door=part("Door",Vector3.new(10,8,1),Vector3.new(0,4,20),Color3.fromRGB(65,85,120))
local closed=door.CFrame;local open=false;local tween
while world.Parent do
 local occupied=false
 for _,p in ipairs(Players:GetPlayers()) do
  local r=root(p);local name="Outside"
  if r then
   for _,z in ipairs(zones) do if math.abs(r.Position.X-z[2])<=11 and math.abs(r.Position.Z-5)<=12 and r.Position.Y<9 then name=z[1];break end end
   if math.abs(r.Position.X)<7 and math.abs(r.Position.Z-20)<10 and r.Position.Y<10 then occupied=true end
  end
  if p:GetAttribute("ForgeZone")~=name then p:SetAttribute("ForgeZone",name) end
 end
 if occupied~=open then
  open=occupied;if tween then tween:Cancel() end
  if open then door.CanCollide=false end
  tween=TweenService:Create(door,TweenInfo.new(.45),{CFrame=closed*CFrame.new(open and 11 or 0,0,0)})
  local current=tween;current.Completed:Once(function(s) if current==tween and not open and s==Enum.PlaybackState.Completed then door.CanCollide=true end end);current:Play()
 end
 task.wait(.2)
end
