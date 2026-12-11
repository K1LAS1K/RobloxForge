-- Independent bounded survival adaptation of the historical factory concept.
local Players=game:GetService("Players")
local Debris=game:GetService("Debris")
for _,v in ipairs(game:GetService("StarterPack"):GetChildren()) do if v:IsA("HopperBin") then v:Destroy() end end
local original=workspace:FindFirstChild("Killbot")
local anchor=Vector3.new(0,15,0)
if original and original:IsA("Model") then anchor=original:GetPivot().Position;original:Destroy() end
local folder=Instance.new("Folder");folder.Name="ForgeKillbots";folder.Parent=workspace
local bots,players={},{}
local function setup(p)
 if players[p] then return end
 local stats=Instance.new("Folder");stats.Name="leaderstats";stats.Parent=p
 local kills=Instance.new("IntValue");kills.Name="Bots";kills.Parent=stats
 local survival=Instance.new("IntValue");survival.Name="Survival";survival.Parent=stats
 players[p]={kills=kills,survival=survival}
 local function spawn(c)
  local h=c:WaitForChild("Humanoid",10)
  local root=c:WaitForChild("HumanoidRootPart",10)
  if not h or not root or p.Character~=c then return end
  survival.Value=0
  local tool=Instance.new("Tool");tool.Name="Bot Blaster";tool.RequiresHandle=false;tool.CanBeDropped=false
  local last=-math.huge
  tool.Activated:Connect(function()
   local now=os.clock()
   if tool.Parent~=c or p.Character~=c or h.Health<=0 or now-last<.45 then return end
   last=now
   local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c}
   local hit=workspace:Raycast(root.Position+Vector3.new(0,1,0),root.CFrame.LookVector*100,params)
   local bot=hit and bots[hit.Instance]
   if bot then
    bot.hp-=1
    if bot.hp<=0 then bots[hit.Instance]=nil;hit.Instance:Destroy();kills.Value+=1 end
   end
  end)
  local pack=p:WaitForChild("Backpack",10)
  if pack and p.Character==c then tool.Parent=pack else tool:Destroy() end
 end
 p.CharacterAdded:Connect(spawn)
 if p.Character then task.spawn(spawn,p.Character) end
end
Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(p) players[p]=nil end)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
local function nearest(pos)
 local best,dist=nil,100
 for p in pairs(players) do
  local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
  if r and h and h.Health>0 then local d=(r.Position-pos).Magnitude;if d<dist then best={c=c,h=h,r=r};dist=d end end
 end
 return best,dist
end
local t,nextSpawn,nextSecond=0,0,1
while script.Parent and folder.Parent do
 local dt=math.min(task.wait(.15),.3);t+=dt
 local count=0
 for part,bot in pairs(bots) do
  if not part.Parent then bots[part]=nil else
   count+=1
   local target,dist=nearest(part.Position)
   if target then
    local desired=target.r.Position+Vector3.new(0,1,0)-part.Position
    if desired.Magnitude>2 then
     local step=desired.Unit*math.min(desired.Magnitude,dt*9)
     local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={folder,target.c}
     if not workspace:Raycast(part.Position,step,params) then part.Position+=step end
    end
    if dist<5 and t>=bot.attack then bot.attack=t+1;target.h:TakeDamage(12) end
   end
   if t-bot.born>90 then bots[part]=nil;part:Destroy();count-=1 end
  end
 end
 if t>=nextSpawn and count<8 and next(players) then
  nextSpawn=t+4
  local part=Instance.new("Part");part.Name="Killbot";part.Shape=Enum.PartType.Ball;part.Size=Vector3.new(4,4,4)
  part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.Material=Enum.Material.Neon;part.Color=Color3.fromRGB(216,64,55)
  part.Position=anchor+Vector3.new(math.random(-18,18),3,math.random(-18,18));part.Parent=folder
  bots[part]={hp=3,attack=0,born=t}
 end
 if t>=nextSecond then
  nextSecond=t+1
  for p,s in pairs(players) do local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");if h and h.Health>0 then s.survival.Value+=1 end end
 end
end
folder:Destroy()
