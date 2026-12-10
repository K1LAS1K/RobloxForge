-- Original RobloxForge MIT; Packt ObbyDemo original layout.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Physics=game:GetService("PhysicsService")
local event=RS:WaitForChild("Effect")
local states,checkpoints={},{}
for _,part in workspace.SpawnParts:GetChildren() do
    local stage=part:FindFirstChild("Stage")
    if part:IsA("BasePart") and stage and stage:IsA("IntValue") then checkpoints[stage.Value]=part end
end
pcall(function() Physics:RegisterCollisionGroup("ObbyPlayers") end)
pcall(function() Physics:CollisionGroupSetCollidable("ObbyPlayers","ObbyPlayers",false) end)
local function onPlayer(p)
    if states[p] then return end
    local stats=Instance.new("Folder");stats.Name="leaderstats"
    local coins=Instance.new("IntValue");coins.Name="Coins";coins.Parent=stats
    local stage=Instance.new("IntValue");stage.Name="Stage";stage.Value=1;stage.Parent=stats
    stats.Parent=p
    local state={coins=coins,stage=stage,claimed={},damage={},lastShop=-math.huge,boost=false}
    states[p]=state
    local function spawnChar(c)
        state.boost=false
        local function group(d)
            if d:IsA("BasePart") then pcall(function() d.CollisionGroup="ObbyPlayers" end) end
        end
        for _,d in c:GetDescendants() do group(d) end
        c.DescendantAdded:Connect(group)
        local hrp=c:WaitForChild("HumanoidRootPart",8)
        local target=checkpoints[stage.Value]
        if hrp and target and p.Character==c and c.Parent then c:PivotTo(target.CFrame*CFrame.new(0,4,0)) end
    end
    p.CharacterAdded:Connect(spawnChar)
    if p.Character then task.spawn(spawnChar,p.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
for _,p in Players:GetPlayers() do onPlayer(p) end
local function contact(part,hit)
    local c=hit:FindFirstAncestorOfClass("Model")
    local p=c and Players:GetPlayerFromCharacter(c)
    local hrp=c and c:FindFirstChild("HumanoidRootPart")
    local hum=c and c:FindFirstChildOfClass("Humanoid")
    if not p or not states[p] or not hrp or not hum or hum.Health<=0 then return end
    if (hrp.Position-part.Position).Magnitude>part.Size.Magnitude/2+5 then return end
    return p,hum,states[p]
end
local function potion(p,state)
    local shop=RS:FindFirstChild("ShopItems")
    local source=shop and shop:FindFirstChild("Spring Potion")
    local bag=p:FindFirstChildOfClass("Backpack")
    if not source or not source:IsA("Tool") or not bag or state.boost or state.coins.Value<5 then return end
    if bag:FindFirstChild(source.Name) or (p.Character and p.Character:FindFirstChild(source.Name)) then return end
    local tool=source:Clone()
    for _,d in tool:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() end end
    local used=false
    tool.Activated:Connect(function()
        local c=p.Character;local hum=c and c:FindFirstChildOfClass("Humanoid")
        if used or state.boost or tool.Parent~=c or not hum or hum.Health<=0 then return end
        used=true;state.boost=true
        local old,oldMode=hum.JumpPower,hum.UseJumpPower
        hum.UseJumpPower=true;hum.JumpPower=90;tool:Destroy()
        task.delay(30,function()
            if hum.Parent and p.Character==c then hum.JumpPower=old;hum.UseJumpPower=oldMode;state.boost=false end
        end)
    end)
    state.coins.Value-=5;tool.Parent=bag
end
for _,groupName in {"KillParts","DamageParts","SpawnParts","RewardParts","BadgeParts","PurchaseParts","ShopParts"} do
    local folder=workspace:FindFirstChild(groupName)
    if not folder then continue end
    for _,part in folder:GetChildren() do
        if not part:IsA("BasePart") then continue end
        if groupName=="BadgeParts" or groupName=="PurchaseParts" then
            part.Color=Color3.fromRGB(100,100,100)
            local gui=Instance.new("BillboardGui");gui.Size=UDim2.fromOffset(160,32);gui.StudsOffset=Vector3.new(0,3,0);gui.Parent=part
            local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.Text="External demo disabled";label.TextScaled=true;label.Parent=gui
            continue
        end
        part.Touched:Connect(function(hit)
            local p,hum,state=contact(part,hit)
            if not p then return end
            if groupName=="KillParts" then hum.Health=0
            elseif groupName=="DamageParts" then
                local now=os.clock()
                if now-(state.damage[part] or -math.huge)>=.5 then
                    state.damage[part]=now
                    local v=part:FindFirstChild("Damage")
                    if v and v:IsA("IntValue") then hum:TakeDamage(math.clamp(v.Value,0,100)) end
                end
            elseif groupName=="SpawnParts" then
                local v=part:FindFirstChild("Stage")
                if v and v:IsA("IntValue") and v.Value==state.stage.Value+1 then
                    state.stage.Value=v.Value;event:FireClient(p,part)
                end
            elseif groupName=="RewardParts" then
                local v=part:FindFirstChild("Reward")
                if v and v:IsA("IntValue") and not state.claimed[part] then
                    state.claimed[part]=true;state.coins.Value+=math.clamp(v.Value,0,100);event:FireClient(p,part)
                end
            elseif groupName=="ShopParts" then
                local now=os.clock()
                if now-state.lastShop>=1 then state.lastShop=now;potion(p,state) end
            end
        end)
    end
end
