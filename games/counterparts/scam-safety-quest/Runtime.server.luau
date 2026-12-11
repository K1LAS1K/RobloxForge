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
local scenarios={
 {"A stranger offers free currency for your password.","Refuse and report","Share password"},
 {"An unfamiliar link asks you to sign in.","Open the official site yourself","Sign in through the link"},
 {"A message asks for a login verification code.","Keep the code private","Send the code"},
 {"A trade offer says you must pay first outside the game.","Use official trading tools","Send payment elsewhere"},
 {"An account promises a reward if you install an unknown file.","Do not install it","Run the file"}
}
local states=setmetatable({},{__mode="k"})
for i,scenario in ipairs(scenarios) do
 local x=(i-3)*24
 local p=part("Scenario "..i,Vector3.new(8,5,2),Vector3.new(x,3,5),Color3.fromRGB(66,105,151));label(p,scenario[1])
 local a=part("Safe answer",Vector3.new(7,1,7),Vector3.new(x-5,.5,-4),Color3.fromRGB(73,155,111));label(a,scenario[2])
 local b=part("Other answer",Vector3.new(7,1,7),Vector3.new(x+5,.5,-4),Color3.fromRGB(182,93,78));label(b,scenario[3])
 prompt(a,"Choose",function(pl)
  local s=states[pl] or {};states[pl]=s
  if not s[i] then s[i]=true;stat(pl,"Clues").Value+=1;stat(pl,"Shields").Value+=1 end
  pl:SetAttribute("SafetyFeedback","Good choice: "..scenario[2])
  if stat(pl,"Clues").Value==#scenarios then stat(pl,"Complete").Value=1 end
 end)
 prompt(b,"Choose",function(pl) pl:SetAttribute("SafetyFeedback","Try again: "..scenario[2]) end)
end
local function setup(pl)
 local g=Instance.new("ScreenGui");g.ResetOnSpawn=false;g.Name="SafetyFeedback";g.Parent=pl:WaitForChild("PlayerGui",10);if not g.Parent then g:Destroy();return end
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(.8,.085);t.Position=UDim2.fromScale(.1,.08);t.TextScaled=true;t.TextWrapped=true;t.BackgroundColor3=Color3.fromRGB(26,40,58);t.TextColor3=Color3.new(1,1,1);t.Parent=g
 local function update() t.Text=pl:GetAttribute("SafetyFeedback") or "Visit the five safety stations" end
 pl:GetAttributeChangedSignal("SafetyFeedback"):Connect(update);update()
end
Players.PlayerAdded:Connect(setup);for _,pl in ipairs(Players:GetPlayers()) do task.spawn(setup,pl) end
