-- Independently authored RobloxForge demonstration.
local Players=game:GetService("Players")
local world=Instance.new("Folder");world.Name="ForgeDemo";world.Parent=workspace
local function part(name,size,position,color)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=position;p.Color=color;p.Parent=world;return p
end
local function label(p,msg)
 local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(240,68);g.StudsOffset=Vector3.new(0,3,0);g.MaxDistance=70;g.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(20,32,48);t.TextColor3=Color3.new(1,1,1);t.TextScaled=true;t.TextWrapped=true;t.Text=msg;t.Parent=g;return t
end
local function root(player)
 local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return r,h end
end
local function prompt(p,action,callback)
 local q=Instance.new("ProximityPrompt");q.ActionText=action;q.ObjectText=p.Name;q.MaxActivationDistance=9;q.RequiresLineOfSight=true;q.Parent=p
 local last=setmetatable({},{__mode="k"})
 q.Triggered:Connect(function(player)
  local r=root(player);local now=os.clock()
  if not r or (r.Position-p.Position).Magnitude>11 or now-(last[player] or -math.huge)<.5 then return end
  last[player]=now;callback(player,r)
 end)
end
local names={"Lantern","Compass","Flag"};local colors={Color3.fromRGB(240,185,75),Color3.fromRGB(65,174,200),Color3.fromRGB(210,92,100)}
local function give(p,c)
 local bag=p:WaitForChild("Backpack",10);if not bag or p.Character~=c then return end
 for i,name in ipairs(names) do
  if not bag:FindFirstChild(name) and not c:FindFirstChild(name) then
   local t=Instance.new("Tool");t.Name=name;t.CanBeDropped=false
   local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(.7,1.2,.7);handle.Color=colors[i];handle.CanCollide=false;handle.Massless=true;handle.Parent=t;t.Parent=bag
  end
 end
end
local function setup(p) p.CharacterAdded:Connect(function(c) give(p,c) end);if p.Character then task.spawn(give,p,p.Character) end end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
