-- Modern server-owned arena replacement. Aim with character facing; no client damage or position arguments.
local Players=game:GetService("Players")
local Debris=game:GetService("Debris")
local StarterPack=game:GetService("StarterPack")
for _,v in ipairs(StarterPack:GetChildren()) do if v:IsA("HopperBin") then v:Destroy() end end
local registered={}
local function setup(p)
 if registered[p] then return end
 registered[p]=true
 local stats=Instance.new("Folder");stats.Name="leaderstats";stats.Parent=p
 local kos=Instance.new("IntValue");kos.Name="KOs";kos.Parent=stats
 local deaths=Instance.new("IntValue");deaths.Name="Wipeouts";deaths.Parent=stats
 local seen=setmetatable({}, {__mode="k"})
 local function spawn(c)
  if seen[c] then return end
  seen[c]=true
  local h=c:WaitForChild("Humanoid",10)
  if not h or p.Character~=c then return end
  h.Died:Once(function() deaths.Value+=1 end)
  local tool=Instance.new("Tool");tool.Name="Arena Blaster";tool.RequiresHandle=false;tool.CanBeDropped=false
  local last=-math.huge
  tool.Activated:Connect(function()
   local root=c:FindFirstChild("HumanoidRootPart")
   local now=os.clock()
   if p.Character~=c or tool.Parent~=c or h.Health<=0 or not root or now-last<0.7 then return end
   last=now
   local origin=root.Position+Vector3.new(0,1.4,0)
   local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c}
   local ray=workspace:Raycast(origin,root.CFrame.LookVector*120,params)
   local target=ray and ray.Position or origin+root.CFrame.LookVector*120
   local length=(target-origin).Magnitude
   if length>0.01 then
    local beam=Instance.new("Part");beam.Anchored=true;beam.CanCollide=false;beam.CanTouch=false;beam.CanQuery=false
    beam.Material=Enum.Material.Neon;beam.Color=Color3.fromRGB(255,135,40);beam.Size=Vector3.new(.22,.22,length)
    beam.CFrame=CFrame.lookAt((origin+target)/2,target);beam.Parent=workspace;Debris:AddItem(beam,.12)
   end
   local model=ray and ray.Instance:FindFirstAncestorOfClass("Model")
   local victim=model and Players:GetPlayerFromCharacter(model)
   local other=model and model:FindFirstChildOfClass("Humanoid")
   if victim and victim~=p and other and other.Health>0 then
    other:TakeDamage(35)
    if other.Health<=0 then kos.Value+=1 end
   end
  end)
  local backpack=p:WaitForChild("Backpack",10)
  if backpack and p.Character==c then tool.Parent=backpack else tool:Destroy() end
 end
 p.CharacterAdded:Connect(spawn)
 if p.Character then task.spawn(spawn,p.Character) end
end
Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(p) registered[p]=nil end)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
