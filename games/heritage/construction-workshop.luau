-- Original bounded construction mode shared by two historical map adaptations.
-- Runs in the reviewed former Workspace leaderboard script slot.
local Players = game:GetService("Players")
local folder = Instance.new("Folder")
folder.Name = "ForgeWorkshop"
local highest = 0
local center = Vector3.zero
local count = 0
for _, p in workspace:GetDescendants() do
	if p:IsA("BasePart") and p.Anchored then
		highest = math.max(highest, p.Position.Y + p.Size.Magnitude/2)
		center += p.Position
		count += 1
	end
end
if count > 0 then center /= count end
local origin = Vector3.new(center.X, highest + 12, center.Z)
local function make(name, size, position, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = position
	p.Color = color
	p.Parent = folder
	return p
end
local platform = make("WorkshopBase", Vector3.new(66,2,66),origin-Vector3.new(0,1,0),Color3.fromRGB(75,85,100))
local spawn = Instance.new("SpawnLocation")
spawn.Name = "WorkshopSpawn"
spawn.Anchored = true
spawn.Size = Vector3.new(7,1,7)
spawn.Position = origin + Vector3.new(0,1,0)
spawn.Neutral = true
spawn.Duration = 0
spawn.Parent = folder
local last = {}
local owned = {}
local records = {}
local function valid(player, cell)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local now = os.clock()
	if not root or not hum or hum.Health <= 0 or (root.Position-cell.Position).Magnitude > 17 then return false end
	if (last[player] or 0) > now then return false end
	last[player] = now+0.25
	return true
end
for x=-3,3 do
	for z=-3,3 do
		if x == 0 and z == 0 then continue end
		local tile = make("BuildCell",Vector3.new(7.6,0.3,7.6),origin+Vector3.new(x*8,0.15,z*8),Color3.fromRGB(108,132,156))
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Build / remove"
		prompt.ObjectText = "Your block"
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.HoldDuration = 0.2
		prompt.Parent = tile
		local record = {owner=nil,block=nil}
		table.insert(records,record)
		prompt.Triggered:Connect(function(player)
			if not valid(player,tile) then return end
			if record.owner == player then
				record.block:Destroy()
				record.block=nil
				record.owner=nil
				owned[player]=math.max(0,(owned[player] or 1)-1)
			elseif record.owner == nil and (owned[player] or 0)<12 then
				record.block=make("PlacedBlock",Vector3.new(6,4,6),tile.Position+Vector3.new(0,2.15,0),Color3.fromRGB(55,180,138))
				record.owner=player
				owned[player]=(owned[player] or 0)+1
			end
		end)
	end
end
folder.Parent = workspace
local function setup(p)
	p.RespawnLocation = spawn
	local function character(c)
		local r=c:WaitForChild("HumanoidRootPart",10)
		if r and p.Character==c then c:PivotTo(CFrame.new(spawn.Position+Vector3.new(0,4,0))) end
	end
	p.CharacterAdded:Connect(character)
	if p.Character then task.spawn(character,p.Character) end
end
Players.PlayerAdded:Connect(setup)
for _,p in Players:GetPlayers() do setup(p) end
Players.PlayerRemoving:Connect(function(p)
	for _,r in records do
		if r.owner==p then r.block:Destroy();r.block=nil;r.owner=nil end
	end
	owned[p]=nil;last[p]=nil
end)
