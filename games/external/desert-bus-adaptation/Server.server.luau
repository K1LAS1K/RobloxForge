-- Original standalone runtime, using exact MIT source models.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local SS=game:GetService("ServerStorage")
local RunService=game:GetService("RunService")
local models=SS:WaitForChild("DesertModels")
local bus=models.Bus:Clone();bus.Parent=workspace
local body=bus:FindFirstChild("Body",true)
assert(body and body:IsA("BasePart"))
bus:PivotTo(CFrame.new(0,3,0)*body.CFrame:Inverse()*bus:GetPivot())
for _,d in bus:GetDescendants() do if d:IsA("BasePart") then d.Anchored=true end end
local seat=bus:FindFirstChild("DriverSeat",true)
assert(seat and seat:IsA("Seat"))
local lobby=models.Lobby:Clone();lobby.Parent=workspace;lobby:PivotTo(CFrame.new(90,2,0))
local spawn=lobby:FindFirstChildWhichIsA("SpawnLocation",true)
assert(spawn)
local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Board bus";prompt.ObjectText="Desert Bus";prompt.MaxActivationDistance=12;prompt.Parent=spawn
local road={}
for i=-4,4 do
    local m=models.RoadSegment:Clone();m.Name="Road_"..i;m.Parent=workspace
    for _,d in m:GetDescendants() do
        if d:IsA("BasePart") then d.Anchored=true;d.CanCollide=false;d.CanTouch=false;d.CanQuery=false end
    end
    table.insert(road,{model=m,index=i})
end
local remote=Instance.new("RemoteEvent");remote.Name="DesertSteer";remote.Parent=RS
local status=Instance.new("Folder");status.Name="DesertTripStatus";status.Parent=RS
local state=nil
local driver=nil
local input=0
local lastInput=-math.huge
local lastRequest={}
local resetAt=0
local message="Board the bus and take the driver seat"
local function sync()
    status:SetAttribute("Message",message)
    status:SetAttribute("Driver",driver and driver.UserId or 0)
    status:SetAttribute("Distance",state and math.floor(state.distance) or 0)
    status:SetAttribute("Target",1200)
    status:SetAttribute("Offset",state and math.floor(state.lateral*10)/10 or 0)
    status:SetAttribute("Phase",state and state.phase or "idle")
end
local function getDriver()
    local h=seat.Occupant
    return h and h.Parent and Players:GetPlayerFromCharacter(h.Parent)
end
local function reset()
    state=nil;input=0;lastInput=-math.huge;resetAt=0;message="Board the bus and take the driver seat"
end
prompt.Triggered:Connect(function(p)
    local char=p.Character;local h=char and char:FindFirstChildOfClass("Humanoid")
    local hrp=char and char:FindFirstChild("HumanoidRootPart")
    if not h or h.Health<=0 or not hrp or (hrp.Position-spawn.Position).Magnitude>15 then return end
    if h.SeatPart then return end
    local chosen=not seat.Occupant and seat or nil
    if not chosen then for _,d in bus:GetDescendants() do if d:IsA("Seat") and not d.Occupant then chosen=d;break end end end
    if chosen then char:PivotTo(chosen.CFrame*CFrame.new(0,3,0));chosen:Sit(h) end
end)
remote.OnServerEvent:Connect(function(p,value)
    if p~=driver or p~=getDriver() or not state or state.phase~="driving" then return end
    if type(value)~="number" or (value~=-1 and value~=0 and value~=1) then return end
    local now=os.clock()
    if now-(lastRequest[p] or -math.huge)<.06 then return end
    lastRequest[p]=now;input=value;lastInput=now
end)
Players.PlayerRemoving:Connect(function(p) lastRequest[p]=nil;if p==driver then driver=nil;reset() end end)
local function draw()
    local distance=state and state.distance or 0
    local lateral=state and state.lateral or 0
    for _,rec in road do
        -- Fixed nine tiles recycle; actual bus stays still to preserve seat/weld physics.
        local z=((rec.index*40+distance+180)%360)-180
        rec.model:PivotTo(CFrame.new(-lateral,.5,z))
    end
end
sync();draw()
local acc=0
RunService.Heartbeat:Connect(function(dt)
    acc+=math.min(dt,.25)
    if acc<.08 then return end
    local step=math.min(acc,.25);acc=0
    local actual=getDriver()
    if actual~=driver then driver=actual;reset() end
    if driver and not state then state=Trip.new(1200);message="Steer left/right to stay on the road"
    elseif driver and state and state.phase~="driving" and os.clock()>=resetAt then state=Trip.new(1200);message="New trip";input=0;lastInput=-math.huge end
    if state and state.phase=="driving" then
        Trip.step(state,step,if os.clock()-lastInput<.5 then input else 0)
        if state.phase~="driving" then
            message=if state.phase=="finished" then "Arrived! Next trip in five seconds" else "Off road! Next trip in five seconds"
            resetAt=os.clock()+5
        end
    end
    draw();sync()
end)
