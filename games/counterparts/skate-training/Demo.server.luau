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
local boosts=setmetatable({},{__mode="k"});local checkpoints=setmetatable({},{__mode="k"})
local start=part("Start skating",Vector3.new(8,1,6),Vector3.new(0,.5,-17),Color3.fromRGB(57,143,123));label(start,"Start and follow the numbered gates")
local function reset(p,r)
 local h=p.Character:FindFirstChildOfClass("Humanoid");if not h then return end
 h.WalkSpeed=16;boosts[p]=nil;checkpoints[p]=0;p:SetAttribute("CourseProgress",0);r.CFrame=CFrame.new(0,4,-12)
end
prompt(start,"Reset course",reset)
for i=1,5 do
 local x=(i%2==0 and 8 or -8);local z=i*10
 local p=part("Checkpoint "..i,Vector3.new(7,1,7),Vector3.new(x,.5,z),Color3.fromRGB(71,130,190));label(p,"Gate "..i)
 p.Touched:Connect(function(hit)
  local c=hit:FindFirstAncestorOfClass("Model");local player=c and Players:GetPlayerFromCharacter(c)
  if not player or not root(player) or (checkpoints[player] or 0)~=i-1 then return end
  checkpoints[player]=i;player:SetAttribute("CourseProgress",i)
 end)
 local pad=part("Speed strip",Vector3.new(5,.25,5),Vector3.new(x,.15,z-5),Color3.fromRGB(246,192,67))
 pad.Touched:Connect(function(hit)
  local c=hit:FindFirstAncestorOfClass("Model");local p=c and Players:GetPlayerFromCharacter(c);if not p then return end
  local r,h=root(p);if not r or boosts[p] then return end
  local ticket={};boosts[p]=ticket;h.WalkSpeed=28
  task.delay(2,function() if boosts[p]==ticket then boosts[p]=nil;if h.Parent==p.Character then h.WalkSpeed=16 end end end)
 end)
 part("Rail",Vector3.new(1,1,6),Vector3.new(x+5,1,z),Color3.fromRGB(134,151,167))
end
Players.PlayerRemoving:Connect(function(p) boosts[p]=nil;checkpoints[p]=nil end)
