-- Community Construction: original Minutes Building score; one bounded update loop.
local Players = game:GetService("Players")
local joined = {}
local function bind(player)
    if joined[player] then return end
    local stats = player:FindFirstChild("leaderstats")
    if not stats then
        stats = Instance.new("Folder")
        stats.Name = "leaderstats"
        stats.Parent = player
    end
    if not stats:IsA("Folder") then return end
    local score = stats:FindFirstChild("Minutes Building")
    if not score then
        score = Instance.new("IntValue")
        score.Name = "Minutes Building"
        score.Parent = stats
    end
    if not score:IsA("IntValue") then return end
    joined[player] = {started = os.clock(), score = score}
end
Players.PlayerAdded:Connect(bind)
Players.PlayerRemoving:Connect(function(player) joined[player] = nil end)
for _, player in Players:GetPlayers() do bind(player) end
while true do
    task.wait(5)
    for player, record in pairs(joined) do
        if player.Parent == Players and record.score.Parent then
            record.score.Value = math.floor((os.clock() - record.started) / 60)
        else
            joined[player] = nil
        end
    end
end
