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
label(part("Guide",Vector3.new(6,3,1),Vector3.new(0,2,-23),Color3.fromRGB(75,110,155)),"Walk around: scenery loads locally.")
