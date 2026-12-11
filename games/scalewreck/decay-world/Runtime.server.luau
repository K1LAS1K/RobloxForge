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
local rng=Random.new();local bots={};local count=0;local owned={}
local colors={Color3.fromRGB(227,83,82),Color3.fromRGB(65,153,229)}
local station=part("Population",Vector3.new(8,2,2),Vector3.new(0,2,-16),Color3.fromRGB(64,88,114));local text=label(station,"0 / 40 units")
local function remove(p)
 local b=bots[p];if not b then return end
 bots[p]=nil;count-=1;owned[b.owner]=math.max(0,(owned[b.owner] or 1)-1);p:Destroy()
end
local function spawn(owner,team,kind)
 if count>=40 or (owned[owner] or 0)>=12 then return end
 local ranged=kind=="Ranged";local p=part(kind,Vector3.new(3,3,3),Vector3.new((team==1 and -1 or 1)*rng:NextNumber(10,35),2.5,rng:NextNumber(5,35)),colors[team]);p.CanCollide=false
 bots[p]={owner=owner,team=team,hp=ranged and 60 or 100,range=ranged and 30 or 5,damage=ranged and 8 or 15,speed=ranged and 8 or 12,next=0};count+=1;owned[owner]=(owned[owner] or 0)+1
end
for team=1,2 do for i,kind in ipairs({"Melee","Ranged"}) do
 local p=part((team==1 and "Red " or "Blue ")..kind,Vector3.new(7,1,6),Vector3.new((team==1 and -1 or 1)*12,1.5,-12+i*8),colors[team])
 prompt(p,"Spawn unit",function(pl) spawn(pl,team,kind) end)
end end
prompt(part("Clear your units",Vector3.new(8,1,6),Vector3.new(0,1.5,-8),Color3.fromRGB(93,122,140)),"Clear",function(pl) for p,b in pairs(bots) do if b.owner==pl then remove(p) end end end)
Players.PlayerRemoving:Connect(function(pl) for p,b in pairs(bots) do if b.owner==pl then remove(p) end end;owned[pl]=nil end)
while world.Parent do
 local dt=math.min(task.wait(.15),.3);local now=os.clock()
 for p,b in pairs(bots) do
  if not p.Parent or b.hp<=0 then remove(p) else
   local nearest,dist=nil,math.huge
   for q,c in pairs(bots) do if c.team~=b.team and c.hp>0 then local d=(q.Position-p.Position).Magnitude;if d<dist then nearest,dist=q,d end end end
   if nearest then
    if dist>b.range then local d=nearest.Position-p.Position;if d.Magnitude>.01 then p.Position+=d.Unit*math.min(b.speed*dt,d.Magnitude) end
    elseif now>=b.next then b.next=now+.8;local target=bots[nearest];if target then target.hp-=b.damage;if target.hp<=0 then remove(nearest) end end end
   end
  end
 end
 text.Text=("%d / 40 units | Red vs Blue"):format(count)
end
