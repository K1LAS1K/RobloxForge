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
local board=workspace.RecoveredGeometry
local seats={};local pieces={};local selected=nil;local turn=1;local chain=false;local finished=false
local status=label(part("Status",Vector3.new(8,3,1),Vector3.new(-7,3,-125),Color3.fromRGB(65,92,127)),"Join Red or Blue")
local colors={Color3.fromRGB(194,67,70),Color3.fromRGB(62,130,221)}
local function key(x,z) return (z-1)*8+x end
local function inside(x,z) return x>=1 and x<=8 and z>=1 and z<=8 end
local function center(x,z) return Vector3.new(-59+(x-1)*6,1,-92-(z-1)*6) end
local function update(msg) status.Text=msg or ((turn==1 and "Red" or "Blue").." turn"..(chain and " - continue jump" or "")) end
local function moveVisual(v)
 v.part.Position=center(v.x,v.z);v.part.Color=v.king and colors[v.team]:Lerp(Color3.new(1,1,1),.45) or colors[v.team]
end
local function jumps(v)
 local result={}
 for _,dx in ipairs({-1,1}) do for _,dz in ipairs({-1,1}) do
  if v.king or dz==(v.team==1 and 1 or -1) then
   local x,z=v.x+2*dx,v.z+2*dz;local victim=pieces[key(v.x+dx,v.z+dz)]
   if inside(x,z) and victim and victim.team~=v.team and not pieces[key(x,z)] then result[#result+1]={x=x,z=z,victim=victim} end
  end
 end end
 return result
end
local function moves(v)
 local a=jumps(v);if #a>0 then return a end
 for _,dx in ipairs({-1,1}) do for _,dz in ipairs({-1,1}) do
  if v.king or dz==(v.team==1 and 1 or -1) then local x,z=v.x+dx,v.z+dz;if inside(x,z) and not pieces[key(x,z)] then a[#a+1]={x=x,z=z} end end
 end end;return a
end
local function mustJump(team)
 for _,v in pairs(pieces) do if v.team==team and #jumps(v)>0 then return true end end;return false
end
local function hasMove(team)
 for _,v in pairs(pieces) do if v.team==team and #moves(v)>0 then return true end end;return false
end
local function reset()
 for _,v in pairs(pieces) do v.part:Destroy() end;pieces={};selected=nil;chain=false;turn=1;finished=false
 for z=1,8 do for x=1,8 do
  if (x+z)%2==0 and (z<=3 or z>=6) then local team=z<=3 and 1 or 2
   local p=part("Checker",Vector3.new(3.8,.8,3.8),center(x,z),colors[team]);p.CanCollide=false
   pieces[key(x,z)]={x=x,z=z,team=team,king=false,part=p}
  end
 end end
 update(seats[1] and seats[2] and "Red turn" or "Join Red or Blue")
end
for team=1,2 do
 local p=part(team==1 and "Join Red" or "Join Blue",Vector3.new(5,1,5),Vector3.new(-7,.5,-101-team*6),colors[team])
 prompt(p,"Join",function(pl) if seats[team] or seats[3-team]==pl then return end;seats[team]=pl;if seats[1] and seats[2] then reset() else update("Waiting for opponent") end end)
end
for z=1,8 do for x=1,8 do
 local tile=board:FindFirstChild(("Tile_%d_%d"):format(x,z))
 prompt(tile,"Select / move",function(pl)
  if finished or not seats[1] or not seats[2] or seats[turn]~=pl then return end
  local v=pieces[key(x,z)]
  if v and v.team==turn and not chain then
   if mustJump(turn) and #jumps(v)==0 then return end
   selected=v;update("Selected "..x..","..z);return
  end
  if not selected or v then return end
  local legal=chain and jumps(selected) or moves(selected)
  for _,m in ipairs(legal) do if m.x==x and m.z==z and (m.victim or not mustJump(turn)) then
   pieces[key(selected.x,selected.z)]=nil
   if m.victim then pieces[key(m.victim.x,m.victim.z)]=nil;m.victim.part:Destroy() end
   selected.x=x;selected.z=z;pieces[key(x,z)]=selected
   local promoted=not selected.king and (turn==1 and z==8 or turn==2 and z==1)
   if promoted then selected.king=true end;moveVisual(selected)
   if m.victim and not promoted and #jumps(selected)>0 then chain=true;update();return end
   selected=nil;chain=false;local winner=turn;turn=3-turn
   if not hasMove(turn) then finished=true;stat(seats[winner],"Wins").Value+=1;update((winner==1 and "Red" or "Blue").." wins") else update() end;return
  end end
 end)
end end
prompt(part("Rematch",Vector3.new(5,1,5),Vector3.new(-7,.5,-138),Color3.fromRGB(98,132,107)),"Rematch",function(pl) if finished and (seats[1]==pl or seats[2]==pl) then reset() end end)
Players.PlayerRemoving:Connect(function(pl) for team=1,2 do if seats[team]==pl then seats[team]=nil;reset() end end end)
reset()
