-- Local exploration score. A new visit to each named room is recorded per life.
local Players=game:GetService("Players")
local rooms={"LivingRoom","BottomFloor","Upstairs","TopFloor","SoulSpire","RegenScenery"}
local points={}
for _,name in ipairs(rooms) do
 local room=workspace:FindFirstChild(name)
 if room and room:IsA("Model") then
  local cf,size=room:GetBoundingBox()
  points[name]={cf=cf,size=size}
 end
end
local state={}
local function setup(p)
 if state[p] then return end
 local f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p
 local score=Instance.new("IntValue");score.Name="Rooms";score.Parent=f
 state[p]={seen={},score=score,character=nil}
end
Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(p) state[p]=nil end)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
while script.Parent do
 task.wait(.5)
 for p,s in pairs(state) do
  local c=p.Character
  if c~=s.character then s.character=c;s.seen={};s.score.Value=0 end
  local root=c and c:FindFirstChild("HumanoidRootPart")
  local h=c and c:FindFirstChildOfClass("Humanoid")
  if root and h and h.Health>0 then
   for name,b in pairs(points) do
    local v=b.cf:PointToObjectSpace(root.Position)
    if not s.seen[name] and math.abs(v.X)<=b.size.X/2+2 and math.abs(v.Y)<=b.size.Y/2+5 and math.abs(v.Z)<=b.size.Z/2+2 then
     s.seen[name]=true;s.score.Value+=1
    end
   end
  end
 end
end
