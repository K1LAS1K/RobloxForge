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
local N=13;local rng=Random.new();local dirs={{1,0},{-1,0},{0,1},{0,-1}}
local open={};local function key(x,z) return (z-1)*N+x end
local function pos(x,z,y) return Vector3.new((x-7)*5,y,(z-1)*5-10) end
local function valid(x,z) return x>=1 and x<=N and z>=1 and z<=N end
local stack={{1,1}};open[1]=true
while #stack>0 do
 local c=stack[#stack];local opts={}
 for _,d in ipairs(dirs) do local x,z=c[1]+2*d[1],c[2]+2*d[2];if valid(x,z) and not open[key(x,z)] then table.insert(opts,{x,z,d}) end end
 if #opts==0 then table.remove(stack) else local v=opts[rng:NextInteger(1,#opts)];open[key(v[1],v[2])]=true;open[key(c[1]+v[3][1],c[2]+v[3][2])]=true;table.insert(stack,{v[1],v[2]}) end
end
local q={{1,1}};local seen={[1]=0};local front=1;local far=q[1]
while front<=#q do
 local c=q[front];front+=1;far=c
 for _,d in ipairs(dirs) do local x,z=c[1]+d[1],c[2]+d[2];if valid(x,z) and open[key(x,z)] and seen[key(x,z)]==nil then seen[key(x,z)]=seen[key(c[1],c[2])]+1;table.insert(q,{x,z}) end end
end
for z=1,N do for x=1,N do if not open[key(x,z)] then part("Wall",Vector3.new(5,7,5),pos(x,z,3.5),Color3.fromRGB(92,106,129)) end end end
local states=setmetatable({},{__mode="k"})
local function state(p) local s=states[p];if not s then s={coins={},n=0,active=false};states[p]=s end;return s end
local candidates={};for _,c in ipairs(q) do if seen[key(c[1],c[2])]>4 and c~=far then table.insert(candidates,c) end end
for i=1,math.min(8,#candidates) do
 local c=table.remove(candidates,rng:NextInteger(1,#candidates));local coin=part("Coin "..i,Vector3.new(1.5,1.5,1.5),pos(c[1],c[2],1.5),Color3.fromRGB(244,191,65));coin.CanCollide=false
 prompt(coin,"Collect",function(p) local s=state(p);if s.active and not s.coins[i] then s.coins[i]=true;s.n+=1;stat(p,"Coins").Value+=1 end end)
end
local entrance=part("Enter maze",Vector3.new(7,1,7),Vector3.new(0,.5,-24),Color3.fromRGB(75,148,119))
prompt(entrance,"Begin",function(p) local s=state(p);s.coins={};s.n=0;s.active=true;p.Character:PivotTo(CFrame.new(pos(1,1,4))) end)
local exit=part("Exit",Vector3.new(4,.4,4),pos(far[1],far[2],.2),Color3.fromRGB(63,192,132));label(exit,"Exit | need 3 coins")
prompt(exit,"Finish",function(p) local s=state(p);if s.active and s.n>=3 then s.active=false;stat(p,"Wins").Value+=1;p.Character:PivotTo(CFrame.new(0,4,-32)) end end)
local monsters={}
for i=1,math.min(4,#candidates) do local c=candidates[i];local m=part("Maze guardian",Vector3.new(2.5,3,2.5),pos(c[1],c[2],1.5),Color3.fromRGB(189,82,98));m.CanCollide=false;monsters[i]={p=m,x=c[1],z=c[2]} end
while world.Parent do
 task.wait(.7)
 for _,m in ipairs(monsters) do
  local opts={};for _,d in ipairs(dirs) do local x,z=m.x+d[1],m.z+d[2];if valid(x,z) and open[key(x,z)] then table.insert(opts,{x,z}) end end
  if #opts>0 then local c=opts[rng:NextInteger(1,#opts)];m.x,m.z=c[1],c[2];m.p.Position=pos(m.x,m.z,1.5) end
  for _,p in ipairs(Players:GetPlayers()) do local r,h=root(p);if r and state(p).active and (r.Position-m.p.Position).Magnitude<4 then h:TakeDamage(12) end end
 end
end
