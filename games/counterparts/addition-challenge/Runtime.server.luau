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
local remote=Instance.new("RemoteEvent");remote.Name="ForgeAddition";remote.Parent=game:GetService("ReplicatedStorage")
local modes={Classic={time=30,limit=math.huge},Blitz={time=10,limit=90},Zen={time=90,limit=math.huge},Survival={time=20,limit=math.huge},TimeAttack={time=30,limit=120}}
local function send(p,s,msg)
 remote:FireClient(p,s.mode,s.id,s.a,s.b,s.score,s.streak,s.deadline and math.max(0,s.deadline-os.clock()) or 0,s.active,msg)
end
local function question(s)
 s.id+=1;local n=s.mode=="Zen" and 9 or math.min(99,9+math.floor(s.correct/10)*10)
 s.a=rng:NextInteger(1,n);s.b=rng:NextInteger(1,n);s.begin=os.clock()
 s.deadline=math.min(s.begin+modes[s.mode].time,s.endTime)
end
remote.OnServerEvent:Connect(function(p,action,value,id)
 local now=os.clock();local s=states[p]
 if s and now-s.last<.2 then return end
 if action=="Start" then
  if type(value)~="string" or not modes[value] then return end
  local previous=s and s.id or 0;s={mode=value,id=previous,score=0,streak=0,correct=0,active=true,last=now,endTime=now+modes[value].limit};states[p]=s;question(s);send(p,s,"Solve")
 elseif s then
  s.last=now
  if action=="View" then send(p,s,"Ready");return end
  if action~="Answer" or not s.active or type(id)~="number" or id~=s.id or type(value)~="number" or value~=value or value%1~=0 or value<0 or value>198 then return end
  if now>=s.deadline then
   s.streak=0;if s.mode=="Survival" or now>=s.endTime then s.active=false else question(s) end;send(p,s,"Time expired");return
  end
  local correct=value==s.a+s.b
  if correct then
   s.streak+=1;s.correct+=1;s.score=math.min(999999,s.score+math.floor(10*(1+.5*math.max(0,(s.deadline-now)/modes[s.mode].time))*math.min(3,1+.1*(s.streak-1))*(s.mode=="Blitz" and 1.5 or 1)))
   stat(p,"Best").Value=math.max(stat(p,"Best").Value,s.score)
  else s.streak=0;if s.mode=="Survival" then s.active=false end end
  if now>=s.endTime then s.active=false end
  if s.active then question(s) end;send(p,s,correct and "Correct" or "Incorrect")
 end
end)
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
while world.Parent do task.wait(.5);local now=os.clock();for p,s in pairs(states) do if s.active and now>=s.deadline then s.streak=0;if s.mode=="Survival" or now>=s.endTime then s.active=false else question(s) end;send(p,s,"Time expired") end end end
