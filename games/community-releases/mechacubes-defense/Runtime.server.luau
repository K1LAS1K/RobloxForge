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
local path={Vector3.new(100,14,580),Vector3.new(100,14,660),Vector3.new(190,14,660),Vector3.new(190,14,580)}
local towers={};local mobs={};local cash={};local lives=40;local wave=0;local count=0;local nextWave=os.clock()+10
local board=label(part("Defense",Vector3.new(10,3,1),Vector3.new(150,5,550),Color3.fromRGB(65,93,126)),"Prepare")
local function balance(p,v) cash[p]=math.clamp(v,0,99999);p:SetAttribute("Cash",cash[p]) end
local function setup(p) balance(p,150) end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do setup(p) end
for i=1,8 do
 local p=part("Tower pad "..i,Vector3.new(8,1,8),Vector3.new(120+(i-1)%4*20,2,600+math.floor((i-1)/4)*35),Color3.fromRGB(80,135,109))
 local kind=i%2==0 and "Slow" or "Damage";local t={pad=p,kind=kind,next=0,level=0};towers[i]=t;local labelText=label(p,kind.." 50")
 prompt(p,"Build / upgrade",function(pl)
  if not cash[pl] or t.owner and t.owner~=pl or t.level>=3 then return end
  local cost=t.level==0 and 50 or 40*t.level;if cash[pl]<cost then return end;balance(pl,cash[pl]-cost);t.owner=pl;t.level+=1
  if not t.model then t.model=part(kind.." tower",Vector3.new(4,6,4),p.Position+Vector3.new(0,3.5,0),Color3.fromRGB(67,141,201)) end;labelText.Text=kind.." Lv "..t.level
 end)
 t.clear=function() if t.model then t.model:Destroy() end;t.model=nil;t.owner=nil;t.level=0;labelText.Text=kind.." 50" end
end
Players.PlayerRemoving:Connect(function(p) cash[p]=nil;for _,t in ipairs(towers) do if t.owner==p then t.clear() end end end)
local function remove(p) if mobs[p] then mobs[p]=nil;count-=1;p:Destroy() end end
while world.Parent do
 local dt=math.min(task.wait(.15),.25);local now=os.clock()
 if lives<=0 then for p in pairs(mobs) do remove(p) end;for _,t in ipairs(towers) do t.clear() end;for p in pairs(cash) do balance(p,150) end;lives=40;wave=0;nextWave=now+8 end
 if count==0 and now>=nextWave and #Players:GetPlayers()>0 then wave+=1;for i=1,math.min(5+wave,24) do local p=part("Cube",Vector3.new(3,3,3),path[1],Color3.fromRGB(207,79,88));p.CanCollide=false;mobs[p]={hp=35+math.min(wave*8,165),index=2,start=now+i*.4,slowUntil=0};count+=1 end end
 for p,m in pairs(mobs) do if now>=m.start then local d=path[m.index]-p.Position;if d.Magnitude<.3 then m.index+=1;if m.index>#path then lives=math.max(0,lives-1);remove(p) end else local speed=now<m.slowUntil and 5 or 12;p.Position+=d.Unit*math.min(speed*dt,d.Magnitude) end end end
 for _,t in ipairs(towers) do if t.level>0 and now>=t.next then local target,dist=nil,42+t.level*3;for p,m in pairs(mobs) do local d=(p.Position-t.model.Position).Magnitude;if now>=m.start and d<dist then target,dist=p,d end end
 if target then t.next=now+.6;local m=mobs[target];if t.kind=="Slow" then m.slowUntil=now+1.5 end;m.hp-=t.level*(t.kind=="Slow" and 7 or 18);if m.hp<=0 then if cash[t.owner] then balance(t.owner,cash[t.owner]+12);stat(t.owner,"Defeated").Value+=1 end;remove(target) end end end end
 if count==0 and nextWave<=now then nextWave=now+8 end;board.Text=("Wave %d | Lives %d | Cubes %d"):format(wave,lives,count)
end
