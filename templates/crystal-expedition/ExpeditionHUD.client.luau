--!strict
-- Replicated display only. All state mutations live on the server.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "ExpeditionHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.Size = UDim2.new(1, -24, 0, 126)
panel.Position = UDim2.fromOffset(12, 12)
panel.BackgroundColor3 = Color3.fromRGB(25, 33, 48)
panel.Parent = gui
local constraint = Instance.new("UISizeConstraint")
constraint.MaxSize = Vector2.new(340, 126)
constraint.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -24, 1, -16)
label.Position = UDim2.fromOffset(12, 8)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(240, 247, 255)
label.TextSize = 16
label.Font = Enum.Font.GothamMedium
label.TextWrapped = true
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Top
label.Parent = panel
local function refresh()
	local crystals = player:GetAttribute("ExpCrystal") or 0
	local ore = player:GetAttribute("ExpOre") or 0
	local coins = player:GetAttribute("ExpCoins") or 0
	local claimed = player:GetAttribute("ExpClaimed") == true
	local hint = if claimed then "Expedition complete!" elseif crystals >= 3 and ore >= 2 then "Visit the green desk to claim." else "Walk to a station and use its prompt."
	label.Text = string.format("CRYSTAL EXPEDITION\nCrystals: %d/3   Ore: %d/2\nCoins: %d\n%s", crystals, ore, coins, hint)
end
for _, key in {"ExpCrystal", "ExpOre", "ExpCoins", "ExpClaimed"} do
	player:GetAttributeChangedSignal(key):Connect(refresh)
end
refresh()
