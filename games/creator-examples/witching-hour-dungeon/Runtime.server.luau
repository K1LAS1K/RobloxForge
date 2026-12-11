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
local center=Vector3.new(17800,0,1300);local states={};local slots={};local rng=Random.new()
local gate=part("Dungeon entrance",Vector3.new(8,2,6),center+Vector3.new(0,1.5,-15),Color3.fromRGB(128,87,161));label(gate,"Enter private dungeon | Sword / ranged")
local function cleanup(p,returnHome)
 local s=states[p];if not s then return end;states[p]=nil;slots[s.slot]=nil
 if s.tool then s.tool:Destroy() end;if s.ranged then s.ranged:Destroy() end
 for _,v in ipairs(s.parts) do v:Destroy() end
 if returnHome then local rr=root(p);if rr then rr.CFrame=CFrame.new(center+Vector3.new(0,4,0)) end end
end
local function enter(p)
 if states[p] then return end
 local slot;for i=1,8 do if not slots[i] then slot=i;break end end;if not slot then return end
 local r,h=root(p);local c=p.Character;local bag=p:FindFirstChildOfClass("Backpack");if not r or not bag then return end
 slots[slot]=p
 local origin=center+Vector3.new(slot*90,0,100)
 local s={slot=slot,parts={},bots={},energy=100,character=c,last=-math.huge};states[p]=s
 local function make(name,size,pos,color) local v=part(name,size,origin+pos,color);table.insert(s.parts,v);return v end
 make("Dungeon floor",Vector3.new(56,1,56),Vector3.new(0,0,0),Color3.fromRGB(61,63,80))
 for _,pos in ipairs({Vector3.new(-28,4,0),Vector3.new(28,4,0),Vector3.new(0,4,-28),Vector3.new(0,4,28)}) do make("Wall",math.abs(pos.X)>0 and Vector3.new(2,8,56) or Vector3.new(56,8,2),pos,Color3.fromRGB(88,85,110)) end
 for i=1,5 do local b=make("Guardian",Vector3.new(3,3,3),Vector3.new((i-3)*8,2,12),Color3.fromRGB(219,111,64));b.CanCollide=false;s.bots[b]={hp=60,last=0} end
 local info=make("Status",Vector3.new(8,2,1),Vector3.new(0,3,-24),Color3.fromRGB(71,93,123));s.text=label(info,"Clear guardians")
 local function tool(name,range,cost,dmg)
  local t=Instance.new("Tool");t.Name=name;t.RequiresHandle=false;t.CanBeDropped=false
  t.Activated:Connect(function()
   local rr=root(p);local now=os.clock()
   if states[p]~=s or not rr or t.Parent~=c or now-s.last<.7 or s.energy<cost then return end
   s.last=now;s.energy-=cost
   local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c}
   local hit=workspace:Raycast(rr.Position+Vector3.new(0,1,0),rr.CFrame.LookVector*range,params);local bot=hit and s.bots[hit.Instance]
   if bot then bot.hp-=dmg;if bot.hp<=0 then s.bots[hit.Instance]=nil;hit.Instance:Destroy() end end
  end)
  t.Parent=bag;return t
 end
 s.tool=tool("Sword",12,0,30);s.ranged=tool("Pumpkin",70,40,50);r.CFrame=CFrame.new(origin+Vector3.new(0,4,-18));h.Died:Once(function() if states[p]==s then cleanup(p,false) end end)
end
prompt(gate,"Enter",enter)
Players.PlayerRemoving:Connect(function(p) cleanup(p,false) end)
while world.Parent do
 local dt=math.min(task.wait(.15),.3)
 for p,s in pairs(states) do local rr,h=root(p)
  if not rr or p.Character~=s.character then cleanup(p,false) else
   s.energy=math.min(100,s.energy+dt*20);p:SetAttribute("Energy",math.floor(s.energy))
   local n=0;for b,v in pairs(s.bots) do n+=1;local d=Vector3.new(rr.Position.X-b.Position.X,0,rr.Position.Z-b.Position.Z)
    if d.Magnitude>4 then b.Position+=d.Unit*math.min(dt*6,d.Magnitude-3) elseif os.clock()-v.last>1 then v.last=os.clock();h:TakeDamage(8) end
   end
   if n==0 then stat(p,"Dungeons").Value+=1;cleanup(p,true) else s.text.Text=("Guardians %d | Energy %d"):format(n,s.energy) end
  end
 end
end
