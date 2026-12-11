--!strict
-- Original finite multiplayer gathering example. No remotes or data store.
local Players = game:GetService("Players")
local E = require(script.Parent:WaitForChild("ExpeditionState"))
local Ledger = require(script.Parent:WaitForChild("ResourceLedger"))
local Objectives = require(script.Parent:WaitForChild("ObjectiveSet"))
local Cooldowns = require(script.Parent:WaitForChild("Cooldowns"))
local Node = require(script.Parent:WaitForChild("ResourceNode"))
local states = {}
local folder = Instance.new("Folder")
folder.Name = "ExpeditionStations"
folder.Parent = workspace

local function sync(player, state)
	local s = state.quest.snapshot()
	player:SetAttribute("ExpCrystal", s.progress.crystal)
	player:SetAttribute("ExpOre", s.progress.ore)
	player:SetAttribute("ExpCoins", s.balances.coins)
	player:SetAttribute("ExpClaimed", s.claimed)
end
local function add(player)
	if player.Parent ~= Players or states[player] then return end
	local state = {quest = E.new(Ledger, Objectives), gate = Cooldowns.new({interact = 0.65})}
	states[player] = state
	sync(player, state)
end
Players.PlayerAdded:Connect(add)
Players.PlayerRemoving:Connect(function(player) states[player] = nil end)
for _, player in Players:GetPlayers() do add(player) end

local function nearby(player, part)
	if player.Parent ~= Players or not states[player] then return false end
	local character = player.Character
	if not character or not character:IsDescendantOf(workspace) then return false end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then return false end
	local distance = (root.Position - part.Position).Magnitude
	return distance == distance and distance <= 10
end
local function station(name, position, color, action)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = Vector3.new(4, 4, 4)
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = folder
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = name
	prompt.ActionText = action
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = true
	prompt.HoldDuration = 0.35
	prompt.Parent = part
	return part, prompt
end
local nodes = {}
local function resource(kind, name, position, color)
	local part, prompt = station(name, position, color, "Gather")
	local node = Node.new(4, 8)
	table.insert(nodes, {part = part, prompt = prompt, node = node, color = color})
	prompt.Triggered:Connect(function(player)
		if not nearby(player, part) then return end
		local state = states[player]
		local now = time()
		if not state.quest.canCollect(kind) then return end
		if not state.gate.tryUse("interact", now) then return end
		if not node.take(now) then return end
		-- No yielding between eligibility, node depletion and collection.
		assert(state.quest.collect(kind), "collection invariant")
		sync(player, state)
	end)
end
resource("crystal", "Crystal", Vector3.new(-12, 2, -10), Color3.fromRGB(89, 220, 240))
resource("crystal", "Crystal", Vector3.new(-12, 2, 10), Color3.fromRGB(89, 220, 240))
resource("ore", "Ore", Vector3.new(12, 2, -10), Color3.fromRGB(185, 133, 82))
resource("ore", "Ore", Vector3.new(12, 2, 10), Color3.fromRGB(185, 133, 82))
local desk, claim = station("Expedition Desk", Vector3.new(0, 2, 18), Color3.fromRGB(105, 210, 135), "Claim 25 coins")
claim.Triggered:Connect(function(player)
	if not nearby(player, desk) then return end
	local state = states[player]
	if not state.gate.tryUse("interact", time()) then return end
	if state.quest.claim() then sync(player, state) end
end)
-- One fixed-rate loop for four nodes; no per-interaction delayed tasks.
while task.wait(0.25) do
	local now = time()
	for _, entry in nodes do
		local remaining = entry.node.snapshot(now)
		local available = remaining ~= nil and remaining > 0
		entry.prompt.Enabled = available
		entry.part.Color = if available then entry.color else Color3.fromRGB(70, 75, 82)
		entry.part:SetAttribute("Remaining", remaining or 0)
	end
end
