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
local remote=Instance.new("RemoteEvent");remote.Name="ForgeDialogue";remote.Parent=game:GetService("ReplicatedStorage")
local npc=part("Archivist",Vector3.new(3,6,3),Vector3.new(0,3,-10),Color3.fromRGB(128,102,170));label(npc,"Archivist")
local token=part("Lost parcel",Vector3.new(2,2,2),Vector3.new(18,1,12),Color3.fromRGB(231,175,75));label(token,"Quest parcel")
local states={}
local function state(p) if not states[p] then states[p]={stage=0,node="greet",rev=0,last=-math.huge} end;return states[p] end
local function view(p,s)
 local text,choices
 if s.stage==3 then text="Thank you. The archive is restored.";choices={"Close"}
 elseif s.stage==2 then text="You found my parcel! Return it?";choices={"Return parcel","Close"}
 elseif s.stage==1 then text="Look for the parcel near the eastern marker.";choices={"Close"}
 elseif s.node=="details" then text="A parcel is missing. Will you recover it?";choices={"Accept","Back"}
 else text="Welcome to the archive.";choices={"Learn about the quest","Close"} end
 s.rev+=1;remote:FireClient(p,s.rev,text,choices)
end
prompt(npc,"Speak",function(p) local s=state(p);s.node="greet";view(p,s) end)
prompt(token,"Collect",function(p) local s=state(p);if s.stage==1 then s.stage=2 end end)
remote.OnServerEvent:Connect(function(p,revision,choice)
 local s=states[p];local rr=root(p);local now=os.clock()
 if not s or not rr or (rr.Position-npc.Position).Magnitude>12 or revision~=s.rev or now-s.last<.25 or type(choice)~="number" or choice%1~=0 then return end
 s.last=now
 if s.stage==2 and choice==1 then s.stage=3;stat(p,"Quests").Value+=1;view(p,s)
 elseif s.stage==0 and s.node=="greet" and choice==1 then s.node="details";view(p,s)
 elseif s.stage==0 and s.node=="details" then if choice==1 then s.stage=1;view(p,s) elseif choice==2 then s.node="greet";view(p,s) end
 else s.rev+=1;remote:FireClient(p,s.rev,"",{}) end
end)
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
