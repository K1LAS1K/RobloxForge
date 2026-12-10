-- Soccer field and match runtime. Original RobloxForge MIT.
local Players=game:GetService("Players")
local Teams=game:GetService("Teams")
local RunService=game:GetService("RunService")
local field=Instance.new("Folder");field.Name="SoccerArena";field.Parent=workspace
local function part(name,size,pos,color,collide)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color
    p.Anchored=true;p.CanCollide=collide;p.Parent=field;return p
end
local red=Color3.fromRGB(210,55,65)
local blue=Color3.fromRGB(55,115,230)
part("Grass",Vector3.new(72,1,112),Vector3.new(0,-.5,0),Color3.fromRGB(46,137,73),true)
for _,x in {-36,36} do part("SideWall",Vector3.new(1,8,112),Vector3.new(x,4,0),Color3.fromRGB(40,70,50),true) end
for _,z in {-56,56} do
    for _,x in {-23,23} do part("EndWall",Vector3.new(26,8,1),Vector3.new(x,4,z),Color3.fromRGB(40,70,50),true) end
end
part("CenterLine",Vector3.new(70,.05,.3),Vector3.new(0,.03,0),Color3.new(1,1,1),false)
local function makeTeam(name,color,z)
    local t=Instance.new("Team");t.Name=name;t.TeamColor=BrickColor.new(color);t.AutoAssignable=false;t.Parent=Teams
    local spawn=Instance.new("SpawnLocation");spawn.Name=name.."Spawn";spawn.Size=Vector3.new(8,.2,8)
    spawn.Position=Vector3.new(0,.1,z);spawn.Anchored=true;spawn.Neutral=false;spawn.TeamColor=t.TeamColor
    spawn.AllowTeamChangeOnTouch=false;spawn.Color=color;spawn.Parent=field
    return t
end
local rt=makeTeam("Red",red,-28)
local bt=makeTeam("Blue",blue,28)
local function assign(p)
    if p.Team==rt or p.Team==bt then return end
    p.Team=if #rt:GetPlayers()<=#bt:GetPlayers() then rt else bt
    p.Neutral=false
end
Players.PlayerAdded:Connect(assign)
for _,p in Players:GetPlayers() do assign(p) end
for _,z in {-56,56} do
    local col=if z<0 then red else blue
    for _,x in {-10,10} do part("GoalPost",Vector3.new(1,8,1),Vector3.new(x,4,z),col,true) end
    part("Crossbar",Vector3.new(21,1,1),Vector3.new(0,8,z),col,true)
    part("GoalBack",Vector3.new(21,8,1),Vector3.new(0,4,z+math.sign(z)*5),col,true).Transparency=.65
    for _,x in {-10,10} do part("GoalSide",Vector3.new(1,8,5),Vector3.new(x,4,z+math.sign(z)*2.5),col,true).Transparency=.65 end
end
local board=part("Scoreboard",Vector3.new(22,8,1),Vector3.new(-35,12,0),Color3.fromRGB(24,30,40),false)
board.Orientation=Vector3.new(0,90,0)
local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Back;gui.Parent=board
local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.TextScaled=true;label.BackgroundTransparency=1
label.TextColor3=Color3.new(1,1,1);label.Font=Enum.Font.GothamBold;label.Parent=gui
local ball=Instance.new("Part");ball.Name="SoccerBall";ball.Shape=Enum.PartType.Ball;ball.Size=Vector3.new(3,3,3)
ball.Color=Color3.new(1,1,1);ball.Position=Vector3.new(0,4,0);ball.Parent=field
ball.CustomPhysicalProperties=PhysicalProperties.new(.7,.3,.65);ball:SetNetworkOwner(nil)
local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Kick";prompt.ObjectText="Soccer ball";prompt.MaxActivationDistance=8
prompt.RequiresLineOfSight=true;prompt.HoldDuration=0;prompt.Parent=ball
local state=Match.new(5)
local last={}
local nextReset=0
local function display()
    label.Text=string.format("RED %d : %d BLUE\n%s",state.red,state.blue,state.winner and (state.winner.." wins!") or state.phase)
end
local function resetBall()
    ball.Anchored=true;ball.CFrame=CFrame.new(0,4,0);ball.AssemblyLinearVelocity=Vector3.zero;ball.AssemblyAngularVelocity=Vector3.zero
    ball.Anchored=false;ball:SetNetworkOwner(nil)
end
Players.PlayerRemoving:Connect(function(p)last[p]=nil end)
prompt.Triggered:Connect(function(p)
    if state.phase~="playing" or (p.Team~=rt and p.Team~=bt) then return end
    local char=p.Character;local hrp=char and char:FindFirstChild("HumanoidRootPart");local hum=char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health<=0 then return end
    local offset=ball.Position-hrp.Position
    if offset.Magnitude>8 or offset.Magnitude<.1 then return end
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={char}
    local hit=workspace:Raycast(hrp.Position,offset,params)
    if not hit or hit.Instance~=ball then return end
    local now=os.clock()
    if now-(last[p] or -math.huge)<.45 then return end
    last[p]=now
    local dir=hrp.CFrame.LookVector;local v=Vector3.new(dir.X,0,dir.Z)
    if v.Magnitude<.01 then return end
    local desired=v.Unit*65+Vector3.new(0,12,0)
    ball:ApplyImpulse((desired-ball.AssemblyLinearVelocity)*ball.AssemblyMass)
end)
display()
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt;if elapsed<.05 then return end;elapsed=0
    local now=os.clock()
    if state.phase~="playing" then
        if now>=nextReset then Match.restart(state);resetBall();prompt.Enabled=true;display() end
        return
    end
    local pos=ball.Position
    if math.abs(pos.X)<=9 and pos.Y>=0 and pos.Y<=7 and math.abs(pos.Z)>=57 and math.abs(pos.Z)<=62 then
        local team=if pos.Z>0 then "Red" else "Blue"
        if Match.goal(state,team,state.round) then
            prompt.Enabled=false;ball.Anchored=true;nextReset=now+(if state.winner then 5 else 2);display()
        end
    elseif pos.Y< -10 or pos.Y>60 or math.abs(pos.X)>45 or math.abs(pos.Z)>65 then resetBall() end
end)
