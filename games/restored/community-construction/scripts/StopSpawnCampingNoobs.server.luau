-- Community Construction: randomized spawn, server-owned and bounded.
local Players = game:GetService("Players")
local rng = Random.new()
local function spawnCharacter(player, character)
    local root = character:WaitForChild("HumanoidRootPart", 10)
    if not root or player.Character ~= character or not character.Parent then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}
    params.RespectCanCollide = true
    for _ = 1, 12 do
        local x, z = rng:NextNumber(-64, 64), rng:NextNumber(-64, 64)
        local hit = workspace:Raycast(Vector3.new(x, 100, z), Vector3.new(0, -200, 0), params)
        if hit and hit.Normal.Y > 0.5 and player.Character == character and character.Parent then
            local position = hit.Position + Vector3.new(0, 5, 0)
            character:PivotTo(CFrame.new(position))
            return
        end
    end
end
local function bind(player)
    player.CharacterAdded:Connect(function(character) task.spawn(spawnCharacter, player, character) end)
    if player.Character then task.spawn(spawnCharacter, player, player.Character) end
end
Players.PlayerAdded:Connect(bind)
for _, player in Players:GetPlayers() do bind(player) end
