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
local center=Vector3.new(-225,2,0)
part("New arcade floor",Vector3.new(660,2,270),Vector3.new(-230,-.5,15),Color3.fromRGB(89,80,100))
local start=part("Card recognition",Vector3.new(6,2,5),center+Vector3.new(0,1,-9),Color3.fromRGB(67,120,155));label(start,"Practice only - no betting")
local questions={
 {hand="2H 2C 7S",choices={"Pair","Three alike","All same suit"},answer=1},
 {hand="5H 5C 5S",choices={"Run","Three alike","Pair"},answer=2},
 {hand="3D 6D 9D",choices={"Pair","Run","All same suit"},answer=3},
 {hand="4C 5D 6S",choices={"Run","Three alike","Pair"},answer=1},
 {hand="7S 7H 10C",choices={"Run","All same suit","Pair"},answer=3}
}
local states={}
local function setup(p)
 local pg=p:WaitForChild("PlayerGui",10);if not pg or p.Parent~=Players then return end
 local g=Instance.new("ScreenGui");g.Name="CardPractice";g.ResetOnSpawn=false;g.Parent=pg
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(.8,.13);t.Position=UDim2.fromScale(.1,.09);t.TextScaled=true;t.TextWrapped=true;t.BackgroundColor3=Color3.fromRGB(31,44,63);t.TextColor3=Color3.new(1,1,1);t.Text="Walk to the practice desk";t.Parent=g
 states[p]={index=1,active=false,text=t}
end
local function show(s)
 local q=questions[s.index];s.text.Text=q and (q.hand.." | 1: "..q.choices[1].." | 2: "..q.choices[2].." | 3: "..q.choices[3]) or "Practice complete"
end
Players.PlayerAdded:Connect(setup);for _,p in ipairs(Players:GetPlayers()) do task.spawn(setup,p) end
prompt(start,"Start practice",function(p) local s=states[p];if not s or s.active then return end;s.index=1;s.active=true;show(s) end)
for i=1,3 do
 local q=part("Answer "..i,Vector3.new(6,1,6),center+Vector3.new((i-2)*9,0,4),Color3.fromRGB(77,145,128));label(q,"Answer "..i)
 prompt(q,"Select",function(p)
  local s=states[p];if not s or not s.active then return end;local qn=questions[s.index]
  if i==qn.answer then stat(p,"Correct").Value+=1;s.index+=1;if s.index>#questions then s.active=false;stat(p,"Completed").Value+=1 end;show(s) else s.text.Text="Try again | "..qn.hand.." | 1: "..qn.choices[1].." | 2: "..qn.choices[2].." | 3: "..qn.choices[3] end
 end)
end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
