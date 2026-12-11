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
part("New floor",Vector3.new(90,1,65),Vector3.new(133,-.5,53),Color3.fromRGB(84,104,125))
local states={};local function state(p)
 if not states[p] then states[p]={cash=0,capacity=1,carried=0,next=0,token=0} end;return states[p]
end
local function update(p,s) p:SetAttribute("Carried",s.carried);p:SetAttribute("Capacity",s.capacity);stat(p,"Coins").Value=s.cash end
local station=part("Arcade token challenge",Vector3.new(4,3,4),Vector3.new(135,2,52),Color3.fromRGB(204,160,72));label(station,"Hold to collect game token")
local q=Instance.new("ProximityPrompt");q.ActionText="Collect";q.HoldDuration=3;q.MaxActivationDistance=8;q.RequiresLineOfSight=true;q.Parent=station
local began={}
q.PromptButtonHoldBegan:Connect(function(p) local r=root(p);if r and (r.Position-station.Position).Magnitude<=10 then began[p]=os.clock() end end)
q.Triggered:Connect(function(p)
 local r=root(p);local now=os.clock();local s=state(p);local start=began[p];began[p]=nil
 if not r or (r.Position-station.Position).Magnitude>10 or not start or now-start<2.8 or now-start>10 or s.carried>=s.capacity or now<s.next then return end
 s.carried+=1;s.next=now+6;update(p,s)
end)
q.PromptButtonHoldEnded:Connect(function(p) local start=began[p];if start then task.delay(.2,function() if began[p]==start then began[p]=nil end end) end end)
local deposit=part("Arcade deposit",Vector3.new(6,1,6),Vector3.new(157,.5,61),Color3.fromRGB(76,164,112));label(deposit,"Deposit for 10 coins each")
prompt(deposit,"Deposit",function(p) local s=state(p);if s.carried==0 then return end;s.cash=math.min(99999,s.cash+s.carried*10);s.carried=0;update(p,s) end)
local upgrade=part("Upgrade bag",Vector3.new(6,1,6),Vector3.new(157,.5,45),Color3.fromRGB(85,132,192));label(upgrade,"Upgrade capacity: 30 coins")
prompt(upgrade,"Upgrade",function(p) local s=state(p);if s.cash>=30 and s.capacity<5 then s.cash-=30;s.capacity+=1;update(p,s) end end)
local function setup(p) local s=state(p);update(p,s);p.CharacterAdded:Connect(function() s.carried=0;began[p]=nil;update(p,s) end) end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil;began[p]=nil end)
