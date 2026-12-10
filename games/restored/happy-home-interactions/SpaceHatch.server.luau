-- SpaceHatch: preserve the original door weld offsets and permission modes.
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local m=script.Parent
local a,b=m:FindFirstChild("Door1"),m:FindFirstChild("Door2")
local t1,t2=m:FindFirstChild("TouchDoor1"),m:FindFirstChild("TouchDoor2")
local edge=m:FindFirstChild("OuterEdge")
local owner=m:FindFirstChild("PlayerIdTag")
local config=m:FindFirstChild("Configuration")
local mode=config and config:FindFirstChild("FriendMode")
if not (a and b and t1 and t2 and edge and owner and mode) then return end
if not (a:IsA("BasePart") and b:IsA("BasePart") and t1:IsA("BasePart") and t2:IsA("BasePart") and edge:IsA("BasePart") and owner:IsA("IntValue") and mode:IsA("StringValue")) then return end
local w1,w2=a:FindFirstChild("DoorWeld"),b:FindFirstChild("DoorWeld")
if not (w1 and w2 and w1:IsA("JointInstance") and w2:IsA("JointInstance") and w1.Part0==a and w2.Part0==b and w1.Part1==edge and w2.Part1==edge) then return end
local close1,close2=w1.C1,w2.C1
local open1,open2=close1+Vector3.new(0,0,2),close2+Vector3.new(0,0,-2)
local deadline=0
local opened=false
local checking={}
local last={}
local tweens={}
local function near(player)
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    return root and hum and hum.Health>0 and math.min((root.Position-t1.Position).Magnitude,(root.Position-t2.Position).Magnitude)<=8
end
local function permit(player)
    local value,id=mode.Value,owner.Value
    if value=="Everyone" then return true end
    if id<=0 then return false end
    if value=="Only Me" then return player.UserId==id end
    if value=="Friends" then return player.UserId==id or player:IsFriendsWith(id) end
    if value=="Group" then return player:IsInGroup(id) end
    -- Best Friends no longer has a supported membership API; unknown modes fail closed.
    return false
end
local function move(open)
    for _, tween in tweens do tween:Cancel() end
    tweens={TweenService:Create(w1,TweenInfo.new(1),{C1=if open then open1 else close1}),TweenService:Create(w2,TweenInfo.new(1),{C1=if open then open2 else close2})}
    for _, tween in tweens do tween:Play() end
    opened=open
end
local function touched(hit)
    local player=hit.Parent and Players:GetPlayerFromCharacter(hit.Parent)
    if not player or not near(player) or checking[player] then return end
    local now=os.clock()
    if now-(last[player] or -math.huge)<1 then return end
    last[player]=now; checking[player]=true
    local ok,allowed=pcall(permit,player)
    checking[player]=nil
    if ok and allowed and player.Parent==Players and near(player) and m:IsDescendantOf(workspace) and w1.Parent and w2.Parent then
        deadline=os.clock()+4
        if not opened then move(true) end
    end
end
local c1=t1.Touched:Connect(touched)
local c2=t2.Touched:Connect(touched)
local removing=Players.PlayerRemoving:Connect(function(p) last[p]=nil;checking[p]=nil end)
while m:IsDescendantOf(workspace) and w1.Parent and w2.Parent do
    task.wait(.25)
    if opened and os.clock()>=deadline then
        local occupied=false
        for _, p in Players:GetPlayers() do if near(p) then occupied=true;break end end
        if not occupied then move(false) end
    end
end
c1:Disconnect();c2:Disconnect();removing:Disconnect()
for _, tween in tweens do tween:Cancel() end
