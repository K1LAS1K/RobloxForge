-- Independently authored RobloxForge demonstration.
local Players=game:GetService("Players")
local world=Instance.new("Folder");world.Name="ForgeDemo";world.Parent=workspace
local function part(name,size,position,color)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=position;p.Color=color;p.Parent=world;return p
end
local function label(p,msg)
 local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(240,68);g.StudsOffset=Vector3.new(0,3,0);g.MaxDistance=70;g.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(20,32,48);t.TextColor3=Color3.new(1,1,1);t.TextScaled=true;t.TextWrapped=true;t.Text=msg;t.Parent=g;return t
end
local function root(player)
 local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return r,h end
end
local function prompt(p,action,callback)
 local q=Instance.new("ProximityPrompt");q.ActionText=action;q.ObjectText=p.Name;q.MaxActivationDistance=9;q.RequiresLineOfSight=true;q.Parent=p
 local last=setmetatable({},{__mode="k"})
 q.Triggered:Connect(function(player)
  local r=root(player);local now=os.clock()
  if not r or (r.Position-p.Position).Magnitude>11 or now-(last[player] or -math.huge)<.5 then return end
  last[player]=now;callback(player,r)
 end)
end
local remote=Instance.new("RemoteEvent");remote.Name="ForgeCardLab";remote.Parent=game:GetService("ReplicatedStorage")
local tablePart=part("Card table",Vector3.new(12,2,8),Vector3.new(0,1,-12),Color3.fromRGB(58,114,85));label(tablePart,"Card Lab: walk near the table, draw, discard or meld a set.")
local states={};local rng=Random.new()
local function newState()
 local deck={};for suit=1,4 do for rank=1,13 do table.insert(deck,{suit=suit,rank=rank}) end end
 for i=#deck,2,-1 do local j=rng:NextInteger(1,i);deck[i],deck[j]=deck[j],deck[i] end
 local hand={};for i=1,7 do hand[i]=table.remove(deck) end
 return {deck=deck,hand=hand,drawn=false,score=0,rev=0,last=-math.huge}
end
local function send(p,s) remote:FireClient(p,s.hand,s.drawn,s.score,#s.deck,s.rev) end
remote.OnServerEvent:Connect(function(p,action,rev,index)
 local r=root(p);if not r or (r.Position-tablePart.Position).Magnitude>14 then return end
 local s=states[p];if not s then s=newState();states[p]=s end
 local now=os.clock();if now-s.last<.25 then return end;s.last=now
 if action=="View" then send(p,s);return end
 if type(rev)~="number" or rev~=s.rev then send(p,s);return end
 if action=="Reset" then local oldRev=s.rev;s=newState();s.rev=oldRev;s.last=now;states[p]=s
 elseif action=="Draw" and not s.drawn and #s.deck>0 and #s.hand<8 then table.insert(s.hand,table.remove(s.deck));s.drawn=true
 elseif action=="Discard" and s.drawn and type(index)=="number" and index%1==0 and s.hand[index] then table.remove(s.hand,index);s.drawn=false
 elseif action=="Meld" and s.drawn and type(index)=="number" and index%1==0 and s.hand[index] then
  local rank=s.hand[index].rank;local matching={}
  for i,c in ipairs(s.hand) do if c.rank==rank then table.insert(matching,i) end end
  if #matching<3 then send(p,s);return end
  for i=#matching,1,-1 do table.remove(s.hand,matching[i]) end
  s.score+=#matching;s.drawn=false
 else send(p,s);return end
 s.rev+=1;send(p,s)
end)
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
