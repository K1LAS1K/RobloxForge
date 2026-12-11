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
local shed=Vector3.new(-1296,104,387)
local dock=Vector3.new(-1459,101,110)
part("New shed terrain",Vector3.new(70,2,85),shed-Vector3.new(0,1.5,0),Color3.fromRGB(95,123,83))
part("New dock terrain",Vector3.new(75,2,70),dock-Vector3.new(0,1.5,0),Color3.fromRGB(101,117,126))
local state={}
local function get(p) local s=state[p];if not s then s={food=0,capacity=3,gold=0,next=0};state[p]=s end;return s end
local function update(p,s) p:SetAttribute("Food",s.food);p:SetAttribute("Capacity",s.capacity);stat(p,"Gold").Value=s.gold end
local a=part("Travel to dock",Vector3.new(5,1,5),shed+Vector3.new(-15,0,-15),Color3.fromRGB(73,132,166))
local b=part("Travel to market",Vector3.new(5,1,5),dock+Vector3.new(12,0,12),Color3.fromRGB(73,132,166))
prompt(a,"Travel",function(p) p.Character:PivotTo(CFrame.new(dock+Vector3.new(0,4,0))) end)
prompt(b,"Travel",function(p) p.Character:PivotTo(CFrame.new(shed+Vector3.new(0,4,0))) end)
local supply=part("Fishing supply",Vector3.new(5,2,5),dock+Vector3.new(-10,1,-10),Color3.fromRGB(81,152,126));label(supply,"Collect food every 4 seconds")
prompt(supply,"Collect",function(p) local s=get(p);if os.clock()<s.next or s.food>=s.capacity then return end;s.next=os.clock()+4;s.food+=1;update(p,s) end)
local market=part("Food market",Vector3.new(5,2,5),shed+Vector3.new(12,1,-10),Color3.fromRGB(181,137,71));label(market,"Deliver food: 10 gold each")
prompt(market,"Deliver",function(p) local s=get(p);if s.food>0 then s.gold=math.min(99999,s.gold+10*s.food);s.food=0;update(p,s) end end)
local upgrade=part("Pouch upgrade",Vector3.new(5,2,5),shed+Vector3.new(-12,1,10),Color3.fromRGB(81,129,176));label(upgrade,"Upgrade for 30 gold")
prompt(upgrade,"Upgrade",function(p) local s=get(p);if s.gold>=30 and s.capacity<9 then s.gold-=30;s.capacity+=1;update(p,s) end end)
local heal=part("Tavern meal",Vector3.new(5,2,5),shed+Vector3.new(12,1,10),Color3.fromRGB(152,102,75));label(heal,"Heal for 5 gold")
prompt(heal,"Heal",function(p) local s=get(p);local rr,h=root(p);if h and h.Health<h.MaxHealth and s.gold>=5 then s.gold-=5;h.Health=math.min(h.MaxHealth,h.Health+35);update(p,s) end end)
local function setup(p) update(p,get(p)) end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
Players.PlayerRemoving:Connect(function(p) state[p]=nil end)
