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
local states={};local slots={};local colors={Color3.fromRGB(200,76,72),Color3.fromRGB(63,150,214),Color3.fromRGB(85,176,117),Color3.fromRGB(221,169,65)}
local points={}
for i=1,3 do local p=part("Capture "..i,Vector3.new(10,1,10),Vector3.new((i-2)*28,1.25,25),Color3.fromRGB(120,120,120));points[i]={p=p};label(p,"Capture point") end
local function refresh(pl,s) pl:SetAttribute("Cash",s.cash);pl:SetAttribute("Farms",s.farms);pl:SetAttribute("Troops",s.troops);s.text.Text=("Cash %d | Farms %d | Troops %d"):format(s.cash,s.farms,s.troops) end
local function start(pl)
 if states[pl] then return end
 local slot;for i=1,4 do if not slots[i] then slot=i;break end end;if not slot then return end;slots[slot]=pl
 local x=(slot-2.5)*40;local c=colors[slot]
 local capital=part("Capital",Vector3.new(10,8,10),Vector3.new(x,4.75,-48),c)
 local farm=part("Farm upgrade",Vector3.new(8,1,6),Vector3.new(x,1.25,-32),c)
 local troop=part("Recruit troop",Vector3.new(8,1,6),Vector3.new(x,1.25,-22),c)
 local s={slot=slot,cash=60,farms=1,troops=3,capital=capital,farm=farm,troop=troop,text=label(capital,"Capital")};states[pl]=s
 prompt(farm,"Upgrade (25)",function(p) if p==pl and states[p]==s and s.cash>=25 and s.farms<10 then s.cash-=25;s.farms+=1;refresh(pl,s) end end)
 prompt(troop,"Recruit (15)",function(p) if p==pl and states[p]==s and s.cash>=15 and s.troops<20 then s.cash-=15;s.troops+=1;refresh(pl,s) end end)
 refresh(pl,s)
end
prompt(part("Join empire",Vector3.new(8,1,7),Vector3.new(0,1.25,-8),Color3.fromRGB(95,128,143)),"Claim capital",start)
for _,point in ipairs(points) do prompt(point.p,"Capture (3 troops)",function(pl) local s=states[pl];if not s or s.troops<3 or point.owner==pl then return end;s.troops-=3;point.owner=pl;point.p.Color=colors[s.slot];refresh(pl,s) end) end
Players.PlayerRemoving:Connect(function(pl) local s=states[pl];if not s then return end;slots[s.slot]=nil;for _,v in ipairs({s.capital,s.farm,s.troop}) do v:Destroy() end;for _,p in ipairs(points) do if p.owner==pl then p.owner=nil;p.p.Color=Color3.fromRGB(120,120,120) end end;states[pl]=nil end)
while world.Parent do task.wait(3);for pl,s in pairs(states) do local n=0;for _,p in ipairs(points) do if p.owner==pl then n+=1 end end;s.cash=math.min(9999,s.cash+s.farms*3+n*5);refresh(pl,s) end end
