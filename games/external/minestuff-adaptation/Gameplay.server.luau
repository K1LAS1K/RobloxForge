-- MineStuff-inspired finite mining demo. Original RobloxForge MIT code.
local Players = game:GetService("Players")
local map = Instance.new("Folder")
map.Name = "MineBlocks"
map.Parent = workspace
local size = 3
local maxBlocks = 12*12*5
local live = 0
local cycle = 0
local nextMine = {}
local rng = Random.new(741)
local palette = {
    {name="Stone",value=1,color=Color3.fromRGB(100,104,112)},
    {name="Copper",value=3,color=Color3.fromRGB(181,114,69)},
    {name="Crystal",value=8,color=Color3.fromRGB(55,191,219)},
}
local function playerStats(player)
    if player:FindFirstChild("leaderstats") then return end
    local folder=Instance.new("Folder")
    folder.Name="leaderstats"
    local score=Instance.new("IntValue")
    score.Name="Ore"
    score.Parent=folder
    folder.Parent=player
end
Players.PlayerAdded:Connect(playerStats)
Players.PlayerRemoving:Connect(function(player) nextMine[player]=nil end)
for _,player in Players:GetPlayers() do playerStats(player) end
local function spawnBlock(x,y,z)
    if live>=maxBlocks then return end
    local roll=rng:NextInteger(1,100)
    local ore=palette[if roll<=6 then 3 elseif roll<=26 then 2 else 1]
    local p=Instance.new("Part")
    p.Name=ore.name
    p.Size=Vector3.new(size,size,size)
    p.Position=Vector3.new(x*size,y*size+2,z*size+32)
    p.Anchored=true
    p.Color=ore.color
    p.Material=Enum.Material.Slate
    p.Parent=map
    live+=1
    local detector=Instance.new("ClickDetector")
    detector.MaxActivationDistance=14
    detector.Parent=p
    local claimed=false
    detector.MouseClick:Connect(function(player)
        if claimed or p.Parent~=map then return end
        local char=player.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local stats=player:FindFirstChild("leaderstats")
        local score=stats and stats:FindFirstChild("Ore")
        if not root or not hum or hum.Health<=0 or not score or not score:IsA("IntValue") then return end
        local offset=p.Position-root.Position
        if offset.Magnitude>14 or offset.Magnitude<.01 then return end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={char}
        local hit=workspace:Raycast(root.Position,offset,params)
        if not hit or hit.Instance~=p then return end
        local now=os.clock()
        if now<(nextMine[player] or 0) then return end
        nextMine[player]=now+.25
        claimed=true
        score.Value=math.min(1000000000,score.Value+ore.value)
        live-=1
        p:Destroy()
    end)
end
local function fill()
    cycle+=1
    map:ClearAllChildren()
    live=0
    for y=0,4 do
        for x=-6,5 do
            for z=0,11 do spawnBlock(x,y,z) end
        end
    end
end
fill()
while true do
    task.wait(5)
    if live==0 then fill() end
end
