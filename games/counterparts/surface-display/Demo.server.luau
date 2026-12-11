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
local p=part("Display",Vector3.new(14,7,14),Vector3.new(0,3.5,4),Color3.fromRGB(22,31,48))
label(p,"Walk around the shared four-face canvas")
local faces={Enum.NormalId.Front,Enum.NormalId.Right,Enum.NormalId.Back,Enum.NormalId.Left};local dots={}
for i,face in ipairs(faces) do
 local g=Instance.new("SurfaceGui");g.Face=face;g.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;g.CanvasSize=Vector2.new(256,112);g.Parent=p
 local f=Instance.new("Frame");f.Size=UDim2.fromScale(1,1);f.BackgroundColor3=Color3.fromRGB(22,31,48);f.ClipsDescendants=true;f.Parent=g;dots[i]={}
 for j=1,5 do
  local d=Instance.new("Frame");d.Size=UDim2.fromOffset(24,24);d.AnchorPoint=Vector2.new(.5,.5);d.BackgroundColor3=Color3.fromHSV(j/5,.8,.95);d.BorderSizePixel=0;d.Parent=f;dots[i][j]=d
  local u=Instance.new("UICorner");u.CornerRadius=UDim.new(1,0);u.Parent=d
 end
end
while p.Parent do
 local t=os.clock()
 for i,ds in ipairs(dots) do for j,d in ipairs(ds) do
  local x=(t*95+j*204)%1024-(i-1)*256
  if x>512 then x-=1024 elseif x< -512 then x+=1024 end
  d.Position=UDim2.fromOffset(x,56+30*math.sin(t+j))
 end end
 task.wait(.06)
end
