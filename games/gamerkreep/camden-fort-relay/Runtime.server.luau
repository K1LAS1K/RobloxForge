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
local center=Vector3.new(1350,57,240)
part("New ground",Vector3.new(110,2,110),center-Vector3.new(0,1,0),Color3.fromRGB(105,124,86))
local colors={Color3.fromRGB(195,75,77),Color3.fromRGB(69,132,205)};local states={};local totals={0,0}
local board=label(part("Supply board",Vector3.new(8,3,1),center+Vector3.new(0,3,-18),Color3.fromRGB(63,92,126)),"Join a team")
local function refresh() board.Text=("Red supplies %d | Blue supplies %d"):format(totals[1],totals[2]) end
for team=1,2 do
 local x=team==1 and -25 or 25;local join=part("Join "..team,Vector3.new(5,1,5),center+Vector3.new(x,.5,-24),colors[team])
 prompt(join,"Join",function(p) if not states[p] then states[p]={team=team,carrying=false,next=0};p:SetAttribute("SupplyTeam",team) end end)
 local depot=part("Supply depot "..team,Vector3.new(5,2,5),center+Vector3.new(x,1,25),colors[team])
 prompt(depot,"Collect",function(p) local s=states[p];if s and s.team==team and not s.carrying and os.clock()>=s.next then s.carrying=true;s.next=os.clock()+5;p:SetAttribute("Carrying",true) end end)
 local drop=part("Deliver "..team,Vector3.new(5,1,5),center+Vector3.new(x,.5,-10),colors[team])
 prompt(drop,"Deliver",function(p) local s=states[p];if s and s.team==team and s.carrying then s.carrying=false;p:SetAttribute("Carrying",false);totals[team]+=1;stat(p,"Deliveries").Value+=1;refresh() end end)
 for i=1,3 do local pad=part("Build pad",Vector3.new(5,.4,5),center+Vector3.new(x+(i-2)*7,.2,7),colors[team]);local built
 prompt(pad,"Build (2 supplies)",function(p) local s=states[p];if not s or s.team~=team or built or totals[team]<2 then return end;totals[team]-=2;built=part("Barricade",Vector3.new(5,4,1),pad.Position+Vector3.new(0,2,0),Color3.fromRGB(124,92,65));refresh();task.delay(45,function() if built then built:Destroy();built=nil end end) end) end
end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
local function setup(p) p.CharacterAdded:Connect(function() local s=states[p];if s then s.carrying=false;p:SetAttribute("Carrying",false) end end) end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
