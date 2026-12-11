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
local tablePart=part("Dice table",Vector3.new(12,2,8),Vector3.new(0,1,-15),Color3.fromRGB(70,116,97))
local die=part("Die",Vector3.new(4,4,4),Vector3.new(0,4,-15),Color3.fromRGB(236,240,232));local text=label(tablePart,"Roll the die")
local faces={Enum.NormalId.Top,Enum.NormalId.Bottom,Enum.NormalId.Front,Enum.NormalId.Back,Enum.NormalId.Left,Enum.NormalId.Right}
local rotations={CFrame.new(),CFrame.Angles(math.pi,0,0),CFrame.Angles(math.pi/2,0,0),CFrame.Angles(-math.pi/2,0,0),CFrame.Angles(0,0,math.pi/2),CFrame.Angles(0,0,-math.pi/2)}
local result={}
for i,f in ipairs(faces) do
 for _,rotation in ipairs(rotations) do if rotation:VectorToWorldSpace(Vector3.FromNormalId(f)).Y>.99 then result[i]=rotation;break end end
 local g=Instance.new("SurfaceGui");g.Face=f;g.CanvasSize=Vector2.new(128,128);g.Parent=die
 local t=Instance.new("TextLabel");t.Text=tostring(i);t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.TextScaled=true;t.Parent=g
end
local rng=Random.new();local busy=false
prompt(tablePart,"Roll",function()
 if busy then return end;busy=true;text.Text="Rolling..."
 local center=CFrame.new(die.Position)
 for i=1,5 do TweenService:Create(die,TweenInfo.new(.12),{CFrame=center*CFrame.Angles(rng:NextNumber(0,6.28),rng:NextNumber(0,6.28),rng:NextNumber(0,6.28))}):Play();task.wait(.14) end
 local value=rng:NextInteger(1,6);die.CFrame=center*result[value];text.Text=("Result: %d"):format(value);busy=false
end)
