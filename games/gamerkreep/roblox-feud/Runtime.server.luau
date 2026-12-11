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
local map=workspace.RecoveredGeometry
local s1=label(map.Family1Score,"Red: 0");local s2=label(map.Family2Score,"Blue: 0");local question=label(map.CurrentScore,"Join a team")
local qboard=part("Question",Vector3.new(8,3,1),Vector3.new(16,4,-30),Color3.fromRGB(40,82,125));local qtext=label(qboard,"Join a team")
local answers={
 {"Which animal is a mammal?",{"Shark","Dolphin","Trout"},2},
 {"Which planet is closest to the Sun?",{"Mercury","Earth","Mars"},1},
 {"How many sides does a hexagon have?",{"Five","Seven","Six"},3},
 {"Which gas do plants absorb?",{"Oxygen","Carbon dioxide","Helium"},2},
 {"Which number is prime?",{"21","29","35"},2}
}
local teams={};local scores={0,0};local index=1;local holder=nil;local deadline=0;local locked=false;local buttons={}
local function display(msg)
 qtext.Text=msg or answers[index][1];question.Text=qtext.Text;s1.Text="Red: "..scores[1];s2.Text="Blue: "..scores[2]
 for i,v in ipairs(buttons) do v.Text=answers[index][2][i] end
end
for team=1,2 do
 local p=part("Join "..team,Vector3.new(5,1,5),Vector3.new(12,.5,-22.31+(team==1 and -8 or 8)),team==1 and Color3.fromRGB(193,75,78) or Color3.fromRGB(69,134,213))
 prompt(p,"Join",function(pl) if holder==pl then return end;teams[pl]=team;display() end)
 local buzzer=part("Buzzer "..team,Vector3.new(2,1,2),Vector3.new(24.04,2.5,-22.31+(team==1 and -3 or 3)),p.Color)
 prompt(buzzer,"Buzz",function(pl) if not locked and not holder and teams[pl]==team then holder=pl;deadline=os.clock()+12;display(pl.Name.." - choose answer") end end)
end
local function nextQuestion(msg)
 locked=true;holder=nil;display(msg);task.delay(2,function() index=index%#answers+1;locked=false;display() end)
end
for i=1,3 do
 local p=part("Answer "..i,Vector3.new(5,1,4),Vector3.new(18,.5,-22.31+(i-2)*6),Color3.fromRGB(85,128,152));buttons[i]=label(p,"")
 prompt(p,"Answer",function(pl)
  if locked or holder~=pl or os.clock()>deadline or not teams[pl] then return end
  if i==answers[index][3] then scores[teams[pl]]+=10;stat(pl,"Correct").Value+=1;nextQuestion("Correct!") else nextQuestion("Incorrect") end
 end)
end
Players.PlayerRemoving:Connect(function(pl) teams[pl]=nil;if holder==pl then nextQuestion("Next question") end end)
display()
while world.Parent do if holder and not locked and os.clock()>deadline then nextQuestion("Time expired") end;task.wait(.25) end
