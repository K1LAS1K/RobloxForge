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
local rng=Random.new();local towerSlots={};local enemies={};local count=0;local wave=0;local health=150;local money={};local nextWave=os.clock()+45
local laneY=20
part("Practice lane",Vector3.new(190,1,28),Vector3.new(80.5,laneY,-5),Color3.fromRGB(64,84,102))
local board=part("Defense status",Vector3.new(8,3,1),Vector3.new(80.5,24,8),Color3.fromRGB(50,89,122));local text=label(board,"Prepare")
local access=part("Tower deck access",Vector3.new(6,1,6),Vector3.new(80.5,1,-5),Color3.fromRGB(80,160,110))
prompt(access,"Enter deck",function(p) p.Character:PivotTo(CFrame.new(80.5,24,-5)) end)
local function updateMoney(p,value) money[p]=math.clamp(value,0,99999);p:SetAttribute("Cash",money[p]) end
local function setup(p) updateMoney(p,100);stat(p,"Defeated") end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
for i=1,8 do
 local pad=part("Tower slot "..i,Vector3.new(8,1,7),Vector3.new(80.5+(i-4.5)*20,21,4),Color3.fromRGB(85,143,115))
 local t={pad=pad,level=0,next=0};towerSlots[i]=t;local display=label(pad,"Build 50")
 prompt(pad,"Build / upgrade",function(p)
  if not money[p] then return end
  if t.owner and t.owner~=p then return end
  local cost=t.level==0 and 50 or 30*t.level
  if t.level>=3 or money[p]<cost then return end
  updateMoney(p,money[p]-cost);t.owner=p;t.level+=1
  if not t.model then t.model=part("Tower",Vector3.new(4,5,4),pad.Position+Vector3.new(0,3,0),Color3.fromRGB(70,152,207)) end
  t.model.Color=Color3.fromRGB(70+40*t.level,152,207);display.Text="Level "..t.level
 end)
 local sell=part("Sell "..i,Vector3.new(4,1,4),pad.Position+Vector3.new(0,0,6),Color3.fromRGB(157,119,82))
 t.clear=function() if t.model then t.model:Destroy();t.model=nil end;t.level=0;t.owner=nil;display.Text="Build 50" end
 prompt(sell,"Sell tower",function(p) if t.owner==p then updateMoney(p,money[p]+25+10*(t.level-1));t.clear() end end)
end
Players.PlayerRemoving:Connect(function(p) money[p]=nil;for _,t in ipairs(towerSlots) do if t.owner==p then t.clear() end end end)
local function remove(p) if enemies[p] then enemies[p]=nil;count-=1;p:Destroy() end end
while world.Parent do
 local dt=math.min(task.wait(.12),.25);local now=os.clock()
 if health<=0 then
  for p in pairs(enemies) do remove(p) end;for _,t in ipairs(towerSlots) do t.clear() end;for p in pairs(money) do updateMoney(p,100) end
  health=150;wave=0;nextWave=now+10
 end
 if count==0 and now>=nextWave and #Players:GetPlayers()>0 then
  wave+=1;local n=math.min(4+wave,20)
  for i=1,n do local boss=wave%10==0 and i==n;local hp=boss and 350 or math.min(35+wave*8,180)
   local p=part(boss and "Boss" or "Enemy",Vector3.new(3,4,3),Vector3.new(168-i*3,22.5,-6),boss and Color3.fromRGB(186,70,151) or Color3.fromRGB(228,120,66));p.CanCollide=false
   enemies[p]={hp=hp};count+=1
  end
 end
 for p in pairs(enemies) do p.Position-=Vector3.new(dt*math.min(8+wave*.2,13),0,0);if p.Position.X< -8 then health=math.max(0,health-10);remove(p) end end
 for _,t in ipairs(towerSlots) do if t.level>0 and now>=t.next then
  local target,dist=nil,35+t.level*5
  for p in pairs(enemies) do local d=(p.Position-t.model.Position).Magnitude;if d<dist then target,dist=p,d end end
  if target then t.next=now+.5;local e=enemies[target];e.hp-=12*t.level;if e.hp<=0 then local owner=t.owner;if money[owner] then updateMoney(owner,money[owner]+12);stat(owner,"Defeated").Value+=1 end;remove(target) end end
 end end
 if count==0 and nextWave<=now then nextWave=now+10 end
 text.Text=("Wave %d | Enemies %d | Base %d | Next %ds"):format(wave,count,health,math.max(0,math.ceil(nextWave-now)))
end
