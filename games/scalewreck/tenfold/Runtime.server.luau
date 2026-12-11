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
local rng=Random.new();local states={}
local requirements={{{"set",3},{"set",3}},{{"set",3},{"run",4}},{{"set",4},{"run",4}},{{"run",7}},{{"run",8}},{{"run",9}},{{"set",4},{"set",4}},{{"color",7}},{{"set",5},{"run",2}},{{"set",5},{"run",3}}}
local goals={"2 sets of 3","set 3 + run 4","set 4 + run 4","run 7","run 8","run 9","2 sets of 4","7 of a color","set 5 + run 2","set 5 + run 3"}
local function deal(s)
 local d={};for c=1,4 do for v=1,12 do for copy=1,2 do table.insert(d,{c,v}) end end end
 for i=#d,2,-1 do local j=rng:NextInteger(1,i);d[i],d[j]=d[j],d[i] end
 s.deck=d;s.hand={};for i=1,10 do s.hand[i]=table.remove(d) end;s.drawn=false
end
local function canPhase(hand,reqs)
 local function match(k,used)
  local req=reqs[k];if not req then return true end
  local chosen={}
  local function choose(start,mask)
   if #chosen==req[2] then
    local first=hand[chosen[1]];local seen={};local low,high=12,1
    for _,i in ipairs(chosen) do local c=hand[i]
     if req[1]=="set" and c[2]~=first[2] or req[1]=="color" and c[1]~=first[1] then return false end
     if req[1]=="run" then if seen[c[2]] then return false end;seen[c[2]]=true;low=math.min(low,c[2]);high=math.max(high,c[2]) end
    end
    return (req[1]~="run" or high-low+1==#chosen) and match(k+1,mask)
   end
   for i=start,#hand do local bit=2^(i-1);if bit32.band(mask,bit)==0 then chosen[#chosen+1]=i;if choose(i+1,bit32.bor(mask,bit)) then return true end;chosen[#chosen]=nil end end
   return false
  end
  return choose(1,used)
 end
 return match(1,0)
end
local function update(s,msg)
 local pieces={};local colors={"R","B","G","Y"}
 for i,c in ipairs(s.hand) do pieces[i]=i..":"..colors[c[1]]..c[2] end
 s.text.Text=("Phase %d: %s | %s | %s"):format(math.min(s.phase,10),goals[s.phase] or "Complete",table.concat(pieces," "),msg or "")
end
local function setup(p)
 if states[p] then return end
 local gui=Instance.new("ScreenGui");gui.Name="TenfoldPractice";gui.ResetOnSpawn=false;gui.Parent=p:WaitForChild("PlayerGui",10)
 if not gui.Parent then gui:Destroy();return end
 local t=Instance.new("TextLabel");t.Size=UDim2.new(.9,0,0,105);t.Position=UDim2.fromScale(.05,.1);t.TextWrapped=true;t.TextScaled=true;t.BackgroundColor3=Color3.fromRGB(27,40,56);t.TextColor3=Color3.new(1,1,1);t.Parent=gui
 local s={phase=1,text=t};states[p]=s;deal(s);update(s,"Use table controls")
end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do task.spawn(setup,p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
prompt(part("Draw",Vector3.new(5,1,5),Vector3.new(-8,.5,-42),Color3.fromRGB(77,149,110)),"Draw",function(p) local s=states[p];if s and s.phase<=10 and not s.drawn and #s.deck>0 then table.insert(s.hand,table.remove(s.deck));s.drawn=true;update(s,"Choose discard") end end)
prompt(part("Check phase",Vector3.new(5,1,5),Vector3.new(8,.5,-42),Color3.fromRGB(75,122,165)),"Check",function(p) local s=states[p];if not s or s.phase>10 then return end;if canPhase(s.hand,requirements[s.phase]) then s.phase+=1;stat(p,"Phases").Value=s.phase-1;if s.phase<=10 then deal(s) end;update(s,"Phase complete") else update(s,"Not ready") end end)
for i=1,11 do
 local p=part("Discard "..i,Vector3.new(3,1,3),Vector3.new((i-6)*3.4,.5,-35),Color3.fromRGB(102,122,143))
 prompt(p,"Discard "..i,function(pl) local s=states[pl];if s and s.phase<=10 and s.drawn and s.hand[i] then table.remove(s.hand,i);s.drawn=false;update(s,"Draw again") end end)
end
