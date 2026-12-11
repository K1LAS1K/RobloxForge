-- Original RobloxForge sample; no external assets or dependencies.
local Players=game:GetService("Players")
local world=Instance.new("Folder");world.Name="ForgeDemo";world.Parent=workspace
local function part(name,size,pos,color,parent)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos;p.Color=color;p.Parent=parent or world;return p
end
local function label(p,msg)
 local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(280,70);g.StudsOffset=Vector3.new(0,3,0);g.MaxDistance=80;g.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(18,28,45);t.TextColor3=Color3.new(1,1,1);t.TextWrapped=true;t.TextScaled=true;t.Text=msg;t.Parent=g;return t
end
local function root(p)
 local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 if r and h and h.Health>0 then return r end
end
local function prompt(p,action,fn)
 local q=Instance.new("ProximityPrompt");q.ActionText=action;q.ObjectText=p.Name;q.MaxActivationDistance=10;q.HoldDuration=.15;q.RequiresLineOfSight=true;q.Parent=p
 local last=setmetatable({},{__mode="k"})
 q.Triggered:Connect(function(pl)
  local r=root(pl);local now=os.clock()
  if not r or (r.Position-p.Position).Magnitude>12 or now-(last[pl] or -math.huge)<.8 then return end
  last[pl]=now;fn(pl,r)
 end)
end
local N=11;local rng=Random.new();local maze=Instance.new("Folder");maze.Parent=world;local grid,tiles={},{}
local dirs={{1,0},{-1,0},{0,1},{0,-1}}
local function key(x,z) return (z-1)*N+x end
local function inside(x,z) return x>=1 and x<=N and z>=1 and z<=N end
local function pos(x,z,y) return Vector3.new((x-6)*5,y,(z-1)*5-10) end
local function generate()
 maze:ClearAllChildren();grid={};tiles={};local stack={{1,1}};grid[1]=true
 while #stack>0 do
  local c=stack[#stack];local options={}
  for _,d in ipairs(dirs) do local x,z=c[1]+2*d[1],c[2]+2*d[2];if inside(x,z) and not grid[key(x,z)] then table.insert(options,{x,z,d}) end end
  if #options==0 then table.remove(stack) else local v=options[rng:NextInteger(1,#options)];grid[key(v[1],v[2])]=true;grid[key(c[1]+v[3][1],c[2]+v[3][2])]=true;table.insert(stack,{v[1],v[2]}) end
 end
 for z=1,N do for x=1,N do local k=key(x,z);if grid[k] then tiles[k]=part("Path",Vector3.new(5,.2,5),pos(x,z,.1),Color3.fromRGB(54,75,90),maze) else part("Wall",Vector3.new(5,6,5),pos(x,z,3),Color3.fromRGB(115,132,156),maze) end end end
 label(tiles[N*N],"Finish");tiles[N*N].Color=Color3.fromRGB(255,175,61)
end
local function solve()
 for _,p in pairs(tiles) do p.Color=Color3.fromRGB(54,75,90) end
 local q={{1,1}};local front=1;local prev={[1]=0}
 while front<=#q do local c=q[front];front+=1;if key(c[1],c[2])==N*N then break end
  for _,d in ipairs(dirs) do local x,z=c[1]+d[1],c[2]+d[2];if inside(x,z) then local k=key(x,z);if grid[k] and prev[k]==nil then prev[k]=key(c[1],c[2]);table.insert(q,{x,z}) end end end
 end
 local k=N*N;while k and k~=0 do tiles[k].Color=Color3.fromRGB(64,201,224);k=prev[k] end
end
prompt(part("Generate",Vector3.new(6,2,5),Vector3.new(-8,1,-23),Color3.fromRGB(72,125,94)),"Generate",generate)
prompt(part("Solve",Vector3.new(6,2,5),Vector3.new(8,1,-23),Color3.fromRGB(64,112,150)),"Show path",solve)
prompt(part("Entrance",Vector3.new(6,2,5),Vector3.new(0,1,-20),Color3.fromRGB(114,87,150)),"Enter",function(p) p.Character:PivotTo(CFrame.new(pos(1,1,4))) end)
generate()
