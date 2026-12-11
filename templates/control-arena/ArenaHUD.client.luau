--!strict
local player = game:GetService("Players").LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "ControlArenaHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.Size = UDim2.new(1,-24,0,144)
panel.Position = UDim2.fromOffset(12,12)
panel.BackgroundColor3 = Color3.fromRGB(24,31,44)
panel.Parent = gui
local size = Instance.new("UISizeConstraint")
size.MaxSize = Vector2.new(390,144)
size.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0,12)
corner.Parent = panel
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1,-20,1,-12)
label.Position = UDim2.fromOffset(10,6)
label.BackgroundTransparency = 1
label.Font = Enum.Font.GothamMedium
label.TextColor3 = Color3.fromRGB(245,248,255)
label.TextSize = 17
label.TextWrapped = true
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Top
label.Parent = panel
local function refresh()
	local phase = workspace:GetAttribute("ForgeArenaPhase") or "waiting"
	local blue = workspace:GetAttribute("ForgeArenaBlue") or 0
	local red = workspace:GetAttribute("ForgeArenaRed") or 0
	local remaining = workspace:GetAttribute("ForgeArenaTime") or 0
	local owner = workspace:GetAttribute("ForgeArenaOwner") or "Neutral"
	local point = workspace:GetAttribute("ForgeArenaPoint") or "empty"
	local progress = workspace:GetAttribute("ForgeArenaProgress") or 0
	local winner = workspace:GetAttribute("ForgeArenaWinner") or ""
	local team = player:GetAttribute("ForgeArenaTeam") or "Spectator"
	local hint = if phase=="waiting" then "Waiting for both teams"
		elseif phase=="intermission" then "Match starting"
		elseif phase=="results" then "Result: "..winner
		elseif point=="capturing" then "Capturing: "..tostring(progress).."%"
		else "Point: "..owner.." / "..point
	label.Text = string.format("CONTROL ARENA | %s\nBLUE %d  -  %d RED   |   %ds\n%s\nStand inside the point without opponents.",team,blue,red,remaining,hint)
end
for _, key in {"Phase","Blue","Red","Time","Owner","Point","Winner","Progress"} do
	workspace:GetAttributeChangedSignal("ForgeArena"..key):Connect(refresh)
end
player:GetAttributeChangedSignal("ForgeArenaTeam"):Connect(refresh)
refresh()
